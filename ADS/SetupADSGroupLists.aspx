<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupADSGroupLists.aspx.vb"
    Inherits="ADS_SetupADSGroupLists" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmADSGrplist" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmADSGrplist" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpADSGrplist" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramADSGrplist" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblADSGrpList">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblADSGrpList" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAthTrainer">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAthTrainer" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSports">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSports" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblBodyAreas">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblBodyAreas" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblPlayStatus">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblPlayStatus" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblReportPeriods">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblReportPeriods" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttTypes">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttTypes" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblMedProviders">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblMedProviders" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSportsLoc">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSportsLoc" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblProtectiveGears">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblProtectiveGears" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEventTypes">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEventTypes" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblTrainCategories">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblTrainCategories" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblVirtualFiles">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblVirtualFiles" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAdminDocs">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAdminDocs" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblMedicalHistory">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblMedicalHistory" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAllergies">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAllergies" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblDoctorOrderTemplates">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblDoctorOrderTemplates" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblUserAccess">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblUserAccess" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblPortalUsers">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblPortalUsers" LoadingPanelID="ralpADSGrplist" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpADSGrplist" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbADSGrplist" runat="server">
                <script type="text/javascript" language="javascript">
                    var browserWinHeight;
                    //-----------------------------Below functions are Common ----------------//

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

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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
                        browserWinHeight = (browserWinHeight - 400);
                        document.getElementById("<%= hfBrowHt.ClientID %>").value = browserWinHeight;

                        var tabStrip = $find("<%= rtsADSGroupSetup.ClientID %>");
                        if (tabStrip != null) {
                            if (tabStrip.get_selectedTab().get_text() == "Athletic Trainers") {
                                rgAthTrainer_OnGridCreated($find("<%= rgAthTrainer.ClientID %>"), '');
                            }
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function preventBackspace(sender, e) {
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
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    //-----------------------------Below functions are Group functions----------------//

                    function rbFind_OnClientClicked(sender, args) {
                        ucSearchGroup(" g.school_flag='Y' ", "N");
                        return false;
                    }

                    function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                        document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                        document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                    }


                    function rpbGroups_OnClientItemCollapse(sender, args) {
                        rescheBarIsExpanded = !args.get_item().get_expanded();
                        args.get_item().set_text("Group - " + $find("<%= ucGroupForGridgrp.ClientID %>" + "_rcbGroup")._originalText + " - " + $find("<%= rtbName.ClientID %>").get_value());
                    }

                    function rpbGroups_OnClientItemExpand(sender, args) {
                        rescheBarIsExpanded = true;
                    }

                    function rcbGrp_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                            document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                        }
                    }

                    //-----------------------------Athletic Trainer Tab----------------//

                    function rgAthTrainer_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgAthTrainer.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgAthTrainer.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (270 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "270px";
                            }
                        }
                        if ($find("rgAthTrainer").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgAthTrainer").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgAthTrainer_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("VgAthTrainers")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }

                    function AddAthleticTrainerRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Sports Tab----------------//

                    function rgSports_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgSports.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgSports.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgSports").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgSports").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddSportsRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Body Area Tab----------------//

                    function rgBodyAreas_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgBodyAreas.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgBodyAreas.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgBodyAreas").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgBodyAreas").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }


                    function AddBodyAreasRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Play Status Tab----------------//

                    function rgPlayStatus_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgPlayStatus.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgPlayStatus.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (230 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "230px";
                            }
                        }
                        if ($find("rgPlayStatus").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgPlayStatus").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddPlayStatusRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    function rcbGroupPlayStaus_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        }
                    }

                    function rbCopy_OnClientClicking(sender, args) {
                        var rcbGroup = $find("<%= ucGroupForGridPlay.ClientID %>" + "_rcbGroup");
                        if (rcbGroup.get_value() == "") {
                            alert("Please select a group to copy the play status to");
                            args.set_cancel(true);
                        }
                        if (rcbGroup.get_value() == document.getElementById("<%= hfGroupId.ClientID %>").value) {
                            alert("Please select a different group to copy");
                            args.set_cancel(true);
                        }
                    }

                    function rcbGroupPlayStaus_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                        }
                    }

                    //-----------------------------Reporting Periods Tab----------------//

                    function rgReportPeriods_OnGridCreated(sender, args) {
                        var ReportPeriodsHt = browserWinHeight * 0.8;
                        var scrollArea = $find("<%= rgReportPeriods.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgReportPeriods.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgReportPeriods").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgReportPeriods").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddReportingRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Attachment Types Tab----------------//

                    function rgAttachmentTypes_OnGridCreated(sender, args) {
                        var AttachmentTypeHt = browserWinHeight * 0.8;
                        var scrollArea = $find("<%= rgAttachmentTypes.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgAttachmentTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgAttachmentTypes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgAttachmentTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddAttachmentRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Medical Providers Tab----------------//

                    function rgMedProviders_OnGridCreated(sender, args) {
                        var MedProvidersHt = browserWinHeight * 0.8;
                        var scrollArea = $find("<%= rgMedProviders.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgMedProviders.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgMedProviders").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgMedProviders").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddMedicalRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }


                    //-----------------------------Sports Location Tab----------------//

                    function rgSportsLoc_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgSportsLoc.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgSportsLoc.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgSportsLoc").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgSportsLoc").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddLocationsRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Protective Gears Tab----------------//

                    function rgProtectiveGears_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgProtectiveGears.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgProtectiveGears.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgProtectiveGears").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgProtectiveGears").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddProtectiveRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Event Types Tab----------------//

                    function rgEventTypes_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgEventTypes.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgEventTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgEventTypes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgEventTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddEventRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Training Categories Tab----------------//

                    function rgTrainCategories_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgTrainCategories.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgTrainCategories.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgTrainCategories").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTrainCategories").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddTrainingRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Virtual Files Tab----------------//

                    function rgVirtualFiles_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgVirtualFiles.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgVirtualFiles.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgVirtualFiles").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgVirtualFiles").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddVirtualRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }


                    //-----------------------------Admin Docs Tab----------------//

                    function rgAdminDocs_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgAdminDocs.clientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgAdminDocs.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (145 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }

                            else {
                                scrollArea.style.height = "145px";
                            }
                        }
                        if ($find("rgAdminDocs").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgAdminDocs").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgAdminDocs_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("VgAdminDocs")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }

                        if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Delete") {
                            if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "Signed") {
                                alert("Please save or cancel To be signed during changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    //Function that pass value to get Admin Docs Attachments
                    function imgAdminDocAttach_OnClientClick(sender, NewIndex) {
                        var rebindChildGrid = "N";
                        if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "Signed") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                        else {
                            var rowindex = document.getElementById("<%= hfRowIndex.ClientID %>").value;
                            var rgAdminDocs = $find("<%= rgAdminDocs.ClientID%>").get_masterTableView();
                            if (NewIndex != rowindex) {
                                $find("<%= rgAdminDocs.ClientID %>").clearSelectedItems();
                                $find("<%= rgAdminDocs.ClientID %>").get_masterTableView().get_dataItems()[NewIndex].set_selected(true);
                            }
                            if (NewIndex == rowindex && rebindChildGrid == "N") {
                                var GrpComDocId = $find("<%= rgAdminDocs.ClientID %>").get_masterTableView().get_dataItems()[NewIndex].getDataKeyValue("GRP_COMP_DOC_ID");
                                if (GrpComDocId != null) {
                                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfGrpComDocId").value = GrpComDocId;
                                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "GRP_COMP_DOC_ID";
                                    document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                                    GetBindAttachments();
                                    return false;
                                }
                                else {
                                    alert("Please select a Document record");
                                }
                            }
                        }
                    }

                    var AllowRowSelect = "Y";
                    var SelectedIndex;

                    function VgAdminDocs_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function VgAdminDocs_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%=hfSaveChang.ClientID %>").value == "Signed") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }
                        }
                    }

                    function AdminAddNewRcrdBn_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "Signed") {
                            alert("Please save or cancel To be signed during changes");
                            return false;
                        }

                    }

                    function lnkCmdItemText_OnClientClick(sender) {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;

                        }

                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "Signed") {
                            alert("Please save or cancel To be signed during changes");
                            return false;
                        }
                    }

                    function lnkAdminDocClearFilter_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "Signed") {
                            alert("Please save or cancel To be signed during changes");
                            return false;
                        }
                    }

                    function lnkAdminDocShowFilter_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "Signed") {
                            alert("Please save or cancel To be signed during changes");
                            return false;
                        }
                    }

                    function imgAdminDocRefresh_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "Signed") {
                            alert("Please save or cancel To be signed during changes");
                            return false;
                        }
                    }

                    function rgTobeSignduring_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgTobeSignduring.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgTobeSignduring.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (70 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }

                            else {
                                scrollArea.style.height = "70px";
                            }
                        }
                        if ($find("rgTobeSignduring").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTobeSignduring").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgTobeSignduring_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("VgTobeSign")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }

                        if (args.get_commandName() == "InitInsert") {
                            if ($find("<%=rgAdminDocs.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a Admin Docs");
                                args.set_cancel(true);
                                return false;
                            }
                        }

                        if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Delete") {
                            if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "AdminDocs") {
                                alert("Please save or cancel Admin Docs changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function SignAddNewRcrdBn_OnClientClick(sender) {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "AdminDocs") {
                            alert("Please save or cancel Admin Docs changes");
                            return false;
                        }

                        if ($find("<%=rgAdminDocs.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Admin Docs");
                            return false;
                        }
                    }

                    function lnkSignCmdItemText_OnClientClick(sender) {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            return false;

                        }

                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "AdminDocs") {
                            alert("Please save or cancel Admin Docs changes");
                            return false;
                        }

                        if ($find("<%=rgAdminDocs.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Admin Docs");
                            return false;
                        }
                    }

                    function lnkSignDocClearFilter_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "AdminDocs") {
                            alert("Please save or cancel Admin Docs changes");
                            return false;
                        }
                        if ($find("rgAdminDocs").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Admin Docs");
                            return false;
                        }
                    }

                    function lnkSignDocShowFilter_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "AdminDocs") {
                            alert("Please save or cancel Admin Docs changes");
                            return false;
                        }
                        if ($find("rgAdminDocs").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Admin Docs");
                            return false;
                        }
                    }

                    function imgSignDocRefresh_OnClientClick(sender) {
                        if (document.getElementById("<%= hfSaveChang.ClientID %>").value == "AdminDocs") {
                            alert("Please save or cancel Admin Docs changes");
                            return false;
                        }
                        if ($find("rgAdminDocs").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Admin Docs");
                            return false;
                        }
                    }

                    function rcbReportPeriod_OnClientSelectedIndexChanged(sender, eventArgs) {
                        if (sender.get_selectedItem() != null) {
                            var EffDate = $telerik.findElement(eventArgs.get_item().get_element(), "lblEffDate").innerHTML;
                            var TermDate = $telerik.findElement(eventArgs.get_item().get_element(), "lblTermDate").innerHTML;
                            $find(sender.get_id().replace("rcbReportPeriod", "rtbEffDate")).set_value(EffDate);
                            $find(sender.get_id().replace("rcbReportPeriod", "rtbTermDate")).set_value(TermDate);
                        }
                        $find(sender.get_id().replace("rcbReportPeriod", "rdpDueDate")).get_dateInput().focus();
                    }


                    //-----------------------------Medical History Tab----------------//

                    function rgMedicalHistory_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgMedicalHistory.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgMedicalHistory.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgMedicalHistory").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgMedicalHistory").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddMedicalRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    function rcbDecription_OnClientSelectedIndexChanged(sender, eventArgs) {
                        var rcbDecription = sender.get_id();
                        var senderID = sender.get_element().id;
                        var lblItmDocType = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                        $find(sender.get_id().replace("rcbDecription", "rtbGrpFillDocType")).set_value(lblItmDocType);
                    }

                    function rcbDescription_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            var rtbGrpFillDocType = $find(sender.get_id().replace("rcbDecription", "rtbGrpFillDocType"));
                            rtbGrpFillDocType.set_value("");
                        }
                    }

                    //-----------------------------Allergies Tab----------------//

                    function rgAllergies_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgAllergies.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgAllergies.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (250 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "250px";
                            }
                        }
                        if ($find("rgAllergies").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgAllergies").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function AddAllergiesRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Doctor Order Templates Tab----------------//

                    function rgDoctorOrderTemplates_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgDoctorOrderTemplates.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (230 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "230px";
                            }
                        }
                        if ($find("rgDoctorOrderTemplates").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgDoctorOrderTemplates").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgDoctorOrderTemplates_OnCommand(sender, args) {
                        if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                            alert("Please select a Group");
                            args.set_cancel(true);
                        }
                    }

                    function rbCopyDoc_OnClientClicking(sender, args) {
                        var rcbGroup = $find("<%= ucGroupForGridDoctor.ClientID %>" + "_rcbGroup");

                        if ($find("rgDoctorOrderTemplates").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select Doctor Order Template(s) to copy.");
                            args.set_cancel(true);
                        }

                        if ((rcbGroup.get_value() == "") && ($find("rgDoctorOrderTemplates").get_masterTableView().get_selectedItems().length > 0)) {
                            alert("Please select a group to copy");
                            args.set_cancel(true);
                        }

                        if ((rcbGroup.get_value() != "") && ($find("rgDoctorOrderTemplates").get_masterTableView().get_selectedItems().length > 0)) {
                            if (confirm("Templates will be copied, only if the treatments exist in destination group. Are you sure you want to continue? ") == true) {
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }

                    // Dhamu commented for copy with in group on 13-Jan-2015
                    //                    if (rcbGroup.get_value() == document.getElementById("<%= hfGroupId.ClientID %>").value) {
                        //                        alert("Please select a different group to copy");
                        //                        args.set_cancel(true);
                        //                    }

                    }

                    function rcbGroupDocOrder_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbDocGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        }
                    }

                    function rcbGroupDocOrder_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDocGroupName.ClientID %>").set_value("");
                        }
                    }

                    function lnkDocOrderShowHideFilter_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfGroupId.ClientID%>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    function imgRefresh_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfGroupId.ClientID%>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    //-----------------------------Doctor Order Templates Tab End----------------//

                    // ---------------------------------------------------Nutrition tab----------------------------------------------------------//
                    function rgNutritionForms_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgNutritionForms.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.7;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgNutritionForms.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }

                            else {

                                scrollArea.style.height = provdecidedHt + "px";
                            }

                        }
                    }

                    function rcbDestGrp_OnClientKeyPressing(sender, eventArgs) {
                        if (sender.get_highlightedItem() != null) {
                            if (eventArgs.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());


                            }
                        }
                    }

                    function rcbDestGrp_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    }


                    function rcbDestGrp_OnClientItemsRequested(sender, eventargs) {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbDestGrp_OnClientSelectedIndexChanged(sender, args) {
                        var rcbDestGrp = sender.get_id();
                        var senderID = sender.get_element().id;
                        $find("<%= rtbNutGrpName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("name"));
                    }

                    function rbcopies_OnClientClicking(sender, args) {
                        if ($find("<%= rgNutritionForms.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select any items");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgNutritionForms.ClientID %>").get_masterTableView().get_selectedItems().length != 0 && $find("<%= rcbDestGrp.ClientID %>").get_value() == "") {
                            alert("Please select the Destination Group to copy the Nutrition Forms");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rgNutritionForms.ClientID %>").get_masterTableView().get_selectedItems().length == 0 && $find("<%= rcbDestGrp.ClientID %>").get_value() == "") {
                            alert("Please select the Destination Group to copy the Nutrition Forms");
                            args.set_cancel(true);
                        }
                    }
                    //-----------------------------Nutritionist Tab----------------//
                    function rgNutritionist_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgNutritionist.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 1.5;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgNutritionist.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }

                            else {

                                scrollArea.style.height = provdecidedHt + "px";
                            }

                        }
                    }

                    function DoNotAllowToEdit(WarMsg, chkID) {
                        if (WarMsg != "") {
                            alert(WarMsg);
                        }

                        if (chkID.checked) {
                            chkID.checked = false;
                        }
                        else {
                            chkID.checked = true;
                        }
                    }

                    function rgNutritionist_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("VgNutritionist")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }

                    function AddNutritionistRecordButton_OnClientClick(sender) {
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                    }

                    // Added by shabitha (09-19-17) to allow to enter only numbers

                    function OnkeyPressSoftTinExtn(sender, args) {
                        var char = args.get_keyCharacter();
                        if (char == "0" || char == "1" || char == "2" || char == "3" || char == "4" || char == "5" || char == "6" || char == "7" || char == "8" || char == "9") {

                        }
                        else {
                            args.set_cancel(true);
                        }
                    }

                    //---------- Activate/InActivate Students - Start --------//

                    function rgActiveStudents_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgActiveStudents.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 1.5;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgActiveStudents.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }
                    }

                    function rgActiveStudents_OnCommand(sender, args) {
                        if (args.get_commandName() == "Filter") {
                            if ($find("<%= rcbActiveSport.ClientID %>").get_value() == "") {
                                alert("Please select sport");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rcbSport_OnClientItemsRequesting(sender, args) {
                        if (document.getElementById("<%=hfGroupId.ClientID%>").value == "") {
                            alert("Please select group");
                            args.set_cancel(true);
                        }
                    }

                    function rbActivate_OnClientClicking(sender, args) {                        
                        if ($find("<%= rgActiveStudents.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record.");
                            args.set_cancel(true);
                        }
                        else {
                            if (confirm("Are you sure you want to activate the selected students?") == false)
                                args.set_cancel(true);
                        }
                    }

                    function rbInactivate_OnClientClicking(sender, args) {
                        if ($find("<%= rgActiveStudents.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a record.");
                            args.set_cancel(true);
                        }
                        else {
                            if (confirm("Are you sure you want to inactivate the selected students?") == false)
                                args.set_cancel(true);
                        }
                    }

                    //---------- Activate/InActivate Students - End --------//

                    // Default Student Password Tab - Start                    

                    function rbSave_OnClientClicking(sender, args) {
                        if (document.getElementById("<%=hfGroupId.ClientID%>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                        else if ($find("<%=rtbPassword.ClientID%>").get_value().length < 6) {
                            alert("Please enter atleast 6 characters.");
                            args.set_cancel(true);
                        }
                    }

                    function rbCancel_OnClientClicking(sender, args) {
                        if (document.getElementById("<%=hfGroupId.ClientID%>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                    }

                    function rbDftPwd_OnClientClicking(sender, args) {
                        if (document.getElementById("<%=hfGroupId.ClientID%>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                        else if (!Page_ClientValidate('vgDefaultSport')) {
                            Page_BlockSubmit = false;
                            args.set_cancel(true);
                        }                      
                    }

                    function rbUpdStudent_OnClientClicking(sender, args) {                        
                        var sportName = $find("<%= rcbSport.ClientID %>").get_text();
                        if (document.getElementById("<%=hfGroupId.ClientID%>").value == "") {
                            alert("Please select Group");
                            args.set_cancel(true);
                        }
                        else if (!Page_ClientValidate('vgDefaultSport')) {
                            Page_BlockSubmit = false;
                            args.set_cancel(true);
                        }                        
                        else {                            
                            if (confirm("Are you sure you want to update default password for " + sportName + " students?") == false)
                                args.set_cancel(true);
                        }
                    }                    

                    function rbPrintPdf_OnClientClicked(sender, args) {
                        $find("<%= ralpADSGrplist.ClientID %>").show("<%= tblDefaultPwd.ClientID %>");
                        PageMethods.RunDefaultStudentPasswordReport(document.getElementById("<%=hfGroupId.ClientID%>").value, $find("<%= rcbSport.ClientID%>").get_value(),"PDF"
                            , GetReportFileNameSuccess, GetReportFileNameFailure);
                        return false;
                    }

                    function rbPrintExcel_OnClientClicked(sender, args) {
                        $find("<%= ralpADSGrplist.ClientID %>").show("<%= tblDefaultPwd.ClientID %>");
                        PageMethods.RunDefaultStudentPasswordReport(document.getElementById("<%=hfGroupId.ClientID%>").value
                            , $find("<%= rcbSport.ClientID%>").get_value(),"xlsx", GetReportFileNameSuccess, GetReportFileNameFailure);
                        return false;
                    }

                    function GetReportFileNameSuccess(result) {
                        result = result.split("|");
                        if (result[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = result[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(result[1]);
                        }
                        $find("<%= ralpADSGrplist.ClientID %>").hide("<%= tblDefaultPwd.ClientID %>");
                        return false;
                    }
                    function GetReportFileNameFailure(result) {
                        alert(result.get_message());
                        $find("<%= ralpADSGrplist.ClientID %>").hide("<%= tblDefaultPwd.ClientID %>");
                        return false;
                    }

                    // Default Student Password Tab - End

                    //Missing Destination Group Treatment List --Begin

//function onRequestStart(sender, args) {
//  if (args.get_eventTarget().indexOf("ExportToExcelButton") >= 0)
//    args.set_enableAjax(false);
//}
                    function rbMissingTrmts_OnClientClicking(sender, args) {
                        
                        $find("<%= ralpADSGrplist.ClientID %>").show("<%= tblMissingTreatments.ClientID %>");
                        var rcbGroup = $find("<%= ucGroupForGridDoctor.ClientID %>" + "_rcbGroup");
                        var destinationgrpid = rcbGroup.get_value();
                        if (document.getElementById("hfGroupId").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        if (destinationgrpid == "") {
                            alert("Please select a group to copy");
                            return false;
                        }
                        var SelectCount = $find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView().get_selectedItems().length;
                        var masterTableView = $find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView();
                        if (SelectCount != 0) {
                            var docOrderTempId = "";
                            if ($find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                                docOrderTempId = $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("doc_order_temp_id");
                            }
                            else {
                                for (var item = 0; item < $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems().length; item++) {
                                    if (docOrderTempId == "")
                                        docOrderTempId = $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("doc_order_temp_id");
                                    else
                                        docOrderTempId = docOrderTempId + "," + $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("doc_order_temp_id");
                                }
                            }
                            var rgMissingTreatments = $find("<%=rgMissingTreatments.ClientID %>").get_masterTableView();
                            $find("<%= rwMissingTrmts.ClientID %>").show();
                            $find("<%= rwMissingTrmts.ClientID %>").set_title("Missing Destination Group Treatment List");
                            document.getElementById("<%= hfdocOrderTempIdlist.ClientID %>").value = docOrderTempId
                            document.getElementById("<%= hfdestinationgrpid.ClientID %>").value = destinationgrpid
                            PageMethods.GetMissingTreatmentClass(docOrderTempId, destinationgrpid, rgMissingTreatments.get_currentPageIndex(), rgMissingTreatments.get_pageSize(), rgMissingTreatments.get_sortExpressions().toString(), rgMissingTreatments.get_filterExpressions().toList(), GetMissingTreatmentListSuccess, GetMissingTreatmentListFailure);
                            return false;
                        }
                        else {
                            alert("Please select at least one Source Group Template");
                            return false;
                        }
                    }
                    function ibExportToExcel_Click(sender, args) {
                        $find("<%= rbHiddenExportExcel1.ClientID %>").click();
                        return false;
                    }

                
                    function rcb_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }
                    function imgActivityLogRefresh_OnClientClick(sender, args) {
                        BindMissingTreatments();
                        return false;
                    }

                    function GetMissingTreatmentListSuccess(result) {
                        var rgMissingTreatments = $find("<%= rgMissingTreatments.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgMissingTreatments.clearSelectedItems();
                                rgMissingTreatments.set_virtualItemCount(result[0].RowCount);
                                rgMissingTreatments.set_dataSource(result);
                                rgMissingTreatments.dataBind();
                                rgMissingTreatments.selectItem(rgMissingTreatments.get_dataItems()[0].get_element());
                                rgMissingTrmts_OnGridCreated($find("<%= rgMissingTreatments.ClientID %>"), '');
                                        $find("<%= ralpADSGrplist.ClientID %>").hide("<%= tblMissingTreatments.ClientID %>");
                                    }
                                }
                                else {
                                    BindEmptyMissingTreatmentList();
                                    $find("<%= ralpADSGrplist.ClientID %>").hide("<%= tblMissingTreatments.ClientID %>");
                        }
                        $find("<%= ralpADSGrplist.ClientID %>").hide("<%= tblMissingTreatments.ClientID %>");
                    }

                    function GetMissingTreatmentListFailure(result) {
                        $find("<%= ralpADSGrplist.ClientID %>").hide("<%= tblMissingTreatments.ClientID %>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }
                    function BindEmptyMissingTreatmentList() {
                        var rgMissingTreatments = $find("<%= rgMissingTreatments.ClientID%>").get_masterTableView();
                        rgMissingTreatments.clearSelectedItems();
                        rgMissingTreatments.set_virtualItemCount(0);
                        rgMissingTreatments.set_dataSource(new Array());
                        rgMissingTreatments.dataBind();
                        return false;
                    }


                    function rgMissingTrmts_OnCommand(sender, args)
                    {
                         args.set_cancel(true);
                         if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                             BindMissingTreatments();
                             args.set_cancel(true);
                         }
                    }
                    function BindMissingTreatments()
                    {
                        $find("<%= ralpADSGrplist.ClientID %>").show("<%= tblMissingTreatments.ClientID %>");
                        var rcbGroup = $find("<%= ucGroupForGridDoctor.ClientID %>" + "_rcbGroup");
                        var destinationgrpid = rcbGroup.get_value();
                        var SelectCount = $find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView().get_selectedItems().length;
                        var masterTableView = $find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView();
                        if (SelectCount != 0)
                        {
                            var docOrderTempId = "";
                            if ($find("<%= rgDoctorOrderTemplates.ClientID %>").get_masterTableView().get_selectedItems().length == 1)
                            {
                                     docOrderTempId = $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("doc_order_temp_id");
                            }
                            else
                            {
                                for (var item = 0; item < $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems().length; item++)
                                {
                                    if (docOrderTempId == "")
                                        docOrderTempId = $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("doc_order_temp_id");
                                    else
                                        docOrderTempId = docOrderTempId + "," + $find("<%= rgDoctorOrderTemplates.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("doc_order_temp_id");
                                }
                            }
                                 var rgMissingTreatments = $find("<%=rgMissingTreatments.ClientID %>").get_masterTableView();
                                 PageMethods.GetMissingTreatmentClass(docOrderTempId, destinationgrpid, rgMissingTreatments.get_currentPageIndex(), rgMissingTreatments.get_pageSize(), rgMissingTreatments.get_sortExpressions().toString(), rgMissingTreatments.get_filterExpressions().toList(), GetMissingTreatmentListSuccess, GetMissingTreatmentListFailure);
                                 return false;
                        }
                    }

            function rgMissingTrmt_OnRowDataBound(sender, args)
            {
                var cbUnitBasedFlag = args.get_item().findElement("cbUnitBasedFlag");
                var cbAllowForPreventativeFlag = args.get_item().findElement("cbAllowForPreventativeFlag");
                var cbAllowForUnbillableInjuryFlag = args.get_item().findElement("cbAllowForUnbillableInjuryFlag");
                var cbBillableFlag = args.get_item().findElement("cbBillableFlag");
                    var cbPortalFlag = args.get_item().findElement("cbDisplayFlag");
                        if (cbPortalFlag != null) 
                        {
                            if (args.get_dataItem()["display_flag"] == "Y")
                            cbPortalFlag.checked = true;
                        else
                            cbPortalFlag.checked = false;
                }
                if (cbBillableFlag != null)
                        {
                    if (args.get_dataItem()["billable_flag"] == "Y")
                            cbBillableFlag.checked = true;
                        else
                            cbBillableFlag.checked = false;
                }
                if (cbAllowForUnbillableInjuryFlag != null)
                        {
                    if (args.get_dataItem()["allow_for_unbillable_inj_flag"] == "Y")
                        cbAllowForUnbillableInjuryFlag.checked = true;
                        else
                        cbAllowForUnbillableInjuryFlag.checked = false;
                }
                if (cbAllowForPreventativeFlag != null)
                        {
                    if (args.get_dataItem()["allow_for_preventative_flag"] == "Y")
                        cbAllowForPreventativeFlag.checked = true;
                        else
                        cbAllowForPreventativeFlag.checked = false;
                }
                if (cbUnitBasedFlag != null)
                        {
                    if (args.get_dataItem()["unit_based_billing"] == "Y")
                        cbUnitBasedFlag.checked = true;
                        else
                        cbUnitBasedFlag.checked = false;
                    }
                    }
                    function rwMissingTreatments_OnClientClose() {
                        clearFilterMissingTrmts();
                    }

                    function rgMissingTrmts_OnGridCreated(sender, args)
                    {                       
                            var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = 202;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgMissingTreatments.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgMissingTreatments.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgMissingTreatments.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgMissingTreatments.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    }

                    function lnkMissingTrmtsClearFilter_OnClientClick(sender, args) {
                        clearFilterMissingTrmts();
                        return false;
                    }

                    function clearFilterMissingTrmts() {                        
                        $find("<%= ralpADSGrplist.ClientID %>").show("<%= tblMissingTreatments.ClientID %>");
                        var rgMissingTreatments = $find("<%= rgMissingTreatments.ClientID %>");
                        var filterRow = $telerik.$(rgMissingTreatments.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "treatment").value = "";
                        $telerik.findElement(filterRow[0], "treatment_type").value = "";
                        $telerik.findElement(filterRow[0], "cpt_code").value = "";
                        $telerik.findElement(filterRow[0], "modifier").value = "";
                        $telerik.findElement(filterRow[0], "unit_cost").value = "";
                        $telerik.findElement(filterRow[0], "billed_units").value = "";                        
                        var rcbdisplay = $telerik.findControl(filterRow[0], "rcbdisplay");
                        if (rcbdisplay.get_value() != "All") {
                            rcbdisplay.findItemByText("All").select();                        }
                        var rcbbillable = $telerik.findControl(filterRow[0], "rcbbillable");
                        if (rcbbillable.get_value() != "All") {
                            rcbbillable.findItemByText("All").select();}                            

                        var allowforUnbillflag = $telerik.findControl(filterRow[0], "rcballow_for_unbillable_injury");
                        if (allowforUnbillflag.get_value() != "All")
                            allowforUnbillflag.findItemByText("All").select();

                        var allowforPreventative = $telerik.findControl(filterRow[0], "rcballow_for_preventative");
                        if (allowforPreventative.get_value() != "All")
                            allowforPreventative.findItemByText("All").select();

                        var unitbasedbilling = $telerik.findControl(filterRow[0], "rcbunit_based");
                        if (unitbasedbilling.get_value() != "All")
                            unitbasedbilling.findItemByText("All").select();
                        rgMissingTreatments.get_masterTableView().get_filterExpressions().clear();        
                        BindMissingTreatments();
                        return false;
                    }

                    function lnkMissingShowHideFilter_OnClientClick(sender, args)
                    {                       
                        if (sender.innerHTML == "Show Filter")
                        {         
                                $find("<%= rgMissingTreatments.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgMissingTreatments.ClientID%>").get_element(), "lnkMissingTrmtsClearFilter").style.display = "";                            
                        }
                        else
                        {
                            $find("<%= rgMissingTreatments.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgMissingTreatments.ClientID%>").get_element(), "lnkMissingTrmtsClearFilter").style.display = "none";
                        }
                        return false;
                    }

                    //Missing Destination Group Treatment List --End

                </script>
            </telerik:RadScriptBlock>
            <table id="tblADSGrpList" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfSaveChang" runat="server" />
                        <asp:HiddenField ID="hfdocOrderTempIdlist" runat="server" />
                        <asp:HiddenField ID="hfdestinationgrpid" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadPanelBar ID="rpbGroups" runat="server" Width="100%" OnClientItemCollapse="rpbGroups_OnClientItemCollapse"
                            OnClientItemExpand="rpbGroups_OnClientItemExpand">
                            <Items>
                                <telerik:RadPanelItem runat="server" Text="Group" Font-Bold="true" ChildGroupCssClass="splitterItem"
                                    PostBack="false" Expanded="true" Value="rpiGroups">
                                    <ContentTemplate>
                                        <table>
                                            <tr>
                                                <td style="padding-left: 12px">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Groups" OnClientClick="return rbFind_OnClientClicked(this);" />
                                                </td>
                                                <td style="padding-left: 60px">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                </td>
                                                <td style="padding: 5px">
                                                    <uc:ucGroupForGrid ID="ucGroupForGridgrp" runat="server" />
                                                </td>
                                                <td style="padding-left: 80px">
                                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                </td>
                                                <td style="padding: 5px">
                                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="preventBackspace(this, event);" Width="320px">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <uc:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadPanelItem>
                            </Items>
                        </telerik:RadPanelBar>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <telerik:RadTabStrip ID="rtsADSGroupSetup" runat="server" MultiPageID="rmpADSGroupSetup"
                            SelectedIndex="0" AutoPostBack="True">
                            <Tabs>
                                <telerik:RadTab Text="Athletic Trainers" runat="server" PageViewID="rpvAthleticTrainers"
                                    Selected="true">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Sports" runat="server" PageViewID="rpvSports">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Body Areas" runat="server" PageViewID="rpvBodyAreas">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Play Status" runat="server" PageViewID="rpvPlayStatus">
                                </telerik:RadTab>
                                <telerik:RadTab Text="User Access" runat="server" PageViewID="rpvUserAccess">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Portal Users" runat="server" PageViewID="rpvPortalUsers">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Reporting Periods" runat="server" PageViewID="rpvReportingPeriods">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Attachment Types" runat="server" PageViewID="rpvAttachmentTypes">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Medical Providers" runat="server" PageViewID="rpvMedicalProviders">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Sports Locations" runat="server" PageViewID="rpvSportsLocations">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Protective Gears" runat="server" PageViewID="rpvProtectiveGears">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Event Types" runat="server" PageViewID="rpvEventTypes">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Training Categories" runat="server" PageViewID="rpvTrainingCategories">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Virtual Files" runat="server" PageViewID="rpvVirtualFiles">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Admin Docs" runat="server" PageViewID="rpvAdminDocs">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Medical History" runat="server" PageViewID="rpvMedicalHistory">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Allergies" runat="server" PageViewID="rpvAllergies">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Doctor Order Templates" runat="server" PageViewID="rpvDoctorOrderTemplates">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Nutrition Forms" runat="server" PageViewID="rpvNutrition">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Nutritionist" runat="server" PageViewID="rpvNutritionist">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Activate/Inactivate Students" runat="server" PageViewID="rpvStuActInactive" style="display:none">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Default Student Password" runat="server" PageViewID="rpvDftPwd" style="display:none"></telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpADSGroupSetup" runat="server" SelectedIndex="0" RenderSelectedPageOnly="true"
                            Width="100%">
                            <telerik:RadPageView ID="rpvAthleticTrainers" runat="server" Width="100%">
                                <table id="tblAthTrainer" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAthTrainer" runat="server" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                AllowAutomaticDeletes="true" AllowSorting="true" HeaderStyle-HorizontalAlign="Center"
                                                AutoGenerateColumns="False" PageSize="10" HeaderStyle-Font-Bold="true" Width="100%"
                                                GridLines="None" AllowFilteringByColumn="false">
                                                <ValidationSettings ValidationGroup="VgAthTrainers" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgAthTrainer_OnGridCreated" OnCommand="rgAthTrainer_OnCommand" />
                                                    <Scrolling UseStaticHeaders="true" ScrollHeight="131px" AllowScroll="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" Width="100%" DataKeyNames="ATH_TRAINER_ID"
                                                    EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Athletic Trainer"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddAthleticTrainerRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddAthletic" runat="server" ToolTip="Add Athletic Trainer"
                                                                        Text="Add Athletic Trainer" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddAthleticTrainerRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkAthleticClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkAthleticShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" Width="18px" Height="18px" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="AthTraEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                            HeaderText="First Name" SortExpression="FIRST_NAME" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="FIRST_NAME" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbFirstName" Style="text-transform: uppercase;" runat="server"
                                                                    Text='<%# Bind("FIRST_NAME") %>' TabIndex="1" Width="85%" MaxLength="40" onkeydown="preventBackspace(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblErrFirstName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ControlToValidate="rtbFirstName"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter First Name" ForeColor="Red"
                                                                    ValidationGroup="VgAthTrainers"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="21%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="21%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                                                            HeaderText="Last Name" SortExpression="LAST_NAME" FilterControlWidth="77%" UniqueName="LAST_NAME"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbLastName" runat="server" Style="text-transform: uppercase;"
                                                                    Text='<%# Bind("LAST_NAME") %>' TabIndex="2" Width="85%" MaxLength="40" onkeydown="preventBackspace(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblErrLastName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Last Name" ForeColor="Red"
                                                                    ValidationGroup="VgAthTrainers"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("LAST_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="21%" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="21%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="46%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDisplayFlag" runat="server" Width="100%"
                                                                    OnClientSelectedIndexChanged="rcbDisplayFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="3" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked="true" TabIndex="3" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Enabled="false" Checked='<%#IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CERTIFIED_TRAINER_FLAG" FilterControlAltText="Filter CERTIFIED_TRAINER_FLAG column"
                                                            HeaderText="Certified Trainer?" SortExpression="CERTIFIED_TRAINER_FLAG" UniqueName="CERTIFIED_TRAINER_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="46%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbCertifiedTrainerFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("CERTIFIED_TRAINER_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbCertifiedTrainerFlag_OnClientSelectedIndexChanged"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbCertifiedTrainerFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbCertifiedTrainerFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("CERTIFIED_TRAINER_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("CERTIFIED_TRAINER_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbCertifiedAthFlag" runat="server" Checked='<%# If(Eval("CERTIFIED_TRAINER_FLAG") Is DBNull.Value, "False", IIf(Eval("CERTIFIED_TRAINER_FLAG") = "Y", "True", "False")) %>'
                                                                    TabIndex="4" />
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbCertifiedAthFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("CERTIFIED_TRAINER_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="SOFTCARE_TIN_EXTENSION" FilterControlAltText="Filter SOFTCARE_TIN_EXTENSION column" HeaderText="Softcare TIN Extension"
                                                            SortExpression="SOFTCARE_TIN_EXTENSION" FilterControlWidth="50%" CurrentFilterFunction="EqualTo"
                                                            UniqueName="SOFTCARE_TIN_EXTENSION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rbSoftTinExtn" Width="75%" MaxLength="2" runat="server" TabIndex="5" Text='<%# Bind("SOFTCARE_TIN_EXTENSION") %>'
                                                                    onkeydown="preventBackspace(this, event);" EnabledStyle-HorizontalAlign="Left" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    <ClientEvents OnKeyPress="OnkeyPressSoftTinExtn" />
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSoftTinExtn" runat="server" SkinID="NoBold" Text='<%# Eval("SOFTCARE_TIN_EXTENSION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="10%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="NPI_NUMBER" FilterControlAltText="Filter NPI_NUMBER column"
                                                            HeaderText="NPI Number" SortExpression="NPI_NUMBER" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="NPI_NUMBER" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbNPINumb" Style="text-transform: uppercase;" runat="server"
                                                                    Text='<%# Bind("NPI_NUMBER") %>' TabIndex="6" Width="85%" MaxLength="20" onkeydown="preventBackspace(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblNPINumb" runat="server" SkinID="NoBold" Text='<%# Eval("NPI_NUMBER") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="20%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="20%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TRAINER_TYPES.description" FilterControlAltText="Filter TRAINER_TYPES.description column"
                                                            HeaderText="Trainer Type" AutoPostBackOnFilter="true" SortExpression="TRAINER_TYPES.description"
                                                            FilterControlWidth="63%" UniqueName="TRAINER_TYPES.description" CurrentFilterFunction="StartsWith">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbAthTraType" runat="server" DataTextField="description"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" DataValueField="ATH_TRAIN_TYP_ID"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                    SelectedValue='<%# Bind("ATH_TRAIN_TYP_ID") %>' Width="90%" TabIndex="7" DataSourceID="edsAthTrainerType">
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrAthTarinType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvAthTrainType" runat="server" ControlToValidate="rcbAthTraType"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Trainer Type" ValidationGroup="VgAthTrainers"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTrainerType" runat="server" Text='<%#Eval("TRAINER_TYPES.description")%>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="29%" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="29%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AthTraDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Athletic Trainer - {0}, {1}?"
                                                            ConfirmTextFields="LAST_NAME,FIRST_NAME">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="True" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsAthTrainer" runat="server" DefaultContainerName="ADSAthTrainerPlayStatusEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="ATHLETIC_TRAINERS" Include="TRAINER_TYPES" OrderBy="it.FIRST_NAME,it.LAST_NAME">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                    <asp:Parameter Name="CERTIFIED_TRAINER_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                    <asp:Parameter Name="CERTIFIED_TRAINER_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsAthTrainerType" runat="server" DefaultContainerName="ADSAthTrainerPlayStatusEntities"
                                                EnableFlattening="False" EntitySetName="TRAINER_TYPES" OrderBy="it.description">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center">
                                            <asp:Label ID="lblAthTraErrmsg" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvSports" runat="server" Width="100%">
                                <table id="tblSports" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSports" runat="server" AllowAutomaticInserts="True" AllowAutomaticDeletes="True"
                                                AllowSorting="True" Width="75%" AutoGenerateColumns="False" HeaderStyle-HorizontalAlign="Center"
                                                GridLines="None" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false">
                                                <ValidationSettings ValidationGroup="VgSports" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgSports_OnGridCreated" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_SPORT_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" Width="100%">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Sport" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddSportsRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddSports" runat="server" ToolTip="Add Sport" Text="Add Sport"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddSportsRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkSportsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkSportsShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" Width="18px" Height="18px" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="SportsEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="STUDENT_SPORTS.description" FilterControlAltText="Filter STUDENT_SPORTS.description column"
                                                            HeaderText="Sport" FilterControlWidth="80%" SortExpression="STUDENT_SPORTS.description"
                                                            UniqueName="STUDENT_SPORTS.description" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbSportDesc" runat="server" DataTextField="description"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                    DataValueField="SPORT_ID" MarkFirstMatch="true" DropDownWidth="320px" EmptyMessage="Select"
                                                                    SelectedValue='<%# Bind("SPORT_ID") %>' Width="320px" TabIndex="1" DataSourceID="edsStuSports">
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblErrSports" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvSports" runat="server" ControlToValidate="rcbSportDesc"
                                                                    Display="Dynamic" ErrorMessage=" <br/>Please select Sport" ValidationGroup="VgSports"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSports" runat="server" Text='<%#Eval("STUDENT_SPORTS.description")%>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85%" Wrap="True"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="85%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="SportDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Sport - {0}?" ConfirmTextFields="STUDENT_SPORTS.description">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsSports" runat="server" DefaultContainerName="ADSAthTrainerPlayStatusEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="GROUP_SPORTS"
                                                Include="STUDENT_SPORTS" OrderBy="it.STUDENT_SPORTS.description Asc">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsStuSports" runat="server" DefaultContainerName="ADSAthTrainerPlayStatusEntities"
                                                EnableFlattening="False" EntitySetName="STUDENT_SPORTS" OrderBy="it.description Asc">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left">
                                            <asp:Label ID="lblSportErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvBodyAreas" runat="server" Width="100%">
                                <table id="tblBodyAreas" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgBodyAreas" runat="server" GridLines="None" AutoGenerateColumns="false"
                                                AllowSorting="true" Width="75%" AllowAutomaticInserts="true" AllowAutomaticDeletes="true"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false">
                                                <ValidationSettings ValidationGroup="VgBodyArea" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgBodyAreas_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" ScrollHeight="100px" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" DataKeyNames="GRP_BODY_AREA_ID"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" Width="100%">
                                                    <CommandItemSettings AddNewRecordText="Add Body Areas" ShowRefreshButton="true" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Body Area" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddBodyAreasRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddBodyAreas" runat="server" ToolTip="Add Body Area" Text="Add Body Area"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddBodyAreasRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkBodyAreasClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkBodyAreasShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="BodyAreaEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="BODY_AREAS.description" FilterControlAltText="Filter BODY_AREAS.description column"
                                                            HeaderText="Description" FilterControlWidth="75%" SortExpression="BODY_AREAS.description"
                                                            UniqueName="BODY_AREAS.description" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbBodyAreaDesc" runat="server" DataTextField="description"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" DataValueField="BODY_AREA_ID"
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                                                    SelectedValue='<%# Bind("BODY_AREA_ID") %>' Width="320px" TabIndex="1" DataSourceID="sdsBodyAreas">
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfBodyArea" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvBodyArea" runat="server" ControlToValidate="rcbBodyAreaDesc"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Body Area" ValidationGroup="VgBodyArea"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblBodyArea" runat="server" Text='<%#Eval("BODY_AREAS.description")%>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85%" Wrap="True"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="85%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="BodyAreaDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Body Area - {0}?" ConfirmTextFields="BODY_AREAS.description">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsGrpBodyAreas" runat="server" DefaultContainerName="ADSAthTrainerPlayStatusEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="GROUP_BODY_AREAS"
                                                Include="BODY_AREAS" OrderBy="it.BODY_AREAS.description Asc">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:SqlDataSource ID="sdsBodyAreas" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                           ba.body_area_id
                                            , ba.description
                                        FROM
                                             body_areas ba 
                                        WHERE
                                             ba.display_flag = 'Y'
                                             AND NOT EXISTS(SELECT
                                                            1
                                                           FROM
                                                            group_body_areas gba
                                                           WHERE
                                                            gba.body_area_id = ba.body_area_id
                                                            AND grp_id = :P_GRP_ID)
                                        ORDER BY
                                                 ba.description ">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="P_GRP_ID"
                                                        DbType="Int32" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 170px">
                                            <asp:Label ID="lblBodyAreaErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPlayStatus" runat="server" Width="100%">
                                <table id="tblPlayStatus" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPlayStatus" runat="server" Width="85%" AutoGenerateColumns="false"
                                                AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                AllowAutomaticDeletes="true" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                                                HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false">
                                                <ValidationSettings ValidationGroup="VgPlayStatus" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgPlayStatus_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" Width="100%" DataKeyNames="PLAY_STAT_ID"
                                                    AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Play Status"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddPlayStatusRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddPlayStatus" runat="server" ToolTip="Add Play Status" Text="Add Play Status"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddPlayStatusRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkPlayStatusClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkPlayStatusShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="PlayStatusEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="PLAY_STAT_CODE" FilterControlAltText="Filter PLAY_STAT_CODE column"
                                                            HeaderText="Code" SortExpression="PLAY_STAT_CODE" FilterControlWidth="77%" UniqueName="PLAY_STAT_CODE"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbCode" runat="server" Style="text-transform: uppercase;"
                                                                    Text='<%# Bind("PLAY_STAT_CODE") %>' TabIndex="1" Width="85%" MaxLength="10"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Code" ForeColor="Red" ValidationGroup="VgPlayStatus"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("PLAY_STAT_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="23%" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="23%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="DESCRIPTION" FilterControlWidth="77%"
                                                            UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase;"
                                                                    Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" Width="85%" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Description" ForeColor="Red"
                                                                    ValidationGroup="VgPlayStatus"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="42%" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="42%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                            SortExpression="DISPLAY_SEQ" HeaderText="Seq." FilterControlWidth="56%" UniqueName="DISPLAY_SEQ"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbDisSeg" runat="server" MinValue="0" MaxLength="5"
                                                                    NumberFormat-DecimalDigits="0" Text='<%# Bind("DISPLAY_SEQ") %>' TabIndex="3"
                                                                    Width="82%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfDisSeg" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDisSeg" runat="server" ControlToValidate="rntbDisSeg"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter <br/> Display Seq" ForeColor="Red"
                                                                    ValidationGroup="VgPlayStatus"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDisSeg" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="12%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbPlayDisplayFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbPlayDisplayFlag_OnClientSelectedIndexChanged"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbPlayDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="4" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked="true" TabIndex="4" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Enabled="false" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="PlayStatusDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Play Status - {0}?"
                                                            ConfirmTextFields="PLAY_STAT_CODE">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsPlayStatus" runat="server" DefaultContainerName="ADSAthTrainerPlayStatusEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="PLAY_STATUS" OrderBy="it.PLAY_STAT_CODE">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" DefaultValue="Y" />
                                                    <asp:Parameter Name="MISSED_DAYS_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:Parameter Name="LIMITED_DAYS_FLAG" DbType="String" DefaultValue="N" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                    <asp:Parameter Name="MISSED_DAYS_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:Parameter Name="LIMITED_DAYS_FLAG" DbType="String" DefaultValue="N" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 170px">
                                            <asp:Label ID="lblPlayStatusErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <asp:Panel ID="pnlCpyPlayStatus" runat="server" Width="100%">
                                    <table id="tblCopyGrp" runat="server" width="70%">
                                        <tr>
                                            <td colspan="4" style="white-space: nowrap; padding-bottom: 5px">
                                                <asp:Label ID="lblCopyPlayStatus" runat="server" Text="Copy"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td width="120px" valign="top">
                                                <asp:Label ID="lblGrpNo" runat="server" Text="Destination Group"></asp:Label>
                                            </td>
                                            <td valign="top" width="170px">
                                                <uc:ucGroupForGrid ID="ucGroupForGridPlay" runat="server" />
                                            </td>
                                            <td valign="top" width="100px">
                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" onkeydown="preventBackspace(this, event);"
                                                    Width="280px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadButton ID="rbCoPY" Text="Copy" runat="server" OnClientClicking="rbCopy_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                            
                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <asp:Label ID="lblCopyErrMge" runat="server" ForeColor="Red"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </asp:Panel>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvUserAccess" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td>
                                            <div id="divUserAccess" runat="server">
                                            </div>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPortalUsers" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td>
                                            <div id="divPortalUser" runat="server">
                                            </div>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvReportingPeriods" runat="server" Width="100%">
                                <table id="tblReportPeriods" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgReportPeriods" runat="server" AllowAutomaticDeletes="true"
                                                AllowSorting="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                AllowFilteringByColumn="false" AutoGenerateColumns="False" Width="75%">
                                                <ValidationSettings ValidationGroup="VgReportPeriods" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgReportPeriods_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="RPT_PER_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" Width="100%">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Reporting Period"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddReportingRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddReporting" runat="server" ToolTip="Add Reporting Period"
                                                                        Text="Add Reporting Period" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddReportingRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkReportingClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkReportingShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="ReportPerEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="REPORTING_PERIOD_NAME" FilterControlAltText="Filter REPORTING_PERIOD_NAME column"
                                                            HeaderText="Reporting Period Name" SortExpression="REPORTING_PERIOD_NAME" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="REPORTING_PERIOD_NAME" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbReportPeriodName" runat="server" Text='<%# Bind("REPORTING_PERIOD_NAME") %>'
                                                                    TabIndex="1" Width="85%" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfReportPerName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvReportPerName" runat="server" ControlToValidate="rtbReportPeriodName"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Reporting Period Name" ForeColor="Red"
                                                                    ValidationGroup="VgReportPeriods"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblReportPerName" runat="server" SkinID="NoBold" Text='<%# Eval("REPORTING_PERIOD_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="32%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="32%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput runat="server" TabIndex="2">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Effective Date" ForeColor="Red"
                                                                    ValidationGroup="VgReportPeriods"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                            HeaderText="Term Date" SortExpression="TERMINATION_DATE" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput runat="server" TabIndex="3">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfTerminationDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvTerminationDate" runat="server" ControlToValidate="rdpTerminationDate"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Termination Date" ForeColor="Red"
                                                                    ValidationGroup="VgReportPeriods"></asp:RequiredFieldValidator>
                                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffectiveDate"
                                                                    ForeColor="Red" ControlToValidate="rdpTerminationDate" Display="Dynamic" ErrorMessage="<br/>Termination Date <br/> should be greater than <br/> Effective Date "
                                                                    Operator="GreaterThanEqual" Type="Date" ValidationGroup="VgReportPeriods">
                                                                </asp:CompareValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTermiDate" runat="server" SkinID="NoBold" Text='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ReportPerDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Reporting Period - {0}?"
                                                            ConfirmTextFields="REPORTING_PERIOD_NAME">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsReportPeriods" runat="server" DefaultContainerName="ADSGroupRepPeriodEventTypeEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="ACADEMIC_REPORTING_PERIODS" OrderBy="it.EFFECTIVE_DATE desc,it.TERMINATION_DATE desc">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 150px">
                                            <asp:Label ID="lblReportErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvAttachmentTypes" runat="server" Width="100%">
                                <table id="tblAttTypes" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAttachmentTypes" runat="server" AllowAutomaticInserts="true"
                                                AllowSorting="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                AllowFilteringByColumn="false" AutoGenerateColumns="False" Width="75%">
                                                <ValidationSettings ValidationGroup="VgAttTypes" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgAttachmentTypes_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_ATT_TYP_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" Width="100%">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Attachment Type"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddAttachmentRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddAttachment" runat="server" ToolTip="Add Attachment Type"
                                                                        Text="Add Attachment Type" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddAttachmentRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkAttachmentClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkAttachmentShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="AttTypesEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="ATT_TYP_CODE" FilterControlAltText="Filter ATT_TYP_CODE column"
                                                            HeaderText="Att Typ Code" SortExpression="ATT_TYP_CODE" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="ATT_TYP_CODE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAttTypCode" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="20" Width="87%" Text='<%# Bind("ATT_TYP_CODE") %>' TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfReportPerName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvReportPerName" runat="server" ControlToValidate="rtbAttTypCode"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Attachment Type Code" ForeColor="Red"
                                                                    ValidationGroup="VgAttTypes"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAttTypCode" runat="server" SkinID="NoBold" Text='<%# Eval("ATT_TYP_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="25%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="25%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="DESCRIPTION" FilterControlWidth="87%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Text='<%# Bind("DESCRIPTION") %>'
                                                                    TabIndex="2" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Description" ForeColor="Red"
                                                                    ValidationGroup="VgAttTypes"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="55%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="55%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AttTypesDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Attachment Type - {0}?"
                                                            ConfirmTextFields="ATT_TYP_CODE">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsAttTypes" runat="server" DefaultContainerName="ADSGroupRepPeriodEventTypeEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="GROUP_ATTACHMENT_TYPES" OrderBy="it.ATT_TYP_CODE">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="APPLICATION_NAME" DbType="String" DefaultValue="ADS" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="APPLICATION_NAME" DbType="String" DefaultValue="ADS" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblAttachTypeErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvMedicalProviders" runat="server" Width="100%">
                                <table id="tblMedProviders" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgMedProviders" runat="server" AllowAutomaticInserts="true"
                                                AllowSorting="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                AllowFilteringByColumn="false" AutoGenerateColumns="False" Width="80%">
                                                <ValidationSettings ValidationGroup="VgMedProviders" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgMedProviders_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ATH_DOCTOR_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" Width="100%">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Medical Provider"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddMedicalRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddMedical" runat="server" ToolTip="Add Medical Provider"
                                                                        Text="Add Medical Provider" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddMedicalRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkMedicalClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkMedicalShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="MedProvidersEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                            HeaderText="First Name" SortExpression="FIRST_NAME" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="FIRST_NAME" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbFirstName" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="40" Text='<%# Bind("FIRST_NAME") %>' TabIndex="1" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfFirstName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ControlToValidate="rtbFirstName"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter First Name" ForeColor="Red"
                                                                    ValidationGroup="VgMedProviders"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="36%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="36%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                                                            HeaderText="Last Name" SortExpression="LAST_NAME" FilterControlWidth="77%" UniqueName="LAST_NAME"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbLastName" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="40" Text='<%# Bind("LAST_NAME") %>' TabIndex="2" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfLastName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Last Name" ForeColor="Red"
                                                                    ValidationGroup="VgMedProviders"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("LAST_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="36%" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="36%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbMedDisplayFlag" runat="server" Width="90%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbMedDisplayFlag_OnClientSelectedIndexChanged"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbMedDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");

                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="3" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked="true" TabIndex="3" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Enabled="false" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="MedProvidersDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Medical Provider - {0}, {1}?"
                                                            ConfirmTextFields="LAST_NAME,FIRST_NAME">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsAthleticDoctors" runat="server" DefaultContainerName="ADSGroupRepPeriodEventTypeEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="ATHLETIC_DOCTORS" OrderBy="it.FIRST_NAME">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="EXTERNAL_DR_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" DefaultValue="Y" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="EXTERNAL_DR_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblMedProviderErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvSportsLocations" runat="server" Width="100%">
                                <table id="tblSportsLoc" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSportsLoc" runat="server" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                AllowAutomaticDeletes="true" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                                                AllowSorting="true" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                                                AutoGenerateColumns="False" Width="65%">
                                                <ValidationSettings ValidationGroup="VgSportsLoca" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgSportsLoc_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="SPORT_LOCATION_ID" Width="100%"
                                                    AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Sport Location"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddLocationsRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddLocations" runat="server" ToolTip="Add Sport Location"
                                                                        Text="Add Sports Location" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddLocationsRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkLocationsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkLocationsShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="SportsLocaEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Sports Location" SortExpression="DESCRIPTION" FilterControlWidth="87%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' TabIndex="1" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Sports Location" ForeColor="Red"
                                                                    ValidationGroup="VgSportsLoca"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="77%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="77%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="46%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbLocDisplayFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbLocDisplayFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbLocDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbLocDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbLocDisp" runat="server" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="2" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbLocDisp" runat="server" Checked="true" TabIndex="2" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbLocDisp" runat="server" Enabled="false" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="8%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="SportsLocaDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Sports Location - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsSportLocations" runat="server" DefaultContainerName="ADSGroupRepPeriodEventTypeEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="SPORTS_LOCATIONS" OrderBy="it.DESCRIPTION">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblSportLocErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvProtectiveGears" runat="server" Width="100%">
                                <table id="tblProtectiveGears" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgProtectiveGears" runat="server" AllowAutomaticInserts="true"
                                                AllowSorting="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                AllowFilteringByColumn="false" AutoGenerateColumns="False" Width="65%">
                                                <ValidationSettings ValidationGroup="VgProteGears" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgProtectiveGears_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PROTECTIVE_GEAR_ID" Width="100%"
                                                    AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Protective Gear"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddProtectiveRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddProtective" runat="server" ToolTip="Add Protective Gear"
                                                                        Text="Add Protective Gear" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddProtectiveRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkProtectiveClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkProtectiveShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="ProtecGearsEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Protective Gear" SortExpression="DESCRIPTION" FilterControlWidth="87%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' TabIndex="1" Width="87%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Protective Gear" ForeColor="Red"
                                                                    ValidationGroup="VgProteGears"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="77%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="77%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ProtecGearsDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Protective Gear - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsProtectiveGears" runat="server" DefaultContainerName="ADSGroupRepPeriodEventTypeEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="PROTECTIVE_GEARS" OrderBy="it.DESCRIPTION">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblProGearsErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvEventTypes" runat="server" Width="100%">
                                <table id="tblEventTypes" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgEventTypes" runat="server" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                AllowAutomaticDeletes="true" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                                                AllowSorting="true" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false"
                                                AutoGenerateColumns="False" Width="65%">
                                                <ValidationSettings ValidationGroup="VgEventTypes" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgEventTypes_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="STU_EVT_TYPE_ID" Width="100%"
                                                    AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddEventRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddEvent" runat="server" ToolTip="Add Event Type" Text="Add Event Type"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddEventRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkEventClearFilter" runat="server" ToolTip="Add Event Type"
                                                                        Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkEventShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="EventTypesEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Event Type" SortExpression="DESCRIPTION" FilterControlWidth="87%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' TabIndex="1" Width="87%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Event Type" ForeColor="Red"
                                                                    ValidationGroup="VgEventTypes"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="77%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="77%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="EventTypesDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete Event Type - {0}?" ConfirmTextFields="DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsEventTypes" runat="server" DefaultContainerName="ADSGroupRepPeriodEventTypeEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="STUDENT_EVENT_TYPES" OrderBy="it.DESCRIPTION">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="APPLICATION_NAME" DbType="String" DefaultValue="ADS" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="APPLICATION_NAME" DbType="String" DefaultValue="ADS" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblEventTypeErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvTrainingCategories" runat="server" Width="100%">
                                <table id="tblTrainCategories" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTrainCategories" runat="server" AllowAutomaticInserts="true"
                                                AllowSorting="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                GridLines="None" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                AllowFilteringByColumn="false" AutoGenerateColumns="False" Width="65%">
                                                <ValidationSettings ValidationGroup="VgTrainCategories" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgTrainCategories_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="STU_TRN_CAT_ID" Width="100%"
                                                    AllowMultiColumnSorting="true" EditMode="InPlace" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Training Category"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddTrainingRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddTraining" runat="server" ToolTip="Add Training Category"
                                                                        Text="Add Training Category" CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddTrainingRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTrainingClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTrainingShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="TrainCategoriesEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Training Category" SortExpression="DESCRIPTION" FilterControlWidth="87%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase;"
                                                                    MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' TabIndex="1" Width="87%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Training Category" ForeColor="Red"
                                                                    ValidationGroup="VgTrainCategories"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="77%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="77%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="TrainCategoriesDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Training Category - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsTrainCategory" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="STUDENT_TRAINING_CATEGORIES" OrderBy="it.DESCRIPTION">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblTrainCateErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvVirtualFiles" runat="server" Width="100%">
                                <table id="tblVirtualFiles" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgVirtualFiles" runat="server" AllowAutomaticInserts="true"
                                                AllowSorting="true" GridLines="None" AutoGenerateColumns="false" Width="75%"
                                                AllowAutomaticDeletes="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false">
                                                <ValidationSettings ValidationGroup="VgVirtualFiles" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgVirtualFiles_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" ScrollHeight="100px" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="STU_VIR_FILE_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Virtual File"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddVirtualRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddVirtual" runat="server" ToolTip="Add Virtual File" Text="Add Virtual File"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddVirtualRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkVirtualClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkVirtualShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="VirtualFilesEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="ATTACHMENT_TYPES.ATT_TYP_CODE" FilterControlAltText="Filter ATTACHMENT_TYPES.ATT_TYP_CODE column"
                                                            HeaderText="Doc Type" FilterControlWidth="80%" SortExpression="ATTACHMENT_TYPES.ATT_TYP_CODE"
                                                            UniqueName="ATTACHMENT_TYPES.ATT_TYP_CODE" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbDocType" runat="server" DataTextField="ATT_TYP_CODE"
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" DataValueField="ATT_TYP_ID" MarkFirstMatch="true" DropDownWidth="550px"
                                                                    EmptyMessage="Select" SelectedValue='<%# Bind("ATT_TYP_ID") %>' Width="320px"
                                                                    HighlightTemplatedItems="true" TabIndex="1" DataSourceID="edsAttachmentTypes">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 130px;">
                                                                                    <asp:Label ID="lblHdrAttType" runat="server" Text="Type"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 200px;">
                                                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 130px; text-align: left;">
                                                                                    <asp:Label ID="lblItmAttType" runat="server" SkinID="NoBold" Text='<%# Eval("ATT_TYP_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 350px; text-align: left;">
                                                                                    <asp:Label ID="lblItmDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfDocType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDocType" runat="server" ControlToValidate="rcbDocType"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Doc Type" ValidationGroup="VgVirtualFiles"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEDocType" runat="server" Text='<%# Eval("ATTACHMENT_TYPES.ATT_TYP_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblIDocType" runat="server" Text='<%# Eval("ATTACHMENT_TYPES.ATT_TYP_CODE") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="56%" Wrap="True"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="56%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TRAINER_VIEW_FLAG" FilterControlAltText="Filter TRAINER_VIEW_FLAG column"
                                                            HeaderText="Trainer?" SortExpression="TRAINER_VIEW_FLAG" UniqueName="TRAINER_VIEW_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbTrainerFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("TRAINER_VIEW_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbTrainerFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbTrainer" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbTrainerFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("TRAINER_VIEW_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("TRAINER_VIEW_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbETrainer" runat="server" Checked='<%# IIf(Eval("TRAINER_VIEW_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="1" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbETrainer" runat="server" TabIndex="2" Checked="false" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbETrainer" runat="server" Enabled="false" Checked='<%# IIf(Eval("TRAINER_VIEW_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STUDENT_VIEW_FLAG" FilterControlAltText="Filter STUDENT_VIEW_FLAG column"
                                                            HeaderText="Student?" SortExpression="STUDENT_VIEW_FLAG" UniqueName="STUDENT_VIEW_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbStudentFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("STUDENT_VIEW_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbStudentFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbStudent" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbStudentFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("STUDENT_VIEW_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("STUDENT_VIEW_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEStudent" runat="server" Checked='<%# IIf(Eval("STUDENT_VIEW_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="2" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbEStudent" runat="server" TabIndex="3" Checked="false" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbEStudent" runat="server" Enabled="false" Checked='<%# IIf(Eval("STUDENT_VIEW_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="CONFIDENTIAL_FLAG" FilterControlAltText="Filter CONFIDENTIAL_FLAG column"
                                                            HeaderText="Confidential?" SortExpression="CONFIDENTIAL_FLAG" UniqueName="CONFIDENTIAL_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbConfidentialFlag" Width="100%" MarkFirstMatch="true"
                                                                    runat="server" Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("CONFIDENTIAL_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbConfidentialFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbConfidential" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbConfidentialFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("CONFIDENTIAL_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("CONFIDENTIAL_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEConfidential" runat="server" Checked='<%# IIf(Eval("CONFIDENTIAL_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="3" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbEConfidential" runat="server" TabIndex="4" Checked="false" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbEConfidential" runat="server" Enabled="false" Checked='<%# IIf(Eval("CONFIDENTIAL_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="VirtualFilesDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Virtual File - {0}?"
                                                            ConfirmTextFields="ATTACHMENT_TYPES.ATT_TYP_CODE">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsStuVirtualFileSetup" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                OrderBy="it.ATTACHMENT_TYPES.ATT_TYP_CODE" EntitySetName="STUDENT_VIRTUAL_FILE_SETUP"
                                                Include="ATTACHMENT_TYPES">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="TRAINER_VIEW_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:Parameter Name="STUDENT_VIEW_FLAG" DbType="String" DefaultValue="N" />
                                                    <asp:Parameter Name="CONFIDENTIAL_FLAG" DbType="String" DefaultValue="N" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="TRAINER_VIEW_FLAG" DbType="String" />
                                                    <asp:Parameter Name="STUDENT_VIEW_FLAG" DbType="String" />
                                                    <asp:Parameter Name="CONFIDENTIAL_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsAttachmentTypes" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableFlattening="False" EntitySetName="ATTACHMENT_TYPES" OrderBy="it.ATT_TYP_CODE">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblVirutalFileErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvAdminDocs" runat="server" Width="100%">
                                <table id="tblAdminDocs" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAdminDocs" runat="server" Width="80%" AllowAutomaticInserts="true"
                                                AllowSorting="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                DataSourceID="edsGrpCompDocs" GridLines="None">
                                                <ValidationSettings ValidationGroup="VgAdminDocs" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgAdminDocs_OnGridCreated" OnCommand="rgAdminDocs_OnCommand"
                                                        OnRowClick="VgAdminDocs_OnRowClick" OnRowSelecting="VgAdminDocs_OnRowSelecting" />
                                                    <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="100px" SaveScrollPosition="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_COMP_DOC_ID" DataSourceID="edsGrpCompDocs"
                                                    ClientDataKeyNames="GRP_COMP_DOC_ID" AllowMultiColumnSorting="true" EditMode="InPlace"
                                                    Width="100%" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table id="tblAdminCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="imgAddRecord" runat="server" ToolTip="Add Admin Doc" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AdminAddNewRcrdBn_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkCmdItemText" OnClientClick="return lnkCmdItemText_OnClientClick(this);"
                                                                        ToolTip="Add Admin Doc" CommandName="InitInsert" runat="server" Text="Add Admin Doc"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkAdminDocClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkAdminDocClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkAdminDocShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkAdminDocShowFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgAdminDocRefresh_OnClientClick(this); " Width="18px"
                                                                        Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="AdminDocsEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="AdminDocAttachClm"
                                                            AllowFiltering="false" Display="true">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgAdminDocAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                                    CommandName="RepAttachment" Visible='<%# IIf((TypeOf (Container) Is GridDataInsertItem), "False", "True")%>'
                                                                    Width="18px" Height="18px" />
                                                            </ItemTemplate>
                                                            <HeaderStyle VerticalAlign="Top" Wrap="false" Width="30px"></HeaderStyle>
                                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="30px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="DESCRIPTION" FilterControlWidth="87%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" TextMode="MultiLine" MaxLength="128"
                                                                    Text='<%# Bind("DESCRIPTION") %>' TabIndex="1" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Description" ForeColor="Red"
                                                                    ValidationGroup="VgAdminDocs"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="42%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Left" Width="42%" VerticalAlign="Top" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" FilterControlWidth="70%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="DateInput1" runat="server" TabIndex="2">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Eff Date" ForeColor="Red"
                                                                    ValidationGroup="VgAdminDocs"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="19%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="19%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                            HeaderText="Term Date" SortExpression="TERMINATION_DATE" FilterControlWidth="70%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="DateInput3" runat="server" TabIndex="3">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffectiveDate"
                                                                    ForeColor="Red" ControlToValidate="rdpTerminationDate" Display="Dynamic" ErrorMessage="&lt;br/&gt;Termination Date<br>should be&lt;br/&gt;greater than <br> Effective Date "
                                                                    Operator="GreaterThanEqual" Type="Date" ValidationGroup="VgAdminDocs">
                                                                </asp:CompareValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTermiDate" runat="server" SkinID="NoBold" Text='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="17%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="17%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AdminDocsDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Admin Doc - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsGrpCompDocs" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="GROUP_COMPLIANCE_DOCS" OrderBy="it.EFFECTIVE_DATE desc,it.TERMINATION_DATE desc">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblAdminDocsErrMge" runat="server" ForeColor="Red"></asp:Label>
                                            <asp:HiddenField ID="hfRowIndex" runat="server" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTobeSignduring" runat="server" DataSourceID="edsCompDocRPeriods"
                                                AllowSorting="true" Width="80%" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AllowAutomaticDeletes="True" GridLines="None">
                                                <ValidationSettings ValidationGroup="VgTobeSign" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgTobeSignduring_OnGridCreated" OnCommand="rgTobeSignduring_OnCommand" />
                                                    <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMP_DOC_PER_ID" DataSourceID="edsCompDocRPeriods"
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                    <CommandItemTemplate>
                                                        <table id="tblSignduring" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="imgAddRecord" runat="server" ToolTip="To be signed during" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return SignAddNewRcrdBn_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkSignCmdItemText" OnClientClick="return lnkSignCmdItemText_OnClientClick(this);"
                                                                        CommandName="InitInsert" runat="server" ToolTip="To be signed during" Text="To be signed during"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkSignDocClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkSignDocClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkSignDocShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkSignDocShowFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgSignDocRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="TobeSignduringEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME"
                                                            FilterControlAltText="Filter ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME column"
                                                            HeaderText="Reporting Period" FilterControlWidth="80%" SortExpression="ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME"
                                                            UniqueName="ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbReportPeriod" runat="server" DataTextField="REPORTING_PERIOD_NAME"
                                                                    EnableLoadOnDemand="true" Filter="StartsWith" DataValueField="RPT_PER_ID" MarkFirstMatch="true"
                                                                    HighlightTemplatedItems="true" AutoPostBack="false" AppendDataBoundItems="true"
                                                                    ChangeTextOnKeyBoardNavigation="true" DropDownWidth="350px" EmptyMessage="Select"
                                                                    OnClientKeyPressing="OnClientKeyPressing" SelectedValue='<%# Bind("RPT_PER_ID") %>'
                                                                    Width="220px" TabIndex="101" OnClientSelectedIndexChanged="rcbReportPeriod_OnClientSelectedIndexChanged"
                                                                    DataSourceID="edsAcademicPeriods">
                                                                    <HeaderTemplate>
                                                                        <table width="300px">
                                                                            <tr>
                                                                                <td align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                                    <asp:Label ID="lblHReportPeriod" runat="server" Text="Reporting Period"></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblHEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblHTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table width="320px">
                                                                            <tr>
                                                                                <td align="left" style="width: 120px; min-width: 120px; max-width: 120px;">
                                                                                    <asp:Label ID="lblReportPeriod" runat="server" SkinID="NoBold" Text='<%# Eval("REPORTING_PERIOD_NAME") %>'></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                                                </td>
                                                                                <td align="center" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfDocType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDocType" runat="server" ControlToValidate="rcbReportPeriod"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Reporting Period" ValidationGroup="VgTobeSign"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblIDocType" runat="server" Text='<%# Eval("ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="36%" Wrap="True"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="36%" Wrap="True" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE"
                                                            FilterControlAltText="Filter ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE column"
                                                            DataType="System.DateTime" HeaderText="Effective Date?" SortExpression="ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" UniqueName="ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbEffDate" runat="server" ReadOnly="true" onkeydown="preventBackspace(this, event);"
                                                                    Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Eval("ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE"
                                                            FilterControlAltText="Filter ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE column"
                                                            HeaderText="Termination Date?" SortExpression="ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE"
                                                            DataType="System.DateTime" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                            UniqueName="ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbTermDate" runat="server" ReadOnly="true" Width="95%" onkeydown="preventBackspace(this, event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="16%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DUE_DATE" FilterControlAltText="Filter DUE_DATE column"
                                                            HeaderText="Due Date" SortExpression="DUE_DATE" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                            UniqueName="DUE_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpDueDate" runat="server" DbSelectedDate='<%# Bind("DUE_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="DateInput1" runat="server" TabIndex="102">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfDueDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDueDate" runat="server" ControlToValidate="rdpDueDate"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Due Date" ValidationGroup="VgTobeSign"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDueDate" runat="server" SkinID="NoBold" Text='<%# Eval("DUE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="19%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="19%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="TobeSignduringDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this To be signed during - {0}?"
                                                            ConfirmTextFields="ACADEMIC_REPORTING_PERIODS.REPORTING_PERIOD_NAME">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsCompDocRPeriods" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="COMPLIANCE_DOC_REP_PERIODS" Include="ACADEMIC_REPORTING_PERIODS"
                                                OrderBy="it.ACADEMIC_REPORTING_PERIODS.EFFECTIVE_DATE desc,it.ACADEMIC_REPORTING_PERIODS.TERMINATION_DATE desc">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="rgAdminDocs" DbType="Int32" Name="GRP_COMP_DOC_ID"
                                                        PropertyName="SelectedValue" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsAcademicPeriods" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableFlattening="False" EntitySetName="ACADEMIC_REPORTING_PERIODS" OrderBy="it.REPORTING_PERIOD_NAME"
                                                Where="it.GRP_ID =@grp_id">
                                                <WhereParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </WhereParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblSignDuringErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvMedicalHistory" runat="server" Width="100%">
                                <table id="tblMedicalHistory" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgMedicalHistory" runat="server" Width="100%" AllowAutomaticDeletes="true"
                                                AllowAutomaticInserts="true" AutoGenerateColumns="false" AllowFilteringByColumn="false"
                                                AllowSorting="true" AllowAutomaticUpdates="true">
                                                <ValidationSettings ValidationGroup="VgMedicalHistory" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgMedicalHistory_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="GRP_FILL_IN_DOC_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Medical History"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return AddMedicalRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddMedical" runat="server" ToolTip="Add Medical History" Text="Add Medical History"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddMedicalRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkMedicalClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkMedicalShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="MedicalHisEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="FILL_IN_DOCS.DESCRIPTION" FilterControlAltText="Filter FILL_IN_DOCS.DESCRIPTION column"
                                                            HeaderText="Description" FilterControlWidth="85%" SortExpression="FILL_IN_DOCS.DESCRIPTION"
                                                            UniqueName="FILL_IN_DOCS.DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadComboBox ID="rcbDecription" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" AutoPostBack="false"
                                                                    OnClientDropDownClosed="rcbDescription_OnClientDropDownClosed" EnableLoadOnDemand="true"
                                                                    OnClientSelectedIndexChanged="rcbDecription_OnClientSelectedIndexChanged" DataValueField="FILL_IN_DOC_ID"
                                                                    DataTextField="DESCRIPTION" AppendDataBoundItems="true" DropDownWidth="500px"
                                                                    EmptyMessage="Select" SelectedValue='<%# Bind("FILL_IN_DOC_ID") %>' Width="230px"
                                                                    TabIndex="1" DataSourceID="edsFillDescription">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 330px;">
                                                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                                <td style="width: 130px;">
                                                                                    <asp:Label ID="lblHdrDocType" runat="server" Text="Doc Type"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 330px; text-align: left;">
                                                                                    <asp:Label ID="lblItmDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 150px; text-align: left;">
                                                                                    <asp:Label ID="lblItmDocType" runat="server" SkinID="NoBold" Text='<%# Eval("FILL_IN_DOC_TYPE") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rcbDecription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Description" ValidationGroup="VgMedicalHistory"
                                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblIFillDocType" runat="server" SkinID="NoBold" Text='<%# Eval("FILL_IN_DOCS.DESCRIPTION") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblIFillDocType" runat="server" SkinID="NoBold" Text='<%# Eval("FILL_IN_DOCS.DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="26%" Wrap="false"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="26%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="FILL_IN_DOCS.FILL_IN_DOC_TYPE" FilterControlAltText="Filter FILL_IN_DOCS.FILL_IN_DOC_TYPE column"
                                                            HeaderText="Fill in Doc Type" SortExpression="FILL_IN_DOCS.FILL_IN_DOC_TYPE"
                                                            FilterControlWidth="77%" UniqueName="FILL_IN_DOCS.FILL_IN_DOC_TYPE" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <InsertItemTemplate>
                                                                <telerik:RadTextBox ID="rtbGrpFillDocType" runat="server" MaxLength="10" Width="95%"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="preventBackspace(this, event);">
                                                                </telerik:RadTextBox>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbGrpFillDocType" runat="server" MaxLength="10" Width="95%"
                                                                    Text='<%# Eval("FILL_IN_DOCS.FILL_IN_DOC_TYPE") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    ReadOnly="true" onkeydown="preventBackspace(this, event);">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGrpFillDoc" runat="server" SkinID="NoBold" Text='<%# Eval("FILL_IN_DOCS.FILL_IN_DOC_TYPE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13.5%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="13.5%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="GROUP_DESCRIPTION" FilterControlAltText="Filter GROUP_DESCRIPTION column"
                                                            HeaderText="Group Desc" SortExpression="GROUP_DESCRIPTION" FilterControlWidth="77%"
                                                            UniqueName="GROUP_DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbGroupDesc" runat="server" MaxLength="60" Text='<%# Bind("GROUP_DESCRIPTION") %>'
                                                                    TabIndex="2" Width="93%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfGroupDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvGroupDesc" runat="server" ControlToValidate="rtbGroupDesc"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Group Desc" ForeColor="Red"
                                                                    ValidationGroup="VgMedicalHistory"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblGroupDesc" runat="server" SkinID="NoBold" Text='<%# Eval("GROUP_DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="18%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="18%" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                            HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="DateInput2" runat="server" TabIndex="3">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select Eff Date" ForeColor="Red"
                                                                    ValidationGroup="VgMedicalHistory"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="13%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="13%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                            HeaderText="Term Date" SortExpression="TERMINATION_DATE" FilterControlWidth="77%"
                                                            CurrentFilterFunction="StartsWith" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                                    Width="100px" AutoPostBack="false" MinDate="01/01/1900" MaxDate="01/01/3000"
                                                                    DateInput-DateFormat="MM-dd-yyyy">
                                                                    <DateInput ID="DateInput2" runat="server" TabIndex="4">
                                                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffectiveDate"
                                                                    ForeColor="Red" ControlToValidate="rdpTerminationDate" Display="Dynamic" ErrorMessage="&lt;br/&gt;Termination Date<br>should be&lt;br/&gt;greater than <br> Effective Date "
                                                                    Operator="GreaterThanEqual" Type="Date" ValidationGroup="VgMedicalHistory">
                                                                </asp:CompareValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTermiDate" runat="server" SkinID="NoBold" Text='<%# Bind("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="12%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="MedicalHisDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Medical History - {0}?"
                                                            ConfirmTextFields="FILL_IN_DOCS.DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="True" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsMedicalHis" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="GROUP_FILL_IN_DOCS" Include="FILL_IN_DOCS" OrderBy="it.FILL_IN_DOCS.DESCRIPTION, it.EFFECTIVE_DATE">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsFillDescription" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableFlattening="False" OrderBy="it.DESCRIPTION" EntitySetName="FILL_IN_DOCS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblMedHisErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvAllergies" runat="server" Width="100%">
                                <table id="tblAllergies" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAllergies" runat="server" GridLines="None" AllowAutomaticInserts="true"
                                                AllowSorting="true" Width="85%" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                AllowFilteringByColumn="false">
                                                <ValidationSettings ValidationGroup="VgAllergies" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgAllergies_OnGridCreated" />
                                                    <Scrolling UseStaticHeaders="true" AllowScroll="true" ScrollHeight="100px" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ALLERGY_ID" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Allergy" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddAllergiesRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddAllergies" runat="server" Text="Add Allergy" ToolTip="Add Allergy"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddAllergiesRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkAllergiesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkAllergiesShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            UniqueName="AllergiesEditCmdClmn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                            HeaderText="Display Seq" FilterControlWidth="56%" UniqueName="DISPLAY_SEQ" SortExpression="DISPLAY_SEQ"
                                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbDisSeg" runat="server" MinValue="0" MaxLength="3"
                                                                    NumberFormat-DecimalDigits="0" Text='<%# Bind("DISPLAY_SEQ") %>' TabIndex="1"
                                                                    Width="82%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblrfDisSeg" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDisSeg" runat="server" ControlToValidate="rntbDisSeg"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter <br/> Display Seq" ForeColor="Red"
                                                                    ValidationGroup="VgAllergies"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDisSeg" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="12%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ALLERGY_TYPE" FilterControlAltText="Filter ALLERGY_TYPE column"
                                                            HeaderText="Allergy Type" SortExpression="ALLERGY_TYPE" FilterControlWidth="77%"
                                                            UniqueName="ALLERGY_TYPE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbAllergyType" runat="server" MaxLength="60" Text='<%# Bind("ALLERGY_TYPE") %>'
                                                                    TabIndex="2" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfAllergyType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvAllergyType" runat="server" ControlToValidate="rtbAllergyType"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Allergy Type" ForeColor="Red"
                                                                    ValidationGroup="VgAllergies"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAllergyType" runat="server" SkinID="NoBold" Text='<%# Eval("ALLERGY_TYPE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="34%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="34%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="DESCRIPTION" FilterControlWidth="77%"
                                                            UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" Text='<%# Bind("DESCRIPTION") %>'
                                                                    TabIndex="3" Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please enter Description" ForeColor="Red"
                                                                    ValidationGroup="VgAllergies"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="34%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="34%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="APPLICATION_NAME" FilterControlAltText="Filter APPLICATION_NAME column"
                                                            HeaderText="Application" SortExpression="APPLICATION_NAME" FilterControlWidth="67%"
                                                            UniqueName="APPLICATION_NAME" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbApplication" runat="server" Width="90px" EmptyMessage="Select"
                                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                                                    TabIndex="4" SelectedValue='<%# Bind("APPLICATION_NAME") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="ADS" Value="ADS" />
                                                                        <telerik:RadComboBoxItem Text="COUNSEL" Value="COUNSEL" />
                                                                        <telerik:RadComboBoxItem Text="PM" Value="PM" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblrfApplication" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvApplication" runat="server" ControlToValidate="rcbApplication"
                                                                    Display="Dynamic" ErrorMessage="<br/>Please select <br/> Application" ForeColor="Red"
                                                                    ValidationGroup="VgAllergies"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblApplication" runat="server" SkinID="NoBold" Text='<%# Eval("APPLICATION_NAME") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="17%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="17%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="56%">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDispFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDispFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplay" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDispFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>'
                                                                    TabIndex="5" />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Checked="true" TabIndex="5" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbEDisp" runat="server" Enabled="false" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AllergiesDelcmdClmn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Allergy - {0}?"
                                                            ConfirmTextFields="ALLERGY_TYPE">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsAllergy" runat="server" DefaultContainerName="ADSTrainingCatDocOrderEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="ALLERGY_TYPES" OrderBy="it.DISPLAY_SEQ,it.APPLICATION_NAME">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" DefaultValue="Y" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblAllergyErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvDoctorOrderTemplates" runat="server" Width="100%">
                                <table id="tblDoctorOrderTemplates" runat="server" width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgDoctorOrderTemplates" runat="server" Width="75%" GridLines="None"
                                                AllowSorting="true" AllowFilteringByColumn="false" AutoGenerateColumns="False"
                                                DataSourceID="sdsDocOrderTemp" AllowMultiRowSelection="true" AllowMultiRowEdit="true">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgDoctorOrderTemplates_OnGridCreated" OnCommand="rgDoctorOrderTemplates_OnCommand" />
                                                    <Selecting AllowRowSelect="True" />
                                                    <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" EditMode="InPlace"
                                                    DataSourceID="sdsDocOrderTemp" DataKeyNames="doc_order_temp_id,template_name" ClientDataKeyNames="doc_order_temp_id"
                                                    CommandItemDisplay="Top" CommandItemSettings-AddNewRecordText="" CommandItemSettings-RefreshText=""
                                                    Width="100%">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="right" style="white-space: nowrap; width: 100%">
                                                                    <asp:LinkButton ID="lnkDocOrderClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkDocOrderShowHideFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" Visible="true" OnClientClick="return lnkDocOrderShowHideFilter_OnClientClick(this)">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn Text="Sel?" UniqueName="Sel" CommandName="RowClick">
                                                            <HeaderStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridTemplateColumn DataField="template_name" FilterControlAltText="Filter template_name column"
                                                            HeaderText="Name" SortExpression="template_name" FilterControlWidth="85%" UniqueName="template_name"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblStandOrderName" runat="server" SkinID="NoBold" Text='<%# Eval("template_name") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60%" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                            HeaderText="Eff Date" SortExpression="eff_date" FilterControlWidth="77%" UniqueName="eff_date"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Eval("eff_date", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                            HeaderText="Term Date" SortExpression="term_date" FilterControlWidth="70%" UniqueName="term_date"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTermiDate" runat="server" SkinID="NoBold" Text='<%# Eval("term_date", "{0:MM-dd-yyyy}") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true"
                                                                Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsDocOrderTemp" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                              dot.doc_order_temp_id
                                              , dot.template_name
                                              , TRUNC(dot.effective_date)         eff_date
                                              , TRUNC(dot.termination_date)       term_date
                                              , dot.effective_date
                                              , dot.termination_date
                                        FROM 
                                             doc_order_templates dot 
                                        WHERE
                                             dot.grp_id = :P_GRP_ID
                                        ORDER BY
                                                 dot.template_name Asc ">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="P_GRP_ID"
                                                        DbType="Int32" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" style="padding-left: 100px">
                                            <asp:Label ID="lblDocOrderErrMge" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <asp:Panel ID="PnlCpyDorOrderTemp" runat="server" Width="100%">
                                    <table id="tblCpyDocGrp" runat="server" width="70%">
                                        <tr>
                                            <td style="white-space: nowrap; padding-bottom: 5px">
                                                <asp:Label ID="lblCopyDocOrderTemp" runat="server" Text="Copy"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top" width="120px" style="white-space: nowrap;">
                                                <asp:Label ID="lblDocDesGrp" runat="server" Text="Destination Group"></asp:Label>
                                            </td>
                                            <td valign="top" width="170px">
                                                <uc:ucGroupForGrid ID="ucGroupForGridDoctor" runat="server" />
                                            </td>
                                            <td valign="top" width="100px">
                                                <telerik:RadTextBox ID="rtbDocGroupName" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="preventBackspace(this, event);" Width="280px">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadButton ID="rbCopyDoc" Text="Copy" runat="server" Width="70px" OnClientClicking="rbCopyDoc_OnClientClicking">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbMissingTrmts" Text="Missing Treatments" Width="140px" runat="server" OnClientClicking="rbMissingTrmts_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                            
                                        </tr>
                                        <tr>
                                            <td align="left">
                                                <asp:Label ID="lblCpyErrorMge" runat="server" ForeColor="Red"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </asp:Panel>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvNutrition" runat="server" Width="100%">
                                <table id="tblNutrition" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgNutritionForms" runat="server" AutoGenerateColumns="false"
                                                HeaderStyle-Font-Bold="true" Width="90%" AllowMultiRowSelection="true" GridLines="None"
                                                AllowFilteringByColumn="false" AllowSorting="true">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgNutritionForms_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" DataKeyNames="nutri_form_typ_id">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblNutriFormItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 10%;">
                                                                    <asp:Label ID="lblAdminDoc" runat="server" Text="Nutrition Forms" SkinID="NoBold"></asp:Label>
                                                                </td>
                                                                <td align="right" width="84%">
                                                                    <asp:LinkButton ID="lnkNutriFormClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkNutriFormShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="1%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="NutriFormSelClm" HeaderText="Sel?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="DESCRIPTION" HeaderText="Description" FilterControlAltText="Filter DESCRIPTION column"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="90%" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsNutritionForms" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT
                                                nft.nutri_form_typ_id
                                                ,nft.description
                                             FROM
                                                nutrition_form_types nft
                                             WHERE
                                                nft.grp_id=:P_GRP_ID
                                             ORDER BY
                                                nft.description">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="P_GRP_ID"
                                                        DefaultValue="0" DbType="Int32" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-top: 15px">
                                            <table id="tblCopyGroup" runat="server" cellpadding="0">
                                                <tr>
                                                    <td style="white-space: nowrap; width: 110px;">
                                                        <asp:Label ID="lblDescCen" runat="server" Text="Destination Group: "></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 300px;">
                                                        <telerik:RadComboBox ID="rcbDestGrp" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                            Width="300px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                            DataTextField="grp_num" OnClientItemsRequesting="rcbDestGrp_OnClientItemsRequesting"
                                                            OnClientKeyPressing="rcbDestGrp_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbDestGrp_OnClientItemsRequested"
                                                            ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" OnClientSelectedIndexChanged="rcbDestGrp_OnClientSelectedIndexChanged">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 80px;">
                                                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td align="left">
                                                                            <asp:Label ID="lblName" runat="server" Text="Name">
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
                                                            <WebServiceSettings Path="SetupADSGroupLists.aspx" Method="GetGroups">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="white-space: nowrap; padding-left: 1%; width: 45px;">
                                                        <asp:Label ID="lblGrpName" runat="server" Text="Name: "></asp:Label>
                                                    </td>
                                                    <td style="padding-left: 1%; width: 320px;">
                                                        <telerik:RadTextBox ID="rtbNutGrpName" runat="server" Width="300px" ReadOnly="true">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td>
                                                        <telerik:RadButton ID="rbcopies" Text="Copy" runat="server" OnClientClicking="rbcopies_OnClientClicking"
                                                            TabIndex="201">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvNutritionist" runat="server" Width="100%">
                                <table id="tblNutritionist" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgNutritionist" runat="server" AllowFilteringByColumn="false"
                                                AllowSorting="True" HeaderStyle-Font-Bold="true" DataSourceID="SDSNutritionist">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgNutritionist_OnGridCreated" OnCommand="rgNutritionist_OnCommand" />
                                                    <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgNutritionist" CommandsToValidate="PerformInsert,Update" EnableValidation="true" />
                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    EditMode="InPlace" DataKeyNames="ADS_RES_ID">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemSettings AddNewRecordText="Add Nutritionist" />
                                                    <CommandItemTemplate>
                                                        <table id="tblNutritionistItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Nutritionist" CommandName="InitInsert" OnClientClick="return AddNutritionistRecordButton_OnClientClick(this); " />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkNutriCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Nutritionist" OnClientClick="return AddNutritionistRecordButton_OnClientClick(this); ">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td id="tdNutriClearFilter" runat="server" align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkNutriClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkNutriShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save" CancelText="Cancel"
                                                            UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                                                            HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="180px">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbLastName" runat="server" MaxLength="40" TabIndex="1" Width="220px"
                                                                    Text='<%# Bind("LAST_NAME") %>' ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblRfLastName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbLastName"
                                                                    Display="Dynamic" ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="VgNutritionist">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLastName" runat="server" Text='<%# Eval("LAST_NAME") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="240px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="240px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                            HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="190px">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbFirstName" runat="server" MaxLength="40" Width="220px"
                                                                    TabIndex="2" Text='<%# Bind("FIRST_NAME") %>' ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("FIRST_NAME") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="240px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="240px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                                                            HeaderText="Middle Initial" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="50px">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbMiddIn" runat="server" MaxLength="10" Width="70px" TabIndex="3"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("MIDDLE_INITIAL") %>'
                                                                    Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblMiddIn" runat="server" Text='<%# Eval("MIDDLE_INITIAL") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="TITLE" FilterControlAltText="Filter TITLE column"
                                                            HeaderText="Title" SortExpression="TITLE" UniqueName="TITLE"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="50px">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbTitle" runat="server" MaxLength="10" Width="70px" TabIndex="3"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("TITLE") %>'
                                                                    Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTitle" runat="server" Text='<%# Eval("TITLE") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="NPI" FilterControlAltText="Filter NPI column"
                                                            HeaderText="NPI" SortExpression="NPI" UniqueName="NPI" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="140px">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbNPI" runat="server" MaxLength="20" TabIndex="6" Text='<%# Bind("NPI") %>'
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                </telerik:RadTextBox>
                                                                <asp:RegularExpressionValidator ID="regexvalNPINumber" runat="server" ControlToValidate="rtbNPI"
                                                                    ForeColor="Red" ValidationExpression="^[a-zA-Z0-9]{10,20}$" Display="Dynamic"
                                                                    ValidationGroup="VgNutritionist" Style="text-align: left;" ErrorMessage="<br/>Please enter valid 10 characters <br/> of NPI Number">
                                                                </asp:RegularExpressionValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblNPI" runat="server" Text='<%# Eval("NPI") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG" HeaderText="Display?"
                                                            SortExpression="DISPLAY_FLAG" ItemStyle-Width="60px" HeaderStyle-Width="60px"
                                                            HeaderStyle-Font-Bold="true" FilterControlWidth="40px">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbdisplayflag" runat="server" Width="50px" SelectedValue='<%#TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbdisplayflag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbEditActive" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbdisplayflag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="center"></ItemStyle>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkDisplayFlag" runat="server" Checked='<%# If(Eval("display_flag") Is DBNull.Value, "True", IIf(Eval("display_flag") = "Y", "True", "False")) %>'
                                                                    onclick="return DoNotAllowToEdit('', this )" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="chkEditDisplayFlag" runat="server" Checked='<%# If(Eval("display_flag") Is DBNull.Value, "True", IIf(Eval("display_flag") = "Y", "True", "False")) %>' TabIndex="7"></asp:CheckBox>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" />
                                                            <HeaderStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="MAX_APPT_COUNT" HeaderText="Max Appt<br/> Count" SortExpression="MAX_APPT_COUNT"
                                                            HeaderStyle-Font-Bold="true" UniqueName="MAX_APPT_COUNT" HeaderStyle-HorizontalAlign="center" FilterControlWidth="60px">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbmaxapptcount" runat="server" Width="90px" SelectedValue='<%#TryCast(Container, GridItem).OwnerTableView.GetColumn("MAX_APPT_COUNT").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbmaxapptcount_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="1 " Value="1" />
                                                                        <telerik:RadComboBoxItem Text="2" Value="2" />
                                                                        <telerik:RadComboBoxItem Text="3" Value="3" />
                                                                        <telerik:RadComboBoxItem Text="4" Value="4" />
                                                                        <telerik:RadComboBoxItem Text="5" Value="5" />
                                                                        <telerik:RadComboBoxItem Text="6" Value="6" />
                                                                        <telerik:RadComboBoxItem Text="7" Value="7" />
                                                                        <telerik:RadComboBoxItem Text="8" Value="8" />
                                                                        <telerik:RadComboBoxItem Text="9" Value="9" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbMaxApptCount" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbmaxapptcount_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("MAX_APPT_COUNT", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("MAX_APPT_COUNT", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblMaxApptCount" Text='<%#Bind("MAX_APPT_COUNT") %>' SkinID="NoBold"
                                                                    runat="server">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="60px" />
                                                            <HeaderStyle Width="100px" />
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbMaxApptCount" runat="server" SelectedValue='<%# Bind("MAX_APPT_COUNT") %>'
                                                                    Width="60px" AutoPostBack="false" TabIndex="8">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="1" Value="1" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="2" Value="2" />
                                                                        <telerik:RadComboBoxItem Text="3" Value="3" />
                                                                        <telerik:RadComboBoxItem Text="4" Value="4" />
                                                                        <telerik:RadComboBoxItem Text="5" Value="5" />
                                                                        <telerik:RadComboBoxItem Text="6" Value="6" />
                                                                        <telerik:RadComboBoxItem Text="7" Value="7" />
                                                                        <telerik:RadComboBoxItem Text="8" Value="8" />
                                                                        <telerik:RadComboBoxItem Text="9" Value="9" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblMaxApptCount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvMaxApptCount" runat="server" ControlToValidate="rcbMaxApptCount"
                                                                    ValidationGroup="VgNutritionist" ErrorMessage="<br/>Please select Max Appt Count"
                                                                    InitialValue="Select" Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="user_name" FilterControlAltText="Filter user_name column"
                                                            HeaderText="User Name" SortExpression="user_name" UniqueName="user_name" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="110px" ReadOnly="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblusername" runat="server" Text='<%# Eval("user_name") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="160px" />
                                                        </telerik:GridTemplateColumn>




                                                        <telerik:GridTemplateColumn DataField="CERTIFY_FLAG" UniqueName="CERTIFY_FLAG"
                                                            HeaderText="Certified?" SortExpression="CERTIFY_FLAG" ItemStyle-Width="70px"
                                                            HeaderStyle-Width="70px" HeaderStyle-Font-Bold="true" FilterControlWidth="50px">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbcertifyflag" runat="server" Width="50px" SelectedValue='<%#TryCast(Container, GridItem).OwnerTableView.GetColumn("CERTIFY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbcertifyflag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbEditCertify" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbcertifyflag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("CERTIFY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("CERTIFY_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="center"></ItemStyle>

                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkCertifyFlag" runat="server" Checked='<%# If(Eval("CERTIFY_FLAG") Is DBNull.Value, "True", IIf(Eval("CERTIFY_FLAG") = "Y", "True", "False")) %>'
                                                                    onclick="return DoNotAllowToEdit('', this )" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="chkEditCertifyFlag" runat="server" Checked='<%# If(Eval("CERTIFY_FLAG") Is DBNull.Value, "False", IIf(Eval("CERTIFY_FLAG") = "Y", "True", "False")) %>' TabIndex="10"></asp:CheckBox>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" />
                                                            <HeaderStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>

                                                        <telerik:GridTemplateColumn DataField="CREDENTIAL_FLAG" UniqueName="CREDENTIAL_FLAG"
                                                            HeaderText="Credentialed?" SortExpression="CREDENTIAL_FLAG" ItemStyle-Width="70px"
                                                            HeaderStyle-Width="85px" HeaderStyle-Font-Bold="true" FilterControlWidth="50px">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbcredentialflag" runat="server" Width="50px" SelectedValue='<%#TryCast(Container, GridItem).OwnerTableView.GetColumn("CREDENTIAL_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbcredentialflag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbEditCredential" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbcredentialflag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("CREDENTIAL_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("CREDENTIAL_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="center"></ItemStyle>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkCredentialFlag" runat="server" Checked='<%# If(Eval("CREDENTIAL_FLAG") Is DBNull.Value, "True", IIf(Eval("CREDENTIAL_FLAG") = "Y", "True", "False")) %>'
                                                                    onclick="return DoNotAllowToEdit('', this )" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="chkEditCredentialFlag" runat="server" Checked='<%# If(Eval("CREDENTIAL_FLAG") Is DBNull.Value, "False", IIf(Eval("CREDENTIAL_FLAG") = "Y", "True", "False")) %>' TabIndex="9"></asp:CheckBox>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" />
                                                            <HeaderStyle VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>


                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Last_Name - {0}?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="25px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="SDSNutritionist" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT 
                                                        ads_res_id
	                                                  , last_name
	                                                  , first_name
	                                                  , middle_initial
	                                                  , title
	                                                  , resource_type
	                                                  , npi
	                                                  , display_flag
	                                                  , grp_id
	                                                  , port_session_id
	                                                  , source
	                                                  , max_appt_count
	                                                  , credential_flag
                                                      , CERTIFY_FLAG
	                                                  , (select username from portal_users where port_user_id = ar.port_user_id) user_name
                                               FROM 
	                                               ads_resources ar
                                               WHERE
                                               grp_id=:P_GRP_ID AND ar.resource_type = 'N'">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="P_GRP_ID"
                                                        DefaultValue="0" DbType="Int32" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvStuActInactive" runat="server" Width="100%">
                                <table id="tblStuActInactive" runat="server" width="480px">
                                    <tr>
                                        <td style="padding-top: 10px;">
                                            <asp:Label ID="lblInActivesport" runat="server" Text="Sport: " />
                                            <telerik:RadComboBox ID="rcbActiveSport" runat="server" Width="150px" EnableLoadOnDemand="true"
                                                DataSourceID="sdsActiveSport" DataTextField="description"
                                                DataValueField="sport_id" AutoPostBack="true" DropDownWidth="200px" TabIndex="1"
                                                EmptyMessage="Select Sport" OnClientItemsRequesting="rcbSport_OnClientItemsRequesting" 
                                                MarkFirstMatch="true">
                                            </telerik:RadComboBox>
                                            <asp:SqlDataSource ID="sdsActiveSport" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT
   	                                                                gs.sport_id
    	                                                            , ss.description
                                                               FROM
    	                                                            group_sports    gs
    	                                                            JOIN student_sports     ss ON (gs.sport_id = ss.sport_id)
                                                               WHERE
   	                                                                gs.grp_id = :P_GRP_ID
                                                               ORDER BY 
	                                                                ss.description">
                                                <SelectParameters>
                                                    <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGroupId" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="padding-top: 10px;">
                                            <telerik:RadGrid ID="rgActiveStudents" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true"
                                                Width="750px" DataSourceID="sdsStudents" AllowMultiRowSelection="true">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgActiveStudents_OnGridCreated" OnCommand="rgActiveStudents_OnCommand" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling UseStaticHeaders="true" AllowScroll="true"/>
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" DataKeyNames="port_user_id">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="selColumn" CommandName="RowClick">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn HeaderText="Student Name" UniqueName="stu_name" DataField="stu_name" AutoPostBackOnFilter="true" 
                                                            FilterControlAltText="Filter stu_name column" CurrentFilterFunction="StartsWith" FilterControlWidth="180px">
                                                            <HeaderStyle Width="210px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="210px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="active_flag" HeaderText="Active?" UniqueName="active_flag" ReadOnly="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="130px" SelectedValue='<%#TryCast(Container, GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Show Active Only " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Show Inactive Only" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbEditActive" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbActive" runat="server" Enabled="false" 
                                                                    Checked='<%# If(Eval("active_flag") Is DBNull.Value, "False", IIf(Eval("active_flag") = "Y", "True", "False")) %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"/>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="140px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="Username" UniqueName="username" DataField="username" AutoPostBackOnFilter="true" 
                                                            FilterControlAltText="Filter username column" CurrentFilterFunction="StartsWith" FilterControlWidth="60px">
                                                            <HeaderStyle Width="100px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="100px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                        </telerik:GridBoundColumn>                                                
                                                        <telerik:GridTemplateColumn DataField="default_password_flag" HeaderText="Default Pwd?" UniqueName="default_password_flag" ReadOnly="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDefaultFlag" runat="server" Width="130px" SelectedValue='<%#TryCast(Container, GridItem).OwnerTableView.GetColumn("default_password_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDefaultFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbEditDefault" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDefaultFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("default_password_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("default_password_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbDefaultPwd" runat="server" Enabled="false"   
                                                                    Checked='<%# If(Eval("default_password_flag") Is DBNull.Value, "False", IIf(Eval("default_password_flag") = "Y", "True", "False")) %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"/>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="140px" />
                                                        </telerik:GridTemplateColumn>                                                        
                                                        <telerik:GridBoundColumn Visible="false" UniqueName="stu_id" DataField="stu_id">
                                                            <HeaderStyle Width="30px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn Visible="false" UniqueName="port_user_id" DataField="port_user_id">
                                                            <HeaderStyle Width="30px" Font-Bold="true" VerticalAlign="Top" Wrap="true" HorizontalAlign="Center" />
                                                            <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>                                                        
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsStudents" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT 
                                                                    puw.stu_id 
                                                                    , pm_pkg.get_student_name(puw.stu_id) stu_name   
                                                                    , puw.active_flag  
                                                                    , puw.port_user_id 
                                                                    , puw.username
                                                                    , puw.password_type
                                                                    , puw.default_password_flag
                                                                 FROM 
                                                                     portal_users_view   puw  
                                                                 WHERE 
                                                                     puw.grp_id = :P_GRP_ID  
                                                                     AND puw.sport_id = :P_SPORT_ID
                                                                     AND puw.sel_for_active = 'Y'
                                                                 ORDER BY
                                                                     stu_name "> 
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="P_GRP_ID"
                                                        DefaultValue="0" DbType="Int32" />
                                                    <asp:ControlParameter ControlID="hfSportID" PropertyName="Value" Name="P_SPORT_ID"
                                                        DefaultValue="0" DbType="Int32" />
                                                </SelectParameters>                                                
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="center">
                                            <telerik:RadButton ID="rbActivate" runat="server" Text="Activate" AutoPostBack="true"
                                                OnClientClicking="rbActivate_OnClientClicking"></telerik:RadButton>                                        
                                            <telerik:RadButton ID="rbInactivate" runat="server" Text="Inactivate" AutoPostBack="true"
                                                OnClientClicking="rbInactivate_OnClientClicking"></telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvDftPwd" runat="server" Width="100%">
                                <table id="tblDefaultPwd" runat="server">
                                    <tr>
                                        <td style="padding-top: 10px;">
                                            <fieldset>
                                                <table>
                                                    <tr>
                                                        <td>
                                                            <asp:Label ID="lblPassword" runat="server" Text="Password: "></asp:Label>
                                                        </td>
                                                        <td>
                                                            <telerik:RadTextBox ID="rtbPassword" runat="server" TabIndex="1"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="preventBackspace(this, event);" Style="text-transform: lowercase;">
                                                            </telerik:RadTextBox>
                                                        </td>
                                                        <td style="padding-left: 5px;">
                                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save" Width="70px"
                                                                TabIndex="2" OnClientClicking="rbSave_OnClientClicking">
                                                            </telerik:RadButton>
                                                        </td>
                                                        <td>
                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" TabIndex="3"
                                                                OnClientClicking="rbCancel_OnClientClicking" Width="70px">
                                                            </telerik:RadButton>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>                                        
                                    </tr>
                                    <tr>
                                        <td style="padding-top: 10px;">
                                            <fieldset>
                                                <table>
                                                    <tr>
                                                        <td style="width:390px">
                                                            <asp:Label ID="lblsport" runat="server" Text="Sport: " />
                                                            <telerik:RadComboBox ID="rcbSport" runat="server" Width="164px" style="padding-left:19px;" EnableLoadOnDemand="true"
                                                                DataSourceID="sdsSportDesc" DataTextField="description" DataValueField="sport_id"
                                                                AutoPostBack="false" DropDownWidth="200px" TabIndex="4"                                                               
                                                                EmptyMessage="Select Sport">
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblSportMand" runat="server" Text="*" ForeColor="Red"></asp:Label>                                                            
                                                            <asp:RequiredFieldValidator ID="rfvdDefaultSport" runat="server" ControlToValidate="rcbSport" ErrorMessage="Please select Sport" Display="Dynamic"
                                                                ValidationGroup="vgDefaultSport" ForeColor="Red"></asp:RequiredFieldValidator>
                                                            <asp:SqlDataSource ID="sdsSportDesc" runat="server" ProviderName="System.Data.OracleClient"
                                                                SelectCommand=" SELECT
   	                                                                                gs.sport_id
    	                                                                            , ss.description
                                                                                FROM
    	                                                                            group_sports    gs
    	                                                                            JOIN student_sports     ss ON (gs.sport_id = ss.sport_id)
                                                                                WHERE
   	                                                                                gs.grp_id = :P_GRP_ID
                                                                                ORDER BY 
	                                                                                ss.description">
                                                                <SelectParameters>
                                                                    <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGroupId" />
                                                                </SelectParameters>
                                                            </asp:SqlDataSource>
                                                        </td>                                                        
                                                    </tr>
                                                    <tr align="center" style="padding-left:20px;">
                                                        <td align="center" style="padding-top: 10px;">
                                                            <telerik:RadButton ID="rbUpdStudent" runat="server" Text="Update Students" TabIndex="5" ValidationGroup="vgDefaultSport"
                                                                OnClientClicking="rbUpdStudent_OnClientClicking">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbPrintPdf" runat="server" Text="Print Pdf" AutoPostBack="false" Width="70px"
                                                                OnClientClicking="rbDftPwd_OnClientClicking" TabIndex="6" OnClientClicked="rbPrintPdf_OnClientClicked" ValidationGroup="vgDefaultSport">
                                                            </telerik:RadButton>
                                                            <telerik:RadButton ID="rbPrintExcel" runat="server" Text="Print Excel" 
                                                                OnClientClicking="rbDftPwd_OnClientClicking" OnClientClicked="rbPrintExcel_OnClientClicked" ValidationGroup="vgDefaultSport"
                                                                TabIndex="7" AutoPostBack="false">
                                                            </telerik:RadButton>
                                                        </td>
                                                        
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Button ID="btnGrpSelect" runat="server" Text="Hidden" Style="display: none;" />
                    </td>
                </tr>
            </table>
            <table id="tblBtnSelect" runat="server">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGroupId" runat="server" />
                        <asp:HiddenField ID="hfAppName" runat="server" Value="ADS" />
                        <asp:HiddenField ID="hfBrowHt" runat="server" />
                        <asp:HiddenField ID="hfDocOrderTempId" runat="server" />
                        <asp:HiddenField ID="hfTempName" runat="server" />
                        <asp:HiddenField ID="hfSportID" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" />
                    </td>
                </tr>
            </table>
            <div id="divAttach" runat="server">
                <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
            </div>
      <%--   <%--Rad Window For Destination Group Missing Treatment List Begin %>--%>
                 <telerik:RadWindow ID="rwMissingTrmts" runat="server" Modal="true" VisibleStatusbar="false" OnClientClose="rwMissingTreatments_OnClientClose"
                Behaviors="Move, Close" Width="1000px" Height="400px" Style="justify-content: center; ">
            <ContentTemplate>
                                   <table id="tblMissingTreatments" runat="server" width="100%"  style="table-layout: fixed;">
                                        <tr>
                                            <td>
                                                 <telerik:RadGrid ID="rgMissingTreatments" AllowFilteringByColumn="true"
                                                     PageSize="50" AllowPaging="true" AllowSorting="true" runat="server"
                                                     AutoGenerateColumns="false" Width="100%">  
                                                        <PagerStyle AlwaysVisible="true" />
                                                   <ClientSettings EnablePostBackOnRowClick="false">
                                                       <Selecting AllowRowSelect="true" />
                                                       <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                       <ClientEvents OnGridCreated="rgMissingTrmts_OnGridCreated"  OnCommand="rgMissingTrmts_OnCommand" OnRowDataBound="rgMissingTrmt_OnRowDataBound"/>                                               
                                                   </ClientSettings>  
                                                      <ExportSettings OpenInNewWindow="true" ExportOnlyData="true" IgnorePaging="True"  Excel-Format="Xlsx">
                                        
                                    </ExportSettings>
                                                   <MasterTableView  
                                                      AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"  CommandItemSettings-AddNewRecordText="" CommandItemSettings-RefreshText=""
                                                       ClientDataKeyNames="treatment,treatment_type,cpt_code,modifier,unit_cost,billed_units,display_flag,billable_flag,allow_for_unbillable_inj_flag,allow_for_preventative_flag,unit_based_billing">                                                    
                                                      <NoRecordsTemplate >
                                                        <center>
                                                            No records to display.
                                                        </center>
                                                      </NoRecordsTemplate>
                                                       
                                                       <CommandItemTemplate>
                                    <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                        <tr>                                          
                                           
                                            <td align="right" style="white-space: nowrap; width: 550px;">
                                                <asp:LinkButton ID="lnkMissingTrmtsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkMissingTrmtsClearFilter_OnClientClick(this);" >
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 40px; vertical-align: top">
                                                <asp:LinkButton ID="lnkMissingTrmtsShowFilter" runat="server" Text="Hide Filter"
                                                    OnClientClick="return lnkMissingShowHideFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                             <td align="right" style="white-space: nowrap; width: 5px; vertical-align: top">
                                               <asp:ImageButton ID="imgActivityLogRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgActivityLogRefresh_OnClientClick(this);"
                                                    Width="18px" Height="18px" ToolTip="Refresh" />
                                                  </td>
                                             <td align="right" style="white-space: nowrap; width: 5px; vertical-align: top">
                                                <asp:ImageButton ID="ExportToExcelButton" runat="server" ImageUrl="~/Picture/ExportToExcel.gif"
                                                    CommandName="ExportToExcel" ToolTip="Export to Excel" OnClientClick="return ibExportToExcel_Click(this)"  />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                                        <Columns>
                                                         <telerik:GridBoundColumn DataField="treatment" HeaderText="Treatment" SortExpression="treatment" UniqueName="treatment"
                                                            FilterControlWidth="300px"  AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith" 
                                                             FilterControlAltText="Filter treatment column">
                                                              <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="340px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="3400px" Wrap="false" />
                                                         </telerik:GridBoundColumn>
                                                         <telerik:GridBoundColumn DataField="treatment_type"  HeaderText="Treatment Type" SortExpression="treatment_type" UniqueName="treatment_type"
                                                             FilterControlWidth="70%"  AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px"   Wrap="true"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                         </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="cpt_code"  HeaderText="CPT Code" SortExpression="" UniqueName="cpt_code"
                                                              FilterControlWidth="70%"    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px"   Wrap="true"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                         </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="modifier"  HeaderText="Modifier " SortExpression="modifier" UniqueName="modifier"
                                                              FilterControlWidth="70%"    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px"   Wrap="true"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                         </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="unit_cost"  HeaderText="Unit Cost " SortExpression="unit_cost" UniqueName="unit_cost"
                                                             FilterControlWidth="70%"     AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px"   Wrap="true"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                         </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="billed_units"  HeaderText="Unit Multiplier"
                                                                AutoPostBackOnFilter="true" SortExpression="billed_units" UniqueName="billed_units" FilterControlWidth="64%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px"   Wrap="true"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" Wrap="false" />
                                                         </telerik:GridBoundColumn> 
                                                            <telerik:GridTemplateColumn DataField="display_flag"  HeaderText="Display?" SortExpression="display_flag" FilterControlWidth="56%"  UniqueName="display_flag">
                                                                     <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbdisplay" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbdisplay_OnClientSelectedIndexChanged" Width="100%" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbdisplay" runat="server">
                                                <script type="text/javascript">
                                                    function rcbdisplay_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                                                <ItemTemplate>
                                                                            <asp:CheckBox ID="cbDisplayFlag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px"  Wrap="true"
                                                                Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="True" />
                                                         </telerik:GridTemplateColumn> 
                                                            <telerik:GridTemplateColumn DataField="billable_flag" HeaderText="Billable?" SortExpression="billable_flag" UniqueName="billable_flag">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top"  Width="70px" Wrap="false"
                                                                Font-Bold="true" />
                                                                <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbbillable" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("billable_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbbillable_OnClientSelectedIndexChanged" Width="100%" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbbillable" runat="server">
                                                <script type="text/javascript">
                                                    function rcbbillable_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("billable_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("billable_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                                                <ItemTemplate>
                                                                            <asp:CheckBox ID="cbBillableFlag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top"  Width="70px"  Wrap="false" />
                                                         </telerik:GridTemplateColumn> 
                                                            <telerik:GridTemplateColumn DataField="allow_for_unbillable_inj_flag"  HeaderText="Allow For Unbillable Injuries?" SortExpression="allow_for_unbillable_inj_flag" UniqueName="allow_for_unbillable_inj_flag">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px"   Wrap="true"
                                                                Font-Bold="true" />
                                                                 <FilterTemplate>
                                            <telerik:RadComboBox ID="rcballow_for_unbillable_injury" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("allow_for_unbillable_inj_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcballow_for_unbillable_injury_OnClientSelectedIndexChanged" Width="100%" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsballow_for_unbillable_injury" runat="server">
                                                <script type="text/javascript">
                                                    function rcballow_for_unbillable_injury_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("allow_for_unbillable_inj_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("allow_for_unbillable_inj_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                                                 <ItemTemplate>
                                                                            <asp:CheckBox ID="cbAllowForUnbillableInjuryFlag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="false" />
                                                         </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="allow_for_allow_for_preventative_flagpreventative"    HeaderText="Allow For Preventative?" SortExpression="allow_for_preventative_flag" UniqueName="allow_for_preventative_flag">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px"  Wrap="true"
                                                                Font-Bold="true" />
                                                                <FilterTemplate>
                                            <telerik:RadComboBox ID="rcballow_for_preventative" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("allow_for_preventative_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcballow_for_preventative_OnClientSelectedIndexChanged" Width="100%" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsballow_for_preventative" runat="server">
                                                <script type="text/javascript">
                                                    function rcballow_for_preventative_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("allow_for_preventative_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("allow_for_preventative_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                                                 <ItemTemplate>
                                                                            <asp:CheckBox ID="cbAllowForPreventativeFlag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                                                         </telerik:GridTemplateColumn> 
                                                            <telerik:GridTemplateColumn DataField="unit_based_billing"  HeaderText="Unit Based?" SortExpression="unit_based_billing" UniqueName="unit_based_billing">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px"   Wrap="true"
                                                                Font-Bold="true" />
                                                                 <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbunit_based" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("unit_based_billing").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbunit_based_OnClientSelectedIndexChanged" Width="100%" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" >
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbunit_based" runat="server">
                                                <script type="text/javascript">
                                                    function rcbunit_based_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("unit_based_billing", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("unit_based_billing", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                                                 <ItemTemplate>
                                                                            <asp:CheckBox ID="cbUnitBasedFlag" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="false" />
                                                         </telerik:GridTemplateColumn>          
                                                        </Columns>                                                    
                                                   </MasterTableView>
                                           </telerik:RadGrid>
                                        </td>
                                    </tr>                                        
                                   </table>
                 <td>
                                                        <telerik:RadButton ID="rbHiddenExportExcel1" runat="server" Style="display: none;"></telerik:RadButton>
                                                    </td
                              </ContentTemplate>

            </telerik:RadWindow>
               <%-- <%--Rad Window For Destination Group Missing Treatment List End %>--%>
        </div>
    </form>
</body>
</html>
