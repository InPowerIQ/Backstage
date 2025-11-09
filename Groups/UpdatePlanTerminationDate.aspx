<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpdatePlanTerminationDate.aspx.vb"
    Inherits="Groups_UpdatePlanTerminationDate" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPlanSearch.ascx" TagName="ucPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPlnTermDate" runat="server">
    <telerik:RadScriptManager ID="rsmPlnTermDate" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPlnTermDate" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPlnTermDate" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPlanTermDate">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPlanTermDate" LoadingPanelID="ralpPlnTermDate" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPlnTermDate" runat="server">
        <script type="text/javascript">
            var browserWinHeight, alertFlag = "YES";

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
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    BindEmptyParticipantGrid();
                }
            }

            function imgbtnFind_OnClientClick(sender) {
                ucSearchGroup("", "Y");
                return false;
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
            }

            function rcbComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    BindGroups(sender.get_value());
                    $find("<%= rcbGroup.ClientID%>").clearItems();
                    $find("<%= rcbGroup.ClientID%>").clearSelection();
                    $find("<%= rcbGroup.ClientID%>").set_value("");
                    $find("<%= rcbGroup.ClientID%>").set_text("");
                    $find("<%= rtbGrpName.ClientID%>").set_value("");
                    document.getElementById("<%= cbSchFlag.ClientID%>").checked = false;
                    document.getElementById("<%= cbK12.ClientID%>").checked = false;
                    document.getElementById("<%= cbCorpFlag.ClientID%>").checked = false;
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = "";
                    BindEmptyControls();
                    BindEmptyParticipantGrid();
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "") {
                    BindGroups(sender.get_value());
                }
                else {
                    $find("<%= rcbGroup.ClientID%>").clearItems();
                    $find("<%= rcbGroup.ClientID%>").clearSelection();
                    $find("<%= rcbGroup.ClientID%>").set_value("");
                    $find("<%= rcbGroup.ClientID%>").set_text("");
                    $find("<%= rtbGrpName.ClientID%>").set_value("");
                    document.getElementById("<%= cbSchFlag.ClientID%>").checked = false;
                    document.getElementById("<%= cbK12.ClientID%>").checked = false;
                    document.getElementById("<%= cbCorpFlag.ClientID%>").checked = false;
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = "";
                    BindEmptyControls();
                    BindEmptyParticipantGrid();
                }
            }

            function rcbcombobox_OnClientItemsRequested(sender, args) {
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
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }
            }

            function ucSearchGroupResult(grpNum, grpID, ACAReport, GroupName, context) {
                $find("<%= rcbGroup.ClientID%>").clearItems();
                $find("<%= rcbGroup.ClientID%>").clearSelection();
                BindGroups(grpID);
            }

            function BindGroups(grpID) {
                $find("<%= ralpPlnTermDate.ClientID %>").show("<%= tblPlanTermDate.ClientID%>");
                PageMethods.GetGroups(grpID, GetGroupSuccess, GetGroupFailure);
                return false;
            }

            function GetGroupSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = result.split("|")[1];
                    $find("<%= rcbGroup.ClientID%>").set_value(result.split("|")[1]);
                    $find("<%= rcbGroup.ClientID%>").set_text(result.split("|")[2]);
                    $find("<%= rtbGrpName.ClientID%>").set_value(result.split("|")[3]);
                    if (result.split("|")[4] == "Y")
                        document.getElementById("<%= cbSchFlag.ClientID%>").checked = true;
                    else
                        document.getElementById("<%= cbSchFlag.ClientID%>").checked = false;
                    if (result.split("|")[5] == "Y")
                        document.getElementById("<%= cbK12.ClientID%>").checked = true;
                    else
                        document.getElementById("<%= cbK12.ClientID%>").checked = false;
                    if (result.split("|")[6] == "Y")
                        document.getElementById("<%= cbCorpFlag.ClientID%>").checked = true;
                    else
                        document.getElementById("<%= cbCorpFlag.ClientID%>").checked = false;
                }
                else {
                    alert(result[0].ErrMsg);
                }
                $find("<%= ralpPlnTermDate.ClientID %>").hide("<%= tblPlanTermDate.ClientID%>");
            }

            function GetGroupFailure(result) {
                alert(result.get_message());
            }

            function Resizewindow() {
                browserWinHeight = document.body.clientHeight;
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
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function imgPlnFind_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                }
                else {
                    document.getElementById("<%= ucPlanSearch.ClientID %>" + "_hfPlanSeaGrpID").value = document.getElementById("<%= hfSelGrpID.ClientID%>").value;
                    ucPlanSearch("");
                }
                return false;
            }

            function ucPlanSearchReturn(GridCtrlID, PlnID, PlanNum, PlanEff, PlanTerm, Desc, PlanFunding, cbNotBillValue, EmpSalaryFlag) {
                $find("<%= rcbPlans.ClientID%>").clearItems();
                $find("<%= rcbPlans.ClientID%>").clearSelection();
                BindPlan(PlnID);
            }

            function rcbPlans_OnClientDropDownOpening(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rcbPlans_OnClientItemsRequesting(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
                else {
                    args.get_context()["GrpID"] = document.getElementById("<%= hfSelGrpID.ClientID%>").value;
                    args.get_context()["matchStr"] = sender.get_text();
                }
            }

            function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    BindPlan(sender.get_value());
                    BindEmptyControls();
                    BindEmptyParticipantGrid();
                }
            }

            function rcbPlans_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "") {
                    BindPlan(sender.get_value());
                }
                else {
                    BindEmptyControls();
                    BindEmptyParticipantGrid();
                }
            }

            function BindEmptyControls() {
                $find("<%= rcbPlans.ClientID%>").clearItems();
                $find("<%= rcbPlans.ClientID%>").clearSelection();
                $find("<%= rcbPlans.ClientID%>").set_value("");
                $find("<%= rcbPlans.ClientID%>").set_text("");
                $find("<%= rtbPlnDesc.ClientID%>").set_value("");
                document.getElementById("<%= hfSelPlnID.ClientID%>").value = "";
                $find("<%= rtbPlnTypCode.ClientID%>").set_value("");
                $find("<%= rtbPlnFunTyp.ClientID%>").set_value("");
                $find("<%= rtbRateType.ClientID%>").set_value("");
                $find("<%= rdpEffDate.ClientID%>").set_selectedDate(null);
                $find("<%= rdpTermDate.ClientID%>").set_selectedDate(null);
            }

            function BindPlan(PlnID) {
                $find("<%= ralpPlnTermDate.ClientID %>").show("<%= tblPlanTermDate.ClientID%>");
                PageMethods.GetPlans(PlnID, GetPlanSuccess, GetPlanFailure);
                return false;
            }

            function GetPlanSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfSelPlnID.ClientID%>").value = result.split("|")[1];
                    $find("<%= rcbPlans.ClientID%>").set_value(result.split("|")[1]);
                    $find("<%= rcbPlans.ClientID%>").set_text(result.split("|")[3]);
                    $find("<%= rtbPlnDesc.ClientID%>").set_value(result.split("|")[4]);
                    $find("<%= rtbPlnTypCode.ClientID%>").set_value(result.split("|")[2]);
                    $find("<%= rtbPlnFunTyp.ClientID%>").set_value(result.split("|")[5]);
                    $find("<%= rtbRateType.ClientID%>").set_value(result.split("|")[6]);
                    $find("<%= rdpEffDate.ClientID%>").set_selectedDate(new Date(result.split("|")[7]));
                    $find("<%= rdpTermDate.ClientID%>").set_selectedDate(new Date(result.split("|")[8]));
                    BindPlnPrtGrid("");
                }
                else {
                    alert(result[0].ErrMsg);
                }
                $find("<%= ralpPlnTermDate.ClientID %>").hide("<%= tblPlanTermDate.ClientID%>");
            }

            function GetPlanFailure(result) {
                alert(result.get_message());
            }

            function rbSave_OnClientClicked(sender, args) {
                if (document.getElementById("<%= hfSelPlnID.ClientID%>").value == "") {
                    alert("Please select Plan");
                    return false;
                }
                else if ($telerik.findControl(document, "rdpTermDate").get_selectedDate() == null || $telerik.findControl(document, "rdpEffDate").get_selectedDate() == null) {
                    alert("Please enter Eff/Term Date");
                    return false;
                }
                else {
                    if (!confirm("Are you sure you want to update the Plan Dates ?")) {
                        return false;
                    }
                    else {
                        PageMethods.CalculatePeriod(new Date($telerik.findControl(document, "rdpTermDate").get_selectedDate()).format("dd-MMM-yyyy"), new Date($telerik.findControl(document, "rdpEffDate").get_selectedDate()).format("dd-MMM-yyyy"), CalculatePeriodSuccess, CalculatePeriodFailure);

                    }
                }
            }

            function CalculatePeriodSuccess(result) {
                if (result[0] == "SUCCESS") {
                    if (result[1] > 12) {
                        alert("Warning! You have created a plan that spans more than a year");
                    }
                    $find("<%= ralpPlnTermDate.ClientID %>").show("<%= tblPlanTermDate.ClientID%>");
                    PageMethods.UpdatePlan(document.getElementById("<%= hfSelPlnID.ClientID%>").value, new Date($telerik.findControl(document, "rdpTermDate").get_selectedDate()).format("dd-MMM-yyyy"), new Date ($telerik.findControl(document,"rdpEffDate").get_selectedDate()).format("dd-MMM-yyyy"), UpdatePlanSuccess, UpdatePlanFailure);
                }
                else {
                    alert(result[0]);
                    return false;
                }
            }

            function CalculatePeriodFailure(result) {
                alert(result.get_message());
            }

            function rbCancel_OnClientClicked(sender, args) {
                if (document.getElementById("<%= hfSelPlnID.ClientID%>").value == "") {
                    alert("Please select Plan");
                }
                else {
                    BindPlan(document.getElementById("<%= hfSelPlnID.ClientID%>").value);
                }
                return false;
            }

            function UpdatePlanSuccess(result) {
                $find("<%= ralpPlnTermDate.ClientID %>").hide("<%= tblPlanTermDate.ClientID%>");
                if (result.split("|")[0] != "ERROR") {
                    if (result == "SUCCESS") {
                        BindPlnPrtGrid("PlnSave");
                    }
                    else {
                        alert(result);
                    }
                }
                else {
                    alert(result.split("|")[1]);
                }
            }

            function UpdatePlanFailure(result) {
                alert(result.get_message());
            }

            function rbUpTermDate_OnClientClicking(sender, args) {
                if (!confirm("Are you sure you want to term all Participants as of '" + $find("<%= rdpTermDate.ClientID%>").get_selectedDate().format("dd-MMM-yy") + "'?")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpPlnTermDate.ClientID %>").show("<%= tblPlanTermDate.ClientID%>");
                    PageMethods.UpdatePlanPrt(document.getElementById("<%= hfSelPlnID.ClientID%>").value, $telerik.findControl(document, "rdpTermDate").get_selectedDate().format("dd-MMM-yyyy"), UpdatePlanPrtSuccess, UpdatePlanPrtFailure);
                }
            }

            function UpdatePlanPrtSuccess(result) {
                $find("<%= ralpPlnTermDate.ClientID %>").hide("<%= tblPlanTermDate.ClientID%>");
                if (result.split("|")[0] != "ERROR") {
                    if (result == "SUCCESS") {
                        BindPlnPrtGrid("");
                    }
                    else {
                        alert(result);
                    }
                }
                else {
                    alert(result.split("|")[1]);
                }
            }

            function UpdatePlanPrtFailure(result) {
                alert(result.get_message());
            }

            function rgParticipants_OnGridCreated(sender, args) {
                Resizewindow();
                var otherCtrlHt = 300;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.70;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rgParticipants_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort") {
                    if (document.getElementById("<%= hfSelPlnID.ClientID%>").value == "") {
                        alert("Please select Plan");
                    }
                    else {
                        BindPlnPrtGrid("");
                    }
                }
            }

            function BindEmptyParticipantGrid() {
                $find("<%= rbUpTermDate.ClientID%>").set_visible(false);
                var rgParticipants = $find("<%= rgParticipants.ClientID %>").get_masterTableView();
                rgParticipants.set_virtualItemCount(0);
                rgParticipants.set_dataSource(new Array());
                rgParticipants.dataBind();
                rgParticipants_OnGridCreated($find("<%= rgParticipants.ClientID %>"), '');
            }

            function BindPlnPrtGrid(button) {
                var masterTableView = $find("<%= rgParticipants.ClientID%>").get_masterTableView();
                $find("<%= ralpPlnTermDate.ClientID %>").show("<%= tblPlanTermDate.ClientID%>");
                PageMethods.GetPlanParticipant(document.getElementById("<%= hfSelPlnID.ClientID%>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), function GetPlanParticipantSuccess(PlnPrtList) {
                    var rgParticipants = $find("<%= rgParticipants.ClientID %>").get_masterTableView();
                    if (PlnPrtList.length > 0) {
                        if (PlnPrtList[0].ErrMsg == "SUCCESS") {
                            if (button == "PlnSave") {
                                alert("If you want to terminate the Participants, Please click 'Update Term Date' button");
                            }
                            $find("<%= rbUpTermDate.ClientID%>").set_visible(true);
                            rgParticipants.set_virtualItemCount(PlnPrtList[0].rows_count);
                            rgParticipants.set_dataSource(PlnPrtList);
                            rgParticipants.dataBind();
                            rgParticipants_OnGridCreated($find("<%= rgParticipants.ClientID %>"), '');
                            rgParticipants.selectItem(rgParticipants.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(PlnPrtList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyParticipantGrid();
                    }
                    $find("<%= ralpPlnTermDate.ClientID %>").hide("<%= tblPlanTermDate.ClientID%>");
                }, GetPlanParticipantFailure);
                return false;
            }

            function GetPlanParticipantFailure(result) {
                alert(result.get_message());
            }

            function imgPlnPrtRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelGrpID.ClientID %>").value == "") {
                    alert("Please select Group");
                    return false;
                }
                else if (document.getElementById("<%= hfSelPlnID.ClientID%>").value == "") {
                    alert("Please select Plan");
                    return false;
                }
                else {
                    BindPlnPrtGrid("");
                }
                return false;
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
        </script>
    </telerik:RadScriptBlock>
    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
    <UC:ucPlanSearch ID="ucPlanSearch" runat="server" />
    <asp:HiddenField ID="hfSelGrpID" runat="server" />
    <asp:HiddenField ID="hfSelPlnID" runat="server" />
    <table id="tblPlanTermDate" runat="server" style="table-layout: fixed;">
        <tr>
            <td>
                <fieldset style="width: 850px">
                    <table runat="server" style="table-layout: fixed">
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Group" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px"
                                    OnClientClick="return imgbtnFind_OnClientClick(this)" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                    TabIndex="1" Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbcombobox_OnClientItemsRequested" EnableTextSelection="true"
                                    OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" AutoPostBack="false"
                                    EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                    Filter="StartsWith">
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
                            </td>
                            <td valign="top" width="63px">
                                <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="300px" ReadOnly="true"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <asp:CheckBox ID="cbSchFlag" runat="server" Text="School?" Enabled="false" />
                                <asp:CheckBox ID="cbK12" runat="server" Text="K-12?" Enabled="false" />
                                <asp:CheckBox ID="cbCorpFlag" runat="server" Text="Corporate?" Enabled="false" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="imgPlnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Plan" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px"
                                    OnClientClick="return imgPlnFind_OnClientClick(this)" />
                            </td>
                            <td width="65px">
                                <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbPlans" runat="server" Width="150px" MarkFirstMatch="true"
                                    TabIndex="2" AllowCustomText="true" AppendDataBoundItems="true" DropDownWidth="630px"
                                    Filter="StartsWith" HighlightTemplatedItems="true" EmptyMessage="Select" Height="220px"
                                    EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbcombobox_OnClientItemsRequested"
                                    OnClientDropDownOpening="rcbPlans_OnClientDropDownOpening" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                    OnClientSelectedIndexChanged="rcbPlans_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPlans_OnClientDropDownClosed">
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetPlanDetails">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                    <asp:Label ID="lblHdrPlnNum" runat="server" Text="Pln Num"></asp:Label>
                                                </td>
                                                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                    <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                </td>
                                                <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                    <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                </td>
                                                <td style="width: 220px; min-width: 220px; max-width: 220px;">
                                                    <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Pln Desc"></asp:Label>
                                                </td>
                                                <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                    <asp:Label ID="lblHdrNotBill" runat="server" Text="Not Bill?"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                                        <table >
                                                                            <tr>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    #= Attributes.EffDate #     
                                                                                </td>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    #= Attributes.TermDate #     
                                                                                </td>
                                                                                <td align="left" style="width:  220px; min-width: 220px; max-width: 220px;">
                                                                                    #= Attributes.Descrip #     
                                                                                </td>
                                                                                <td align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                    #= Attributes.BillFlag #     
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:Label ID="lblPlnDesc" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbPlnDesc" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </fieldset>
                <fieldset style="width: 850px">
                    <legend>
                        <asp:Label ID="lblPlan" runat="server" Text="Plan"></asp:Label>
                    </legend>
                    <table>
                        <tr>
                            <td align="left" valign="top">
                                <asp:Label ID="lblPlnTypCode" runat="server" Text="Type"></asp:Label>
                            </td>
                            <td align="left" valign="top">
                                <asp:Label ID="lblPlnFunTypes" runat="server" Text="Funding Type"></asp:Label>
                            </td>
                            <td align="left" valign="top">
                                <asp:Label ID="lblRateType" runat="server" Text="Rate Type"></asp:Label>
                            </td>
                            <td align="left" valign="top">
                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                            </td>
                            <td align="left" valign="top">
                                <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td align="left" valign="top">
                                <telerik:RadTextBox ID="rtbPlnTypCode" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td align="left" valign="top">
                                <telerik:RadTextBox ID="rtbPlnFunTyp" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td align="left" valign="top">
                                <telerik:RadTextBox ID="rtbRateType" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td align="left" valign="top">                             
                                 <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="3"
                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadDatePicker>
                            </td>
                            <td align="left" valign="top">
                                <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" AutoPostBack="false"
                                    MinDate="01-01-1900" MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="3"
                                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" ToolTip="Save" AutoPostBack="false"
                                    TabIndex="4" OnClientClicked="rbSave_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" ToolTip="Cancel" AutoPostBack="false"
                                    OnClientClicked="rbCancel_OnClientClicked" TabIndex="5">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </fieldset>
                <table runat="server" width="855px" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgParticipants" runat="server" GridLines="None" AllowSorting="true"
                                Width="855px" AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="10"
                                AutoGenerateColumns="false" AllowFilteringByColumn="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnGridCreated="rgParticipants_OnGridCreated" OnCommand="rgParticipants_OnCommand" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" Width="855px"
                                    AllowMultiColumnSorting="true">
                                    <CommandItemSettings ShowAddNewRecordButton="false" />
                                    <CommandItemTemplate>
                                        <table id="tblPlanTemplate" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblPartTit" runat="server" SkinID="NoBold" Text="Employees"></asp:Label>
                                                </td>
                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPlnPrtRefresh_OnClientClick(this);" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn DataField="fid_ssn" DataType="System.String" FilterControlAltText="Filter fid_ssn column"
                                            HeaderText="SSN" ReadOnly="True" SortExpression="fid_ssn" UniqueName="fid_ssn"
                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="90px" DataType="System.DateTime"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                            SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date"
                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="90px"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                            ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                            FilterControlWidth="70%" HeaderStyle-Width="90px" DataType="System.DateTime"
                                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                            SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date"
                                            ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="90px"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                            ItemStyle-Wrap="false">
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridBoundColumn DataField="Name" DataType="System.String" FilterControlAltText="Filter Name column"
                                            HeaderText="Last Name" SortExpression="Name" UniqueName="Name" FilterControlWidth="70%"
                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="first_name" DataType="System.String" FilterControlAltText="Filter first_name column"
                                            HeaderText="First Name" FilterControlWidth="70%" SortExpression="first_name"
                                            UniqueName="first_name" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="150px" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                    <tr align="right">
                        <td>
                            <telerik:RadButton ID="rbUpTermDate" runat="server" Text="Update Term Date" AutoPostBack="false"
                                ToolTip="Update the Participant Term Date" OnClientClicking="rbUpTermDate_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
