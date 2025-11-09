<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ADSGeneralLists.aspx.vb"
    Inherits="ADS_ADSGeneralLists" %>

<%@ Register Src="~/Tools/ucFlight.ascx" TagName="ucFlight" TagPrefix="UC" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgAltRow td {
            border-style: none !important;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmGeneralLists" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpGeneralLists" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="rampGeneralLists" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblGeneralLists">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblGeneralLists" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSports">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSports" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tbltrainertypes">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tbltrainertypes" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblScholarship">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblScholarship" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSeverities">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSeverities" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblActions">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblActions" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblMechanisms">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblMechanisms" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblOnset">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblOnset" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblLevels">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblLevels" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblActivities">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblActivities" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSeasons">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSeasons" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEnvironments">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEnvironments" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSurfaces">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSurfaces" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblEventSurfaces">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblEventSurfaces" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblrelations">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblrelations" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblConcussion">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblConcussion" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblTransportSetup">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblTransportSetup" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblUCFlight">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblUCFlight" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="divFlightInfo">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="divFlightInfo" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgTreatmentMedicalCodes">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgTreatmentMedicalCodes" LoadingPanelID="ralpGeneralLists" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbPayroll" runat="server">
                <script language="javascript" type="text/javascript">

                    var AllowRowSelect = 'Y';
                    var SelectedIndex;
                    var browserWinHeight;
                    var clearfiltervar = "NO";
                    var TransSetupXML = "";
                    var mode = "";
                    var tran_set_hdr_id = "";

                    var InsertFlag = "N";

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
                        browserWinHeight = (browserWinHeight - 260);

                        if ($find("<%= rgTransport.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgTransport.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgTransport.ClientID %>").get_element(), "lnkShowHideFilter").click();
                                $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                                BindTransportSetupHdr();
                            }
                        }

                        if ($find("<%= rgTransportSetupDtl.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgTransportSetupDtl.ClientID %>").get_element(), "lnkTransSetupDtlsShowFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgTransportSetupDtl.ClientID %>").get_element(), "lnkTransSetupDtlsShowFilter").click();
                            }
                        }

                    }

                    function AddNewButton_OnClientClick(sender, args) {

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Sport") {
                            alert("Please save or cancel the changes");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Position") {
                            alert("Please save or cancel the changes");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContexts") {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextRoles") {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextTypes") {
                            alert("Please save or cancel the changes");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypes") {
                            alert("Please save or cancel the changes");
                            return false;
                        }

                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypesContext") {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }

                    function Position_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Sport") {
                                alert("Please save or cancel  Sports changes");
                                args.set_cancel(true);
                            }

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Position") {
                                alert("Please save or cancel Position changes");
                                args.set_cancel(true);
                            }
                        }

                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgPositions")) {
                                args.set_cancel(true);
                            }
                        }

                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }                    

                    function SportPOS_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Sport") {
                                alert("Please save or cancel  Sports changes");
                                args.set_cancel(true);
                            }

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Position") {
                                alert("Please save or cancel Position changes");
                                args.set_cancel(true);
                            }
                        }

                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgSports")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }


                    function rgSports_OnRowSelecting(sender, args) {                        
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%=hfSaveChanges.ClientID %>").value == "Sport") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "Position") {
                                alert("Please save or cancel the changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y";
                                args.set_cancel(true);
                            }
                        }
                    }


                    function rgSports_OnRowClick(sender, args) {                      
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }

                    }

                    function rgSurfaces_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgSurfaces.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgSurfaces.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgSurfaces").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgSurfaces").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgMechanisms_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgMechanisms.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgMechanisms.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgMechanisms").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgMechanisms").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgTrainerTypes_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgTrainerTypes.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgTrainerTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgTrainerTypes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTrainerTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }


                    function rgScholarship_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgScholarship.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgScholarship.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgScholarship").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgScholarship").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }


                    function rgSeverities_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgSeverities.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgSeverities.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgSeverities").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgSeverities").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgOnSet_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgOnSet.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgOnSet.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgOnSet").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgOnSet").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }


                    function rgActions_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgActions.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgActions.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgActions").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgActions").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgrelations_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgrelations.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgrelations.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgrelations").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgrelations").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    // Added by Poorna K (24-Nov-2016) --------- Begin ----------
                    function rgConcussion_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgConcussion.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgConcussion.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 20 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "330px";
                            }
                        }
                        if ($find("rgConcussion").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgConcussion").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    //  -------- End ---------


                    function rgLevels_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgLevels.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgLevels.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgLevels").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgLevels").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgActivities_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgActivities.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgActivities.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgActivities").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgActivities").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgSeasons_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgSeasons.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgSeasons.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgSeasons").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgSeasons").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }


                    function rgEnvironments_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgEnvironments.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgEnvironments.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgEnvironments").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgEnvironments").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgEventSurfaces_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgEventSurfaces.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgEventSurfaces.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgEventSurfaces").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgEventSurfaces").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgSports_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgSports.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgSports.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (200 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "200px";
                            }
                        }
                        if ($find("rgSports").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgSports").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgPositions_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgPositions.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgPositions.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (120 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "200px";
                            }
                        }
                        if ($find("rgPositions").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgPositions").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function cvSportCode_rtbSportCode(sender, args) {
                        var cbDatalysRept = document.getElementById(sender.id.replace("cvSportCode", "cbDatalysRept"));
                        var lblSportCodeStar = document.getElementById(sender.id.replace("cvSportCode", "lblSportCodeStar"));
                        var rtbSportCode = $find(sender.id.replace("cvSportCode", "rtbSportCode"));
                        lblSportCodeStar.innerHTML = "";
                        if (cbDatalysRept.checked != false) {
                            if (rtbSportCode.get_value() == "") {
                                lblSportCodeStar.innerHTML = "*";
                                args.IsValid = false;
                            }

                            else {
                                args.IsValid = true;
                            }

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

                    function rgNutritionVisitReasons_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%= rgNutritionVisitReasons.ClientID %>").GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.7;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgNutritionVisitReasons.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }

                            else {

                                scrollArea.style.height = provdecidedHt + "px";
                            }

                        }
                    }


                    // Added by Sruthi V --------- Begin ----------                

                    function rgTeamEventTypes_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgTeamEventTypes.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgTeamEventTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (200 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "200px";
                            }
                        }
                        if ($find("rgTeamEventTypes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTeamEventTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgTeamEventTypes_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%=hfSaveChanges.ClientID %>").value == "TeamEventTypes") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypesContext") {
                                alert("Please save or cancel the changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y";
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgTeamEventTypes_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function rgTeamEventTypes_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypes") {
                                alert("Please save or cancel  Team Event Types changes");
                                args.set_cancel(true);
                            }

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypesContext") {
                                alert("Please save or cancel Team Event Types Context changes");
                                args.set_cancel(true);
                            }
                        }

                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgTeamEventTypes")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }

                    function rgTeamEventTypesContext_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgTeamEventTypesContext.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgTeamEventTypesContext.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (120 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "120px";
                            }
                        }
                        if ($find("rgTeamEventTypesContext").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTeamEventTypesContext").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgTeamEventTypesContext_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypes") {
                                alert("Please save or cancel  TeamEventTypes changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventTypesContext") {
                                alert("Please save or cancel TeamEventTypesContext changes");
                                args.set_cancel(true);
                            }
                        }

                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgTeamEventTypesContext")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }

                    function rcbCode_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDesc = document.getElementById(sender.get_id().replace("rcbCode", "lblDesc"));
                            lblDesc.innerHTML = sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerHTML;
                        }
                    }

                    function rcbCode_OnClientKeyPressing(sender, args) {
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }


                    //  -------- End ---------

                    // Added by Naveen, Pavithra --------- Begin ----------  
                    var alertFlag = "YES";

                    function rgTeamEventContext_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgTeamEventContext.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgTeamEventContext.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (200 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "200px";
                            }
                        }
                        if ($find("rgTeamEventContext").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTeamEventContext").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgTeamEventContextRoles_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgTeamEventContextRoles.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgTeamEventContextRoles.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (200 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "200px";
                            }
                        }
                        if ($find("rgTeamEventContextRoles").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgTeamEventContextRoles").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgTeamEventContextTypes_OnGridCreated(sender, args) {
                        var scrollArea = $find("<%=rgTeamEventContextTypes.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgTeamEventContextTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (200 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = "200px";
                            }
                        }
                        if ($find("<%=rgTeamEventContextTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%=rgTeamEventContextTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    function rcbCombo_OnClientKeyPressing(sender, args) {
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }
                    function rcbPortalroles_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblRoles = document.getElementById(sender.get_id().replace("rcbPortalroles", "lblRoles"));
                            lblRoles.innerHTML = sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerHTML;
                        }
                    }
                    function rgTeamEventContext_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            if (document.getElementById("<%=hfSaveChanges.ClientID %>").value == "TeamEventContexts") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextRoles") {
                                alert("Please save or cancel the changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y";
                                args.set_cancel(true);
                            }

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextTypes") {
                                alert("Please save or cancel the changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                                AllowRowSelect = "Y";
                                args.set_cancel(true);
                            }
                        }
                    }
                    function rgTeamEventContext_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContexts") {
                                alert("Please save or cancel  TeamEventContexts changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextRoles") {
                                alert("Please save or cancel TeamEventContextRoles changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextTypes") {
                                alert("Please save or cancel TeamEventContextTypes changes");
                                args.set_cancel(true);
                            }
                        }
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgTeamEventContext")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }

                    }
                    function rgTeamEventContextRoles_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContexts") {
                                alert("Please save or cancel  TeamEventContexts changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextRoles") {
                                alert("Please save or cancel TeamEventContextRoles changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextTypes") {
                                alert("Please save or cancel TeamEventContextTypes changes");
                                args.set_cancel(true);
                            }
                        }
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgTeamEventContextRoles")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }
                    function rgTeamEventContextTypes_OnCommand(sender, args) {
                        if (args.get_commandName() == "Edit") {

                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContexts") {
                                alert("Please save or cancel  TeamEventContexts changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextRoles") {
                                alert("Please save or cancel TeamEventContextRoles changes");
                                args.set_cancel(true);
                            }
                            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "TeamEventContextTypes") {
                                alert("Please save or cancel TeamEventContextTypes changes");
                                args.set_cancel(true);
                            }
                        }
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgTeamEventContextTypes")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }

                    function rgTeamEventContext_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }

                    }

                    function rcbTmEvntContTypCode_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblConDescription = document.getElementById(sender.get_id().replace("rcbTmEvntContTypCode", "lblConDescription"));
                            lblConDescription.innerHTML = sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerHTML;
                            var lblEditColorCode = document.getElementById(sender.get_id().replace("rcbTmEvntContTypCode", "lblEditColorCode"));
                            lblEditColorCode.style.backgroundColor = sender.get_highlightedItem().get_element().getElementsByTagName("span")[2].style.backgroundColor;
                            var cbDispFlag = document.getElementById(sender.get_id().replace("rcbTmEvntContTypCode", "cbDispFlag"));
                            cbDispFlag.checked = sender.get_highlightedItem().get_element().getElementsByTagName("span")[3].childNodes[0].checked;
                            var cbTravelFlag = document.getElementById(sender.get_id().replace("rcbTmEvntContTypCode", "cbTravelFlag"));
                            cbTravelFlag.checked = sender.get_highlightedItem().get_element().getElementsByTagName("span")[4].childNodes[0].checked;
                            var cbCovid19Flag = document.getElementById(sender.get_id().replace("rcbTmEvntContTypCode", "cbCovid19Flag"));
                            cbCovid19Flag.checked = sender.get_highlightedItem().get_element().getElementsByTagName("span")[5].childNodes[0].checked;
                            var lblCondefaultduration = document.getElementById(sender.get_id().replace("rcbTmEvntContTypCode", "lblCondefaultduration"));
                            lblCondefaultduration.innerHTML = sender.get_highlightedItem().get_element().getElementsByTagName("span")[6].innerHTML;
                        }
                    }
                    //  -------- End ---------

                    // Added by Pavithra D --- Start (Transport Setup)
                    // Added by Yohapriya S ---Start
                    function rgTransport_OnGridCreated(sender, args) {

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

                        var lnkShowHideFilter = $telerik.findElement($find("<% =rgTransport.ClientID %>").get_element(), "lnkShowHideFilter")
                         var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        var rgTransport = $find("<%= rgTransport.ClientID %>").GridDataDiv;
                         if (rgTransport != null) {
                             
                            var dhTransport = $find("<%= rgTransport.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.22;

                            if (ImagesDecidedHt > dhTransport) {
                                rgTransport.style.height = dhTransport + 5 + "px";
                                $find("<%= rgTransport.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgTransport.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                if (lnkShowHideFilter.innerHTML == "Hide Filter") {
                                    rgTransport.style.height = (ImagesDecidedHt - 0) + "px";
                                }
                                else {
                                    rgTransport.style.height = ImagesDecidedHt + "px";
                                    $find("<%= rgTransport.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                    $find("<%= rgTransport.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                             }
                         }
                         if (sender.get_id() == "rgTransport") {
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
                                         if ($find("<%= rgTransport.ClientID %>").GridDataDiv.clientWidth > 1000) {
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
                    }
                    //End
                    function rgTransport_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                            BindTransportSetupHdr();
                        }
                        if (args.get_commandName() == "Edit") {
                            if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfTranSetHdrId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tran_set_hdr_id");
                            $telerik.findControl(document, "rcbTransportType").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("transport_type"));
                            $telerik.findControl(document, "rcbTransportType").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("transport_type"));
                            $telerik.findControl(document, "rtbTransportName").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("transport_name"));
                            var show_seat_allocation_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("show_seat_allocation_flag");
                            if (show_seat_allocation_flag == "Y") {
                                document.getElementById("<%= cbShowSeat.ClientID %>").checked = true;
                            }
                            else {
                                document.getElementById("<%= cbShowSeat.ClientID %>").checked = false;
                            }
                            $find("<%= rwTransport.ClientID %>").set_title("Edit Transport Setup Header ");
                            $find("<%= rwTransport.ClientID%>").show();
                        }
                        if (args.get_commandName() == "Delete") {
                            if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                                if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                            tran_set_hdr_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tran_set_hdr_id");
                            var transport_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("transport_name");
                            if (confirm(" Are you sure you want to delete this Transport - " + transport_name + "?")) {
                                PageMethods.ManageTransportHdrs("DELETE", "", "", "", tran_set_hdr_id, ManageTransportHdrsSuccess, ManageTransportHdrsFailure);
                            }
                        }
                    }

                    function rgTransport_OnRowDataBound(sender, args) {

                        if (document.getElementById("<%= hfTranSetHdrId.ClientID%>").value == args.get_dataItem()["tran_set_hdr_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }

                        if (document.getElementById("<%= hftranSetHdrIdToSelect.ClientID %>").value == args.get_dataItem()["tran_set_hdr_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                        var cbShowSeatAllocation = args.get_item().findElement("cbShowSeatAllocation");
                        if (args.get_item().get_dataItem().show_seat_allocation_flag == "Y") {
                            cbShowSeatAllocation.checked = true;
                        }
                        else {
                            cbShowSeatAllocation.checked = false;
                        }

                        args.get_item().findElement("lnkPreviewSeats").setAttribute("tran_set_hdr_id", args.get_dataItem()["tran_set_hdr_id"]);
                        args.get_item().findElement("lnkPreviewSeats").setAttribute("transport_name", args.get_dataItem()["transport_name"]);
                    }

                    function AddTransportSetupHdr_OnClientClick(sender, args) {
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        document.getElementById("<%= hfTranSetHdrId.ClientID%>").value = "";
                        $find("<%= rtbTransportName.ClientID %>").set_value("");
                        $find("<%= rcbTransportType.ClientID %>").clearSelection();
                        $find("<%= rcbTransportType.ClientID %>").get_items().clear();
                        document.getElementById("<%= cbShowSeat.ClientID%>").checked = false;
                        var masterTableView = $find("<%=rgTransport.ClientID %>").get_masterTableView();
                        $find("<%= rwTransport.ClientID %>").set_title("Add Transport Setup Header");
                        $find("<%= rwTransport.ClientID %>").show();
                        $telerik.findControl(document, "rtbTransportName").focus();
                        return false;
                    }

                    function lnkShowHideFilterHdr_OnClientClick(sender) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgTransportSetupDtl").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgTransport.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgTransport.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgTransport.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgTransport.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                            clearFilterHdr();
                        }
                        return false;
                    }

                    function lnkClearFilterHdr_OnClientClick(Sender) {
                        clearFilterHdr();
                        return false;
                    }

                    function clearFilterHdr() {

                        var rgTransport = $find("<%=rgTransport.ClientID %>");
                        var filterRow = $telerik.$(rgTransport.get_element()).find(".rgFilterRow");
                        var transport_name = $telerik.findElement(filterRow[0], "transport_name");
                        var transport_type = $telerik.findElement(filterRow[0], "transport_type");
                        var rcbshowseatallocationflag = $telerik.findControl(filterRow[0], "rcbshowseatallocationflag");
                        rgTransport.get_masterTableView().get_filterExpressions().clear();
                        if (transport_name.value != "" || transport_type.value != "" || rcbshowseatallocationflag.get_value() != "") {
                            BindTransportSetupHdr();
                        }
                        transport_name.value = "";
                        transport_type.value = "";
                        rcbshowseatallocationflag.set_text("All");
                        return false;
                    }

                    function imgRefreshHdr_OnClientClick(sender, args) {
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                        BindTransportSetupHdr();
                        return false;
                    }

                    function BindTransportSetupHdr() {
                        var rgTransport = $find("<%= rgTransport.ClientID%>").get_masterTableView();
                        PageMethods.GetTransportHdrs(rgTransport.get_currentPageIndex(), rgTransport.get_pageSize(), rgTransport.get_sortExpressions().toString(), rgTransport.get_filterExpressions().toList(),
                            GetTransportHdrsSuccess, GetTransportHdrsFailure);
                        return false;
                    }

                    function GetTransportHdrsSuccess(result) {
                        var rgTransport = $find("<%= rgTransport.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgTransport.set_virtualItemCount(result[0].RowCount);
                                rgTransport.set_dataSource(result);
                                rgTransport.clearSelectedItems();
                                rgTransport.dataBind();
                                if (document.getElementById("<%= hftranSetHdrIdToSelect.ClientID %>").value == "")
                                    rgTransport.selectItem(rgTransport.get_dataItems()[0].get_element());
                                else if (rgTransport.get_selectedItems().length == 0)
                                    rgTransport.selectItem(rgTransport.get_dataItems()[0].get_element());
                                else
                                    document.getElementById("<%= hftranSetHdrIdToSelect.ClientID %>").value = "";
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyrgTransport();

                        }
                        rgTransport_OnGridCreated($find("<%= rgTransport.ClientID%>"), '');
                         $get($find("<%= rgTransport.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                        $find("<%=ralpGeneralLists.ClientID %>").hide("<%=tblTransportSetup.ClientID %>");
                        return false;
                    }

                    function EmptyrgTransport() {
                        var masterTableView = $find("<%= rgTransport.ClientID %>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgTransport_OnGridCreated($find("<%= rgTransport.ClientID %>"), '');
                        $get($find("<%= rgTransport.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                        return false;
                    }

                    function GetTransportHdrsFailure(result) {
                        $find('<%= ralpGeneralLists.ClientID %>').hide('<%= tblTransportSetup.ClientID %>');
                        alert(result[0].ErrMsg);
                    }

                    function rbSave_OnClientClicking(sender, args) {

                        if (!Page_ClientValidate("vgTransport")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpGeneralLists.ClientID %>").show("<%= rwTransport.ClientID%>_C");
                            var transport_name = $telerik.findControl(document, "rtbTransportName").get_value();
                            var transport_type = $telerik.findControl(document, "rcbTransportType").get_value();
                            var show_seat_allocation_flag = document.getElementById("<%=cbShowSeat.ClientID%>").checked == true ? "Y" : "N";
                            if (document.getElementById("<%=hfTranSetHdrId.ClientID %>").value == "") {
                                PageMethods.ManageTransportHdrs("INSERT", transport_name, transport_type, show_seat_allocation_flag, "", ManageTransportHdrsSuccess, ManageTransportHdrsFailure);
                            }
                            else {
                                PageMethods.ManageTransportHdrs("UPDATE", transport_name, transport_type, show_seat_allocation_flag, document.getElementById("<%=hfTranSetHdrId.ClientID %>").value, ManageTransportHdrsSuccess, ManageTransportHdrsFailure);
                            }
                        }
                    }

                    function ManageTransportHdrsSuccess(result) {
                        $find("<%= ralpGeneralLists.ClientID %>").hide("<%= rwTransport.ClientID%>_C");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfTranSetHdrId.ClientID%>").value = result.split("|")[1];
                            document.getElementById("<%= hftranSetHdrIdToSelect.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwTransport.ClientID%>").close();
                            $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                            BindTransportSetupHdr();
                            return false;
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function ManageTransportHdrsFailure(result) {
                        $find("<%= ralpGeneralLists.ClientID %>").hide("<%= tblTransportSetup.ClientID%>");
                        alert(result.get_message());
                    }

                    function rbCancel_OnClientClicked(sender, args) {
                        $find("<%=rwTransport.ClientID %>").close();
                        return false;
                    }


                    function rgTransport_OnRowSelecting(sender, args) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID%>");
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgTransportSetupDtl").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        document.getElementById("<%=hfTranSetHdrId.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("tran_set_hdr_id");
                        $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                        BindrgTransSetupDtl();
                    }

                    function rgTransport_OnRowDeselecting(sender, args) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID%>");
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgTransportSetupDtl").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function lnkPreviewSeats_OnClientClick(sender) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID%>");
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgTransportSetupDtl").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        var rgTransport = $find("<%= rgTransport.ClientID %>").get_masterTableView();
                        document.getElementById("<%= hfTransportName.ClientID%>").value = sender.getAttribute("transport_name");

                        if (rgTransport.get_selectedItems().length != 0)
                            document.getElementById("<%= hftranSetHdrIdToSelect.ClientID%>").value = sender.getAttribute("tran_set_hdr_id");
                        else
                            document.getElementById("<%= hftranSetHdrIdToSelect.ClientID%>").value = "";
                    }

                    function rwucFlight_OnClientClose(sender, args) {
                        document.getElementById("<%= hftranSetHdrIdToSelect.ClientID %>").value = "";
                    }

                    //Transport setup Details
                    function rgTransportSetupDtl_OnGridCreated(sender, args) {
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

                        var lnkTransSetupDtlsShowFilter = $telerik.findElement($find("<% =rgTransportSetupDtl.ClientID %>").get_element(), "lnkTransSetupDtlsShowFilter")

                        var otherCtrlHt = 200;
                        var usableHt = browserWinHeight - otherCtrlHt;
                        if ($find("<%= rgTransportSetupDtl.ClientID %>") != null) {
                            var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>").GridDataDiv;
                            var dhTransport = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_element().clientHeight;
                            var ImagesDecidedHt = usableHt * 0.4;

                            if (ImagesDecidedHt > dhTransport) {
                                rgTransportSetupDtl.style.height = dhTransport + 17 + "px";
                                $find("<%= rgTransportSetupDtl.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgTransportSetupDtl.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                if (lnkTransSetupDtlsShowFilter.innerHTML == "Hide Filter") {
                                    rgTransportSetupDtl.style.height = (ImagesDecidedHt - 34) + "px";
                                }
                                else {
                                    rgTransportSetupDtl.style.height = ImagesDecidedHt + "px";
                                    $find("<%= rgTransportSetupDtl.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                    $find("<%= rgTransportSetupDtl.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                        if (sender.get_id() == "rgTransportSetupDtl") {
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
                                        if ($find("<%= rgTransportSetupDtl.ClientID %>").GridDataDiv.clientWidth > 1000) {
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
                    }

                    function rgTransportSetupDtl_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var rgTransportSetupDtl = $find("<%=rgTransportSetupDtl.ClientID %>");
                        var masterTableView = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView();

                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            if (($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems().length != 0)) {
                                if (($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTransportSetupDtl.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView()) == true)) {
                                    alert("Please save or cancel the changes");
                                    return false;
                                }
                            }
                            $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                            BindrgTransSetupDtl();
                        }
                    }

                    function BindrgTransSetupDtl() {
                        if ($find("<%=rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%=rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                            ClearBatchEditingChanges($find("<%= rgTransportSetupDtl.ClientID%>"));
                            DeleteNegativeIndexItem($find("<%= rgTransportSetupDtl.ClientID%>"));
                        }
                        PageMethods.GetTransportDtls(document.getElementById("<%=hfTranSetHdrId.ClientID %>").value,
                            $find("<%=rgTransportSetupDtl.ClientID%>").get_masterTableView().get_currentPageIndex(),
                            $find("<%=rgTransportSetupDtl.ClientID%>").get_masterTableView().get_pageSize(),
                            $find("<%=rgTransportSetupDtl.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                            $find("<%=rgTransportSetupDtl.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                            GetTransportDtlsSuccess, GetTransportDtlsFailure);
                        return false;
                    }

                    function GetTransportDtlsSuccess(GetDetails) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView();
                        if (GetDetails.length > 0) {
                            if (GetDetails[0].ErrMsg == "SUCCESS") {
                                rgTransportSetupDtl.set_virtualItemCount(GetDetails[0].RowCount);
                                rgTransportSetupDtl.set_dataSource(GetDetails);
                                rgTransportSetupDtl.clearSelectedItems();
                                rgTransportSetupDtl.dataBind();
                                if (rgTransportSetupDtl.get_selectedItems().length == 0)
                                    rgTransportSetupDtl.selectItem(rgTransportSetupDtl.get_dataItems()[0].get_element());
                                if (InsertFlag == "Y") {
                                    $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().addNewRecord(rgTransportSetupDtl);
                                    InsertFlag = "N";
                                }
                            }
                            else {
                                alert(GetDetails[0].ErrMsg);
                            }
                        }
                        else {
                            BindrgTransSetupDtlEmpGrid();
                        }
                        ClearBatchEditingChanges($find("<%= rgTransportSetupDtl.ClientID%>"));
                        rgTransportSetupDtl_OnGridCreated($find("<%= rgTransportSetupDtl.ClientID%>"), '');
                        $get($find("<%= rgTransportSetupDtl.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                        $find("<%=ralpGeneralLists.ClientID %>").hide("<%=tblTransportSetup.ClientID %>");
                    }

                    function GetTransportDtlsFailure(result) {
                        alert(result.get_message());
                        $find("<%=ralpGeneralLists.ClientID %>").hide("<%=tblTransportSetup.ClientID %>");
                    }

                    function BindrgTransSetupDtlEmpGrid() {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView();
                        DeleteNegativeIndexItem($find("<%= rgTransportSetupDtl.ClientID%>"));
                        rgTransportSetupDtl.clearSelectedItems();
                        rgTransportSetupDtl.set_virtualItemCount(0);
                        rgTransportSetupDtl.set_dataSource(new Array());
                        rgTransportSetupDtl.dataBind();
                        rgTransportSetupDtl_OnGridCreated($find("<%= rgTransportSetupDtl.ClientID %>"), '');
                        $get($find("<%= rgTransportSetupDtl.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                        return false;
                    }

                    function rgTransportSetupDtl_OnRowDataBound(sender, args) {
                        var lblRowSeq = args.get_item().findElement("lblRowSeq");
                        if (lblRowSeq != null) {
                            if (args.get_dataItem()["row_seq"] != null)
                                lblRowSeq.innerHTML = args.get_dataItem()["row_seq"];
                            else
                                lblRowSeq.innerHTML = "";
                        }

                        var cbAllowFlag = args.get_item().findElement("cbAllowFlag");
                        if (cbAllowFlag != null) {
                            if (args.get_dataItem()["allow_flag"] == "Y") {
                                cbAllowFlag.checked = true;
                            }
                            else {
                                cbAllowFlag.checked = false;
                            }
                        }

                        var lblImageType = args.get_item().findElement("lblImageType");
                        if (lblImageType != null) {
                            if (args.get_dataItem()["image_type"] != null)
                                lblImageType.innerHTML = args.get_dataItem()["image_type"];
                            else
                                lblImageType.innerHTML = "";
                        }

                        var lblSeatRow = args.get_item().findElement("lblSeatRow");
                        if (lblSeatRow != null) {
                            if (args.get_dataItem()["seat_row"] != null)
                                lblSeatRow.innerHTML = args.get_dataItem()["seat_row"];
                            else
                                lblSeatRow.innerHTML = "";
                        }

                        var lblSeatCol = args.get_item().findElement("lblSeatCol");
                        if (lblSeatCol != null) {
                            if (args.get_dataItem()["seat_col"] != null)
                                lblSeatCol.innerHTML = args.get_dataItem()["seat_col"];
                            else
                                lblSeatCol.innerHTML = "";
                        }

                        var lblImgWidth = args.get_item().findElement("lblImgWidth");
                        if (lblImgWidth != null) {
                            if (args.get_dataItem()["image_width"] != null)
                                lblImgWidth.innerHTML = args.get_dataItem()["image_width"];
                            else
                                lblImgWidth.innerHTML = "";
                        }

                        var lblImgHeight = args.get_item().findElement("lblImgHeight");
                        if (lblImgHeight != null) {
                            if (args.get_dataItem()["image_height"] != null)
                                lblImgHeight.innerHTML = args.get_dataItem()["image_height"];
                            else
                                lblImgHeight.innerHTML = "";
                        }

                        var lblPaddingLeft = args.get_item().findElement("lblPaddingLeft");
                        if (lblPaddingLeft != null) {
                            if (args.get_dataItem()["padding_left"] != null)
                                lblPaddingLeft.innerHTML = args.get_dataItem()["padding_left"];
                            else
                                lblPaddingLeft.innerHTML = "";
                        }

                        var lblPaddingRight = args.get_item().findElement("lblPaddingRight");
                        if (lblPaddingRight != null) {
                            if (args.get_dataItem()["padding_right"] != null)
                                lblPaddingRight.innerHTML = args.get_dataItem()["padding_right"];
                            else
                                lblPaddingRight.innerHTML = "";
                        }

                        var lblPaddingTop = args.get_item().findElement("lblPaddingTop");
                        if (lblPaddingTop != null) {
                            if (args.get_dataItem()["padding_top"] != null)
                                lblPaddingTop.innerHTML = args.get_dataItem()["padding_top"];
                            else
                                lblPaddingTop.innerHTML = "";
                        }

                        var lblPaddingBottom = args.get_item().findElement("lblPaddingBottom");
                        if (lblPaddingBottom != null) {
                            if (args.get_dataItem()["padding_bottom"] != null)
                                lblPaddingBottom.innerHTML = args.get_dataItem()["padding_bottom"];
                            else
                                lblPaddlblPaddingBottomingTop.innerHTML = "";
                        }

                        var lblSection = args.get_item().findElement("lblSection");
                        if (lblSection != null) {
                            if (args.get_dataItem()["section"] != null)
                                lblSection.innerHTML = args.get_dataItem()["section"];
                            else
                                lblSection.innerHTML = "";
                        }

                        var lblExtLeftImage = args.get_item().findElement("lblExtLeftImage");
                        if (lblExtLeftImage != null) {
                            if (args.get_dataItem()["external_left_image"] != null)
                                lblExtLeftImage.innerHTML = args.get_dataItem()["external_left_image"];
                            else
                                lblExtLeftImage.innerHTML = "";
                        }

                        var lblExtRightImage = args.get_item().findElement("lblExtRightImage");
                        if (lblExtRightImage != null) {
                            if (args.get_dataItem()["external_right_image"] != null)
                                lblExtRightImage.innerHTML = args.get_dataItem()["external_right_image"];
                            else
                                lblExtRightImage.innerHTML = "";
                        }

                        var lblExtImageWidth = args.get_item().findElement("lblExtImageWidth");
                        if (lblExtImageWidth != null) {
                            if (args.get_dataItem()["external_image_width"] != null)
                                lblExtImageWidth.innerHTML = args.get_dataItem()["external_image_width"];
                            else
                                lblExtImageWidth.innerHTML = "";
                        }

                        var lblExtImageHeight = args.get_item().findElement("lblExtImageHeight");
                        if (lblExtImageHeight != null) {
                            if (args.get_dataItem()["external_image_height"] != null)
                                lblExtImageHeight.innerHTML = args.get_dataItem()["external_image_height"];
                            else
                                lblExtImageHeight.innerHTML = "";
                        }

                        var lblSortSeq = args.get_item().findElement("lblSortSeq");
                        if (lblSortSeq != null) {
                            if (args.get_dataItem()["sort_seq"] != null)
                                lblSortSeq.innerHTML = args.get_dataItem()["sort_seq"];
                            else
                                lblSortSeq.innerHTML = "";
                        }

                        var cbShowInReportFlag = args.get_item().findElement("cbShowInReportFlag");
                        if (cbShowInReportFlag != null) {
                            if (args.get_dataItem()["show_in_report_flag"] == "Y") {
                                cbShowInReportFlag.checked = true;
                            }
                            else {
                                cbShowInReportFlag.checked = false;
                            }
                        }

                        var cbShowInScreenFlag = args.get_item().findElement("cbShowInScreenFlag");
                        if (cbShowInScreenFlag != null) {
                            if (args.get_dataItem()["show_in_screen_flag"] == "Y") {
                                cbShowInScreenFlag.checked = true;
                            }
                            else {
                                cbShowInScreenFlag.checked = false;
                            }
                        }

                        if (args.get_item().findElement("DeleteCommandColumn") != null) {
                            document.getElementById(args.get_item().findElement("DeleteCommandColumn").id).setAttribute("tran_set_dtl_id", args.get_dataItem()["tran_set_dtl_id"]);
                            document.getElementById(args.get_item().findElement("DeleteCommandColumn").id).setAttribute("onclick", "javascript:return DeleteTransportDtls(this);");
                        }
                    }

                    function DeleteTransportDtls(sender) {
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        var tran_set_dtl_id = sender.getAttribute("tran_set_dtl_id");
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID%>");
                        if (confirm("Are you sure you want to Delete this Transport Detail ? ")) {
                            if (rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == false) {
                                TransSetupXML = "";
                                TransSetup_XMLForm(tran_set_dtl_id, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "DELETE");

                                PageMethods.ManageTransportDtls("<trans>" + TransSetupXML + "</trans>", ManageTransportDtlsSuccess, ManageTransportDtlsFailure);
                            }
                        }
                        return false;
                    }

                    function AddTransportSetup_OnClientClick(sender, args) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        var lnkTransSetupDtlsShowFilter = $telerik.findElement($find("<%= rgTransportSetupDtl.ClientID %>").get_element(), "lnkTransSetupDtlsShowFilter");
                        if (lnkTransSetupDtlsShowFilter.innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        else if ($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems().length > 0 || $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            rgTransportSetupDtl.clearSelectedItems();
                            $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().addNewRecord($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView());
                            rgTransportSetupDtl_OnGridCreated($find("<%= rgTransportSetupDtl.ClientID%>"), '');
                        }
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgTransportSetupDtl").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                                BindrgTransSetupDtl();
                            }
                        }
                        return false;
                    }

                    function lnkTransSetupDtlsShowFilter_OnClientClick(sender) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("rgTransportSetupDtl").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgTransportSetupDtl.ClientID%>").get_element(), "lnkTransSetupDtlsClearFilter").style.display = "";
                            rgTransportSetupDtl_OnGridCreated($find("<%= rgTransportSetupDtl.ClientID%>"), '');
                        }
                        else {
                            $find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgTransportSetupDtl.ClientID%>").get_element(), "lnkTransSetupDtlsClearFilter").style.display = "none";
                            clearFilter();
                        }
                        return false;
                    }

                    function lnkTransSetupDtlsClearFilter_OnClientClick(sender) {
                        if ($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTransportSetupDtl.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView()) == true)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        clearFilter();
                        return false;
                    }

                    function clearFilter() {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        var filterRow = $telerik.$(rgTransportSetupDtl.get_element()).find(".rgFilterRow");

                        rgTransportSetupDtl.get_masterTableView().get_filterExpressions().clear();

                        var row_seq = $telerik.findElement(filterRow[0], "row_seq");
                        var rcbAllowFlag = $telerik.findControl(filterRow[0], "rcbAllowFlag");
                        var image_type = $telerik.findElement(filterRow[0], "image_type");
                        var seat_row = $telerik.findElement(filterRow[0], "seat_row");
                        var seat_col = $telerik.findElement(filterRow[0], "seat_col");
                        var image_width = $telerik.findElement(filterRow[0], "image_width");
                        var image_height = $telerik.findElement(filterRow[0], "image_height");
                        var padding_left = $telerik.findElement(filterRow[0], "padding_left");
                        var padding_right = $telerik.findElement(filterRow[0], "padding_right");
                        var padding_top = $telerik.findElement(filterRow[0], "padding_top");
                        var padding_bottom = $telerik.findElement(filterRow[0], "padding_bottom");
                        var section = $telerik.findElement(filterRow[0], "section");
                        var rcbExtLeftImgFilter = $telerik.findControl(filterRow[0], "rcbExtLeftImgFilter");
                        var rcbExtRightImgFilter = $telerik.findControl(filterRow[0], "rcbExtRightImgFilter");
                        var external_image_width = $telerik.findElement(filterRow[0], "external_image_width");
                        var external_image_height = $telerik.findElement(filterRow[0], "external_image_height");
                        var sort_seq = $telerik.findElement(filterRow[0], "sort_seq");
                        var rcbShowInReportFlag = $telerik.findControl(filterRow[0], "rcbShowInReportFlag");
                        var rcbShowInScreenFlag = $telerik.findControl(filterRow[0], "rcbShowInScreenFlag");

                        if (row_seq.value != "" || rcbAllowFlag.get_value() != "All" || image_type.value != "" || seat_row.value != "" || seat_col.value != "" ||
                            image_width.value != "" || image_height.value != "" || padding_left.value != "" || padding_right.value != "" || padding_top.value != "" || padding_bottom.value != "" ||
                            section.value != "" || rcbExtLeftImgFilter.get_value() != "All" || rcbExtRightImgFilter.get_value() != "All" || external_image_width.value != "" || external_image_height.value != "" ||
                            sort_seq.value != "" || rcbShowInReportFlag.get_value() != "All" || rcbShowInScreenFlag.get_value() != "All") {
                            $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                            BindrgTransSetupDtl();
                        }

                        row_seq.value = "";
                        rcbAllowFlag.set_text("All");
                        image_type.value = "";
                        seat_row.value = "";
                        seat_col.value = "";
                        image_width.value = "";
                        image_height.value = "";
                        padding_left.value = "";
                        padding_right.value = "";
                        padding_top.value = "";
                        padding_bottom.value = "";
                        section.value = "";
                        rcbExtLeftImgFilter.set_text("All");
                        rcbExtRightImgFilter.set_text("All");
                        external_image_width.value = "";
                        external_image_height.value = "";
                        sort_seq.value = "";
                        rcbShowInReportFlag.set_text("All");
                        rcbShowInScreenFlag.set_text("All");

                        return false;

                    }

                    function rcbExtLeftImg_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                        }
                    }

                    function rcbExtRightImg_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            sender.clearSelection();
                            sender.clearItems();
                        }
                    }

                    function rbTransSetupDtls_OnClientClicking(sender, args) {
                        if ($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems().length != 0) {
                            if (($find("<%= rgTransportSetupDtl.ClientID%>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgTransportSetupDtl.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView())) == true) {
                                alert("Please save or cancel changes.");
                                return false;
                            }
                        }
                        if ($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_filterExpressions().toString() == "") {
                            alert("Please enter some filter criteria");
                            return false;
                        }
                        $find("<% =ralpGeneralLists.ClientID %>").show("<% =tblTransportSetup.ClientID %>");
                        BindrgTransSetupDtl();
                        return false;
                    }

                    function rgTransportSetupDtl_OnKeyDown(sender, event) {
                        // F8 shortcut
                        if (event.keyCode == 119) {
                            document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgTransportSetupDtl.ClientID %>").get_element(), "rbTransSetupDtls").click(); }, 50);
                        }
                    }

                    function ClearBatchEditingChanges(sender) {
                        $find("<%=rlbTransSetup.ClientID %>").get_items().clear();
                        sender.get_batchEditingManager()._changes = {};
                        $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                        sender.repaint();
                        return false;
                    }

                    function DeleteNegativeIndexItem(sender) {
                        var masterTableView = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView();
                        var itemCount = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems().length;
                        if (itemCount > 0) {
                            for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                                if ($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    $find("<%= rgTransportSetupDtl.ClientID %>").get_batchEditingManager().deleteRecord($find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView(), $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView().get_dataItems()[0].get_element());
                                }
                                else
                                    break;
                            }
                        }
                    }

                    function rgTransportSetupDtl_OnBatchEditOpened(sender, args) {
                        if (args.get_row().id.split("__")[1] < 0) {
                            if (args.get_columnUniqueName() == "show_in_report_flag") {
                                $telerik.findElement(args.get_cell(), "cbShowInReportFlag").checked = true;
                            }
                        }

                        if (args.get_row().id.split("__")[1] < 0) {
                            if (args.get_columnUniqueName() == "show_in_screen_flag") {
                                $telerik.findElement(args.get_cell(), "cbShowInScreenFlag").checked = true;
                            }
                        }

                        if (args.get_columnUniqueName() == "allow_flag") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }

                        if (args.get_columnUniqueName() == "show_in_report_flag") {
                            if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                                var element = document.createElement("input");
                                element.setAttribute("type", "checkbox");
                                element.setAttribute("disabled", "true");
                                element.style.textAlign = "center";
                                args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                                args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                            }
                        }

                        if (args.get_columnUniqueName() == "show_in_screen_flag") {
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

                    function rgTransportSetupDtl_OnBatchEditCellValueChanged(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1) {
                            if (args.get_columnUniqueName() == "row_seq" || args.get_columnUniqueName() == "allow_flag" || args.get_columnUniqueName() == "image_type" ||
                                args.get_columnUniqueName() == "seat_row" || args.get_columnUniqueName() == "seat_col" || args.get_columnUniqueName() == "image_width" ||
                                args.get_columnUniqueName() == "image_height" || args.get_columnUniqueName() == "padding_left" || args.get_columnUniqueName() == "padding_right" ||
                                args.get_columnUniqueName() == "padding_top" || args.get_columnUniqueName() == "padding_bottom" || args.get_columnUniqueName() == "section" ||
                                args.get_columnUniqueName() == "external_left_image" || args.get_columnUniqueName() == "external_right_image" || args.get_columnUniqueName() == "external_image_width" ||
                                args.get_columnUniqueName() == "external_image_height" || args.get_columnUniqueName() == "sort_seq" || args.get_columnUniqueName() == "show_in_report_flag" ||
                                args.get_columnUniqueName() == "show_in_screen_flag") {

                                var dataItem = args.get_row().control;
                                var tran_set_dtl_id = dataItem.getDataKeyValue("tran_set_dtl_id");
                                var oldrow_seq = dataItem.getDataKeyValue("row_seq");
                                var oldallow_flag = dataItem.getDataKeyValue("allow_flag")
                                var oldimage_type = dataItem.getDataKeyValue("image_type");
                                var oldseat_row = dataItem.getDataKeyValue("seat_row");
                                var oldseat_col = dataItem.getDataKeyValue("seat_col");
                                var oldimage_width = dataItem.getDataKeyValue("image_width");
                                var oldimage_height = dataItem.getDataKeyValue("image_height");
                                var oldpadding_left = dataItem.getDataKeyValue("padding_left")
                                var oldpadding_right = dataItem.getDataKeyValue("padding_right");
                                var oldpadding_top = dataItem.getDataKeyValue("padding_top");
                                var oldpadding_bottom = dataItem.getDataKeyValue("padding_bottom");
                                var oldsection = dataItem.getDataKeyValue("section");
                                var oldexternal_left_image = dataItem.getDataKeyValue("external_left_image");
                                var oldexternal_right_image = dataItem.getDataKeyValue("external_right_image")
                                var oldexternal_image_width = dataItem.getDataKeyValue("external_image_width");
                                var oldexternal_image_height = dataItem.getDataKeyValue("external_image_height");
                                var oldsort_seq = dataItem.getDataKeyValue("sort_seq");
                                var oldshow_in_report_flag = dataItem.getDataKeyValue("show_in_report_flag")
                                var oldshow_in_screen_flag = dataItem.getDataKeyValue("show_in_screen_flag");

                                var newrow_seq, newallow_flag, newimage_type, newseat_row, newseat_col, newimage_width, newimage_height, newpadding_left, newpadding_right, newpadding_top,
                                    newpadding_bottom, newsection, newexternal_left_image, newexternal_right_image, newexternal_image_width, newexternal_image_height, newsort_seq,
                                    newshow_in_report_flag, newshow_in_screen_flag;

                                if (args.get_columnUniqueName() == "row_seq") {
                                    newrow_seq = args.get_editorValue();
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }

                                if (args.get_columnUniqueName() == "allow_flag") {
                                    newallow_flag = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "image_type") {
                                    newimage_type = args.get_editorValue().toUpperCase();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "seat_row") {
                                    newseat_row = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "seat_col") {
                                    newseat_col = args.get_editorValue().toUpperCase();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "image_width") {
                                    newimage_width = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "image_height") {
                                    newimage_height = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "padding_left") {
                                    newpadding_left = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "padding_right") {
                                    newpadding_right = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "padding_top") {
                                    newpadding_top = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "padding_bottom") {
                                    newpadding_bottom = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "section") {
                                    newsection = args.get_editorValue().toUpperCase();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "external_left_image") {
                                    newexternal_left_image = args.get_editorValue().toUpperCase();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "external_right_image") {
                                    newexternal_right_image = args.get_editorValue().toUpperCase();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "external_image_width") {
                                    newexternal_image_width = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "external_image_height") {
                                    newexternal_image_height = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "sort_seq") {
                                    newsort_seq = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "show_in_report_flag") {
                                    newshow_in_report_flag = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_screen_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_screen_flag"));
                                }
                                if (args.get_columnUniqueName() == "show_in_screen_flag") {
                                    newshow_in_screen_flag = args.get_editorValue();
                                    newrow_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "row_seq"));
                                    newallow_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "allow_flag"));
                                    newimage_type = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_type"));
                                    newseat_row = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_row"));
                                    newseat_col = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "seat_col"));
                                    newimage_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_width"));
                                    newimage_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "image_height"));
                                    newpadding_left = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_left"));
                                    newpadding_right = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_right"));
                                    newpadding_top = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_top"));
                                    newpadding_bottom = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "padding_bottom"));
                                    newsection = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "section"));
                                    newexternal_left_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_left_image"));
                                    newexternal_right_image = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_right_image"));
                                    newexternal_image_width = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_width"));
                                    newexternal_image_height = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "external_image_height"));
                                    newsort_seq = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "sort_seq"));
                                    newshow_in_report_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "show_in_report_flag"));
                                }

                                if (newallow_flag == true) {
                                    newallow_flag = "Y";
                                }
                                else {
                                    newallow_flag = "N";
                                }

                                if (newshow_in_screen_flag == true) {
                                    newshow_in_screen_flag = "Y";
                                }
                                else {
                                    newshow_in_screen_flag = "N";
                                }

                                if (newshow_in_report_flag == true) {
                                    newshow_in_report_flag = "Y";
                                }
                                else {
                                    newshow_in_report_flag = "N";
                                }

                                var rlbTransSetup = $find("<%= rlbTransSetup.ClientID%>");
                                var matchItem = rlbTransSetup.findItemByValue(tran_set_dtl_id);
                                if (matchItem == null) {
                                    var item = new Telerik.Web.UI.RadListBoxItem();
                                    item.set_text(newshow_in_screen_flag + "|" + newshow_in_report_flag + "|" + newsort_seq + "|" + newexternal_image_height + "|" + newexternal_image_width
                                        + "|" + newexternal_right_image + "|" + newexternal_left_image + "|" + newsection
                                        + "|" + newpadding_bottom + "|" + newpadding_top + "|" + newpadding_right + "|" + newpadding_left + "|" + newimage_height + "|" + newimage_width
                                        + "|" + newseat_col + "|" + newseat_row + "|" + newimage_type + "|" + newallow_flag + "|" + newrow_seq);
                                    item.set_value(tran_set_dtl_id);
                                    rlbTransSetup.trackChanges();
                                    rlbTransSetup.get_items().add(item);
                                    rlbTransSetup.commitChanges();
                                }
                                else {
                                    if (newrow_seq != oldrow_seq || newallow_flag != oldallow_flag || newimage_type != oldimage_type || newseat_row != oldseat_row ||
                                        newseat_col != oldseat_col || newimage_width != oldimage_width || newimage_height != oldimage_height || newpadding_left != oldpadding_left || newpadding_right != oldpadding_right ||
                                        newpadding_top != oldpadding_top || newpadding_bottom != oldpadding_bottom || newsection != oldsection || newexternal_left_image != oldexternal_left_image || newexternal_right_image != oldexternal_right_image ||
                                        newexternal_image_width != oldexternal_image_width || newexternal_image_height != oldexternal_image_height || newsort_seq != oldsort_seq
                                        || newshow_in_report_flag != oldshow_in_report_flag || newshow_in_screen_flag != oldshow_in_screen_flag) {

                                        matchItem.set_text(newshow_in_screen_flag + "|" + newshow_in_report_flag + "|" + newsort_seq + "|" + newexternal_image_height + "|" + newexternal_image_width
                                            + "|" + newexternal_right_image + "|" + newexternal_left_image + "|" + newsection
                                            + "|" + newpadding_bottom + "|" + newpadding_top + "|" + newpadding_right + "|" + newpadding_left + "|" + newimage_height + "|" + newimage_width
                                            + "|" + newseat_col + "|" + newseat_row + "|" + newimage_type + "|" + newallow_flag + "|" + newrow_seq);
                                    }

                                    else {
                                        rlbTransSetup.trackChanges();
                                        rlbTransSetup.get_items().remove(matchItem);
                                        rlbTransSetup.commitChanges();
                                    }
                                }
                            }
                        }
                    }

                    function rgTransportSetupDtl_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "show_in_screen_flag") {
                            rgTransportSetupDtl_OnGridCreated($find("<%= rgTransportSetupDtl.ClientID%>"), '');
                        }
                    }

                    function ibSaveChanges_OnClientClick(sender) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        if ($find("<%= rgTransportSetupDtl.ClientID %>").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            DeleteNegativeIndexItem(rgTransportSetupDtl);
                            BindrgTransSetupDtl();
                            return false;
                        }

                        var masterTableView = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView();
                        var result;
                        var GridHasChanges = rgTransportSetupDtl.get_batchEditingManager().hasChanges(masterTableView);
                        if (GridHasChanges == true) {
                            result = FormTransSetupXML();
                            PageMethods.ManageTransportDtls("<trans>" + TransSetupXML + "</trans>", ManageTransportDtlsSuccess, ManageTransportDtlsFailure);
                        }
                        else {
                            alert("No changes to save");
                        }
                        return false;
                    }

                    function ManageTransportDtlsSuccess(result) {
                        if (result.split("|")[0] != "SUCCESS") {
                            alert(result.split("|")[0]);
                        }
                        else {
                            $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                            ClearBatchEditingChanges($find("<%= rgTransportSetupDtl.ClientID%>"));
                            DeleteNegativeIndexItem($find("<%= rgTransportSetupDtl.ClientID%>"));
                            BindrgTransSetupDtl();
                        }
                    }

                    function ManageTransportDtlsFailure(result) {
                        alert(result.get_message());
                    }

                    function FormTransSetupXML() {
                        TransSetupXML = "";

                        //Updating
                        var rlbTransSetup = $find("<%= rlbTransSetup.ClientID %>");
                        var listBoxItemCount = rlbTransSetup.get_items().get_count();
                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                            var item = rlbTransSetup.getItem(listItemIndex);
                            mode = "UPDATE";
                            var tran_set_hdr_id = document.getElementById("<%= hfTranSetHdrId.ClientID%>").value;

                            TransSetup_XMLForm(item.get_value(), tran_set_hdr_id, item.get_text().split("|")[18], item.get_text().split("|")[17], item.get_text().split("|")[16], item.get_text().split("|")[15],
                                item.get_text().split("|")[14], item.get_text().split("|")[13], item.get_text().split("|")[12], item.get_text().split("|")[11], item.get_text().split("|")[10],
                                item.get_text().split("|")[9], item.get_text().split("|")[8], item.get_text().split("|")[7], item.get_text().split("|")[6], item.get_text().split("|")[5],
                                item.get_text().split("|")[4], item.get_text().split("|")[3], item.get_text().split("|")[1], item.get_text().split("|")[0], mode, item.get_text().split("|")[2]);
                        }

                        // Inserting
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                        var masterTableView = $find("<%= rgTransportSetupDtl.ClientID %>").get_masterTableView();
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                mode = "INSERT";
                                var tran_set_dtl_id = "";
                                var tran_set_hdr_id = $find("<%=rgTransport.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("tran_set_hdr_id");
                                var row_seq = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("row_seq"));
                                var allow_flag = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("allow_flag"));
                                if (allow_flag == true) {
                                    allow_flag = "Y";
                                }
                                else {
                                    allow_flag = "N";
                                }
                                var image_type = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("image_type"));
                                var seat_row = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("seat_row"));
                                var seat_col = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("seat_col")).toUpperCase();
                                var image_width = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("image_width"));
                                var image_height = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("image_height"));
                                var padding_left = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("padding_left"));
                                var padding_right = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("padding_right"));
                                var padding_top = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("padding_top"));
                                var padding_bottom = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("padding_bottom"));
                                var section = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("section")).toUpperCase();
                                var external_left_image = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("external_left_image"));
                                var external_right_image = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("external_right_image"));
                                var external_image_width = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("external_image_width"));
                                var external_image_height = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("external_image_height"));
                                var sort_seq = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("sort_seq"));
                                var show_in_report_flag = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("show_in_report_flag"));
                                if (show_in_report_flag == true) {
                                    show_in_report_flag = "Y";
                                }
                                else {
                                    show_in_report_flag = "N";
                                }
                                var show_in_screen_flag = rgTransportSetupDtl.get_batchEditingManager().getCellValue(dataItem.get_cell("show_in_screen_flag"));
                                if (show_in_screen_flag == true) {
                                    show_in_screen_flag = "Y";
                                }
                                else {
                                    show_in_screen_flag = "N";
                                }

                                TransSetup_XMLForm(tran_set_dtl_id, tran_set_hdr_id, row_seq, allow_flag, image_type, seat_row, seat_col, image_width,
                                    image_height, padding_left, padding_right, padding_top, padding_bottom, section, external_left_image, external_right_image,
                                    external_image_width, external_image_height, show_in_report_flag, show_in_screen_flag, mode, sort_seq);
                            }

                            else {
                                break;
                            }
                        }
                    }

                    function TransSetup_XMLForm(tran_set_dtl_id, tran_set_hdr_id, row_seq, allow_flag, image_type, seat_row, seat_col, image_width,
                        image_height, padding_left, padding_right, padding_top, padding_bottom, section, external_left_image, external_right_image, external_image_width,
                        external_image_height, show_in_report_flag, show_in_screen_flag, mode, sort_seq) {
                        TransSetupXML = TransSetupXML + "<dtls><tran_set_dtl_id>" + tran_set_dtl_id + "</tran_set_dtl_id>"
                        TransSetupXML = TransSetupXML + "<tran_set_hdr_id>" + tran_set_hdr_id + "</tran_set_hdr_id>"
                        TransSetupXML = TransSetupXML + "<row_seq>" + row_seq + "</row_seq>"
                        TransSetupXML = TransSetupXML + "<allow_flag>" + allow_flag + "</allow_flag>"
                        TransSetupXML = TransSetupXML + "<image_type>" + image_type.toUpperCase() + "</image_type>"
                        TransSetupXML = TransSetupXML + "<seat_row>" + seat_row + "</seat_row>"
                        TransSetupXML = TransSetupXML + "<seat_col>" + seat_col.toUpperCase() + "</seat_col>"
                        TransSetupXML = TransSetupXML + "<image_width>" + image_width + "</image_width>"
                        TransSetupXML = TransSetupXML + "<image_height>" + image_height + "</image_height>"
                        TransSetupXML = TransSetupXML + "<padding_left>" + padding_left + "</padding_left>"
                        TransSetupXML = TransSetupXML + "<padding_right>" + padding_right + "</padding_right>"
                        TransSetupXML = TransSetupXML + "<padding_top>" + padding_top + "</padding_top>"
                        TransSetupXML = TransSetupXML + "<padding_bottom>" + padding_bottom + "</padding_bottom>"
                        TransSetupXML = TransSetupXML + "<section>" + section.toUpperCase() + "</section>"
                        TransSetupXML = TransSetupXML + "<external_left_image>" + external_left_image + "</external_left_image>"
                        TransSetupXML = TransSetupXML + "<external_right_image>" + external_right_image + "</external_right_image>"
                        TransSetupXML = TransSetupXML + "<external_image_width>" + external_image_width + "</external_image_width>"
                        TransSetupXML = TransSetupXML + "<external_image_height>" + external_image_height + "</external_image_height>"
                        TransSetupXML = TransSetupXML + "<show_in_report_flag>" + show_in_report_flag + "</show_in_report_flag>"
                        TransSetupXML = TransSetupXML + "<show_in_screen_flag>" + show_in_screen_flag + "</show_in_screen_flag>"
                        TransSetupXML = TransSetupXML + "<trans_mode>" + mode + "</trans_mode>"
                        TransSetupXML = TransSetupXML + "<sort_seq>" + sort_seq + "</sort_seq></dtls>";
                    }

                    function ibTransCancelChanges_OnClientClick(sender) {
                        var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID%>");
                        if (rgTransportSetupDtl.get_batchEditingManager().hasChanges(rgTransportSetupDtl.get_masterTableView()) == true) {
                            if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                                return false;
                            }
                        }
                        DeleteNegativeIndexItem(rgTransportSetupDtl);
                        $find("<%=ralpGeneralLists.ClientID %>").show("<%=tblTransportSetup.ClientID %>");
                        BindrgTransSetupDtl();
                        return false;
                    }

                    function cbShowInScreenFlag_onkeydown(sender, eve) {
                        if (!eve.shiftKey) {
                            if (eve.keyCode == '<%= Resources.ShortCutKeys.NextField %>') {
                                var rgTransportSetupDtl = $find("<%= rgTransportSetupDtl.ClientID %>");
                                rgTransportSetupDtl.get_batchEditingManager()._tryCloseEdits(rgTransportSetupDtl.get_masterTableView());
                                $get($find("<%= rgTransportSetupDtl.ClientID %>").get_id() + "_Frozen").scrollLeft = 0;
                                $find("<%= rgTransportSetupDtl.ClientID%>").get_batchEditingManager().addNewRecord(rgTransportSetupDtl.get_masterTableView());
                                rgTransportSetupDtl_OnGridCreated($find("<%= rgTransportSetupDtl.ClientID%>"), '');
                                return false;
                            }
                            return false;
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    // --------End--------- (Transport Setup )

                    // Added by ArunPrasad on 01-Feb-2019 - Begin
                    function rgInjProgress_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.90;

                        var scrollArea = $find("<%= rgInjProgress.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%= rgInjProgress.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (320 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "320px";
                            }
                        }
                        if ($find("rgInjProgress").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgInjProgress").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgInjProgress_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgInjProg")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }
                    }

                    // Added by ArunPrasad on 01-Feb-2019 - End

                    // Added by Gayathiri on 04-Feb-2019 - Begin
                    function rgTreatmentMedicalCodes_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 200;
                        var decideHeight = (browserWinHeight - otherCtrlHt) * 0.90;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 0 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }
                    function rgTreatmentMedicalCodes_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgTreatmentMedicalCodes")) {
                                args.set_cancel(true);
                            }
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
                    function rcbTreatmentBase_OnClientKeyPressing(sender, args) {

                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());


                            }
                        }
                    }
                    // Added by Gayathiri on 04-Feb-2019 - End

                </script>
            </telerik:RadScriptBlock>
            <table id="tblGeneralLists" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsGeneralList" runat="server" MultiPageID="rmpGeneralList"
                            OnTabClick="rtsGeneralList_TabClick" SelectedIndex="0" AutoPostBack="True" ResolvedRenderMode="Classic">
                            <Tabs>
                                <telerik:RadTab Text="Sports" PageViewID="rpvSports" Selected="True">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Trainer Types" runat="server" PageViewID="rpvtrainertypes">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Scholarship" runat="server" PageViewID="rpvScholarship">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Severities" runat="server" PageViewID="rpvSeverities">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Actions" runat="server" PageViewID="rpvActions">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Mechanisms" runat="server" PageViewID="rpvMechanisms">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Onset" runat="server" PageViewID="rpvOnset">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Levels" runat="server" PageViewID="rpvLevels">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Activities" runat="server" PageViewID="rpvActivities">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Seasons" runat="server" PageViewID="rpvSeasons">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Environments" runat="server" PageViewID="rpvEnvironments">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Surfaces" runat="server" PageViewID="rpvSurfaces">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Event Surfaces" runat="server" PageViewID="rpvEventSurfaces">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Parent guardian Relationships" runat="server" PageViewID="rpvrelations">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Concussion" runat="server" PageViewID="rpvConcussion">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Nutrition Visit Reasons" runat="server" PageViewID="rpvNutritionVisitReasons">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Team Event Contexts" runat="server" PageViewID="rpvTeamEventContext">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Team Event Types" runat="server" PageViewID="rpvTeamEventTypes">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Transport Setup" runat="server" PageViewID="rpvTransportSetup" Value="TransportSetup">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Injury Progress" runat="server" PageViewID="rpvInjProgress">
                                </telerik:RadTab>
                                <telerik:RadTab Text="Treatment Medical Codes" runat="server" PageViewID="rpvTreatmentMedicalCodes">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpGeneralList" runat="server" SelectedIndex="0" RenderSelectedPageOnly="true">
                            <telerik:RadPageView ID="rpvSports" runat="server">
                                <table id="tblSports" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSports" runat="server" GridLines="None" Width="75%" AllowAutomaticInserts="True"
                                                AllowAutomaticUpdates="True" AllowAutomaticDeletes="True" AllowFilteringByColumn="false"
                                                AllowSorting="True" DataSourceID="edsStudentSports">
                                                <ValidationSettings ValidationGroup="vgSports" />
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <ClientEvents OnGridCreated="rgSports_OnGridCreated" OnRowClick="rgSports_OnRowClick"
                                                        OnRowSelecting="rgSports_OnRowSelecting" OnCommand="SportPOS_OnCommand" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" DataKeyNames="SPORT_ID" DataSourceID="edsStudentSports">
                                                    <CommandItemSettings AddNewRecordText="Add Sport" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Sport" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddSports" runat="server" Text="Add Sport" CommandName="InitInsert"
                                                                        ToolTip="Add Sport" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Sports" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlAltText="Filter DESCRIPTION column" FilterControlWidth="70%" SortExpression="DESCRIPTION"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSports" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvSports" runat="server" ControlToValidate="rtbSports"
                                                                    Display="Dynamic" ErrorMessage="Please enter Sports" ForeColor="Red" ValidationGroup="vgSports"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSports" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="35%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="35%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DATALYS_REPORTING_FLAG" FilterControlAltText="Filter DATALYS_REPORTING_FLAG column"
                                                            FilterControlWidth="70%" HeaderText="Datalys?" SortExpression="DATALYS_REPORTING_FLAG"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DATALYS_REPORTING_FLAG" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDatalysFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DATALYS_REPORTING_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDatalysFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDatalysFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DATALYS_REPORTING_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DATALYS_REPORTING_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbDatalysRept" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked='<%# IIf(Eval("DATALYS_REPORTING_FLAG") = "Y", "True", "False") %>' />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbDatalysRept" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked="false" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbDatalysRept" runat="server" Enabled="False" Checked='<%# IIf(Eval("DATALYS_REPORTING_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DATALYS_SPORT_CODE" FilterControlAltText="Filter DATALYS_SPORT_CODE column"
                                                            HeaderText="Datalys Sport Code" SortExpression="DATALYS_SPORT_CODE" UniqueName="DATALYS_SPORT_CODE"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSportCode" runat="server" Text='<%# Bind("DATALYS_SPORT_CODE") %>'
                                                                    MaxLength="10" Width="80%" TabIndex="3" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblSportCodeStar" runat="server" ForeColor="Red"></asp:Label>
                                                                <asp:CustomValidator ID="cvSportCode" runat="server" ControlToValidate="rtbSportCode"
                                                                    Display="Dynamic" ClientValidationFunction="cvSportCode_rtbSportCode" ErrorMessage="<br> Please enter Datalys Code"
                                                                    ValidationGroup="vgSports" ValidateEmptyText="true" ForeColor="Red"></asp:CustomValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCode" runat="server" Text='<%# Eval("DATALYS_SPORT_CODE") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Sport - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPositions" runat="server" DataSourceID="edsSportsPosition"
                                                Width="75%" GridLines="None" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AllowAutomaticDeletes="True" AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgPositions" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgPositions_OnGridCreated" OnCommand="Position_OnCommand"
                                                        OnRowClick="rgSports_OnRowClick" OnRowSelecting="rgSports_OnRowSelecting" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    Width="100%" DataKeyNames="SPORT_POS_ID" DataSourceID="edsSportsPosition">
                                                    <CommandItemSettings AddNewRecordText="Add Position" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Position" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddPositions" runat="server" Text="Add Position" CommandName="InitInsert"
                                                                        ToolTip="Add Position" OnClientClick="return AddNewButton_OnClientClick(this);"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkPosClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkPosShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn> 
                                                        <telerik:GridTemplateColumn HeaderText="Code" DataField="SPORT_POS_CODE" UniqueName="SPORT_POS_CODE"
                                                            FilterControlWidth="85%" SortExpression="SPORT_POS_CODE" FilterControlAltText="Filter SPORT_POS_CODE column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbPositionsCode" runat="server" Text='<%# Bind("SPORT_POS_CODE") %>'
                                                                    Width="90%" MaxLength="10" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey">                                                                    
                                                                </telerik:RadTextBox> 
                                                                <asp:Label ID="lblImportanPositionCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvPositionCode" runat="server" ControlToValidate="rtbPositionsCode"
                                                                    Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgPositions"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                           <ItemTemplate>
                                                                <asp:Label ID="lblPositionCode" runat="server" Text='<%# Bind("SPORT_POS_CODE") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="25%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="25%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Description" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbPositions" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="2" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportanPosition" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfbPositions" runat="server" ControlToValidate="rtbPositions"
                                                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgPositions"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPosition" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="85%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="85%" />
                                                        </telerik:GridTemplateColumn> 
                                                         <telerik:GridTemplateColumn HeaderText="Position Category" DataField="POSITION_CATEGORIES.DESCRIPTION" UniqueName="POSITION_CATEGORIES.DESCRIPTION"
                                                            FilterControlWidth="80%" SortExpression="POSITION_CATEGORIES.DESCRIPTION" FilterControlAltText="Filter POSITION_CATEGORIES.DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                          <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPositionCategory" runat="server" EmptyMessage="Select"
                                                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" DataTextField="DESCRIPTION"
                                                                    DataValueField="POS_CAT_ID" Filter="StartsWith" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                                                    DataSourceID="sdsPositionCategory" MarkFirstMatch="true"
                                                                     Width="90%" AutoPostBack="false"
                                                                    Height="200px" TabIndex="3"> 
                                                                </telerik:RadComboBox>                                                            
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPositionCategory" runat="server" Text='<%# Eval("POSITION_CATEGORIES.DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="40%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="40%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="DeleteCommandColumn" CommandName="Delete" 
                                                            ConfirmTextFormatString="Are you sure you want to delete this Position - {0}?" ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>                                            
                                        </td>
                                        <td align="left">
                                            <asp:EntityDataSource ID="edsStudentSports" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="STUDENT_SPORTS">
                                                <InsertParameters>
                                                    <asp:Parameter Name="DATALYS_REPORTING_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="DATALYS_REPORTING_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsSportsPosition" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="SPORTS_POSITIONS" Include="POSITION_CATEGORIES">
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="rgSports" DbType="Int32" Name="SPORT_ID" PropertyName="SelectedValue" />
                                                    <asp:Parameter Name="POS_CAT_ID" DbType="Int32" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="POS_CAT_ID" DbType="Int32" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                            <asp:SqlDataSource ID="sdsPositionCategory" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                                    pos_cat_id
                                                                    , description
                                                               FROM
                                                                    position_categories
                                                               WHERE 
                                                                    sport_id =:P_SPORT_ID
                                                               ORDER BY
                                                                    description">
                                                <SelectParameters>
                                                   <asp:ControlParameter ControlID="rgSports" PropertyName="SelectedValue" Name="P_SPORT_ID" DefaultValue="0" />
                                                </SelectParameters>
                                                </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvtrainertypes" runat="server">
                                <table id="tbltrainertypes" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTrainerTypes" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgtrainerTypes" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgTrainerTypes_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="ATH_TRAIN_TYP_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Trainer Type"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkTrainerTypes" runat="server" Text="Add Trainer Type" ToolTip="Add Trainer Type"
                                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTranClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTranShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Trainer Type" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbtrainerType" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" TabIndex="1" MaxLength="60" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvTrainerType" runat="server" ControlToValidate="rtbTrainerType"
                                                                    Display="Dynamic" ErrorMessage="Please enter Trainer Type" ForeColor="Red" ValidationGroup="vgtrainerTypes"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblTrainerType" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Trainer Type - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsTrainerTypes" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="TRAINER_TYPES">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvScholarship" runat="server" Width="100%">
                                <table id="tblScholarship" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgScholarship" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgScholarship" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgScholarship_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="SCHLOR_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Scholarship"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkScholarship" runat="server" Text="Add Scholarship" ToolTip="Add Scholarship"
                                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkSchClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkSchShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Scholarship" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbScholarship" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvScholarship" runat="server" ControlToValidate="rtbScholarship"
                                                                    Display="Dynamic" ErrorMessage="Please enter Scholarship" ForeColor="Red" ValidationGroup="vgScholarship"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblScholarship" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Scholarship - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsScholarships" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="SCHOLARSHIPS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvSeverities" runat="server" Width="100%">
                                <table id="tblSeverities" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSeverities" runat="server" CellSpacing="0" Width="95%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgSeverities" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgSeverities_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="INJ_SEVERITY_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Injury Severity"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkInjurySeverity" runat="server" Text="Add Injury Severity"
                                                                        ToolTip="Add Injury Severity" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkSeverityClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkSeverityShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Injury Severity" DataField="DESCRIPTION"
                                                            UniqueName="DESCRIPTION" FilterControlWidth="90%" SortExpression="DESCRIPTION"
                                                            FilterControlAltText="Filter DESCRIPTION column" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSeverities" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    TabIndex="1" Width="75%" MaxLength="60" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvSeverities" runat="server" ControlToValidate="rtbSeverities"
                                                                    Display="Dynamic" ErrorMessage="Please enter Severities" ForeColor="Red" ValidationGroup="vgSeverities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSeverities" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="50%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Key" DataField="LONG_DESCRIPTION" UniqueName="LONG_DESCRIPTION"
                                                            FilterControlWidth="95%" SortExpression="LONG_DESCRIPTION" FilterControlAltText="Filter LONG_DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" ItemStyle-Wrap="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSevLongDesc" runat="server" Text='<%# Bind("LONG_DESCRIPTION") %>'
                                                                    TabIndex="2" Width="95%" MaxLength="255" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TextMode="MultiLine">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblSevLongDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvSevLongDesc" runat="server" ControlToValidate="rtbSevLongDesc"
                                                                    Display="Dynamic" ErrorMessage="Please enter Key" ForeColor="Red" ValidationGroup="vgSeverities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSevLongDesc" runat="server" Text='<%# Bind("LONG_DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="95%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                            HeaderText="Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ" FilterControlWidth="65%"
                                                            CurrentFilterFunction="EqualTo" DefaultInsertValue="0" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSevDispSeq" MaxLength="3" Style="text-transform: uppercase;"
                                                                    runat="server" Width="50%" Text='<%# Bind("DISPLAY_SEQ") %>' TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblSevDispSeqStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvSevDispSeq" runat="server" ErrorMessage="<br>Please enter Seq"
                                                                    ValidationGroup="ValidateEventSurface" ForeColor="Red" ControlToValidate="rtbSevDispSeq"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblIDispSeq" SkinID="NoBold" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="13%" Font-Bold="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            FilterControlWidth="50%" HeaderText="Display?" SortExpression="DISPLAY_FLAG"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbSevDisplay" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbSevDisplay_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbSevDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbSevDisplay_OnClientSelectedIndexChanged(sender, args) {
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
                                                                <asp:CheckBox ID="cbSevDispFlag" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbSevDispFlag" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbSevDispFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="REPORTING_FLAG" FilterControlAltText="Filter REPORTING_FLAG column"
                                                            FilterControlWidth="50%" HeaderText="Report?" SortExpression="REPORTING_FLAG"
                                                            CurrentFilterFunction="StartsWith" UniqueName="REPORTING_FLAG" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbSevReport" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("REPORTING_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbSevReport_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbSevReportFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbSevReport_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("REPORTING_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("REPORTING_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbSevReportFlag" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked='<%# IIf(Eval("REPORTING_FLAG") = "Y", "True", "False") %>' />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbSevReportFlag" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbSevReportFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("REPORTING_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Severity - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsSeverities" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="INJURY_SEVERITIES" OrderBy="it.DISPLAY_FLAG DESC, it.DISPLAY_SEQ, it.DESCRIPTION">
                                                <InsertParameters>
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                    <asp:Parameter Name="REPORTING_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                    <asp:Parameter Name="REPORTING_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvActions" runat="server" Width="100%">
                                <table id="tblActions" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgActions" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgActions" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgActions_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="INJ_ACTION_ID">
                                                    <CommandItemSettings AddNewRecordText="Add Action" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Action" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAction" runat="server" Text="Add Action" ToolTip="Add Action"
                                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkActionClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkActionShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Actions" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbActions" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvActions" runat="server" ControlToValidate="rtbActions"
                                                                    Display="Dynamic" ErrorMessage="Please enter Actions" ForeColor="Red" ValidationGroup="vgActions"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblActions" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="80%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="80%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Action - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsActions" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="INJURY_ACTIONS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvMechanisms" runat="server" Width="100%">
                                <table id="tblMechanisms" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgMechanisms" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgMechanisms" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgMechanisms_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="MECHANISM_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Mechanism" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkMechanism" runat="server" Text="Add Mechanism" ToolTip="Add Mechanism"
                                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkMechanismClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkMechanismShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Mechanisms" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbMechanisms" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvMechanisms" runat="server" ControlToValidate="rtbMechanisms"
                                                                    Display="Dynamic" ErrorMessage="Please enter Mechanism " ForeColor="Red" ValidationGroup="vgMechanisms"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblMechanisms" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Mechanism - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsMechanisms" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="INJURY_MECHANISMS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvOnset" runat="server" Width="100%">
                                <table id="tblOnset" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgOnSet" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgOnSet" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgOnSet_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="ONSET_ID">
                                                    <CommandItemSettings AddNewRecordText="Add OnSet" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add OnSet" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkOnSet" runat="server" Text="Add OnSet" CommandName="InitInsert"
                                                                        ToolTip="Add OnSet" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkOnSetClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkOnSetShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Onset" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbOnset" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvOnset" runat="server" ControlToValidate="rtbOnset"
                                                                    Display="Dynamic" ErrorMessage="Please enter OnSet" ForeColor="Red" ValidationGroup="vgOnSet"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblOnset" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this OnSet - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsOnSet" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="INJURY_ONSET">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvLevels" runat="server" Width="100%">
                                <table id="tblLevels" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgLevels" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgLevels" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgLevels_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="LEVEL_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Level" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkLevel" runat="server" Text="Add Level" CommandName="InitInsert"
                                                                        ToolTip="Add Level" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkLevelClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkLevelShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Levels" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbLevels" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvLevels" runat="server" ControlToValidate="rtbLevels"
                                                                    Display="Dynamic" ErrorMessage="Please enter Level" ForeColor="Red" ValidationGroup="vgLevels"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblLevels" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Level - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsLevels" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="ATHLETE_LEVELS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvActivities" runat="server" Width="100%">
                                <table id="tblActivities" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgActivities" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgActivities" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgActivities_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="ACTIVITY_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Activity" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkActivities" runat="server" Text="Add Activity" CommandName="InitInsert"
                                                                        ToolTip="Add Activity" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkActivitiesClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkActivitiesShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Activities" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbActivities" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvActivities" runat="server" ControlToValidate="rtbActivities"
                                                                    Display="Dynamic" ErrorMessage="Please enter Activity" ForeColor="Red" ValidationGroup="vgActivities"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblActivities" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Activity - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsActivities" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="SPORTS_ACTIVITIES">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvSeasons" runat="server" Width="100%">
                                <table id="tblSeasons" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSeasons" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgSeasons" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgSeasons_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="SPORT_SEASON_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Season" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkSeasons" runat="server" Text="Add Season" CommandName="InitInsert"
                                                                        ToolTip="Add Season" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkSeasonsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkSeasonsShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Seasons" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSeasons" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvSeasons" runat="server" ControlToValidate="rtbSeasons"
                                                                    Display="Dynamic" ErrorMessage="Please enter Season" ForeColor="Red" ValidationGroup="vgSeasons"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSeasons" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Season - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsSeasons" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="SPORTS_SEASONS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvEnvironments" runat="server" Width="100%">
                                <table id="tblEnvironments" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgEnvironments" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgEnvironments" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgEnvironments_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="SPORT_ENVIRON_ID">
                                                    <CommandItemSettings AddNewRecordText="Add Environment" RefreshText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Environment"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkEnvironment" runat="server" Text="Add Environment" ToolTip="Add Environment"
                                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkEnvironmentClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkEnvironmentShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Environments" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbEnvironments" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="1" Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvEnvironments" runat="server" ControlToValidate="rtbEnvironments"
                                                                    Display="Dynamic" ErrorMessage="Please enter Environment" ForeColor="Red" ValidationGroup="vgEnvironments"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEnvironments" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Environment - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsEnvironments" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="SPORTS_ENVIRONMENTS">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvSurfaces" runat="server" Width="100%">
                                <table id="tblSurfaces" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSurfaces" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgSurfaces" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgSurfaces_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    DataKeyNames="GROUND_SURFACE_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Surface" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkSurface" runat="server" Text="Add Surface" ToolTip="Add Surface"
                                                                        CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkSurfaceClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkSurfaceShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Surfaces" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSurfaces" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Style="text-transform: uppercase;" Width="80%" MaxLength="60" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvSurfaces" runat="server" ControlToValidate="rtbSurfaces"
                                                                    Display="Dynamic" ErrorMessage="Please enter Surface" ForeColor="Red" ValidationGroup="vgSurfaces"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSurfaces" runat="server" Text='<%# Bind("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="70%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="70%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Surface - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsSurfaces" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="GROUND_SURFACES">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvEventSurfaces" runat="server" Width="100%">
                                <table id="tblEventSurfaces" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid runat="server" ID="rgEventSurfaces" AllowFilteringByColumn="false"
                                                Width="75%" AllowSorting="True" DataSourceID="edsEventSurfaces" AllowAutomaticDeletes="True"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True">
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgEventSurfaces_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="ValidateEventSurface" />
                                                <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" DataKeyNames="SPORT_EVENT_SUR_ID"
                                                    AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Event Surface"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkEvenSurface" runat="server" Text="Add Event Surface" CommandName="InitInsert"
                                                                        ToolTip="Add Event Surface" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkEvenSurfaceClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkEvenSurfaceShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter SportSurfaceEditCmd column"
                                                            InsertText="Save" UpdateText="Update" UniqueName="EditCommandColumn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int16" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                            HeaderText="Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ" FilterControlWidth="70%"
                                                            CurrentFilterFunction="EqualTo" DefaultInsertValue="0" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbEDispSeq" MaxLength="3" Style="text-transform: uppercase;"
                                                                    runat="server" Width="80%" Text='<%# Bind("DISPLAY_SEQ") %>' TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblEDispSeqStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" ErrorMessage="<br>Please enter Seq"
                                                                    ValidationGroup="ValidateEventSurface" ForeColor="Red" ControlToValidate="rtbEDispSeq"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblIDispSeq" SkinID="NoBold" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="13%" Font-Bold="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Event Surfaces" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbEDesription" MaxLength="60" runat="server" Width="80%"
                                                                    Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblEDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvSurface" runat="server" ErrorMessage="<br>Please enter Surface"
                                                                    ValidationGroup="ValidateEventSurface" ControlToValidate="rtbEDesription" ForeColor="Red"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblIDescription" SkinID="NoBold" runat="server" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="50%" Font-Bold="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50%" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DATALYS_REPORTING_FLAG" FilterControlAltText="Filter DATALYS_REPORTING_FLAG column"
                                                            HeaderText="Datalys Rpt?" SortExpression="DATALYS_REPORTING_FLAG" UniqueName="DATALYS_REPORTING_FLAG"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDatalysFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DATALYS_REPORTING_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDatalysFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbEventSurface" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDatalysFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("DATALYS_REPORTING_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("DATALYS_REPORTING_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbDatalysRept" runat="server" TabIndex="3" Checked='<%# If(Eval("DATALYS_REPORTING_FLAG") Is DBNull.Value, "False", IIf(Eval("DATALYS_REPORTING_FLAG") = "Y", "True", "False")) %>' />
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbDatalysRept" runat="server" Enabled="false" Checked='<%# IIf(Eval("DATALYS_REPORTING_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DATALYS_SURFACE_CODE" FilterControlAltText="Filter DATALYS_SURFACE_CODE column"
                                                            HeaderText="Datalys Code" SortExpression="DATALYS_SURFACE_CODE" UniqueName="DATALYS_SURFACE_CODE"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSportCode" TabIndex="4" MaxLength="10" Style="text-transform: uppercase;"
                                                                    Width="80%" runat="server" Text='<%# Bind("DATALYS_SURFACE_CODE") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblSportCodeStar" runat="server" ForeColor="Red"></asp:Label>
                                                                <asp:CustomValidator ID="cvSportCode" runat="server" ClientValidationFunction="cvSportCode_rtbSportCode"
                                                                    ControlToValidate="rtbSportCode" ValidateEmptyText="true" Display="Dynamic" ErrorMessage="<br>Please enter<br>Datalys Code"
                                                                    ValidationGroup="ValidateEventSurface" ForeColor="Red"></asp:CustomValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSurfaceCode" SkinID="NoBold" runat="server" Text='<%# Eval("DATALYS_SURFACE_CODE") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="13%" Font-Bold="false" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="13%" Font-Bold="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter EventSurfaceDeleteCmd column"
                                                            UniqueName="DeleteCommandColumn" ConfirmTextFormatString="Are you sure you want to delete this Event Surface - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsEventSurfaces" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="SPORT_EVENT_SURFACES" OrderBy="it.DISPLAY_SEQ, it.DESCRIPTION">
                                                <InsertParameters>
                                                    <asp:Parameter Name="DATALYS_REPORTING_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="DATALYS_REPORTING_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvrelations" runat="server" Width="100%">
                                <table id="tblrelations" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgrelations" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                                                AllowFilteringByColumn="false" AllowSorting="True">
                                                <ValidationSettings ValidationGroup="vgrelations" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgrelations_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" DataKeyNames="PAR_GUA_REL_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Parent Guardian Relationship"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkParRelation" runat="server" Text="Add Parent Guardian Relationship"
                                                                        ToolTip="Add Parent Guardian Relationship" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkParRelationClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkParRelationShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="RELATION_CODE" FilterControlAltText="Filter RELATION_CODE column"
                                                            HeaderText="Relation Code" SortExpression="RELATION_CODE" UniqueName="RELATION_CODE"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbRelationCode" runat="server" Text='<%# Bind("RELATION_CODE") %>'
                                                                    MaxLength="20" Width="80%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblCodeImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbRelationCode"
                                                                    Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgrelations"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCode" runat="server" Text='<%# Eval("RELATION_CODE") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Description" DataField="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" SortExpression="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="80%" MaxLength="60" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgrelations"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblRelationCode" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                                                Width="30%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="30%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="ALLOW_DUPLICATE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                            HeaderText="Duplicate?" SortExpression="ALLOW_DUPLICATE_FLAG" UniqueName="ALLOW_DUPLICATE_FLAG"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDuplicate" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ALLOW_DUPLICATE_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDuplicate_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDuplicateFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDuplicate_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("ALLOW_DUPLICATE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("ALLOW_DUPLICATE_FLAG", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbDuplicate" runat="server" TabIndex="3" Checked='<%# IIf(Eval("ALLOW_DUPLICATE_FLAG") = "Y", "True", "False") %>' />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbDuplicate" runat="server" TabIndex="3" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbDuplicate" runat="server" Enabled="False" Checked='<%# IIf(Eval("ALLOW_DUPLICATE_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="10%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Relation - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsRelationCodes" runat="server" DefaultContainerName="ADSGenListLevelParentGuardEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DESCRIPTION" EnableInsert="True"
                                                EnableUpdate="True" EntitySetName="PARENT_GUARD_RELATIONS">
                                                <InsertParameters>
                                                    <asp:Parameter Name="ALLOW_DUPLICATE_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="ALLOW_DUPLICATE_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvConcussion" runat="server">
                                <table id="tblConcussion" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgConcussion" runat="server" CellSpacing="0" Width="75%" GridLines="None"
                                                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                                AllowSorting="true" DataSourceID="edsConcussion">
                                                <ValidationSettings ValidationGroup="vgConcussion" />
                                                <ClientSettings>
                                                    <ClientEvents OnGridCreated="rgConcussion_OnGridCreated" />
                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                    AllowMultiColumnSorting="true" DataKeyNames="CON_SYM_ID">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px;">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Concussion Symptoms Questions"
                                                                        ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkConcussion" runat="server" Text="Add Concussion Symptoms Questions"
                                                                        ToolTip="Add Concussion Symptoms Questions" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkConcussionClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkConcussionShowHideFilter" runat="server" Text="Show Filter"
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    MaxLength="60" Width="98%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvConcDesc" runat="server" ControlToValidate="rtbDescription"
                                                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgConcSymptoms"></asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                            HeaderText="Display Sequence" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbdisplayseq" runat="server" Text='<%# Bind("DISPLAY_SEQ") %>'
                                                                    Style="text-align: right" MaxLength="3" Width="50%" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lbldisplayseq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvConcdispseq" runat="server" ControlToValidate="rtbdisplayseq"
                                                                    Display="Dynamic" ErrorMessage="Please enter sequence" ForeColor="Red" ValidationGroup="vgConcSymptoms"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lbldisplayseq" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="30%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                            FilterControlWidth="50%" HeaderText="Display?" SortExpression="DISPLAY_FLAG"
                                                            CurrentFilterFunction="StartsWith" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbConcDisplay" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbConcDisplay_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbConcDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbConcDisplay_OnClientSelectedIndexChanged(sender, args) {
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
                                                                <asp:CheckBox ID="cbConcDispFlag" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </EditItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbConcDispFlag" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbConcDispFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Symptom - {0}?"
                                                            ConfirmTextFields="DESCRIPTION">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsConcussion" runat="server" DefaultContainerName="ADSGenListSportOnsetEntities"
                                                EnableDelete="True" EnableFlattening="False" OrderBy="it.DISPLAY_FLAG desc, it.DISPLAY_SEQ"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="CONCUSSION_SYMPTOMS">
                                                <InsertParameters>
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                </InsertParameters>
                                                <UpdateParameters>
                                                    <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                </UpdateParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvNutritionVisitReasons" runat="server" Width="100%">
                                <table id="tblNutritionVisitReasons" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgNutritionVisitReasons" runat="server" AutoGenerateColumns="false"
                                                HeaderStyle-Font-Bold="true" Width="90%" AllowMultiRowSelection="true" AllowFilteringByColumn="false"
                                                AllowSorting="true">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="ValidateNutVisitReasons" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgNutritionVisitReasons_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" DataKeyNames="NUTRI_VIS_REASON_ID" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemSettings AddNewRecordText="Add Nutrition Visit Reason" />
                                                    <CommandItemTemplate>
                                                        <table id="tblNutriVisitRes" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Nutrition Visit Reason" CommandName="InitInsert" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkNutInsert" runat="server" Text="Add Nutrition Visit Reason"
                                                                        CommandName="InitInsert" SkinID="NoBold">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkNutClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkNutShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                                            <HeaderStyle Width="20px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="DX_CODE" HeaderText="Dx Code" HeaderStyle-Font-Bold="true"
                                                            UniqueName="DX_CODE" HeaderStyle-HorizontalAlign="center" SortExpression="DX_CODE"
                                                            FilterControlWidth="90%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter DX_CODE column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDxCode" Text='<%# Bind("DX_CODE") %>' SkinID="NoBold" runat="server"
                                                                    Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDxCode" Text='<%# Bind("DX_CODE") %>' runat="server" Width="480px"
                                                                    MaxLength="10" AutoPostBack="false">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblDxCode" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDxCode" runat="server" ControlToValidate="rtbDxCode"
                                                                    ForeColor="Red" ValidationGroup="ValidateNutVisitReasons" ErrorMessage=" <br/> Please enter Dx Code"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="Description" HeaderText="Description" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="Description" UniqueName="Description"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter Description column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Bind("description") %>'>
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" Text='<%# Bind("Description") %>' runat="server"
                                                                    Width="480px" MaxLength="50" AutoPostBack="false">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblDescription" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    ForeColor="Red" ValidationGroup="ValidateNutVisitReasons" ErrorMessage=" <br/> Please enter Description"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this DX_CODE - {0}?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="SDSNutritionVisitReasons" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
                                             NUTRI_VIS_REASON_ID
                                            ,DESCRIPTION
                                            ,DX_CODE
                                            FROM
                                              nutrition_visit_reasons        
                                            ORDER BY
                                                DESCRIPTION"></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvTeamEventContext" runat="server" Width="100%">
                                <table id="tblTeamEventContext" runat="server" width="95%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 50%; vertical-align: top" colspan="2">
                                            <telerik:RadGrid ID="rgTeamEventContext" runat="server" AutoGenerateColumns="false" DataSourceID="sdsTeamEventContext"
                                                HeaderStyle-Font-Bold="true" Width="100%" AllowMultiRowSelection="true" AllowFilteringByColumn="false"
                                                AllowSorting="true">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="vgTeamEventContext" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgTeamEventContext_OnGridCreated" OnCommand=" rgTeamEventContext_OnCommand" OnRowClick="rgTeamEventContext_OnRowClick" OnRowSelecting="rgTeamEventContext_OnRowSelecting" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" EditMode="InPlace" ClientDataKeyNames="TEAM_EVENT_CONT_ID" DataKeyNames="TEAM_EVENT_CONT_ID,color_code" AllowMultiColumnSorting="true" Width="100%">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <%--  <CommandItemSettings AddNewRecordText="Add Team Event Context" />--%>
                                                    <CommandItemTemplate>
                                                        <table id="tblAddNewContext" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Contexts" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkTmEvntContInsert" runat="server" Text="Add Contexts"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddNewButton_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTmEvntContClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTmEvntContShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                            <HeaderStyle Width="30px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Code" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="center" SortExpression="context_code" DataField="context_code"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter context_code Column" UniqueName="context_code"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblContextCode" Text='<%# Bind("CONTEXT_CODE") %>' SkinID="NoBold" runat="server"
                                                                    Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <InsertItemTemplate>
                                                                <telerik:RadTextBox ID="rtbContextCode" runat="server" TabIndex="1" Width="360px" Text='<%# Bind("CONTEXT_CODE") %>'
                                                                    AutoPostBack="false" Style="text-transform: uppercase;" MaxLength="20">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblContextCode" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvContextCode" runat="server" ControlToValidate="rtbContextCode"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventContext" ErrorMessage=" <br/> Please enter Code"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblCode" SkinID="NoBold" runat="server" Text='<%# Bind("CONTEXT_CODE")  %>'>
                                                                </asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="description" HeaderText="Description" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="description" UniqueName="description"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter description Column "
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>' TabIndex="2"
                                                                    Width="360px" AutoPostBack="false" Style="text-transform: uppercase;" MaxLength="60">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblDescription" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventContext" ErrorMessage=" <br/> Please enter Description"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="color_code" HeaderText="Color Code" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="color_code" UniqueName="color_code" AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblcolorcode" SkinID="NoBold" runat="server" Text="&nbsp;" Width="15px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <table cellpadding="0" cellspacing="0">
                                                                    <tr>
                                                                        <td style="padding: 0px;">
                                                                            <telerik:RadColorPicker runat="server" ID="rcpTeamEventContextColor" PaletteModes="All" ShowEmptyColor="false" TabIndex="3"
                                                                                AutoPostBack="false" ShowIcon="true" SelectedColor="Black">
                                                                            </telerik:RadColorPicker>
                                                                        </td>
                                                                        <td style="padding: 0px; padding-left: 3px;">
                                                                            <asp:Label ID="lblManApptColor" runat="server" ForeColor="Red"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle Width="50px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Context Code - {0}?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsTeamEventContext" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
	                                            team_event_cont_id
	                                            , context_code
	                                            , description
	                                            , color_code
                                            FROM
	                                            team_event_contexts 
                                            ORDER BY
	                                            context_code "></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 35%; vertical-align: top">
                                            <telerik:RadGrid ID="rgTeamEventContextRoles" runat="server" AutoGenerateColumns="false" DataSourceID="sdsContextRoles"
                                                HeaderStyle-Font-Bold="true" Width="100%" AllowMultiRowSelection="true" AllowFilteringByColumn="false"
                                                AllowSorting="true">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="vgTeamEventContextRoles" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgTeamEventContextRoles_OnGridCreated" OnCommand="rgTeamEventContextRoles_OnCommand" OnRowClick="rgTeamEventContext_OnRowClick" OnRowSelecting="rgTeamEventContext_OnRowSelecting" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" DataKeyNames="team_event_cont_role_id,port_role_id" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <%--  <CommandItemSettings AddNewRecordText="Add Context Roles " />--%>
                                                    <CommandItemTemplate>
                                                        <table id="tblAddContextRoles" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add  Roles" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkTmEvntContRoleInsert" runat="server" Text="Add Roles"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddNewButton_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTmEvntContRoleClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" Visible="false">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTmEvntContRoleShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                                            <HeaderStyle Width="30px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="port_role" HeaderText="Port Role" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="port_role" UniqueName="port_role"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter port_role column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblportrole" SkinID="NoBold" runat="server" Text='<%# Bind("port_role") %>' Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPortalroles" runat="server" Width="200px" MarkFirstMatch="true" DropDownWidth="360px" DataValueField="port_role_id" DataTextField="port_role"
                                                                    AppendDataBoundItems="true" DataSourceID="sdsPortRoleCombo" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith"
                                                                    SelectedValue='<%# Eval("port_role_id") %>' TabIndex="1" OnClientKeyPressing="rcbCombo_OnClientKeyPressing"
                                                                    OnClientSelectedIndexChanged="rcbPortalroles_OnClientSelectedIndexChanged" EmptyMessage="Select">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblPortRole" runat="server" Text="Port Role"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 230px;">
                                                                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblPortRole" runat="server" SkinID="NoBold" Text='<%# Eval("port_role")%>'></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 230px;">
                                                                                    <asp:Label ID="lblPortDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description")%>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblPortRole" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvPortRole" runat="server" ControlToValidate="rcbPortalroles"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventContextRoles" ErrorMessage=" <br/> Please enter Port Role"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="description" HeaderText="Description" HeaderStyle-Font-Bold="true"
                                                            UniqueName="description" HeaderStyle-HorizontalAlign="center" SortExpression="description"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter description column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblRoles" Text='<%# Bind("description") %>' SkinID="NoBold" runat="server"
                                                                    Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Context Code - {0}?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsContextRoles" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
	                                                tecr.team_event_cont_role_id
	                                                , pr.port_role
	                                                , pr.description
                                                    , pr.port_role_id 
                                                FROM
	                                                team_event_context_roles	tecr
	                                                JOIN portal_roles 		pr	ON	( pr.port_role_id = tecr.port_role_id )
                                                WHERE
	                                                tecr.team_event_cont_id = :P_TEAM_EVENT_CONT_ID 
                                                    AND
                                                        (
                                                            pr.application_name = 'ADS'
                                                        OR
                                                            pr.application_name = 'MEMBER'
                                                        )
                                                ORDER BY
	                                                pr.port_role">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="rgTeamEventContext" PropertyName="SelectedValue" Name="P_TEAM_EVENT_CONT_ID" DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsPortRoleCombo" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT 
                                                        pr.port_role 
                                                        , pr.port_role_id 
                                                        , pr.description 
                                                    FROM 
                                                        portal_roles pr  
                                                    WHERE
	                                                    NOT EXISTS ( SELECT 1 FROM team_event_context_roles WHERE port_role_id = pr.port_role_id AND team_event_cont_id = :P_TEAM_EVENT_CONT_ID )
                                                        AND
                                                            (
                                                                pr.application_name = 'ADS'
                                                            OR
                                                                pr.application_name = 'MEMBER'
                                                            )
                                                        OR
                                                            (
                                                                :P_PORT_ROLE_ID IS NULL
                                                             OR
                                                                :P_PORT_ROLE_ID IS NOT NULL AND pr.port_role_id = :P_PORT_ROLE_ID
                                                            )
                                                    ORDER BY 
                                                            pr.port_role">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="rgTeamEventContext" PropertyName="SelectedValue" Name="P_TEAM_EVENT_CONT_ID" DefaultValue="0" />
                                                    <asp:ControlParameter ControlID="rgTeamEventContextRoles" PropertyName="SelectedValue" Name="P_PORT_ROLE_ID" DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                        <td style="width: 65%; vertical-align: top">
                                            <telerik:RadGrid ID="rgTeamEventContextTypes" runat="server" AutoGenerateColumns="false" DataSourceID="sdsTeamEventContextTypes"
                                                HeaderStyle-Font-Bold="true" Width="100%" AllowMultiRowSelection="true" AllowFilteringByColumn="false"
                                                AllowSorting="true">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="vgTeamEventContextTypes" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" SaveScrollPosition="true" />
                                                    <ClientEvents OnGridCreated="rgTeamEventContextTypes_OnGridCreated" OnCommand="rgTeamEventContextTypes_OnCommand" OnRowClick="rgTeamEventContext_OnRowClick" OnRowSelecting="rgTeamEventContext_OnRowSelecting" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" DataKeyNames="team_event_typ_id,team_cont_event_typ_id,color_code" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <%--  <CommandItemSettings AddNewRecordText="Add Team Event Context Types" />--%>
                                                    <CommandItemTemplate>
                                                        <table id="tblAddTeamEventContextTypes" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Event Types" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkTmEvntContTypInsert" runat="server" Text="Add Event Types"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddNewButton_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTmEvntContTypClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" Visible="false">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTmEvntContTypShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                            CancelText="Cancel" UniqueName="EditCommandColumn">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                            <HeaderStyle Width="60px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="event_type_code" HeaderText="Code" HeaderStyle-Font-Bold="true"
                                                            UniqueName="event_type_code" HeaderStyle-HorizontalAlign="center" SortExpression="event_type_code"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter event_type_code column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEventContextCode" Text='<%# Bind("event_type_code")%>' SkinID="NoBold" runat="server"
                                                                    Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbTmEvntContTypCode" runat="server" Width="180px" DropDownWidth="746px" DataValueField="team_event_typ_id" DataTextField="event_type_code"
                                                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" DataSourceID="sdsTeamEvntConTypCombo" HighlightTemplatedItems="true" Filter="StartsWith"
                                                                    OnClientKeyPressing="rcbCombo_OnClientKeyPressing" MaxLength="20" AutoPostBack="false" SelectedValue='<%# Eval("team_event_typ_id") %>'
                                                                    OnClientSelectedIndexChanged="rcbTmEvntContTypCode_OnClientSelectedIndexChanged" TabIndex="1" EmptyMessage="Select" OnItemDataBound="rcbTmEvntContTypCode_ItemDataBound">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblHdrEventContextTypeCode" runat="server" Text="Code" Width="100px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblHdrConDescription" runat="server" Text="Description" Width="150px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblHdrConcolorcode" runat="server" Text="Color Code"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 80px;">
                                                                                    <asp:Label ID="lblHdrDisplay" runat="server" Text="Display?" Width="80px"></asp:Label>
                                                                                </td>
                                                                                 <td align="left" style="width: 80px;">
                                                                                    <asp:Label ID="lblHdrTravel" runat="server" Text="Travel?" Width="80px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 80px;">
                                                                                    <asp:Label ID="lblHdrCovid19" runat="server" Text="Covid-19?" Width="80px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblHdrCondefaultduration" runat="server" Text="Default Duration(Minutes)" Width="150px"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblItemEventContextTypeCode" runat="server" SkinID="NoBold" Text='<%# Eval("event_type_code")%>' Width="100px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblItemConDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description")%>' Width="150px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblItemConcolorcode" runat="server" SkinID="NoBold" Text="&nbsp;" Width="15px"></asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 80px;">
                                                                                    <asp:CheckBox ID="cbItemDispFlag" runat="server" SkinID="NoBold" Checked='<%#IIf(Eval("display_flag") = "N", "False", "True") %>' Width="80px" Enabled="false"></asp:CheckBox>
                                                                                </td>
                                                                                <td align="left" style="width: 80px;">
                                                                                    <asp:CheckBox ID="cbItemTravelFlag" runat="server" SkinID="NoBold" Checked='<%#IIf(Eval("travel_flag") = "N", "False", "True") %>' Width="80px" Enabled="false"></asp:CheckBox>
                                                                                </td>
                                                                                <td align="left" style="width: 80px;">
                                                                                    <asp:CheckBox ID="cbItemCovid19" runat="server" SkinID="NoBold" Checked='<%#IIf(Eval("covid_19_flag") = "N", "False", "True") %>' Width="80px" Enabled="false"></asp:CheckBox>
                                                                                </td>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblItemCondefaultduration" runat="server" SkinID="NoBold" Text='<%# Eval("default_duration")%>' Width="150px"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblEventContextTypeCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvEventContextTypeCode" runat="server" ControlToValidate="rcbTmEvntContTypCode"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventContextTypes" ErrorMessage=" <br/> Please enter Code"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                            <HeaderStyle Width="250px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="description" HeaderText="Description" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="description" UniqueName="description"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter description  column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblConDescription" SkinID="NoBold" runat="server" Text='<%# Bind("description") %> ' Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                            <HeaderStyle Width="250px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Color Code" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="color_code" UniqueName="color_code"
                                                            FilterControlWidth="60%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter color_code column"
                                                            AutoPostBackOnFilter="true" AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblConcolorcode" SkinID="NoBold" runat="server" Text="&nbsp;" Width="15px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEditColorCode" SkinID="NoBold" runat="server" Text="&nbsp;" Width="15px"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="display_flag" HeaderText="Display?" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="display_flag" UniqueName="display_flag"
                                                            FilterControlWidth="30%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter display_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDisplayFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDisplayFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbDispFlag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbDispFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("display_flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <HeaderStyle Width="65px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="travel_flag" HeaderText="Travel?" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="travel_flag" UniqueName="travel_flag"
                                                            FilterControlWidth="30%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter travel_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbTravelFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("travel_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbTravelFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbTravelFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbTravelFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("travel_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("travel_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbTravelFlag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbTravelFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("travel_flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <HeaderStyle Width="65px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="covid_19_flag" HeaderText="Covid-19?" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="covid_19_flag" UniqueName="covid_19_flag"
                                                            FilterControlWidth="30%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter covid_19_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbCovid19Flag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("covid_19_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbCovid19Flag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbCovid19Flag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbCovid19Flag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("covid_19_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("covid_19_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbCovid19Flag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbCovid19Flag" runat="server" Enabled="False" Checked='<%# IIf(Eval("covid_19_flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <HeaderStyle Width="80px" />                                                                        
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="default_duration" HeaderText="Default Duration (Minutes)" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="default_duration" UniqueName="default_duration"
                                                            FilterControlWidth="60%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter default_durationcolumn"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCondefaultduration" SkinID="NoBold" runat="server"
                                                                    Width="15px" Text='<%# Bind("default_duration") %>'>
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDefaultDurationFilter" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("default_duration").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDefaultDurationFilter_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="5" Value="5" />
                                                                        <telerik:RadComboBoxItem Text="10" Value="10" />
                                                                        <telerik:RadComboBoxItem Text="15" Value="15" />
                                                                        <telerik:RadComboBoxItem Text="20" Value="20" />
                                                                        <telerik:RadComboBoxItem Text="30" Value="30" />
                                                                        <telerik:RadComboBoxItem Text="45" Value="45" />
                                                                        <telerik:RadComboBoxItem Text="60" Value="60" />
                                                                        <telerik:RadComboBoxItem Text="90" Value="90" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDefaultDuration" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDefaultDurationFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("default_duration", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("default_duration", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="80px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Team Event Context Type Code - {0}?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="30px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsTeamEventContextTypes" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
	                                            tcet.team_cont_event_typ_id  
                                                , tet.team_event_typ_id
	                                            , tet.event_type_code
	                                            , tet.description
	                                            , tet.color_code
	                                            , tet.display_flag
                                                , tet.travel_flag
	                                            , tet.default_duration
                                                , tet.covid_19_flag
                                            FROM
	                                            team_context_event_types	tcet
	                                            JOIN team_event_types	tet	ON	( tet.team_event_typ_id = tcet.team_event_typ_id )
                                            WHERE
	                                            tcet.team_event_cont_id = :P_TEAM_EVENT_CONT_ID 
                                            ORDER BY    
                                                 tet.display_flag desc
                                                 , tet.event_type_code">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="rgTeamEventContext" PropertyName="SelectedValue" Name="P_TEAM_EVENT_CONT_ID" DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                            <asp:SqlDataSource ID="sdsTeamEvntConTypCombo" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
	                                                            team_event_typ_id
	                                                            , event_type_code
	                                                            , description
	                                                            , color_code
	                                                            , display_flag
                                                                , travel_flag
	                                                            , default_duration
                                                                , covid_19_flag
                                                            FROM
	                                                            team_event_types	tet
                                                            WHERE
	                                                            NOT EXISTS (SELECT 1 FROM team_context_event_types WHERE team_event_typ_id = tet. team_event_typ_id AND team_event_cont_id = :P_TEAM_EVENT_CONT_ID)
	                                                            OR
		                                                            (
			                                                            :P_TEAM_EVENT_TYP_ID IS NULL
		                                                            OR
			                                                            :P_TEAM_EVENT_TYP_ID IS NOT NULL AND tet.team_event_typ_id = :P_TEAM_EVENT_TYP_ID
		                                                            )
                                                            ORDER BY
	                                                            display_flag desc
                                                                , event_type_code">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="rgTeamEventContext" PropertyName="SelectedValue" Name="P_TEAM_EVENT_CONT_ID" DefaultValue="0" />
                                                    <asp:ControlParameter ControlID="rgTeamEventContextTypes" PropertyName="SelectedValue" Name="P_TEAM_EVENT_TYP_ID" DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvTeamEventTypes" runat="server" Width="100%">
                                <table id="tblTeamEventTypes" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTeamEventTypes" runat="server" AutoGenerateColumns="false"
                                                HeaderStyle-Font-Bold="true" Width="90%" AllowMultiRowSelection="true" AllowFilteringByColumn="false"
                                                AllowSorting="true" DataSourceID="SDSTeamEventTypes">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="vgTeamEventTypes" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgTeamEventTypes_OnGridCreated" OnRowClick="rgTeamEventTypes_OnRowClick" OnCommand="rgTeamEventTypes_OnCommand" OnRowSelecting="rgTeamEventTypes_OnRowSelecting" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" DataKeyNames="team_event_typ_id,color_code" EditMode="InPlace">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemSettings AddNewRecordText="Add Team Event Types" />
                                                    <CommandItemTemplate>
                                                        <table id="tblEventTypes" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Team Event Types" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkEvntTypInsert" runat="server" Text="Add Team Event Types"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddNewButton_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTmEvntTypClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTmEvntTypShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                            CancelText="Cancel" UniqueName="EditTeamEventTypes">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                            <HeaderStyle Width="30px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="event_type_code" HeaderText="Code" HeaderStyle-Font-Bold="true"
                                                            UniqueName="event_type_code" HeaderStyle-HorizontalAlign="center" SortExpression="event_type_code"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter event_type_code column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEventCode" Text='<%# Bind("event_type_code") %>' SkinID="NoBold" runat="server"
                                                                    Width="90px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbEventTypeCode" Text='<%# Bind("event_type_code") %>' runat="server" Width="150px"
                                                                    MaxLength="20" AutoPostBack="false" Style="text-transform: uppercase;" TabIndex="1">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblEventTypeCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvEventTypeCode" runat="server" ControlToValidate="rtbEventTypeCode"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventTypes" ErrorMessage=" <br/> Please enter Code"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="180px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="description" HeaderText="Description" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="description" UniqueName="description"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter description column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Bind("description") %>'>
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbDescription" Text='<%# Bind("description") %>' runat="server"
                                                                    Width="300px" MaxLength="60" AutoPostBack="false" Style="text-transform: uppercase;" TabIndex="2">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblDescription" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventTypes" ErrorMessage=" <br/> Please enter Description"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" Wrap="false" />
                                                            <HeaderStyle Width="280px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="color_code" HeaderText="Color Code" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="color_code" UniqueName="color_code"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter color_code column"
                                                            AutoPostBackOnFilter="true" AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblcolorcode" SkinID="NoBold" runat="server" Text="&nbsp;" Width="15px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <table cellpadding="0" cellspacing="0">
                                                                    <tr>
                                                                        <td style="padding: 0px;">
                                                                            <telerik:RadColorPicker runat="server" ID="rcpEventColor" PaletteModes="All" ShowEmptyColor="false"
                                                                                AutoPostBack="false" ShowIcon="true" SelectedColor="Black" TabIndex="3">
                                                                            </telerik:RadColorPicker>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="display_flag" HeaderText="Display?" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="display_flag" UniqueName="display_flag"
                                                            FilterControlWidth="30%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter display_flag column" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbdisplayflag" runat="server" Enabled="False" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDisplayFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDisplayFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("display_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("display_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbdisplayflag" runat="server" TabIndex="4" Checked='<%# If(Eval("DISPLAY_FLAG") Is DBNull.Value, "False", IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False")) %>' />
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle Width="60px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="travel_flag" HeaderText="Travel?" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="travel_flag" UniqueName="travel_flag"
                                                            FilterControlWidth="60%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter travel_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbTravelFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("travel_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbTravelFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbTravelFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbTravelFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("travel_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("travel_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbTravelflag" runat="server" Enabled="False" Checked='<%# IIf(Eval("TRAVEL_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbTravelflag" runat="server" TabIndex="5" Checked='<%# If(Eval("TRAVEL_FLAG") Is DBNull.Value, "False", IIf(Eval("TRAVEL_FLAG") = "Y", "True", "False")) %>' />
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <HeaderStyle Width="55px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="covid_19_flag" HeaderText="Covid-19?" HeaderStyle-Font-Bold="true"  
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="covid_19_flag" UniqueName="covid_19_flag" 
                                                            FilterControlWidth="60%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter covid_19_flag column"
                                                            AutoPostBackOnFilter="true" >
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbCovidFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("covid_19_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbCovidFlag_OnClientSelectedIndexChanged" >
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbCovidFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbCovidFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("covid_19_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("covid_19_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbCovidflag" runat="server" Enabled="false" Checked='<%#IIf(Eval("COVID_19_FLAG") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbCovidflag" runat="server" TabIndex="5" Checked='<%# If(Eval("COVID_19_FLAG") Is DBNull.Value, "False", IIf(Eval("COVID_19_FLAG") = "Y", "True", "False")) %>' />
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15px" Wrap="false" />
                                                            <HeaderStyle Width="65px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="default_duration" HeaderText="Default Duration <br/>(Minutes)" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="default_duration" UniqueName="default_duration"
                                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter default_duration column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lbldefaultduration" Text='<%# Eval("default_duration") %>' SkinID="NoBold" runat="server"
                                                                    Width="15px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbDefaultDuration" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                                                    SelectedValue='<%#Bind("default_duration") %>' Width="80px" DropDownWidth="60px" TabIndex="5">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="Select" Value="0" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="5" Value="5" />
                                                                        <telerik:RadComboBoxItem Text="10" Value="10" />
                                                                        <telerik:RadComboBoxItem Text="15" Value="15" />
                                                                        <telerik:RadComboBoxItem Text="20" Value="20" />
                                                                        <telerik:RadComboBoxItem Text="30" Value="30" />
                                                                        <telerik:RadComboBoxItem Text="45" Value="45" />
                                                                        <telerik:RadComboBoxItem Text="60" Value="60" />
                                                                        <telerik:RadComboBoxItem Text="90" Value="90" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblDuration" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvDefaultDuration" runat="server" ControlToValidate="rcbDefaultDuration"
                                                                    ForeColor="Red" ValidationGroup="vgTeamEventTypes" ErrorMessage=" <br/> Please select Default Duration"
                                                                    Display="Dynamic" InitialValue="Select">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbDefaultDurationFilter" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("default_duration").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbDefaultDurationFilter_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="5" Value="5" />
                                                                        <telerik:RadComboBoxItem Text="10" Value="10" />
                                                                        <telerik:RadComboBoxItem Text="15" Value="15" />
                                                                        <telerik:RadComboBoxItem Text="20" Value="20" />
                                                                        <telerik:RadComboBoxItem Text="30" Value="30" />
                                                                        <telerik:RadComboBoxItem Text="45" Value="45" />
                                                                        <telerik:RadComboBoxItem Text="60" Value="60" />
                                                                        <telerik:RadComboBoxItem Text="90" Value="90" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbDefaultDuration" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbDefaultDurationFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("default_duration", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("default_duration", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="180px" Wrap="false" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteTeamEventTypes"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Team Event Type Code - {0}?" ConfirmTextFields="event_type_code">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="SDSTeamEventTypes" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
	                                                        team_event_typ_id
	                                                        ,event_type_code
	                                                        ,description
	                                                        ,color_code
	                                                        ,display_flag
                                                            ,travel_flag
	                                                        ,default_duration
                                                            ,covid_19_flag
                                                        FROM
	                                                        team_event_types      
                                                        ORDER BY
                                                            display_flag desc
                                                           ,event_type_code "></asp:SqlDataSource>

                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgTeamEventTypesContext" runat="server" AutoGenerateColumns="false"
                                                HeaderStyle-Font-Bold="true" Width="70%" AllowMultiRowSelection="true" AllowFilteringByColumn="false"
                                                AllowSorting="true" DataSourceID="SDSTeamEventTypesContext">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" EnableValidation="true"
                                                    ValidationGroup="gTeamEventTypesContext" />
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgTeamEventTypesContext_OnGridCreated" OnRowClick="rgTeamEventTypes_OnRowClick"
                                                        OnCommand="rgTeamEventTypesContext_OnCommand" OnRowSelecting="rgTeamEventTypes_OnRowSelecting" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" DataKeyNames="team_cont_event_typ_id,team_event_cont_id" EditMode="InPlace">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemSettings AddNewRecordText="Add Team Event Types Context" />
                                                    <CommandItemTemplate>
                                                        <table id="tblEventTypesContext" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Contexts" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkTmEvntTypContInsert" runat="server" Text="Add Contexts"
                                                                        CommandName="InitInsert" SkinID="NoBold" OnClientClick="return AddNewButton_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTmEvntTypContClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" Visible="false">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTmEvntTypContShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                            CancelText="Cancel" UniqueName="EditTeamEventTypesContext">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                            <HeaderStyle Width="20px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="context_code" HeaderText="Code" HeaderStyle-Font-Bold="true"
                                                            UniqueName="context_code" HeaderStyle-HorizontalAlign="center" SortExpression="context_code"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter context_code column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblCode" Text='<%# Bind("context_code") %>' SkinID="NoBold" runat="server"
                                                                    Width="80px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbCode" runat="server" DropDownWidth="330px" EmptyMessage="Select"
                                                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" DataTextField="context_code"
                                                                    DataValueField="team_event_cont_id" SelectedValue='<%# Eval("team_event_cont_id") %>' Filter="StartsWith"
                                                                    OnClientKeyPressing="rcbCode_OnClientKeyPressing" DataSourceID="SDSTeamContextEventCombo" MarkFirstMatch="true"
                                                                    OnClientSelectedIndexChanged="rcbCode_OnClientSelectedIndexChanged" Width="100%"
                                                                    Height="200px" TabIndex="1">
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 120px;" align="left">
                                                                                    <asp:Label ID="lblHdrCode" runat="server" Text="Code"></asp:Label>
                                                                                </td>

                                                                                <td style="width: 120px;" align="left">
                                                                                    <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 120px;" align="left">
                                                                                    <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("context_code") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 120px;" align="left">
                                                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblCode" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                </br>
                                                                <asp:RequiredFieldValidator ID="rfvCode" runat="server" Text="Please select Code"
                                                                    ForeColor="Red" SkinID="clserror" ValidationGroup="vgTeamEventTypesContext" ErrorMessage=" <br/> Please enter Team Event Types Context Code" ControlToValidate="rcbCode"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="description" HeaderText="Description" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="description" UniqueName="description"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter description column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblDescription" SkinID="NoBold" runat="server" Text='<%# Bind("description") %>' Width="60px">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description")%>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                            <HeaderStyle Width="125px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="attendance_req_flag" HeaderText="Attendance <br/> Req?" HeaderStyle-Font-Bold="true"
                                                            HeaderStyle-HorizontalAlign="Center" SortExpression="attendance_req_flag" UniqueName="attendance_req_flag"
                                                            FilterControlWidth="30%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter attendance_req_flag column" AutoPostBackOnFilter="true" Display="false">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbAttendanceReqFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("attendance_req_flag") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbAttendanceReqFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("attendance_req_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbAttendanceReqFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbAttendanceReqFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbAttendanceReqFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("attendance_req_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("attendance_req_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbAttendanceReqFlag" runat="server" TabIndex="2" Checked='<%# If(Eval("attendance_req_flag ") Is DBNull.Value, "False", IIf(Eval("attendance_req_flag ") = "Y", "True", "False")) %>' />
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <HeaderStyle Width="23px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteTeamEventTypesContext"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Team Event Type Context Code - {0}?" ConfirmTextFields="context_code">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="20px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="SDSTeamEventTypesContext" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
                                                             tcet.team_cont_event_typ_id
       	                                                        ,tec.team_event_cont_id     	
                                                            	 ,tec.context_code
    	                                                         ,tec.description
                                                                 ,tcet.attendance_req_flag        		
                                                      FROM
    	                                                         team_context_event_types tcet
     	                                                         JOIN team_event_contexts tec ON (tec.team_event_cont_id = tcet.team_event_cont_id)
                                                      WHERE
                                                                  tcet.team_event_typ_id=:P_TEAM_EVENT_TYP_ID                                                  
                                                     ORDER BY
                                                                  tec.context_code ">
                                                <SelectParameters>

                                                    <asp:ControlParameter ControlID="rgTeamEventTypes" DefaultValue="0" Name="P_TEAM_EVENT_TYP_ID" PropertyName="SelectedValue" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                            <asp:SqlDataSource ID="SDSTeamContextEventCombo" runat="server"
                                                ProviderName="System.Data.OracleClient" SelectCommand="SELECT
                                                             tec.team_event_cont_id
                                                        	, tec.context_code
	                                                        , tec.description
                                                    FROM 
	                                                        team_event_contexts	tec
                                                    WHERE
	                                                      NOT EXISTS ( SELECT 1 FROM team_context_event_types WHERE team_event_typ_id = :P_TEAM_EVENT_TYP_ID AND team_event_cont_id = tec.team_event_cont_id)
                                                          OR
                                                            (
                                                                :P_TEAM_EVENT_CONT_ID IS NULL
                                                            OR
                                                                :P_TEAM_EVENT_CONT_ID IS NOT NULL AND tec.team_event_cont_id = :P_TEAM_EVENT_CONT_ID
                                                            )
                                                    ORDER BY
	                                                        tec.context_code">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="rgTeamEventTypes" DefaultValue="0" Name="P_TEAM_EVENT_TYP_ID" PropertyName="SelectedValue" />
                                                    <asp:ControlParameter ControlID="rgTeamEventTypesContext" DefaultValue="0" Name="P_TEAM_EVENT_CONT_ID" PropertyName="SelectedValue" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvTransportSetup" runat="server" Width="100%">
                                <table id="tblTransportSetup" runat="server" width="95%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 50%; vertical-align: top">
                                            <telerik:RadGrid ID="rgTransport" runat="server" AllowSorting="true" Width="70%"
                                                AllowFilteringByColumn="true" AutoGenerateColumns="false" onkeydown="PreventBackSpaceTemp(this, event);" PagerStyle-PageButtonCount="5"
                                                AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true" HeaderStyle-Font-Bold="true" ShowStatusBar="false">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" SaveScrollPosition="true" />
                                                    <ClientEvents OnGridCreated="rgTransport_OnGridCreated" OnCommand="rgTransport_OnCommand" OnRowDataBound="rgTransport_OnRowDataBound"
                                                        OnRowSelecting="rgTransport_OnRowSelecting" OnRowDeselecting="rgTransport_OnRowDeselecting" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                                                </ClientSettings>
                                                <ValidationSettings ValidationGroup="vgTransport" />
                                                <MasterTableView AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top"
                                                    ClientDataKeyNames="tran_set_hdr_id,transport_name,transport_type,show_seat_allocation_flag" AllowMultiColumnSorting="true">
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px" valign="top">
                                                                    <asp:ImageButton ID="imgAddTransportSetup" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Transport Setup Header" TabIndex="1" OnClientClick="return AddTransportSetupHdr_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddTransportSetup" runat="server" Text="Add Transport Setup Header" CommandName="InitInsert"
                                                                        ToolTip="Add Transport Setup Header" OnClientClick="return AddTransportSetupHdr_OnClientClick(this);" TabIndex="2"
                                                                        SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="70px" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkClearFilterHdr_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="63px" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkShowHideFilterHdr_OnClientClick(this);" TabIndex="3">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="30px">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshHdr_OnClientClick(this);" TabIndex="4" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                            InsertText="Save" UpdateText="Update" CancelText="Cancel">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10px"
                                                                Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn AllowFiltering="true" DataField="transport_name" HeaderText="Name" UniqueName="transport_name"
                                                            SortExpression="transport_name" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                            FilterControlAltText="Filter transport_name column" CurrentFilterFunction="StartsWith">
                                                            <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="200px" VerticalAlign="Top" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn AllowFiltering="true" DataField="transport_type" HeaderText="Type" UniqueName="transport_type"
                                                            SortExpression="transport_type" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                            FilterControlAltText="Filter transport_type column" CurrentFilterFunction="StartsWith">
                                                            <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="90px" VerticalAlign="Top" />
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Show Seat Allocation?" UniqueName="show_seat_allocation_flag" SortExpression="show_seat_allocation_flag" DataField="show_seat_allocation_flag"
                                                            HeaderStyle-Font-Bold="true" FilterControlWidth="30%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter show_seat_allocation_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbshowseatallocationflag" Width="100px" MarkFirstMatch="true" runat="server"
                                                                    SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("show_seat_allocation_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbShowSeatAllocation_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbAllowFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbShowSeatAllocation_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("show_seat_allocation_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("show_seat_allocation_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbShowSeatAllocation" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkPreviewSeats" ForeColor="Blue" ToolTip="Preview Seats" runat="server"
                                                                    OnClientClick="return lnkPreviewSeats_OnClientClick(this);" Text="Preview Seats" OnClick="lnkPreviewSeats_Click"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle Width="35px" />
                                                            <ItemStyle Width="35px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Transport - {0}?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwTransport" runat="server" Modal="true" VisibleOnPageLoad="false"
                                                Behaviors="Move,Close" Width="520px" Height="185px" KeepInScreenBounds="true"
                                                VisibleStatusbar="false">
                                                <ContentTemplate>
                                                    <table>
                                                        <tr>
                                                            <td valign="top" width="40px" align="left">
                                                                <asp:Label ID="lbltransportName" runat="server" Text="Name"></asp:Label>
                                                            </td>
                                                            <td valign="top" width="500px" align="left" colspan="3">
                                                                <telerik:RadTextBox ID="rtbTransportName" runat="server" TabIndex="10" Width="340px"
                                                                    MaxLength="40" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblNameVal" runat="server" ForeColor="Red" Text="*">
                                                                </asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvName" runat="server" Display="Dynamic"
                                                                    ErrorMessage="Please enter Name" ForeColor="red" ValidationGroup="vgTransport"
                                                                    ControlToValidate="rtbTransportName">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td valign="top" width="40px" align="left">
                                                                <asp:Label ID="lblTransportType" runat="server" Text="Type"></asp:Label>
                                                            </td>
                                                            <td valign="top" width="90px" align="left">
                                                                <telerik:RadComboBox ID="rcbTransportType" runat="server" SkinID="NoBold" AppendDataBoundItems="true" AutoPostBack="false"
                                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" EmptyMessage="Select" HighlightTemplatedItems="true"
                                                                    Width="140px" TabIndex="11" DropDownWidth="100px" Height="50px"
                                                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="FLIGHT" Value="FLIGHT" />
                                                                        <telerik:RadComboBoxItem Text="BUS" Value="BUS" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblTransporttypeVal" runat="server" Text="*" ForeColor="red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbTransportType"
                                                                    Display="Dynamic" ErrorMessage="Please select Type " ForeColor="red" ValidationGroup="vgTransport"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td valign="top" align="left" style="white-space: nowrap" width="20px">
                                                                <asp:Label ID="lblSeatAllocation" runat="server" Text=" Show Seat Allocation?"></asp:Label>
                                                            </td>
                                                            <td valign="top" align="left" width="20px">
                                                                <asp:CheckBox ID="cbShowSeat" runat="server" TabIndex="12" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="100%">
                                                        <tr align="center">
                                                            <td>
                                                                <telerik:RadButton ID="rbTransportSave" runat="server" Text="Save" AutoPostBack="false"
                                                                    TabIndex="12" ToolTip="Save " OnClientClicking="rbSave_OnClientClicking" Width="70px" Style="text-align: center;">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbTransportCancel" runat="server" Text="Cancel " AutoPostBack="false"
                                                                    TabIndex="13" ToolTip="Cancel" OnClientClicked="rbCancel_OnClientClicked" Width="70px">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 100%; vertical-align: top">
                                            <telerik:RadGrid ID="rgTransportSetupDtl" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="5"
                                                AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true" Width="100%"
                                                AllowFilteringByColumn="true" HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true"
                                                OnKeyDown="rgTransportSetupDtl_OnKeyDown(this,event);">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                    <ClientEvents OnGridCreated="rgTransportSetupDtl_OnGridCreated" OnCommand="rgTransportSetupDtl_OnCommand"
                                                        OnRowDataBound="rgTransportSetupDtl_OnRowDataBound"
                                                        OnBatchEditOpened="rgTransportSetupDtl_OnBatchEditOpened" OnBatchEditClosed="rgTransportSetupDtl_OnBatchEditClosed"
                                                        OnBatchEditCellValueChanged="rgTransportSetupDtl_OnBatchEditCellValueChanged" />
                                                </ClientSettings>
                                                <MasterTableView ClientDataKeyNames="tran_set_dtl_id, tran_set_hdr_id" AutoGenerateColumns="false"
                                                    AllowSorting="true" CommandItemDisplay="Top" EditMode="Batch" AllowMultiColumnSorting="true">
                                                    <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 10px" valign="top">
                                                                    <asp:ImageButton ID="imgAddTransSetupDtl" runat="server" ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert"
                                                                        ToolTip="Add Transport Setup Detail" OnClientClick="return AddTransportSetup_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap; width: 90px" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTransSetupDtl" runat="server" CommandName="InitInsert"
                                                                        Text="Add Transport Setup Detail" ToolTip="Add Transport Setup Detail" SkinID="NoBold"
                                                                        OnClientClick="return AddTransportSetup_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 10px; white-space: nowrap;" valign="top">
                                                                    <asp:ImageButton ID="imgSaveChanges" runat="server" CausesValidation="true" ImageUrl="~/Picture/Save.gif"
                                                                        ToolTip="Save changes" OnClientClick="return ibSaveChanges_OnClientClick (this);" />
                                                                </td>
                                                                <td style="white-space: nowrap; width: 75px;" valign="top">
                                                                    <asp:LinkButton ID="lnkSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick (this);"
                                                                        CausesValidation="true" ToolTip="Save changes"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 10px; white-space: nowrap;" valign="top">
                                                                    <asp:ImageButton ID="imgCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                        ToolTip="Cancel changes" OnClientClick="return ibTransCancelChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td align="left" style="white-space: nowrap;" valign="top">
                                                                    <asp:LinkButton ID="lnkCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibTransCancelChanges_OnClientClick(this);"
                                                                        ToolTip="Cancel changes">
                                                                    </asp:LinkButton>
                                                                    <telerik:RadButton ID="rbTransSetupDtls" runat="server" Text="Get Transport Setup Details (F8)"
                                                                        OnClientClicking="rbTransSetupDtls_OnClientClicking" AutoPostBack="false">
                                                                    </telerik:RadButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkTransSetupDtlsClearFilter" runat="server" Text="Clear Filter" CommandName="Clear Filter"
                                                                        OnClientClick="return lnkTransSetupDtlsClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkTransSetupDtlsShowFilter" runat="server" Text="Hide Filter" CommandName="Hide Filter"
                                                                        OnClientClick="return lnkTransSetupDtlsShowFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="10px" style="white-space: nowrap; padding-right: 7px" valign="top">
                                                                    <asp:ImageButton ID="imgRefreshDtl" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <ColumnGroups>
                                                        <telerik:GridColumnGroup HeaderText="Image" Name="Image" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-Font-Bold="true">
                                                        </telerik:GridColumnGroup>
                                                        <telerik:GridColumnGroup HeaderText="Padding" Name="Padding" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-Font-Bold="true">
                                                        </telerik:GridColumnGroup>
                                                        <telerik:GridColumnGroup HeaderText="External Image" Name="External Image" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-Font-Bold="true">
                                                        </telerik:GridColumnGroup>
                                                    </ColumnGroups>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn UniqueName="row_seq" HeaderText="Row Seq" SortExpression="row_seq" DataField="row_seq"
                                                            HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" FilterControlWidth="50%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter row_seq column" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblRowSeq" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbRowSeq" runat="server" Width="40px" MaxLength="10" NumberFormat-DecimalDigits="0"
                                                                    onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFRowSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvRowSeq" runat="server" ControlToValidate="rntbRowSeq" ForeColor="Red"
                                                                    Display="Dynamic" ValidationGroup="ValidateTransSetupDtl" ErrorMessage="Please enter RowSeq">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= row_seq #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Allow?" UniqueName="allow_flag" SortExpression="allow_flag" DataField="allow_flag"
                                                            HeaderStyle-Font-Bold="true" FilterControlWidth="60%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter allow_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbAllowFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("allow_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbAllowFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbAllowFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbAllowFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("allow_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("allow_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbAllowFlag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbAllowFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbAllowFlag" runat="server" CssClass="SmallCheckbox" />
                                                            </EditItemTemplate>
                                                            <HeaderStyle Width="75px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="75px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Image Type" UniqueName="image_type" SortExpression="image_type"
                                                            DataField="image_type" FilterControlAltText="Filter image_type Column" FilterControlWidth="70%"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblImgType" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbImgType" runat="server" Style="text-transform: uppercase;"
                                                                    Width="125px" MaxLength="30" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblRFImgType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvImgType" runat="server" ControlToValidate="rtbImgType" ForeColor="Red"
                                                                    Display="Dynamic" ValidationGroup="ValidateTransSetupDtl" ErrorMessage="Please enter ImageType"
                                                                    ValidateEmptyText="true">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= image_type #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="170px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="170px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Seat Row" UniqueName="seat_row" SortExpression="seat_row"
                                                            DataField="seat_row" FilterControlWidth="50%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter seat_row column" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSeatRow" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSeatRow" runat="server" Width="40px" MaxLength="30" AutoPostBack="false"
                                                                    onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= seat_row #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Seat Col" UniqueName="seat_col" SortExpression="seat_col"
                                                            DataField="seat_col" FilterControlWidth="50%" CurrentFilterFunction="StartsWith"
                                                            FilterControlAltText="Filter seat_col column" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSeatCol" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSeatCol" runat="server" Style="text-transform: uppercase;"
                                                                    Width="40px" MaxLength="30" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= seat_col #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="60px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Width" UniqueName="image_width" SortExpression="image_width"
                                                            DataField="image_width" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter image_width column" AutoPostBackOnFilter="true" ColumnGroupName="Image">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblImgWidth" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbImgWidth" runat="server" MaxLength="10" NumberFormat-DecimalDigits="0"
                                                                    Width="45px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFImgWidth" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvImgWidth" runat="server" ControlToValidate="rtbImgWidth" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Image Width">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= image_width #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Height" UniqueName="image_height" SortExpression="image_height"
                                                            DataField="image_height" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter image_height column" AutoPostBackOnFilter="true" ColumnGroupName="Image">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblImgHeight" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbImgHeight" runat="server" MaxLength="10" NumberFormat-DecimalDigits="0"
                                                                    Width="45px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFImgHeight" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvImgHeight" runat="server" ControlToValidate="rtbImgHeight" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Image Height">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= image_height #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Left" UniqueName="padding_left" SortExpression="padding_left"
                                                            DataField="padding_left" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter padding_left column" AutoPostBackOnFilter="true" ColumnGroupName="Padding">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPaddingLeft" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbPaddingLeft" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0"
                                                                    Width="45px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFPaddingLeft" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvPaddingLeft" runat="server" ControlToValidate="rtbPaddingLeft" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Padding Left">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= padding_left #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Right" UniqueName="padding_right" SortExpression="padding_right"
                                                            DataField="padding_right" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter padding_right column" AutoPostBackOnFilter="true" ColumnGroupName="Padding">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPaddingRight" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbPaddingRight" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0"
                                                                    Width="45px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFPaddingRight" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvPaddingRight" runat="server" ControlToValidate="rtbPaddingRight" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Padding Right">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= padding_right #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Top" UniqueName="padding_top" SortExpression="padding_top"
                                                            DataField="padding_top" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter padding_top column" AutoPostBackOnFilter="true" ColumnGroupName="Padding">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPaddingTop" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbPaddingTop" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0"
                                                                    Width="45px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFPaddingTop" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvPaddingTop" runat="server" ControlToValidate="rtbPaddingTop" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Padding Top">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= padding_top #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Bottom" UniqueName="padding_bottom" SortExpression="padding_bottom"
                                                            DataField="padding_bottom" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter padding_bottom column" AutoPostBackOnFilter="true" ColumnGroupName="Padding">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPaddingBottom" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbPaddingBottom" runat="server" MaxLength="5" NumberFormat-DecimalDigits="0"
                                                                    Width="45px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFPaddingBottom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvPaddingBottom" runat="server" ControlToValidate="rtbPaddingBottom" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Padding Bottom">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= padding_bottom #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Section" UniqueName="section" SortExpression="section"
                                                            DataField="section" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                            FilterControlAltText="Filter section column" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSection" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbSection" runat="server" Style="text-transform: uppercase;"
                                                                    Width="102px" MaxLength="20" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblRFSection" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvSection" runat="server" ControlToValidate="rtbSection" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Section">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= section #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="140px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="140px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="External Left Image" UniqueName="external_left_image" SortExpression="external_left_image"
                                                            DataField="external_left_image" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                            FilterControlAltText="Filter external_left_image column" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbExtLeftImgFilter" runat="server" Width="140px" MarkFirstMatch="true"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("external_left_image").CurrentFilterValue %>'
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientSelectedIndexChanged="rcbExtLeftImgFilter_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BUS-WHEEL" Value="BUS-WHEEL" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-LEFT" Value="TOP-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-RIGHT" Value="TOP-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-LEFT" Value="BOTTOM-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-RIGHT" Value="BOTTOM-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="RECTANGLE" Value="RECTANGLE" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="WHITERECTANGLE" Value="WHITERECTANGLE" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbExtLeftImgFilter" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbExtLeftImgFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("external_left_image", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("external_left_image", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbExtLeftImg" runat="server" Filter="StartsWith" Width="135px" EmptyMessage=""
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                    EnableLoadOnDemand="True" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                    OnClientDropDownClosed="rcbExtLeftImg_OnClientDropDownClosed">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="BUS-WHEEL" Value="BUS-WHEEL" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-LEFT" Value="TOP-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-RIGHT" Value="TOP-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-LEFT" Value="BOTTOM-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-RIGHT" Value="BOTTOM-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="RECTANGLE" Value="RECTANGLE" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="WHITERECTANGLE" Value="WHITERECTANGLE" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= external_left_image #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="165px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="165px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="External Right Image" UniqueName="external_right_image" SortExpression="external_right_image"
                                                            DataField="external_right_image" FilterControlWidth="60%" CurrentFilterFunction="StartsWith"
                                                            FilterControlAltText="Filter external_right_image column" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbExtRightImgFilter" runat="server" Width="140px" MarkFirstMatch="true"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("external_right_image").CurrentFilterValue %>'
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientSelectedIndexChanged="rcbExtRightImgFilter_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BUS-WHEEL" Value="BUS-WHEEL" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-LEFT" Value="TOP-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-RIGHT" Value="TOP-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-LEFT" Value="BOTTOM-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-RIGHT" Value="BOTTOM-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="RECTANGLE" Value="RECTANGLE" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="WHITERECTANGLE" Value="WHITERECTANGLE" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rcbExtRightImgFilter_OnClientSelectedIndexChanged" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbExtRightImgFilter_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("external_right_image", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("external_right_image", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbExtRightImg" runat="server" Filter="StartsWith" Width="135px" EmptyMessage=""
                                                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                                    EnableLoadOnDemand="True" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                    OnClientDropDownClosed="rcbExtRightImg_OnClientDropDownClosed">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="BUS-WHEEL" Value="BUS-WHEEL" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-LEFT" Value="TOP-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TOP-WING-RIGHT" Value="TOP-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-LEFT" Value="BOTTOM-WING-LEFT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BOTTOM-WING-RIGHT" Value="BOTTOM-WING-RIGHT" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="RECTANGLE" Value="RECTANGLE" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="WHITERECTANGLE" Value="WHITERECTANGLE" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= external_right_image #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="165px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="165px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Width" UniqueName="external_image_width" SortExpression="external_image_width"
                                                            DataField="external_image_width" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter external_image_width column" AutoPostBackOnFilter="true" ColumnGroupName="External Image">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblExtImageWidth" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbExtImgWidth" runat="server" MaxLength="10" NumberFormat-DecimalDigits="0"
                                                                    Width="55px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= external_image_width #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Height" UniqueName="external_image_height" SortExpression="external_image_height"
                                                            DataField="external_image_height" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter external_image_height column" AutoPostBackOnFilter="true" ColumnGroupName="External Image">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblExtImageHeight" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbExtImageHeight" runat="server" MaxLength="10" NumberFormat-DecimalDigits="0"
                                                                    Width="55px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" IncrementSettings-InterceptArrowKeys="false"
                                                                    IncrementSettings-InterceptMouseWheel="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadNumericTextBox>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= external_image_height #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Sort Seq" UniqueName="sort_seq" SortExpression="sort_seq"
                                                            DataField="sort_seq" FilterControlWidth="60%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter sort_seq column" AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblSortSeq" runat="server" SkinID="NoBold">
                                                                </asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rtbSortSeq" runat="server" MaxLength="4" NumberFormat-DecimalDigits="0"
                                                                    Width="60px" AutoPostBack="false" onkeydown="PreventBackSpaceTemp(this,event);" NumberFormat-GroupSeparator=""
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblRFSortSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvSortSeq" runat="server" ControlToValidate="rtbSortSeq" ForeColor="Red"
                                                                    ValidationGroup="ValidateTransSetupDtl" Display="Dynamic" ErrorMessage="Please enter Sort Seq">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= sort_seq #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Show in report?" UniqueName="show_in_report_flag" SortExpression="show_in_report_flag" DataField="show_in_report_flag"
                                                            HeaderStyle-Font-Bold="true" FilterControlWidth="60%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter show_in_report_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbShowInReportFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("show_in_report_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbShowInReportFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbShowInReportFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbShowInReportFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("show_in_report_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("show_in_report_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbShowInReportFlag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbShowInReportFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbShowInReportFlag" runat="server" CssClass="SmallCheckbox" />
                                                            </EditItemTemplate>
                                                            <HeaderStyle Width="75px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="75px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Show in screen?" UniqueName="show_in_screen_flag" SortExpression="show_in_screen_flag" DataField="show_in_screen_flag"
                                                            HeaderStyle-Font-Bold="true" FilterControlWidth="60%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter show_in_screen_flag column"
                                                            AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbShowInScreenFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("show_in_screen_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbShowInScreenFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbShowInScreenFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbShowInScreenFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("show_in_screen_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("show_in_screen_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbShowInScreenFlag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="return cbShowInScreenFlag_onkeydown(this,event)" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbShowInScreenFlag" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbShowInScreenFlag" runat="server" CssClass="SmallCheckbox" onkeydown="return cbShowInScreenFlag_onkeydown(this,event);" />
                                                            </EditItemTemplate>
                                                            <HeaderStyle Width="75px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle Width="75px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                            ConfirmTextFormatString="Are you sure you want to delete this Transport Setup Dtl - {0}?"
                                                            ConfirmText="Are you sure you want to delete?">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwucFlight" runat="server" Modal="true" VisibleOnPageLoad="false"
                                                Behaviors="Move,Close" Width="500px" Height="640px" KeepInScreenBounds="true"
                                                VisibleStatusbar="false" OnClientClose="rwucFlight_OnClientClose">
                                                <ContentTemplate>
                                                    <table id="tblUCFlight" runat="server" width="100%">
                                                        <tr align="center">
                                                            <td>
                                                                <UC:ucFlight ID="ucFlight" runat="server" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadListBox ID="rlbTransSetup" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                            <telerik:RadListBox ID="rlbTransSetupDelete" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvInjProgress" runat="server" Width="100%">
                                <table id="tblInjProgress" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgInjProgress" runat="server" AutoGenerateColumns="false" GridLines="None"
                                                HeaderStyle-Font-Bold="true" Width="70%" AllowFilteringByColumn="false" AllowSorting="true"
                                                DataSourceID="sdsInjProgress">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ValidationSettings ValidationGroup="vgInjProg" EnableValidation="true" />
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <ClientEvents OnGridCreated="rgInjProgress_OnGridCreated" OnCommand="rgInjProgress_OnCommand" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                                                    <Selecting AllowRowSelect="True" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true"
                                                    DataKeyNames="inj_pro_id,inj_prog_description,inj_prog_disp_seq,inj_prog_display">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemSettings AddNewRecordText="Add Injury Progress" />
                                                    <CommandItemTemplate>
                                                        <table id="tblInjuryProgress" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewInjProgdButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" ToolTip="Add Injury Progress" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkInjProgressInsert" runat="server" Text="Add Injury Progress"
                                                                        CommandName="InitInsert" SkinID="NoBold">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkInjProgressClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkInjProgressShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                            CancelText="Cancel" UniqueName="EditInjProg">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                                            <HeaderStyle Width="5%" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Description" DataField="inj_prog_description"
                                                            HeaderStyle-Font-Bold="true" UniqueName="inj_prog_description" HeaderStyle-HorizontalAlign="Center"
                                                            SortExpression="inj_prog_description" HeaderStyle-Width="40%" ItemStyle-Width="40%"
                                                            FilterControlWidth="90%" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter inj_prog_description column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblInjProgress" runat="server" SkinID="NoBold" Width="100%" Text='<%# Bind("inj_prog_description") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbInjProgDesc" Text='<%# Bind("inj_prog_description") %>' TabIndex="1"
                                                                    runat="server" Width="100%" AutoPostBack="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblInjProgDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvInjProgDesc" runat="server" ControlToValidate="rtbInjProgDesc"
                                                                    ValidationGroup="vgInjProg" ForeColor="Red" ErrorMessage=" <br/> Please enter description"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Display Sequence" DataField="inj_prog_disp_seq"
                                                            HeaderStyle-Font-Bold="true" UniqueName="inj_prog_disp_seq" HeaderStyle-HorizontalAlign="Center"
                                                            SortExpression="inj_prog_disp_seq" HeaderStyle-Width="10%" ItemStyle-Width="10%"
                                                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" FilterControlAltText="Filter inj_prog_disp_seq column"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblInjProgSeq" runat="server" SkinID="NoBold" Width="20px" Text='<%# Bind("inj_prog_disp_seq") %>'></asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadNumericTextBox ID="rntbInjProgSeq" runat="server" Text='<%# Bind("inj_prog_disp_seq") %>'
                                                                    Style="text-align: right" MaxLength="3" Width="50%" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="0"
                                                                    NumberFormat-GroupSeparator="">
                                                                </telerik:RadNumericTextBox>
                                                                <asp:Label ID="lblInjProgSeqNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <asp:RequiredFieldValidator ID="rfvInjProgSeq" runat="server" ControlToValidate="rntbInjProgSeq"
                                                                    ValidationGroup="vgInjProg" ForeColor="Red" ErrorMessage=" <br/> Please enter sequence<br/> number"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Display?" DataField="inj_prog_display" HeaderStyle-Font-Bold="true"
                                                            UniqueName="inj_prog_display" HeaderStyle-HorizontalAlign="Center" SortExpression="inj_prog_display"
                                                            HeaderStyle-Width="10%" ItemStyle-Width="10%" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                                            FilterControlAltText="Filter inj_prog_display column" AutoPostBackOnFilter="true">
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbInjProgDisp" Width="100%" MarkFirstMatch="true" runat="server"
                                                                    Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("inj_prog_display").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbInjProgDisp_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbInjProgDispFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbInjProgDisp_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("inj_prog_display", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("inj_prog_display", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbInjProgDisplayFlag" runat="server" Enabled="False" Width="20px"
                                                                    Checked='<%# IIf(Eval("inj_prog_display") = "Y", "True", "False") %>' />
                                                            </ItemTemplate>
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="cbdisplayflag" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);" Checked="true" />
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:CheckBox ID="cbdisplayflag" runat="server" TabIndex="3"
                                                                    Checked='<%# If(Eval("inj_prog_display") Is DBNull.Value, "False", IIf(Eval("inj_prog_display") = "Y", "True", "False")) %>' />
                                                            </EditItemTemplate>
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteInjProg"
                                                            ConfirmTextFormatString="Are you sure you want to delete this injury progress - {0}?"
                                                            ConfirmTextFields="inj_prog_description">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5%" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsInjProgress" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT 
                                                                                             inj_pro_id                  inj_pro_id
                                                                                             , description               inj_prog_description
                                                                                             ,  display_sequence         inj_prog_disp_seq
                                                                                             , display_flag              inj_prog_display
                                                                                 FROM
                                                                                            injury_progress
                                                                                 ORDER BY
                                                                                            display_sequence "></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvTreatmentMedicalCodes" runat="server" Width="100%">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <table id="tblTreatmentMedicalCodes" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgTreatmentMedicalCodes" DataSourceID="sdsTreatmentMedicalCodes"
                                                            runat="server" CellSpacing="0" Width="70%" AllowAutomaticInserts="false" AllowAutomaticUpdates="false"
                                                            AllowFilteringByColumn="false" AllowSorting="True">
                                                            <ValidationSettings ValidationGroup="vgTreatmentMedicalCodes" EnableValidation="true" />
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <ClientSettings>
                                                                <ClientEvents OnGridCreated="rgTreatmentMedicalCodes_OnGridCreated" OnCommand="rgTreatmentMedicalCodes_OnCommand" />
                                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                                                <Selecting AllowRowSelect="True" />
                                                            </ClientSettings>
                                                            <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                                                DataKeyNames="trmtMedCodeId, cptCode, trmtDesc, trmtBased" AllowMultiColumnSorting="true">
                                                                <NoRecordsTemplate>
                                                                    <div style="text-align: center">
                                                                        No records to display
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <CommandItemSettings AddNewRecordText="Add TreatmentMedicalCodes" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblTreatmentMedicalCodescmd" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="AddNewRecordButton" Text="Add TreatmentMedicalCodes" runat="server"
                                                                                    ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add TreatmentMedicalCodes" CommandName="InitInsert" />
                                                                            </td>
                                                                            <td>
                                                                                <asp:LinkButton ID="lnkTreatmentMedicalCodes" runat="server" Text="Add Treatment Medical Codes"
                                                                                    ToolTip="Add Treatment Medical Codes" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkTrmntFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkTrmntShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                        CancelText="Cancel" UniqueName="EditCommandColumn">
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                                                        <HeaderStyle Width="5%" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="cptCode" HeaderText="CPT Code" UniqueName="cptCode"
                                                                        SortExpression="cptCode" FilterControlWidth="50%" CurrentFilterFunction="StartsWith"
                                                                        FilterControlAltText="Filter cptCode column" AutoPostBackOnFilter="true" HeaderStyle-Width="10%">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblCPTCode" Text='<%# Bind("cptCode") %>' SkinID="NoBold" runat="server"
                                                                                Width="40%">
                                                                            </asp:Label>
                                                                        </ItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbCPTCode" Text='<%# Bind("cptCode") %>' runat="server"
                                                                                Width="100%" AutoPostBack="false" Style="text-transform: uppercase" MaxLength="10"
                                                                                TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblCPTCode" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                            <asp:RequiredFieldValidator ID="rfvCPTCode" runat="server" ControlToValidate="rtbCPTCode"
                                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgTreatmentMedicalCodes" ErrorMessage=" <br/> Please enter </br>CPT code">
                                                                            </asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" Wrap="false" />
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="center" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="trmtDesc" HeaderText="Description" UniqueName="trmtDesc"
                                                                        SortExpression="trmtDesc" FilterControlWidth="90%" CurrentFilterFunction="StartsWith"
                                                                        FilterControlAltText="Filter trmtDesc column" AutoPostBackOnFilter="true">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblDescription" Text='<%# Bind("trmtDesc") %>' SkinID="NoBold"
                                                                                runat="server" Width="90px">
                                                                            </asp:Label>
                                                                        </ItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbDescription" Text='<%# Bind("trmtDesc") %>' runat="server"
                                                                                Width="90%" AutoPostBack="false" Style="text-transform: uppercase" MaxLength="255" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblDescription" runat="server" Text=" *" ForeColor="Red"></asp:Label>
                                                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                                ForeColor="Red" Display="Dynamic" ErrorMessage=" <br/> Please enter description" ValidationGroup="vgTreatmentMedicalCodes"> 
                                                                            </asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" Wrap="false" />
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="center" VerticalAlign="Top" Width="60%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="trmtBased" FilterControlAltText="Filter trmtBased column"
                                                                        HeaderText="Treatment Base" SortExpression="trmtBased" UniqueName="trmtBased"
                                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbTreatmentBase" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("trmtBased").CurrentFilterValue %>'
                                                                                Width="60%" MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                                OnClientKeyPressing="rcbTreatmentBase_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbTreatmentBase_OnClientSelectedIndexChanged">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="All" Value="All" />
                                                                                    <telerik:RadComboBoxItem Value="UNIT" Text="UNIT" />
                                                                                    <telerik:RadComboBoxItem Value="TIME" Text="TIME" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbTreatmentBase" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbTreatmentBase_OnClientSelectedIndexChanged(sender, args) {
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            tableView.filter("trmtBased", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("trmtBased", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbETTreatmentBase" runat="server" DataTextField="trmtBased"
                                                                                EmptyMessage="Select" DataValueField="trmtBased" Width="55%" TabIndex="3"
                                                                                HighlightTemplatedItems="true" MarkFirstMatch="true" SelectedValue='<%# Bind("trmtBased") %>'
                                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbTreatmentBase_OnClientKeyPressing">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Value="UNIT" Text="UNIT" />
                                                                                    <telerik:RadComboBoxItem Value="TIME" Text="TIME" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblrfVETTreatmentBase" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <asp:RequiredFieldValidator ID="rfVETTreatmentBase" runat="server" ControlToValidate="rcbETTreatmentBase"
                                                                                Display="Dynamic" ErrorMessage="</br>Please select a </br> Treatment Base" ForeColor="Red"
                                                                                ValidationGroup="vgTreatmentMedicalCodes"></asp:RequiredFieldValidator>
                                                                            <asp:Label ID="lblITTreatmentBase" runat="server"
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblITTreatmentBase" runat="server" Text='<%# Eval("trmtBased") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Font-Bold="true" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="30%" />
                                                                    </telerik:GridTemplateColumn>

                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                                        ConfirmTextFormatString="Are you sure you want to delete this Treatment Medical Code - {0}?">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="5%" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:SqlDataSource ID="sdsTreatmentMedicalCodes" runat="server" ProviderName="System.Data.OracleClient"
                                                            SelectCommand="SELECT
                                                                                                trmt_med_cod_id         trmtMedCodeId
                                                                                                ,cpt_code               cptCode
                                                                                                ,description            trmtDesc
                                                                                                ,treatment_based        trmtBased
                                                                                    FROM
                                                                                                TREATMENT_MEDICAL_CODES
                                                                                    ORDER BY
                                                                                                CPT_CODE"></asp:SqlDataSource>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfSaveChanges" runat="server" />
                        <asp:HiddenField ID="hfTransportSetup" runat="server" />
                        <asp:HiddenField ID="hfTransportName" runat="server" />
                        <asp:HiddenField ID="hfTranSetHdrId" runat="server" />
                        <asp:HiddenField ID="hftranSetHdrIdToSelect" runat="server" />                       
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
