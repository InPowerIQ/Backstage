<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdsDataImport.aspx.vb" Inherits="ADS_AdsDataImport" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmADSGrplist" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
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
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbADSGrplist" runat="server">
            <script type="text/javascript" language="javascript">

                var SelectedIndex;
                var browserWinHeight;
                var browserWinWidth;
                var rgScrollPos;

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
                    browserWinHeight = (browserWinHeight - 280);
                    document.getElementById("<%= hfBrowHt.ClientID %>").value = browserWinHeight;

                    var tabStrip = $find("<%= rtsAdsDataImport.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Sports") {
                            rgSports_OnGridCreated($find("<%= rgSports.ClientID %>"), '');
                            rgPositions_OnGridCreated($find("<%= rgPositions.ClientID %>"), '');

                        }
                    }
                }

                var AllowRowSelect = 'Y';
                var SelectedIndex;
                function rpbGroups_OnClientItemCollapse(sender, args) {
                    rescheBarIsExpanded = !args.get_item().get_expanded();
                    args.get_item().set_text("Group - " + $find("<%= ucGroupForGridgrp.ClientID %>" + "_rcbGroup")._originalText + " - " + $find("<%= rtbName.ClientID %>").get_value());
                }

                function rbFind_OnClientClicked(sender, args) {
                    ucSearchGroup(" g.school_flag='Y' ", "N");
                    return false;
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

                function ucSearchGroupResult(GrpNum, GrpID) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                }

                function rpbGroups_OnClientItemExpand(sender, args) {
                    rescheBarIsExpanded = true;
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbDescription_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function GroupSelectedIndexChange(sender, args) {
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbName.set_value(grpname);
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                }

                function SportPOS_OnCommand(sender, args) {

                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("VgSports")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function POS_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("VgPositions")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function Class_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgClassification")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function Players_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("ValidateInjury")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function Injury_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgInjuries")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function Treatment_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgTreatments")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function rgBatches_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgImport_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgImport_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgBatches_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgBatches_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgBatches.ClientID %>").GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgBatches.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (40 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (80 * 0.67) + "px";
                        }
                    }
                    if ($find("rgBatches").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgBatches").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgSports_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgSports.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgSports.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgSports.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgSports.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgPositions_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPositions.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.3;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPositions.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgPositions.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPositions.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgClassification_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgClassification.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.7;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgClassification.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgClassification.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgClassification.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgTreatments_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgTreatments.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.5;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgTreatments.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgTreatments.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgTreatments.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgPlayers_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPlayers.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.5;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPlayers.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgPlayers.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPlayers.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgInjuries_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgInjuries.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.5;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgInjuries.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }

                        if ($find("<%= rgInjuries.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgInjuries.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgBatches_OnCommand(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }

                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                  if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgBatches")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function AddSportsRecordButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }

                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        return false;
                    }

                    if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "")) {
                        alert("Insert of Sport Lookup must be in context of Ads Interface Batches");
                        return false;
                    }
                    else if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes")) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function AddClassRecordButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }

                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        return false;
                    }

                    if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "")) {
                        alert("Insert of Sport Lookup must be in context of Ads Interface Batches");
                        return false;
                    }
                    else if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes")) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function AddBatchButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }

                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                 }

                function AddPlayerRecordButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }

                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        return false;
                    }

                    if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "")) {
                        alert("Insert of Sport Lookup must be in context of Ads Interface Batches");
                        return false;
                    }
                    else if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes")) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function AddInjuryRecordButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }

                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        return false;
                    }

                    if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "")) {
                        alert("Insert of Sport Lookup must be in context of Ads Interface Batches");
                        return false;
                    }
                    else if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes")) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                                      
                }

                function AddTretmntRecordButton_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGroupId.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }

                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        return false;
                    }

                    if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "")) {
                        alert("Insert of Sport Lookup must be in context of Ads Interface Batches");
                        return false;
                    }
                    else if (($find("<%= rgBatches.ClientID %>").get_masterTableView().get_selectedItems().length == 0) && (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes")) {
                        alert("Please save or cancel the changes");
                        return false;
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

                function rtsAdsDataImport_OnClientTabSelecting(sender, args) {
                    if (document.getElementById("<%= hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblADSGrpList" runat="server" cellpadding="0" cellspacing="0" width="100%"
            style="table-layout: fixed">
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
                                                <UC:ucGroupForGrid ID="ucGroupForGridgrp" runat="server" />
                                            </td>
                                            <td style="padding-left: 80px">
                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td style="padding: 5px">
                                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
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
                <td>
                    <table width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgBatches" runat="server" DataSourceID="edsInterfaces" AutoGenerateColumns="false"
                                    AllowAutomaticInserts="True" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                                    Width="95%" AllowSorting="True">
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgBatches_OnGridCreated" OnCommand="rgBatches_OnCommand"
                                            OnRowSelecting="rgBatches_OnRowSelecting" OnRowClick="rgBatches_OnRowClick" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                                        <Selecting AllowRowSelect="True" />
                                    </ClientSettings>
                                    <ValidationSettings ValidationGroup="vgBatches" />
                                    <MasterTableView AutoGenerateColumns="False" DataSourceID="edsInterfaces" CommandItemDisplay="Top"
                                        DataKeyNames="ADS_BCH_ID" AllowMultiColumnSorting="true" EditMode="InPlace" Width="100%">
                                        <CommandItemSettings AddNewRecordText="Add Batch" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            CommandName="InitInsert" OnClientClick="return AddBatchButton_OnClientClick(this); "
                                                            ToolTip="Add Batch" />
                                                    </td>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkAddBatch" runat="server" Text="Add Batch" CommandName="InitInsert"
                                                            SkinID="NoBold" OnClientClick="return AddBatchButton_OnClientClick(this); " ToolTip="Add Batch"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                InsertText="Save">
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="5%"
                                                    Wrap="false" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="5%" VerticalAlign="Top"
                                                    Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="ADS_BCH_DATE" HeaderText="Date" UniqueName="ADS_BCH_DATE"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" SortExpression="ADS_BCH_DATE">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpHireDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                        DbSelectedDate='<%# Bind("ADS_BCH_DATE", "{0:MM-dd-yyyy}")%>' Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                                        <DateInput runat="server" TabIndex="1">
                                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblHireDateImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvHireDate" runat="server" ControlToValidate="rdpHireDate"
                                                        ErrorMessage="Please select Hire Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgBatches">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffectDate" runat="server" SkinID="NoBold" Text='<%# Bind("ADS_BCH_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="11%" VerticalAlign="Top" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="11%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" HeaderText="Description" SortExpression="DESCRIPTION"
                                                UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbFrom" MaxLength="60" Width="90%" SkinID="NoBold" Style="text-transform: uppercase;"
                                                        runat="server" Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvFrom" runat="server" ControlToValidate="rtbFrom"
                                                        Display="Dynamic" ErrorMessage="<br>Please enter Description " ForeColor="Red"
                                                        ValidationGroup="vgBatches"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFrom" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="35%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="STATUS" HeaderText="Status" SortExpression="STATUS"
                                                DefaultInsertValue="NEW" UniqueName="STATUS" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbAthTra" runat="server" SelectedValue='<%# Bind("STATUS") %>'
                                                        MarkFirstMatch="true" MaxLength="60" AppendDataBoundItems="true" DataValueField="STATUS"
                                                        Filter="StartsWith" DataTextField="STATUS" EmptyMessage="select" Width="80%"
                                                        TabIndex="3">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblToDays" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Left"  VerticalAlign="Top" Width="8%" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ADS_BCH_ID" HeaderText="Batch ID" SortExpression="ADS_BCH_ID"
                                                UniqueName="ADS_BCH_ID" AutoPostBackOnFilter="true">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblBchID" runat="server" SkinID="NoBold" Text='<%# Eval("ADS_BCH_ID") %>'>
                                                    </asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFromDA" runat="server" SkinID="NoBold" Text='<%# Eval("ADS_BCH_ID") %>'></asp:Label>
                                                </ItemTemplate>
                                                <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="7%" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="7%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                ConfirmTextFormatString="Are you sure you want to delete this Batch - {0}?" ConfirmTextFields="DESCRIPTION">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                            <td>
                                <asp:EntityDataSource ID="edsInterfaces" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                    EnableFlattening="False" EnableDelete="True" EnableInsert="true" EnableUpdate="true"
                                    EntitySetName="ADS_INTERFACE_BATCHES" OrderBy="it.ADS_BCH_DATE desc">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="GRP_ID" DbType="Int32" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadTabStrip ID="rtsAdsDataImport" runat="server" MultiPageID="rmpAdsDataImport" OnClientTabSelecting="rtsAdsDataImport_OnClientTabSelecting"
                        SelectedIndex="0" AutoPostBack="True">
                        <Tabs>
                            <telerik:RadTab Text="Sports" runat="server" PageViewID="rpvSports" Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Classification" runat="server" PageViewID="rpvClassification">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Players" runat="server" PageViewID="rpvPlayers">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Injuries" runat="server" PageViewID="rpvInjuries">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Treatments" runat="server" PageViewID="rpvTreatments">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpAdsDataImport" runat="server" SelectedIndex="0" RenderSelectedPageOnly="true"
                        Width="100%">
                        <telerik:RadPageView ID="rpvSports" runat="server" Width="100%">
                            <table id="tblSports" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgSports" runat="server" DataSourceID="edsSports" AllowAutomaticInserts="true"
                                            AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowSorting="true"
                                            HeaderStyle-HorizontalAlign="Center" AutoGenerateColumns="False" HeaderStyle-Font-Bold="true"
                                            Width="75%" GridLines="None" AllowFilteringByColumn="false">
                                            <ValidationSettings ValidationGroup="VgSports" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgSports_OnGridCreated" OnCommand="SportPOS_OnCommand"
                                                    OnRowClick="rgImport_OnRowClick" OnRowSelecting="rgImport_OnRowSelecting" />
                                                <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                <Selecting AllowRowSelect="True" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataSourceID="edsSports" DataKeyNames="SPORT_LOOK_ID,SPORT_ID,SPORT_CODE,DESCRIPTION"
                                                AllowMultiColumnSorting="true" ClientDataKeyNames="SPORT_ID" EditMode="InPlace"
                                                CommandItemDisplay="Top">
                                                <CommandItemSettings AddNewRecordText="Add Sport" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    CommandName="InitInsert" OnClientClick="return AddSportsRecordButton_OnClientClick(this); "
                                                                    ToolTip="Add Sport" />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddSports" runat="server" Text="Add Sport" CommandName="InitInsert"
                                                                    SkinID="NoBold" OnClientClick="return AddSportsRecordButton_OnClientClick(this); "
                                                                    ToolTip="Add Sport"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkSportClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkSportShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save" UpdateText="Update">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="SPORT_CODE" FilterControlAltText="Filter SPORT_CODE column"
                                                        HeaderText="Sport Code" SortExpression="SPORT_CODE" FilterControlWidth="77%"
                                                        CurrentFilterFunction="StartsWith" UniqueName="SPORT_CODE" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSportCode" runat="server" Text='<%# Bind("SPORT_CODE") %>'
                                                                Style="text-transform: uppercase;" TabIndex="1" Width="85%" MaxLength="30" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfFirstName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ControlToValidate="rtbSportCode"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Sport Code" ForeColor="Red"
                                                                ValidationGroup="VgSports"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblSports" runat="server" Text='<%#Eval("SPORT_CODE")%>' SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSportCode" runat="server" SkinID="NoBold" Text='<%# Eval("SPORT_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="26%" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" Width="26%" VerticalAlign="Top" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION  column"
                                                        HeaderText="Legacy Sport" SortExpression="DESCRIPTION" FilterControlWidth="77%"
                                                        UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbLastName" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                Style="text-transform: uppercase;" TabIndex="2" Width="85%" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfLastName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvLegacy" runat="server" ControlToValidate="rtbLastName"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Legacy Sport" ForeColor="Red"
                                                                ValidationGroup="VgSports"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblLastName" runat="server" Text='<%#Eval("DESCRIPTION")%>' SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="26%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="26%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STUDENT_SPORTS.DESCRIPTION" FilterControlAltText="Filter STUDENT_SPORTS.DESCRIPTION  column"
                                                        HeaderText="BO Sport" AutoPostBackOnFilter="true" SortExpression="STUDENT_SPORTS.description"
                                                        FilterControlWidth="65%" UniqueName="STUDENT_SPORTS.DESCRIPTION" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbAthTraType" runat="server" DataTextField="description"
                                                                Filter="StartsWith" DataValueField="SPORT_ID" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                                AllowCustomText="true" MaxLength="60" AppendDataBoundItems="true" DropDownWidth="270px"
                                                                EmptyMessage="select" OnClientKeyPressing="rcbDescription_OnClientKeyPressing"
                                                                SelectedValue='<%# Bind("SPORT_ID") %>' Width="200px" TabIndex="3" DataSourceID="edsSportPositions">
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTrainerType" runat="server" Text='<%#Eval("STUDENT_SPORTS.DESCRIPTION")%>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="20%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                        ConfirmTextFormatString="Are you sure you want to delete this Sport - {0}?" ConfirmTextFields="DESCRIPTION">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsSports" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="SPORT_LOOKUP" Include="STUDENT_SPORTS" OrderBy="it.description Asc">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgBatches" Name="ADS_BCH_ID" PropertyName="SelectedValue"
                                                    DbType="Int32" />
                                            </InsertParameters>
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsSportPositions" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableFlattening="False" EntitySetName="STUDENT_SPORTS" OrderBy="it.description Asc">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgPositions" runat="server" DataSourceID="edsPositions" AllowAutomaticInserts="true"
                                            AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowSorting="true"
                                            HeaderStyle-HorizontalAlign="Center" AutoGenerateColumns="False" HeaderStyle-Font-Bold="true"
                                            Width="75%" GridLines="None" AllowFilteringByColumn="false">
                                            <ValidationSettings ValidationGroup="VgPositions" />
                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                <ClientEvents OnGridCreated="rgPositions_OnGridCreated" OnCommand="POS_OnCommand"
                                                    OnRowClick="rgImport_OnRowClick" OnRowSelecting="rgImport_OnRowSelecting" />
                                                <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="SPORT_POS_LOOK_ID,SPORT_CODE"
                                                AllowMultiColumnSorting="true" DataSourceID="edsPositions" EditMode="InPlace"
                                                CommandItemDisplay="Top">
                                                <CommandItemSettings AddNewRecordText="Add Position" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblAddPosition" runat="server" Text="Position" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    Visible="false" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddPositions" runat="server" Text="Add Positions" CommandName="InitInsert"
                                                                    Visible="false" SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkPositionsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkPositionsShowHideFilter" runat="server" Text="Show Filter"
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%"
                                                            Wrap="false" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                            Wrap="false" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="POSITION_CODE" FilterControlAltText="Filter  POSITION_CODE   column"
                                                        HeaderText="Position Code" SortExpression="POSITION_CODE" FilterControlWidth="77%"
                                                        CurrentFilterFunction="StartsWith" UniqueName="POSITION_CODE" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPosition" runat="server" Text='<%# Bind("POSITION_CODE") %>'
                                                                TabIndex="1" Width="85%" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblPositionsStar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvFirstN" runat="server" ControlToValidate="rtbPosition"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Position Code " ForeColor="Red"
                                                                ValidationGroup="VgPositions"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblPosition" runat="server" Text='<%#Eval("POSITION_CODE")%>' SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPositions" runat="server" SkinID="NoBold" Text='<%# Eval("POSITION_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="26%" VerticalAlign="Top" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" Width="26%" VerticalAlign="Top" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION  column"
                                                        HeaderText="Legacy Position" SortExpression="DESCRIPTION" FilterControlWidth="77%"
                                                        UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbLegacyCode" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                TabIndex="2" Width="85%" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblLegacyCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvLegacyCode" runat="server" ControlToValidate="rtbLegacyCode"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Legacy Position" ForeColor="Red"
                                                                ValidationGroup="VgPositions"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblLegacy" runat="server" Text='<%#Eval("DESCRIPTION")%>' SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLegacyCode" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="26%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="26%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SPORTS_POSITIONS.DESCRIPTION" FilterControlAltText="Filter SPORTS_POSITIONS.DESCRIPTION  column"
                                                        HeaderText="BO Position" AutoPostBackOnFilter="true" SortExpression="SPORTS_POSITIONS.description"
                                                        FilterControlWidth="65%" UniqueName="SPORTS_POSITIONS.DESCRIPTION" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbAthPosType" runat="server" DataTextField="description"
                                                                Filter="StartsWith" OnClientKeyPressing="rcbDescription_OnClientKeyPressing"
                                                                DataValueField="SPORT_POS_ID" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                                AllowCustomText="true" AppendDataBoundItems="true" DropDownWidth="270px" EmptyMessage="select"
                                                                SelectedValue='<%# Bind("SPORT_POS_ID") %>' Width="200px" TabIndex="3" DataSourceID="edsPositionsDesc">
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTrainerType" runat="server" Text='<%#Eval("SPORTS_POSITIONS.description")%>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="20%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                        ConfirmTextFormatString="Are you sure you want to delete this Position - {0}?"
                                                        ConfirmTextFields="DESCRIPTION">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsPositions" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="POSITION_LOOKUP" OrderBy="it.description Asc" Include="SPORTS_POSITIONS">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgBatches" Name="ADS_BCH_ID" PropertyName="SelectedValue"
                                                    DbType="Int32" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="rgBatches" Name="ADS_BCH_ID" PropertyName="SelectedValue"
                                                    DbType="Int32" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsPositionsDesc" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableFlattening="False" EntitySetName="SPORTS_POSITIONS" OrderBy="it.description Asc">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvClassification" runat="server" Width="100%">
                            <table id="tblClassify" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgClassification" runat="server" DataSourceID="edsClassification"
                                            Width="70%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                            AllowSorting="true" HeaderStyle-HorizontalAlign="Center" AutoGenerateColumns="False"
                                            HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false">
                                            <ValidationSettings ValidationGroup="vgClassification" />
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgClassification_OnGridCreated" OnCommand="Class_OnCommand" />
                                                <Scrolling UseStaticHeaders="true" SaveScrollPosition="true" AllowScroll="true" ScrollHeight="100px" />
                                                <Selecting AllowRowSelect="True" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLASS_LOOK_ID,DESCRIPTION"
                                                AllowMultiColumnSorting="true" DataSourceID="edsClassification" Width="100%"
                                                EditMode="InPlace" CommandItemDisplay="Top">
                                                <CommandItemSettings AddNewRecordText="Add Classification" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Classification" CommandName="InitInsert" OnClientClick="return AddClassRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddClassify" runat="server" Text="Add Classification" CommandName="InitInsert"
                                                                    OnClientClick="return AddClassRecordButton_OnClientClick(this);" SkinID="NoBold"
                                                                    ToolTip="Add Classification">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="70px" style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkClassifyClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkClassifyShowHideFilter" runat="server" Text="Show Filter"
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                                        InsertText="Save">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="CLASS_CODE" FilterControlAltText="Filter CLASS_CODE  column"
                                                        HeaderText="Class Code" SortExpression="CLASS_CODE" FilterControlWidth="77%"
                                                        UniqueName="CLASS_CODE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbClassCode" runat="server" Text='<%# Bind("CLASS_CODE") %>'
                                                                Style="text-transform: uppercase;" TabIndex="1" Width="85%" MaxLength="30" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblClassCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbClassCode"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Class Code" ForeColor="Red"
                                                                ValidationGroup="vgClassification"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblClass" runat="server" Text='<%#Eval("CLASS_CODE")%>' SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblClassifyCode" runat="server" SkinID="NoBold" Text='<%# Eval("CLASS_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Legacy Classification" SortExpression="DESCRIPTION" FilterControlWidth="77%"
                                                        UniqueName="DESCRIPTION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                Style="text-transform: uppercase;" TabIndex="2" Width="85%" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Legacy Classification" ForeColor="Red"
                                                                ValidationGroup="vgClassification"></asp:RequiredFieldValidator>
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblDesc" runat="server" Text='<%#Eval("DESCRIPTION")%>' SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="42%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="42%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STUDENT_CLASSIFICATIONS.DESCRIPTION" FilterControlAltText="Filter STUDENT_CLASSIFICATIONS.DESCRIPTION  column"
                                                        HeaderText="BO Classification" AutoPostBackOnFilter="true" SortExpression="STUDENT_CLASSIFICATIONS.description"
                                                        FilterControlWidth="80%" UniqueName="STUDENT_CLASSIFICATIONS.DESCRIPTION" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbAthClassType" runat="server" DataTextField="description"
                                                                Filter="StartsWith" DataSourceID="edsStudClass" DataValueField="STU_CLASS_ID"
                                                                OnClientKeyPressing="rcbDescription_OnClientKeyPressing" MarkFirstMatch="true"
                                                                HighlightTemplatedItems="true" MaxLength="60" AppendDataBoundItems="true" AllowCustomText="true"
                                                                EmptyMessage="select" SelectedValue='<%# Bind("STU_CLASS_ID") %>' Width="100%"
                                                                TabIndex="3">
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTrainerType" runat="server" Text='<%#Eval("STUDENT_CLASSIFICATIONS.DESCRIPTION")%>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50%" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="50%" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                        ConfirmTextFormatString="Are you sure you want to delete this Classification - {0}?"
                                                        ConfirmTextFields="DESCRIPTION">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                    <td>
                                        <asp:EntityDataSource ID="edsClassification" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="CLASSIFICATION_LOOKUP" Include="STUDENT_CLASSIFICATIONS" OrderBy="it.description Asc">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgBatches" Name="ADS_BCH_ID" PropertyName="SelectedValue"
                                                    DbType="Int32" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="rgBatches" Name="ADS_BCH_ID" PropertyName="SelectedValue"
                                                    DbType="Int32" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                        <asp:EntityDataSource ID="edsStudClass" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableFlattening="False" OrderBy="it.Description Asc" EntitySetName="STUDENT_CLASSIFICATIONS">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvPlayers" runat="server">
                            <table id="tblPlayers" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td colspan="2">
                                        <telerik:RadGrid ID="rgPlayers" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                            AllowAutomaticUpdates="True" AllowFilteringByColumn="False" AllowSorting="True"
                                            AllowPaging="true" PagerStyle-AlwaysVisible="true" DataSourceID="edsPlayerInterface"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgPlayers_OnGridCreated" OnCommand="Players_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="ValidateInjury" />
                                            <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="Top" InsertItemPageIndexAction="ShowItemOnCurrentPage" 
                                                DataKeyNames="PLAY_INT_ID" DataSourceID="edsPlayerInterface" EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="Add Player" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Player" CommandName="InitInsert" OnClientClick="return AddPlayerRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddPlayers" runat="server" Text="Add Player" CommandName="InitInsert"
                                                                    ToolTip="Add Player" OnClientClick="return AddPlayerRecordButton_OnClientClick(this);"
                                                                    SkinID="NoBold">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkPlayersClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkPlayersShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn" InsertText="Save">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="PLAYER_ID" FilterControlAltText="Filter PLAYER_ID column"
                                                        HeaderText="Player Id" SortExpression="PLAYER_ID" UniqueName="PLAYER_ID" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPlayerId" runat="server" SkinID="NoBold" MaxLength="240"
                                                                TabIndex="1" Width="80%" Text='<%# Bind("PLAYER_ID") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblPlayerIdStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvPlayerId" runat="server" ValidationGroup="ValidateInjury"
                                                                InitialValue="" ControlToValidate="rtbPlayerId" ForeColor="Red" ErrorMessage="<br>Please enter Player Id"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPlayerId" runat="server" SkinID="NoBold" Text='<%# Eval("PLAYER_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="LAST_NAME" FilterControlAltText="Filter LAST_NAME column"
                                                        HeaderText="Last Name" SortExpression="LAST_NAME" UniqueName="LAST_NAME" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbLastName" runat="server" SkinID="NoBold" TabIndex="2"
                                                                Width="80%" MaxLength="40" Text='<%# Bind("LAST_NAME") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblLastNmeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ValidationGroup="ValidateInjury"
                                                                InitialValue="" ControlToValidate="rtbLastName" ForeColor="Red" ErrorMessage="<br>Please enter Last Name"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("LAST_NAME") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                        HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbFirstName" runat="server" MaxLength="40" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                SkinID="NoBold" TabIndex="3" Text='<%# Bind("FIRST_NAME") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblFirstNmeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ValidationGroup="ValidateInjury"
                                                                InitialValue="" ControlToValidate="rtbFirstName" ForeColor="Red" ErrorMessage="<br>Please enter First Name"
                                                                Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BIRTH_DATE" FilterControlAltText="Filter BIRTH_DATE column"
                                                        HeaderText="Birth Date" SortExpression="BIRTH_DATE" UniqueName="BIRTH_DATE" FilterControlWidth="70%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="edpDOB" runat="server" Width="100px" DbSelectedDate='<%# Bind("BIRTH_DATE") %>' DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput runat="server"  TabIndex="4">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblBirthDate" runat="server" Text='<%# Eval("BIRTH_DATE","{0:MM-dd-yyyy}") %>'
                                                                SkinID="No Bold"></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="110px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SPORT_CODE" FilterControlAltText="Filter SPORT_CODE column"
                                                        HeaderText="Sport Code" SortExpression="SPORT_CODE" UniqueName="SPORT_CODE" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSportCode" runat="server" SkinID="NoBold" Width="60px"
                                                                Style="text-transform: uppercase;" MaxLength="20" TabIndex="5" Text='<%# Bind("SPORT_CODE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblSportCodeStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSportCode" runat="server" ValidationGroup="ValidateInjury"
                                                                InitialValue="" ControlToValidate="rtbSportCode" ForeColor="Red" ErrorMessage="<br>Please enter Sport Code"
                                                                Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSportCode" runat="server" SkinID="NoBold" Text='<%# Eval("SPORT_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="POSITION_CODE" FilterControlAltText="Filter POSITION_CODE column"
                                                        HeaderText="Position Code" SortExpression="POSITION_CODE" UniqueName="POSITION_CODE"
                                                        FilterControlWidth="50%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPosition" runat="server" SkinID="NoBold" TabIndex="6"
                                                                Style="text-transform: uppercase;" Width="60px" MaxLength="20" Text='<%# Bind("POSITION_CODE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPosition" runat="server" SkinID="NoBold" Text='<%# Eval("POSITION_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="JERSEY_NUMBER" FilterControlAltText="Filter JERSEY_NUMBER column"
                                                        HeaderText="Jersey Number" SortExpression="JERSEY_NUMBER" UniqueName="JERSEY_NUMBER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbJerseyNO" runat="server" TabIndex="7" SkinID="NoBold"
                                                                Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Width="60px" MaxLength="10" Text='<%# Bind("JERSEY_NUMBER") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblJerseyNO" runat="server" SkinID="NoBold" Text='<%# Eval("JERSEY_NUMBER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SSN" FilterControlAltText="Filter SSN column"
                                                        HeaderText="Ssn" SortExpression="SSN" UniqueName="SSN" FilterControlWidth="50%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSSN" runat="server" Width="60px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" MaxLength="20" SkinID="NoBold" Text='<%# Bind("SSN") %>'
                                                                TabIndex="8">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSSN" runat="server" SkinID="NoBold" Text='<%# Eval("SSN") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="80px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="GENDER" FilterControlAltText="Filter GENDER column"
                                                        HeaderText="Gender" SortExpression="GENDER" UniqueName="GENDER" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbGender" runat="server" TabIndex="9" SkinID="NoBold" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" Width="60px" MaxLength="10" Text='<%# Bind("GENDER") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGender" runat="server" SkinID="NoBold" Text='<%# Eval("GENDER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="78px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="78px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="HEIGHT_FEET" FilterControlAltText="Filter HEIGHT_FEET column"
                                                        HeaderText="Height Feet" SortExpression="HEIGHT_FEET" UniqueName="HEIGHT_FEET" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbHgt" runat="server" TabIndex="10" SkinID="NoBold" Style="text-align: right"
                                                                NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" Width="40px" MaxLength="1"
                                                                Text='<%# Bind("HEIGHT_FEET") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblHgt" runat="server" SkinID="NoBold" Text='<%# Eval("HEIGHT_FEET") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="HEIGHT_INCHES" FilterControlAltText="Filter HEIGHT_INCHES column"
                                                        HeaderText="Height Inches" SortExpression="HEIGHT_INCHES" UniqueName="HEIGHT_INCHES"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbHgtInches" runat="server" SkinID="NoBold" TabIndex="11" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                                Width="40px" MaxLength="3" Text='<%# Bind("HEIGHT_INCHES") %>' Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblHgtInches" runat="server" SkinID="NoBold" Text='<%# Eval("HEIGHT_INCHES") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="WEIGHT" FilterControlAltText="Filter WEIGHT column"
                                                        HeaderText="Weight" SortExpression="WEIGHT" UniqueName="WEIGHT" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbwgt" runat="server" TabIndex="12" SkinID="NoBold" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                                Width="40px" MaxLength="3" Text='<%# Bind("WEIGHT") %>' Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblwgt" runat="server" SkinID="NoBold" Text='<%# Eval("WEIGHT") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ADDRESS" FilterControlAltText="Filter ADDRESS column"
                                                        HeaderText="Address" SortExpression="ADDRESS" UniqueName="ADDRESS" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbAddress" runat="server" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" SkinID="NoBold" Width="80%" MaxLength="60"
                                                                Text='<%# Bind("ADDRESS") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAddress" runat="server" SkinID="NoBold" Text='<%# Eval("ADDRESS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="125px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="125px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                                        HeaderText="City" SortExpression="CITY" UniqueName="CITY" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCity" runat="server" TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" SkinID="NoBold" Width="80%" MaxLength="30"
                                                                Text='<%# Bind("CITY") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCity" runat="server" SkinID="NoBold" Text='<%# Eval("CITY") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                                        HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" FilterControlWidth="75%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbZip" runat="server" TabIndex="15" SkinID="NoBold" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" Width="65%" MaxLength="10" Text='<%# Bind("ZIP") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblzip" runat="server" SkinID="NoBold" Text='<%# Eval("ZIP") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                                        HeaderText="State" SortExpression="STATE" UniqueName="STATE" FilterControlWidth="75%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbState" runat="server" TabIndex="16" SkinID="NoBold" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" Width="65%" MaxLength="40" Text='<%# Bind("STATE") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblState" runat="server" SkinID="NoBold" Text='<%# Eval("STATE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="COUNTRY" FilterControlAltText="Filter COUNTRY column"
                                                        HeaderText="Country" SortExpression="COUNTRY" UniqueName="COUNTRY" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCountry" runat="server" TabIndex="17" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Style="text-transform: uppercase;" SkinID="NoBold" Width="80%" MaxLength="60"
                                                                Text='<%# Bind("COUNTRY") %>'>
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCountry" runat="server" SkinID="NoBold" Text='<%# Eval("COUNTRY") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PHONE" FilterControlAltText="Filter PHONE column"
                                                        HeaderText="Phone" SortExpression="PHONE" UniqueName="PHONE" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPhone" runat="server" SkinID="NoBold" MaxLength="20" TabIndex="18"
                                                                Style="text-transform: uppercase;" Width="80%" Text='<%# Bind("PHONE") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPhone" runat="server" SkinID="NoBold" Text='<%# Eval("PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="125px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="125px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EMAIL" FilterControlAltText="Filter EMAIL column"
                                                        HeaderText="Email" SortExpression="EMAIL" UniqueName="EMAIL" FilterControlWidth="80%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEmail" runat="server" SkinID="NoBold" MaxLength="60" TabIndex="19"
                                                                Style="text-transform: uppercase;" Width="80%" Text='<%# Bind("EMAIL") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEmail" runat="server" SkinID="NoBold" Text='<%# Eval("EMAIL") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CELL" FilterControlAltText="Filter CELL column"
                                                        HeaderText="Cell" SortExpression="CELL" UniqueName="CELL" FilterControlWidth="75%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCell" runat="server" SkinID="NoBold" MaxLength="60" TabIndex="20"
                                                                Style="text-transform: uppercase;" Width="80%" Text='<%# Bind("CELL") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCell" runat="server" SkinID="NoBold" Text='<%# Eval("CELL") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STATUS_CODE" FilterControlAltText="Filter STATUS_CODE column"
                                                        HeaderText="Status Code" SortExpression="STATUS_CODE" UniqueName="STATUS_CODE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStatusCode" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="21" Width="80%" Text='<%# Bind("STATUS_CODE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblStatusStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvstatus" runat="server" ValidationGroup="ValidateInjury"
                                                                InitialValue="" ControlToValidate="rtbStatusCode" ForeColor="Red" ErrorMessage="<br>Please enter Status Code"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStatusCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="RED_SHIRT_YEAR" FilterControlAltText="Filter RED_SHIRT_YEAR  column"
                                                        HeaderText="Red Shirt Year" SortExpression="RED_SHIRT_YEAR" UniqueName="RED_SHIRT_YEAR"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRedShirt" runat="server" SkinID="NoBold" MaxLength="4"
                                                                Style="text-transform: uppercase;" TabIndex="22" Width="80%" Text='<%# Bind("RED_SHIRT_YEAR") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRedShirt" runat="server" SkinID="NoBold" Text='<%# Eval("RED_SHIRT_YEAR") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ENTRY_YEAR" FilterControlAltText="Filter ENTRY_YEAR column"
                                                        HeaderText="Entry Year" SortExpression="ENTRY_YEAR" UniqueName="ENTRY_YEAR" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEntryYear" runat="server" SkinID="NoBold" MaxLength="4"
                                                                Style="text-transform: uppercase;" TabIndex="23" Width="80%" Text='<%# Bind("ENTRY_YEAR") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEntryYear" runat="server" SkinID="NoBold" Text='<%# Eval("ENTRY_YEAR") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ENTRY_CLASS" FilterControlAltText="Filter ENTRY_CLASS column"
                                                        HeaderText="Entry Class" SortExpression="ENTRY_CLASS" UniqueName="ENTRY_CLASS"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEntryClass" runat="server" SkinID="NoBold" MaxLength="10"
                                                                Style="text-transform: uppercase;" TabIndex="24" Width="80%" Text='<%# Bind("ENTRY_CLASS") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEntryClass" runat="server" SkinID="NoBold" Text='<%# Eval("ENTRY_CLASS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="125px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="125px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                                                        HeaderText="Notes" SortExpression="NOTES" UniqueName="NOTES" FilterControlWidth="80%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbNotes" runat="server" SkinID="NoBold" MaxLength="4000" TextMode="MultiLine" 
                                                                Style="text-transform: uppercase;" TabIndex="25" Width="80%" Text='<%# Bind("NOTES") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblNotes" runat="server" SkinID="NoBold" Text='<%# Eval("NOTES") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="325px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="325px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_EMERGENCY_CONTACT" FilterControlAltText="Filter PRI_EMERGENCY_CONTACT column"
                                                        HeaderText="Pri Emergency Contact" SortExpression="PRI_EMERGENCY_CONTACT" UniqueName="PRI_EMERGENCY_CONTACT"
                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPriEC" runat="server" SkinID="NoBold" MaxLength="60" TabIndex="26"
                                                                Style="text-transform: uppercase;" Width="80%" Text='<%# Bind("PRI_EMERGENCY_CONTACT") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriEC" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_EMERGENCY_CONTACT") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_CONTACT_RELATIONSHIP" FilterControlAltText="Filter PRI_CONTACT_RELATIONSHIP column"
                                                        HeaderText="Pri Contact Relationship" SortExpression="PRI_CONTACT_RELATIONSHIP"
                                                        UniqueName="PRI_CONTACT_RELATIONSHIP" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                                        CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbRelationship" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="27" Width="80%" Text='<%# Bind("PRI_CONTACT_RELATIONSHIP") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblRelationship" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_CONTACT_RELATIONSHIP") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_CONTACT_WORK_PHONE" FilterControlAltText="Filter PRI_CONTACT_WORK_PHONE column"
                                                        HeaderText="Pri Contact Work Phone" SortExpression="PRI_CONTACT_WORK_PHONE" UniqueName="PRI_CONTACT_WORK_PHONE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbWork" runat="server" SkinID="NoBold" MaxLength="60" TabIndex="28"
                                                                Style="text-transform: uppercase;" Width="80%" Text='<%# Bind("PRI_CONTACT_WORK_PHONE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblWorkPhone" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_CONTACT_WORK_PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_CONTACT_HOME_PHONE" FilterControlAltText="Filter PRI_CONTACT_HOME_PHONE column"
                                                        HeaderText="Pri Contact Home Phone" SortExpression="PRI_CONTACT_HOME_PHONE" UniqueName="PRI_CONTACT_HOME_PHONE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbContact" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="29" Width="80%" Text='<%# Bind("PRI_CONTACT_HOME_PHONE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblContact" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_CONTACT_HOME_PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_CONTACT_CELL_PHONE" FilterControlAltText="Filter PRI_CONTACT_CELL_PHONE column"
                                                        HeaderText="Pri Contact Cell Phone" SortExpression="PRI_CONTACT_CELL_PHONE" UniqueName="PRI_CONTACT_CELL_PHONE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPriContactCell" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="30" Width="80%" Text='<%# Bind("PRI_CONTACT_CELL_PHONE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriContactCell" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_CONTACT_CELL_PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_EMERGENCY_CONTACT" FilterControlAltText="Filter SEC_EMERGENCY_CONTACT column"
                                                        HeaderText="Sec Emergency Contact" SortExpression="SEC_EMERGENCY_CONTACT" UniqueName="SEC_EMERGENCY_CONTACT"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecEMergencyContact" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="31" Width="80%" Text='<%# Bind("SEC_EMERGENCY_CONTACT") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecEMergencyContact" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_EMERGENCY_CONTACT") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_CONTACT_RELATIONSHIP" FilterControlAltText="Filter SEC_CONTACT_RELATIONSHIP column"
                                                        HeaderText="Sec Contact Relationship" SortExpression="SEC_CONTACT_RELATIONSHIP"
                                                        CurrentFilterFunction="StartsWith" UniqueName="SEC_CONTACT_RELATIONSHIP" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecRelationship" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="32" Width="80%" Text='<%# Bind("SEC_CONTACT_RELATIONSHIP") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecRelationship" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_CONTACT_RELATIONSHIP") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_CONTACT_WORK_PHONE" FilterControlAltText="Filter SEC_CONTACT_WORK_PHONE column"
                                                        HeaderText="Sec Contact Work Phone" SortExpression="SEC_CONTACT_WORK_PHONE" UniqueName="SEC_CONTACT_WORK_PHONE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecContactWorkPhone" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="33" Width="80%" Text='<%# Bind("SEC_CONTACT_WORK_PHONE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecContactWorkPhone" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_CONTACT_WORK_PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_CONTACT_HOME_PHONE" FilterControlAltText="Filter SEC_CONTACT_HOME_PHONE column"
                                                        HeaderText="Sec Contact Home Phone" SortExpression="SEC_CONTACT_HOME_PHONE" UniqueName="SEC_CONTACT_HOME_PHONE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecContactHome" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="34" Width="80%" Text='<%# Bind("SEC_CONTACT_HOME_PHONE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecContactHome" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_CONTACT_HOME_PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_CONTACT_CELL_PHONE" FilterControlAltText="Filter SEC_CONTACT_CELL_PHONE column"
                                                        HeaderText="Sec Contact Cell Phone" SortExpression="SEC_CONTACT_CELL_PHONE" UniqueName="SEC_CONTACT_CELL_PHONE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecContact" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="35" Width="80%" Text='<%# Bind("SEC_CONTACT_CELL_PHONE") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecContact" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_CONTACT_CELL_PHONE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_COMPANY_NAME" FilterControlAltText="Filter PRI_INS_COMPANY_NAME column"
                                                        HeaderText="Pri Ins Company Name" SortExpression="PRI_INS_COMPANY_NAME" UniqueName="PRI_INS_COMPANY_NAME"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCompanyName" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="36" Width="80%" Text='<%# Bind("PRI_INS_COMPANY_NAME") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCompanyName" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_COMPANY_NAME") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_ID" FilterControlAltText="Filter PRI_INS_ID column"
                                                        HeaderText="Pri Ins Id" SortExpression="PRI_INS_ID" UniqueName="PRI_INS_ID" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rtbPriIns" runat="server" SkinID="NoBold" MaxLength="10" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                                TabIndex="37" Width="80%" Text='<%# Bind("PRI_INS_ID") %>' Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriIns" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Right"  VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_POLICY_NUMBER" FilterControlAltText="Filter PRI_INS_POLICY_NUMBER column"
                                                        HeaderText="Pri Ins Policy Number" SortExpression="PRI_INS_POLICY_NUMBER" UniqueName="PRI_INS_POLICY_NUMBER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" >
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPriInsPolicy" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="38" Width="80%" Text='<%# Bind("PRI_INS_POLICY_NUMBER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriInsPolicy" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_POLICY_NUMBER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_EXPIRATION_DATE" FilterControlAltText="Filter PRI_INS_EXPIRATION_DATE column"
                                                        HeaderText="Pri Ins Expiration Date" SortExpression="PRI_INS_EXPIRATION_DATE"
                                                        CurrentFilterFunction="EqualTo" UniqueName="PRI_INS_EXPIRATION_DATE" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpPriInsExpiryDate" runat="server" MaxDate="01-01-3000"
                                                                MinDate="01-01-1800" DbSelectedDate='<%# Bind("PRI_INS_EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'
                                                                Width="150px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="dpPriInsExpiryDate" runat="server" 
                                                                    TabIndex="39">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriInsExpiryDate" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_GROUP_NUMBER" FilterControlAltText="Filter PRI_INS_GROUP_NUMBER column"
                                                        HeaderText="Pri Ins Group Number" SortExpression="PRI_INS_GROUP_NUMBER" UniqueName="PRI_INS_GROUP_NUMBER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPriInsGrpNo" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="39" Width="80%" Text='<%# Bind("PRI_INS_GROUP_NUMBER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriInsGrpNo" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_GROUP_NUMBER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_EMPLOYER" FilterControlAltText="Filter PRI_INS_EMPLOYER column"
                                                        HeaderText="Pri Ins Employer" SortExpression="PRI_INS_EMPLOYER" UniqueName="PRI_INS_EMPLOYER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPriInsEmployer" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="40" Width="80%" Text='<%# Bind("PRI_INS_EMPLOYER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriInsEmployer" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_EMPLOYER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PRI_INS_BIRTH_DATE" FilterControlAltText="Filter PRI_INS_BIRTH_DATE column"
                                                        HeaderText="Pri Ins Birth Date" SortExpression="PRI_INS_BIRTH_DATE" UniqueName="PRI_INS_BIRTH_DATE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpPriInsBirthDate" runat="server" MaxDate="01-01-3000"
                                                                MinDate="01-01-1800" DbSelectedDate='<%# Bind("PRI_INS_BIRTH_DATE","{0:MM-dd-yyyy}") %>'
                                                                Width="150px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="dpPriInsBirthDate" runat="server" TabIndex="41">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPriInsBirthDate" runat="server" SkinID="NoBold" Text='<%# Eval("PRI_INS_BIRTH_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_COMPANY_NAME" FilterControlAltText="Filter SEC_INS_COMPANY_NAME column"
                                                        HeaderText="Sec Ins Company Name" SortExpression="SEC_INS_COMPANY_NAME" UniqueName="SEC_INS_COMPANY_NAME"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecInsCompany" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="42" Width="80%" Text='<%# Bind("SEC_INS_COMPANY_NAME") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsCompany" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_COMPANY_NAME") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_ID" FilterControlAltText="Filter SEC_INS_ID column"
                                                        HeaderText="Sec Ins Id" SortExpression="SEC_INS_ID" UniqueName="SEC_INS_ID" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rtbSecInsId" runat="server" SkinID="NoBold" MaxLength="10" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                                TabIndex="43" Width="80%" Text='<%# Bind("SEC_INS_ID") %>' Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsId" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Right"  VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_POLICY_NUMBER" FilterControlAltText="Filter SEC_INS_POLICY_NUMBER column"
                                                        HeaderText="Sec Ins Policy Number" SortExpression="SEC_INS_POLICY_NUMBER" UniqueName="SEC_INS_POLICY_NUMBER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecInsPolicy" runat="server" SkinID="NoBold" MaxLength="20"
                                                                Style="text-transform: uppercase;" TabIndex="44" Width="80%" Text='<%# Bind("SEC_INS_POLICY_NUMBER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsPolicy" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_POLICY_NUMBER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_GROUP_NUMBER" FilterControlAltText="Filter SEC_INS_GROUP_NUMBER column"
                                                        HeaderText="Sec Ins Group Number" SortExpression="SEC_INS_GROUP_NUMBER" UniqueName="SEC_INS_GROUP_NUMBER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecInsGrpNo" runat="server" SkinID="NoBold" MaxLength="20"
                                                                Style="text-transform: uppercase;" TabIndex="45" Width="80%" Text='<%# Bind("SEC_INS_GROUP_NUMBER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsGrpNo" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_GROUP_NUMBER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_EXPIRATION_DATE" FilterControlAltText="Filter SEC_INS_EXPIRATION_DATE column"
                                                        HeaderText="Sec Ins Expiration Date" SortExpression="SEC_INS_EXPIRATION_DATE"
                                                        CurrentFilterFunction="EqualTo" UniqueName="SEC_INS_EXPIRATION_DATE" FilterControlWidth="65%"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpSecInsExpiryDate" runat="server" MaxDate="01-01-3000"
                                                                MinDate="01-01-1800" DbSelectedDate='<%# Bind("SEC_INS_EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'
                                                                Width="150px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="dpSecInsExpiryDate" runat="server" 
                                                                    TabIndex="46">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsExpiryDate" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_EXPIRATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_EMPLOYER" FilterControlAltText="Filter SEC_INS_EMPLOYER column"
                                                        HeaderText="Sec Ins Employer" SortExpression="SEC_INS_EMPLOYER" UniqueName="SEC_INS_EMPLOYER"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSecInsEmployer" runat="server" SkinID="NoBold" MaxLength="60"
                                                                Style="text-transform: uppercase;" TabIndex="47" Width="80%" Text='<%# Bind("SEC_INS_EMPLOYER") %>'
                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsEmployer" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_EMPLOYER") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEC_INS_BIRTH_DATE" FilterControlAltText="Filter SEC_INS_BIRTH_DATE column"
                                                        HeaderText="Sec Ins Birth Date" SortExpression="SEC_INS_BIRTH_DATE" UniqueName="SEC_INS_BIRTH_DATE"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpSecInsDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                DbSelectedDate='<%# Bind("SEC_INS_BIRTH_DATE","{0:MM-dd-yyyy}") %>' Width="150px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="dpSecInsDate" runat="server" TabIndex="48">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSecInsDate" runat="server" SkinID="NoBold" Text='<%# Eval("SEC_INS_BIRTH_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="225px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="225px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                        UniqueName="DeleteCommandColumn" ConfirmTextFields="PLAYER_ID" ConfirmTextFormatString="Are you sure you want to delete this Players - {0}?">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="45px" VerticalAlign="Top" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsPlayerInterface" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="PLAYER_INTERFACE" OrderBy="it.player_id">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgBatches" DbType="Int32" Name="ADS_BCH_ID" PropertyName="SelectedValue" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="rgBatches" DbType="Int32" Name="ADS_BCH_ID" PropertyName="SelectedValue" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvInjuries" runat="server">
                            <table id="tblInjuries" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td colspan="2">
                                        <telerik:RadGrid ID="rgInjuries" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                            AllowPaging="true" PagerStyle-AlwaysVisible="true" AllowAutomaticUpdates="True"
                                            AllowFilteringByColumn="False" AllowSorting="True" PagerStyle-PageButtonCount="5"
                                            DataSourceID="edsInjury" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgInjuries_OnGridCreated" OnCommand="Injury_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgInjuries" />
                                            <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="Top" InsertItemPageIndexAction="ShowItemOnCurrentPage" 
                                                DataKeyNames="INJ_INT_ID" DataSourceID="edsInjury" EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="Add Injury" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Injury" CommandName="InitInsert" OnClientClick="return AddInjuryRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddInjuries" runat="server" Text="Add Injury" CommandName="InitInsert"
                                                                    ToolTip="Add Injury" SkinID="NoBold" OnClientClick="return AddInjuryRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkInjuriesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkInjuriesShowHideFilter" runat="server" Text="Show Filter"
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
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn" InsertText="Save">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="60px" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="PLAYER_ID" FilterControlAltText="Filter PLAYER_ID  column"
                                                        HeaderText="Player Id" SortExpression="PLAYER_ID" FilterControlWidth="77%" UniqueName="PLAYER_ID"
                                                        CurrentFilterFunction="StartsWith"  AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjuryPlayer" runat="server" Text='<%# Bind("PLAYER_ID") %>'
                                                                TabIndex="2" Width="85%" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblPlayerMans" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvPlayer" runat="server" ControlToValidate="rtbInjuryPlayer"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Player ID" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPlayer" runat="server" SkinID="NoBold" Text='<%# Eval("PLAYER_ID") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="225px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="225px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EPISODE_NUM" FilterControlAltText="Filter EPISODE_NUM  column"
                                                        HeaderText="Episode Num" SortExpression="EPISODE_NUM" FilterControlWidth="77%"
                                                        UniqueName="EPISODE_NUM" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjuryEpisodeNum" runat="server" Style="text-transform: uppercase;" Text='<%# Bind("EPISODE_NUM") %>'
                                                                TabIndex="3" Width="85%" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjuryEpisode" runat="server" SkinID="NoBold" Text='<%# Eval("EPISODE_NUM") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="125px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="155px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISCOVERY_DATE" FilterControlAltText="Filter DISCOVERY_DATE  column"
                                                        HeaderText="Discovery Date" SortExpression="DISCOVERY_DATE" FilterControlWidth="77%"
                                                        UniqueName="DISCOVERY_DATE" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpDiscoveryDate" runat="server" MaxDate="01-01-3000"
                                                                MinDate="01-01-1800" DbSelectedDate='<%# Bind("DISCOVERY_DATE","{0:MM-dd-yyyy}") %>'
                                                                Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diDiscoveryDate" runat="server"  TabIndex="3">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDiscovery" runat="server" SkinID="NoBold" Text='<%# Eval("DISCOVERY_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INJURY_TYPE" FilterControlAltText="Filter INJURY_TYPE  column"
                                                        HeaderText="Injury Type" SortExpression="INJURY_TYPE" FilterControlWidth="77%"
                                                        UniqueName="INJURY_TYPE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjuryTyp" runat="server" Text='<%# Bind("INJURY_TYPE") %>' Style="text-transform: uppercase;"
                                                                TabIndex="4" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjuryTyp" runat="server" SkinID="NoBold" Text='<%# Eval("INJURY_TYPE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="155px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BODY_PART" FilterControlAltText="Filter BODY_PART  column"
                                                        HeaderText="Body Part" SortExpression="BODY_PART" FilterControlWidth="77%" UniqueName="BODY_PART"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbBodyPart" runat="server" Text='<%# Bind("BODY_PART") %>' Style="text-transform: uppercase;"
                                                                TabIndex="5" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblBodyPart" runat="server" SkinID="NoBold" Text='<%# Eval("BODY_PART") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EXTREMITY" FilterControlAltText="Filter EXTREMITY  column"
                                                        HeaderText="Extremity" SortExpression="EXTREMITY" FilterControlWidth="77%" UniqueName="EXTREMITY"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbExtremity" runat="server" Text='<%# Bind("EXTREMITY") %>' Style="text-transform: uppercase;"
                                                                TabIndex="6" Width="85%" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblExtremity" runat="server" SkinID="NoBold" Text='<%# Eval("EXTREMITY") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STRUCTURE_1" FilterControlAltText="Filter STRUCTURE_1  column"
                                                        HeaderText="Structure 1" SortExpression="STRUCTURE_1" FilterControlWidth="77%"
                                                        UniqueName="STRUCTURE_1" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStructure_1" runat="server" Text='<%# Bind("STRUCTURE_1") %>' Style="text-transform: uppercase;"
                                                                TabIndex="7" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStructure_1" runat="server" SkinID="NoBold" Text='<%# Eval("STRUCTURE_1") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STRUCTURE_2" FilterControlAltText="Filter STRUCTURE_2  column"
                                                        HeaderText="Structure 2" SortExpression="STRUCTURE_2" FilterControlWidth="77%"
                                                        UniqueName="STRUCTURE_2" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStructure_2" runat="server" Text='<%# Bind("STRUCTURE_2") %>' Style="text-transform: uppercase;"
                                                                TabIndex="8" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStructure_2" runat="server" SkinID="NoBold" Text='<%# Eval("STRUCTURE_2") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STRUCTURE_3" FilterControlAltText="Filter STRUCTURE_3  column"
                                                        HeaderText="Structure 3" SortExpression="STRUCTURE_3" FilterControlWidth="77%"
                                                        UniqueName="STRUCTURE_3" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStructure_3" runat="server" Text='<%# Bind("STRUCTURE_3") %>' Style="text-transform: uppercase;"
                                                                TabIndex="9" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStructure_3" runat="server" SkinID="NoBold" Text='<%# Eval("STRUCTURE_3") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STRUCTURE_4" FilterControlAltText="Filter STRUCTURE_4  column"
                                                        HeaderText="Structure 4" SortExpression="STRUCTURE_4" FilterControlWidth="77%"
                                                        UniqueName="STRUCTURE_4" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStructure_4" runat="server" Text='<%# Bind("STRUCTURE_4") %>' Style="text-transform: uppercase;"
                                                                TabIndex="10" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStructure_4" runat="server" SkinID="NoBold" Text='<%# Eval("STRUCTURE_4") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STRUCTURE_5" FilterControlAltText="Filter STRUCTURE_5  column"
                                                        HeaderText="Structure 5" SortExpression="STRUCTURE_5" FilterControlWidth="77%"
                                                        UniqueName="STRUCTURE_5" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStructure_5" runat="server" Text='<%# Bind("STRUCTURE_5") %>' Style="text-transform: uppercase;"
                                                                TabIndex="11" Width="85%" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStructure_5" runat="server" SkinID="NoBold" Text='<%# Eval("STRUCTURE_5") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SEVERITY" FilterControlAltText="Filter SEVERITY  column"
                                                        HeaderText="Severity" SortExpression="SEVERITY" FilterControlWidth="77%" UniqueName="SEVERITY"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSeverity" runat="server" Text='<%# Bind("SEVERITY") %>' MaxLength="40" Style="text-transform: uppercase;"
                                                                TabIndex="12" Width="85%"  ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSeverity" runat="server" SkinID="NoBold" Text='<%# Eval("SEVERITY") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INJURY_LOCATION" FilterControlAltText="Filter INJURY_LOCATION  column"
                                                        HeaderText="Injury Location" SortExpression="INJURY_LOCATION" FilterControlWidth="77%"
                                                        UniqueName="INJURY_LOCATION" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjuryLocatn" runat="server" Text='<%# Bind("INJURY_LOCATION") %>' Style="text-transform: uppercase;"
                                                                TabIndex="13" Width="85%" MaxLength="100" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjuryLocatn" runat="server" SkinID="NoBold" Text='<%# Eval("INJURY_LOCATION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="115px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="115px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ONSET_DATE" FilterControlAltText="Filter Onstedate  column"
                                                        HeaderText="Onset Date" SortExpression="ONSET_DATE" FilterControlWidth="77%"
                                                        DataType="System.DateTime" UniqueName="ONSET_DATE" CurrentFilterFunction="EqualTo"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpOnsetDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                DbSelectedDate='<%# Bind("ONSET_DATE","{0:MM-dd-yyyy}") %>' Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diOnsetDate" runat="server" 
                                                                    TabIndex="14">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblOnsetDate" runat="server" SkinID="NoBold" Text='<%# Eval("ONSET_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CLOSED_DATE" FilterControlAltText="Filter CLOSED_DATE  column"
                                                        HeaderText="Closed Date" SortExpression="CLOSED_DATE" FilterControlWidth="77%"
                                                        UniqueName="CLOSED_DATE" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpClosedDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                DbSelectedDate='<%# Bind("CLOSED_DATE","{0:MM-dd-yyyy}") %>' Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diClosedDate" runat="server" 
                                                                    TabIndex="15">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblClosedDate" runat="server" SkinID="NoBold" Text='<%# Eval("CLOSED_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SPORT_CODE" FilterControlAltText="Filter SPORT_CODE  column"
                                                        HeaderText="Sport Code" SortExpression="SPORT_CODE" FilterControlWidth="77%"
                                                        UniqueName="SPORT_CODE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSportCode" runat="server" Text='<%# Bind("SPORT_CODE") %>' Style="text-transform: uppercase;"
                                                                TabIndex="16" Width="85%" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSportDate" runat="server" SkinID="NoBold" Text='<%# Eval("SPORT_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="POS_CODE" FilterControlAltText="Filter POS_CODE  column"
                                                        HeaderText="Pos Code" SortExpression="POS_CODE" FilterControlWidth="77%" UniqueName="POS_CODE"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbPOSCode" runat="server" Text='<%# Bind("POS_CODE") %>' Style="text-transform: uppercase;"
                                                                TabIndex="17" Width="85%" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPOSDate" runat="server" SkinID="NoBold" Text='<%# Eval("POS_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SURGERY_FLAG" FilterControlAltText="Filter SURGERY_FLAG  column"
                                                        HeaderText="Surgery Flag" SortExpression="SURGERY_FLAG" FilterControlWidth="70%"
                                                        UniqueName="SURGERY_FLAG" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSurgeryFlag" runat="server" Text='<%# Bind("SURGERY_FLAG") %>' Style="text-transform: uppercase;"
                                                                TabIndex="18" Width="85%" MaxLength="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSurgeryFlag" runat="server" SkinID="NoBold" Text='<%# Eval("SURGERY_FLAG") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="85px" Wrap="True"
                                                            Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="85px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS  column"
                                                        HeaderText="Status" SortExpression="STATUS" FilterControlWidth="65%" UniqueName="STATUS"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStatus" runat="server" Text='<%# Bind("STATUS") %>' TabIndex="19" Style="text-transform: uppercase;"
                                                                Width="85%" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStatus" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INJURY_TIME" FilterControlAltText="Filter INJURY_TIME  column"
                                                        HeaderText="Injury Time" SortExpression="INJURY_TIME" FilterControlWidth="77%"
                                                        UniqueName="INJURY_TIME" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpInjuryDate" runat="server" MaxDate="01-JAN-3000" MinDate="01-JAN-1800"
                                                                DbSelectedDate='<%# Bind("INJURY_TIME","{0:dd-MMM-yyyy}") %>' Width="120px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diOnsetDate" runat="server" 
                                                                    TabIndex="20">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblInjuryDte" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvInjuryDate" runat="server" ControlToValidate="rdpInjuryDate"
                                                                Display="Dynamic" ErrorMessage="<br/>Please select Injury Time" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjuryDate" runat="server" SkinID="NoBold" Text='<%# Eval("INJURY_TIME","{0:dd-MMM-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TEAM_STATUS" FilterControlAltText="Filter TEAM_STATUS  column"
                                                        HeaderText="Team Status" SortExpression="TEAM_STATUS" FilterControlWidth="77%"
                                                        UniqueName="TEAM_STATUS" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbTeamStatus" runat="server" Text='<%# Bind("TEAM_STATUS") %>'
                                                                TabIndex="21" Width="85%" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblTeamStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvTeamStatus" runat="server" ControlToValidate="rtbTeamStatus"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Team Status" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTeamStatus" runat="server" SkinID="NoBold" Text='<%# Eval("TEAM_STATUS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="LEAGUE_STATUS" FilterControlAltText="Filter LEAGUE_STATUS  column"
                                                        HeaderText="League Status" SortExpression="LEAGUE_STATUS" FilterControlWidth="77%"
                                                        UniqueName="LEAGUE_STATUS" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbLeagueStatus" runat="server" Text='<%# Bind("LEAGUE_STATUS") %>'
                                                                TabIndex="22" Width="85%" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblLeagueStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvLeagueStatus" runat="server" ControlToValidate="rtbLeagueStatus"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter League Status" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLeagueStatus" runat="server" SkinID="NoBold" Text='<%# Eval("LEAGUE_STATUS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INJ_SEQUENCE" FilterControlAltText="Filter INJ_SEQUENCE  column"
                                                        HeaderText="Inj Seq" SortExpression="INJ_SEQUENCE" FilterControlWidth="73%" UniqueName="INJ_SEQUENCE"
                                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbInjSeq" runat="server" Text='<%# Bind("INJ_SEQUENCE") %>' NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                                TabIndex="22" Width="65%" MaxLength="3" Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblInjSeq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvInjSeq" runat="server" ControlToValidate="rntbInjSeq"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Inj Seq" ForeColor="Red" ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjSeq" runat="server" SkinID="NoBold" Text='<%# Eval("INJ_SEQUENCE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="95px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Right"  VerticalAlign="Top" Width="95px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INJURY_OCCURENCE" FilterControlAltText="Filter INJURY_OCCURENCE  column"
                                                        HeaderText="Inj Occur" SortExpression="INJURY_OCCURENCE" FilterControlWidth="77%"
                                                        UniqueName="INJURY_OCCURENCE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbInjOccur" runat="server" Text='<%# Bind("INJURY_OCCURENCE") %>' MaxLength="50"
                                                                TabIndex="23" Width="65%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblInjOccur" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvInjOccur" runat="server" ControlToValidate="rtbInjOccur"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Inj Occur" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblInjOccur" runat="server" SkinID="NoBold" Text='<%# Eval("INJURY_OCCURENCE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CHRONIC_INJURY" FilterControlAltText="Filter CHRONIC_INJURY  column"
                                                        HeaderText="Chronic Inj" SortExpression="CHRONIC_INJURY" FilterControlWidth="77%"
                                                        UniqueName="CHRONIC_INJURY" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbChronicInj" runat="server" Text='<%# Bind("CHRONIC_INJURY") %>'
                                                                TabIndex="24" Width="65%" MaxLength="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblChronicInj" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvChronicInj" runat="server" ControlToValidate="rtbChronicInj"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Chronic Inj" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblChronicInjr" runat="server" SkinID="NoBold" Text='<%# Eval("CHRONIC_INJURY") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DATE_SENT_TO_LEAGUE" FilterControlAltText="Filter DATE_SENT_TO_LEAGUE  column"
                                                        HeaderText="Date Sent To League" SortExpression="DATE_SENT_TO_LEAGUE" FilterControlWidth="77%"
                                                        UniqueName="DATE_SENT_TO_LEAGUE" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpSendtoDate" runat="server" MaxDate="01-JAN-3000" MinDate="01-JAN-1800"
                                                                DbSelectedDate='<%# Bind("DATE_SENT_TO_LEAGUE","{0:dd-MMM-yyyy}")%>' Width="120px" DateInput-DateFormat="MM-dd-yyyy">
                                                                <DateInput ID="diSendtoDate" runat="server" 
                                                                    TabIndex="25">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblDatetoLeague" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvSendToDate" runat="server" ControlToValidate="rdpSendtoDate"
                                                                Display="Dynamic" ErrorMessage="<br/>Please select Date to League" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDateChronicInjr" runat="server" SkinID="NoBold" Text='<%# Eval("DATE_SENT_TO_LEAGUE","{0:dd-MMM-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EQUIVALENCE" FilterControlAltText="Filter EQUIVALENCE  column"
                                                        HeaderText="Equivalence" SortExpression="EQUIVALENCE" FilterControlWidth="77%"
                                                        UniqueName="EQUIVALENCE" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEquivalence" runat="server" Text='<%# Bind("EQUIVALENCE") %>'
                                                                TabIndex="26" Width="65%" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblEquivalence" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvEquivalence" runat="server" ControlToValidate="rtbEquivalence"
                                                                Display="Dynamic" ErrorMessage="<br/>Please enter Equivalence" ForeColor="Red"
                                                                ValidationGroup="vgInjuries"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEquivalence" runat="server" SkinID="NoBold" Text='<%# Eval("EQUIVALENCE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="true"
                                                            Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="True" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                        ConfirmTextFields="PLAYER_ID" ConfirmTextFormatString="Are you sure you want to delete this Injury - {0}?">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsInjury" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="INJURY_INTERFACE" OrderBy="it.Player_id">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgBatches" DbType="Int32" Name="ADS_BCH_ID" PropertyName="SelectedValue" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="rgBatches" DbType="Int32" Name="ADS_BCH_ID" PropertyName="SelectedValue" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvTreatments" runat="server" Width="100%">
                            <table id="tblTreatments" runat="server" width="100%" style="table-layout: fixed;">
                                <tr>
                                    <td colspan="2">
                                        <telerik:RadGrid ID="rgTreatments" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                            AllowAutomaticUpdates="True" AllowFilteringByColumn="False" AllowSorting="True"
                                            AllowPaging="true" PagerStyle-AlwaysVisible="true" DataSourceID="edsTreatment"
                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" PagerStyle-PageButtonCount="5">
                                            <ClientSettings>
                                                <ClientEvents OnGridCreated="rgTreatments_OnGridCreated" OnCommand="Treatment_OnCommand" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <ValidationSettings ValidationGroup="vgTreatments" />
                                            <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="Top" InsertItemPageIndexAction="ShowItemOnCurrentPage" 
                                                DataKeyNames="TREAT_INT_ID" DataSourceID="edsTreatment" EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="Add Treatment" />
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add Treatment" CommandName="InitInsert" OnClientClick="return AddTretmntRecordButton_OnClientClick(this); " />
                                                            </td>
                                                            <td style="white-space: nowrap">
                                                                <asp:LinkButton ID="lnkAddTreatment" runat="server" Text="Add Treatment" CommandName="InitInsert"
                                                                    ToolTip="Add Treatment" SkinID="NoBold" OnClientClick="return AddTretmntRecordButton_OnClientClick(this); "></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkTreatmentsClearFilter" runat="server" Text="Clear Filter"
                                                                    CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkTreatmentsShowHideFilter" runat="server" Text="Show Filter"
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
                                                        UniqueName="EditCommandColumn">
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="EPISODE_NUM" FilterControlAltText="Filter EPISODE_NUM column"
                                                        HeaderText="Episode Num" SortExpression="EPISODE_NUM" UniqueName="EPISODE_NUM"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEpisodeNum" runat="server" SkinID="NoBold" MaxLength="20"
                                                                TabIndex="1" Width="95%" Text='<%# Bind("EPISODE_NUM") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblEpisodeNumStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvInjury" runat="server" ValidationGroup="vgTreatments"
                                                                ControlToValidate="rtbEpisodeNum" ForeColor="Red" ErrorMessage="<br>Please enter Episode Num"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEpisodeNum" runat="server" SkinID="NoBold" Text='<%# Eval("EPISODE_NUM") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="195px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="195px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TREATMENT_DATE" FilterControlAltText="Filter TREATMENT_DATE column"
                                                        HeaderText="Treatment Date" SortExpression="TREATMENT_DATE" UniqueName="TREATMENT_DATE"
                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="65%" DataType="System.DateTime"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdptreatment" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                DbSelectedDate='<%# Bind("TREATMENT_DATE","{0:MM-dd-yyyy}")%>' Width="100px">
                                                                <DateInput ID="diTreatDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                    TabIndex="2">
                                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblTreatmentDte" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvTreatmentdate" runat="server" ValidationGroup="vgTreatments"
                                                                ControlToValidate="rdptreatment" ForeColor="Red" ErrorMessage="<br>Please enter Treatment Date"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTreatment" runat="server" SkinID="NoBold" Text='<%# Bind("TREATMENT_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TREATMENT" FilterControlAltText="Filter TREATMENT column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Description" SortExpression="TREATMENT"
                                                        UniqueName="TREATMENT" FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" runat="server" TextMode="MultiLine" SkinID="NoBold" Style="text-transform: uppercase;"
                                                                MaxLength="240" TabIndex="3" Width="180px" Text='<%# Bind("TREATMENT") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("TREATMENT") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DURATION" FilterControlAltText="Filter DURATION column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Duration" SortExpression="DURATION"
                                                        UniqueName="DURATION" FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbDuration" runat="server" MaxLength="12" 
                                                                NumberFormat-DecimalDigits="2" Text='<%# Bind("DURATION") %>' TabIndex="4" Style="text-align: right"
                                                                Width="85px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDurations" runat="server" SkinID="NoBold" Text='<%# Eval("DURATION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="110px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="110px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                                        HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS" FilterControlWidth="80%"
                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbComments" runat="server" TextMode="MultiLine" SkinID="NoBold" Style="text-transform: uppercase;"
                                                                Width="180px" MaxLength="240" TabIndex="5" Text='<%# Bind("COMMENTS") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDatacomments" runat="server" SkinID="NoBold" Text='<%# Eval("COMMENTS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TREATMENT_GROUP" FilterControlAltText="Filter TREATMENT_GROUP column"
                                                        HeaderText="Treatment Group" SortExpression="TREATMENT_GROUP" UniqueName="TREATMENT_GROUP"
                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbTreatmntgrp" runat="server" TabIndex="6" SkinID="NoBold"
                                                                Width="100px" MaxLength="40" Text='<%# Bind("TREATMENT_GROUP") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblTreatmentGrp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvTreatmentGrp" runat="server" ValidationGroup="vgTreatments"
                                                                ControlToValidate="rtbTreatmntgrp" ForeColor="Red" ErrorMessage="<br>Please enter Treatment Group"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEInjBilateral" runat="server" SkinID="NoBold" Text='<%# Eval("TREATMENT_GROUP") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="145px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="155px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TREATED_BY" FilterControlAltText="Filter TREATED_BY column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Treated By" SortExpression="TREATED_BY"
                                                        UniqueName="TREATED_BY" FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbTreated" runat="server" TabIndex="7" SkinID="NoBold" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Width="100px" MaxLength="50" Text='<%# Bind("TREATED_BY") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblTreatedBy" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvTreatedBy" runat="server" ValidationGroup="vgTreatments"
                                                                ControlToValidate="rtbTreated" ForeColor="Red" ErrorMessage="<br>Please enter Treated By"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTreatedBy" runat="server" SkinID="NoBold" Text='<%# Eval("TREATED_BY") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="140px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TRAINER_NAME" FilterControlAltText="Filter TRAINER_NAME column"
                                                        CurrentFilterFunction="StartsWith" HeaderText="Trainer Name" SortExpression="TRAINER_NAME"
                                                        UniqueName="TRAINER_NAME" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbTrainerName" runat="server" TabIndex="8" Width="100px"
                                                                ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="50" SkinID="NoBold" Text='<%# Bind("TRAINER_NAME") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblTrainerName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvTrainerName" runat="server" ValidationGroup="vgTreatments"
                                                                ControlToValidate="rtbTrainerName" ForeColor="Red" ErrorMessage="<br>Please enter Trainer Name"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEInjEncInitial" runat="server" SkinID="NoBold" Text='<%# Eval("TRAINER_NAME") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="140px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="UNITS" FilterControlAltText="Filter UNITS column"
                                                        CurrentFilterFunction="EqualTo" HeaderText="Units" SortExpression="UNITS" UniqueName="UNITS"
                                                        FilterControlWidth="65%" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbUnit" runat="server" MaxLength="12" MinValue="-99999999.99" MaxValue="99999999.99"
                                                                NumberFormat-DecimalDigits="2" Text='<%# Bind("UNITS") %>' TabIndex="9" Style="text-align: right"
                                                                Width="85%" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblUnits" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvUnits" runat="server" ValidationGroup="vgTreatments"
                                                                ControlToValidate="rntbUnit" ForeColor="Red" ErrorMessage="<br>Please enter Units"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDataUnits" runat="server" SkinID="NoBold" Text='<%# Eval("UNITS") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle Font-Bold="false" HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn"
                                                        ConfirmTextFields="EPISODE_NUM" ConfirmTextFormatString="Are you sure you want to delete this Treatment - {0}?">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsTreatment" runat="server" DefaultContainerName="EntitiesADSDataImport"
                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                            EntitySetName="TREATMENT_INTERFACE" OrderBy="it.EPISODE_NUM">
                                            <InsertParameters>
                                                <asp:ControlParameter ControlID="rgBatches" DbType="Int32" Name="ADS_BCH_ID" PropertyName="SelectedValue" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:ControlParameter ControlID="rgBatches" DbType="Int32" Name="ADS_BCH_ID" PropertyName="SelectedValue" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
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
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                    <asp:HiddenField ID="hfRowSelect" runat="server" />
                    <asp:HiddenField ID="hfSportId" runat="server" />
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:HiddenField ID="hfSportCode" runat="server" />
                    <asp:HiddenField ID="hfBrowHt" runat="server"/>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
