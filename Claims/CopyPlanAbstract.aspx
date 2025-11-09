<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyPlanAbstract.aspx.vb"
    Inherits="Claims_CopyPalnAbstract" %>

<%@ Register Src="~/Tools/ucClaimPlanSearch.ascx" TagName="ucClaimPlanSearch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCopyPlanAbstract" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCopyPlanAbstract" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCopyPlanAbstract" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCopyPlanAbstract" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCopyPlanAbstract">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCopyPlanAbstract" LoadingPanelID="ralpCopyPlanAbstract" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsManualCardTxns" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";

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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    if (document.getElementById("<%= hfPlanId.ClientID %>").value == "") {
                        EmptyDestinationDetails();
                        if ($find("<%= rgDestinationDetails.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            EmptyDestinationDetails();
                            $telerik.findElement($find("<%= rgDestinationDetails.ClientID %>").get_element(), "lnkShowFilter").click();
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());

                        }
                    }
                }

                function rbFind_OnClientClicked(sender) {
                    ucClaimPlanSearch();
                    return false;
                }

                function ReturnSelectedPlan(PlnClmInfoId, GrpID, PlnID, GroupNum, name, pln_typ_code, effdate, termdate, PlanNum) {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
                    document.getElementById("<%= hfPlanId.ClientID %>").value = PlnID;
                    document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value = PlnClmInfoId;
                    $find("<%= rtbGrpNum.ClientID %>").set_value(GroupNum);
                    $find("<%= rtbGrpName.ClientID %>").set_value(name);
                    $find("<%= rtbPlan.ClientID %>").set_value(PlanNum);
                    $find("<%= rtbEffDate.ClientID %>").set_value(effdate);
                    $find("<%= rtbTermDate.ClientID %>").set_value(termdate);
                    $find("<%= rtbType.ClientID %>").set_value(pln_typ_code);
                    BindDestinationDetails();
                }

                // Source Block

                function rcbBenefitLevel_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }
                function rcbBenefitLevel_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["PlnClmInfoId"] = document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value
                }


                function rcbBenefitLevel_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfAcclvlId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbBenefitCode_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbBenefitCode_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["PlnClmInfoId"] = document.getElementById("<%= hfPlnClmInfoId.ClientID %>").value
                    args.get_context()["AcclvlId"] = document.getElementById("<%= hfAcclvlId.ClientID %>").value
                }

                function rcbBenefitCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfBenId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                //    Destination Details grid
                var lnkDestFilter = "Y"

                function rgDestinationDetails_OnGridCreated(sender, args) {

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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHt = browserWinHeight - 200;
                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                function BindDestinationDetails() {
                    $find("<%=ralpCopyPlanAbstract.ClientID %>").show("<%=tblCopyPlanAbstract.ClientID %>");
                    var PlanId = document.getElementById("<%= hfPlanId.CLientID %>").value;
                    var rgDestinationDetails = $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView();
                    var sortExpressions = $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpressions = $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView().get_filterExpressions();
                    sortExpressionsAsSQL = sortExpressions.toString();
                    if (PlanId != "") {
                        PageMethods.GetDetinationDetails(PlanId, rgDestinationDetails.get_currentPageIndex(), rgDestinationDetails.get_pageSize(), sortExpressionsAsSQL, filterExpressions.toList(), GetDestinationDetailsSuccess, GetDestinationDetailsFailure);
                    }
                }

                function GetDestinationDetailsSuccess(DetinationDetailsList) {
                    var rgDestinationDetails = $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView();

                    if (DetinationDetailsList.length > 0) {
                        if (DetinationDetailsList[0].ErrMsg == "SUCCESS") {
                            rgDestinationDetails.set_virtualItemCount(DetinationDetailsList[0].RowCount);
                            rgDestinationDetails.set_dataSource(DetinationDetailsList);
                            rgDestinationDetails.dataBind();
                            rgDestinationDetails_OnGridCreated($find("<%=rgDestinationDetails.ClientID %>"), "");
                        }
                        else {
                            alert(DetinationDetailsList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyDestinationDetails();
                    }
                    $find("<%=ralpCopyPlanAbstract.ClientID %>").hide("<%=tblCopyPlanAbstract.ClientID %>");
                }

                function GetDestinationDetailsFailure(result) {
                    alert(result.get_message());
                }

                function EmptyDestinationDetails() {
                    var rgDestinationDetails = $find("<%= rgDestinationDetails.ClientID%>").get_masterTableView();
                    rgDestinationDetails.clearSelectedItems();
                    rgDestinationDetails.set_virtualItemCount(0);
                    rgDestinationDetails.set_dataSource(new Array());
                    rgDestinationDetails.dataBind();
                    rgDestinationDetails_OnGridCreated($find("<%= rgDestinationDetails.ClientID %>"), "");
                    $find("<%=ralpCopyPlanAbstract.ClientID %>").hide("<%=tblCopyPlanAbstract.ClientID %>");
                }

                function rgDestinationDetails_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindDestinationDetails();
                    }
                    else {
                        EmptyDestinationDetails();
                    }
                }

                function lnkShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        lnkDestFilter = "N"
                        $telerik.findElement($find("<%= rgDestinationDetails.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        lnkDestFilter = "N"
                        $telerik.findElement($find("<%= rgDestinationDetails.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        ClearDestFilter();
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender, args) {
                    ClearDestFilter();
                    return false;
                }

                function ClearDestFilter() {
                    var rgDestinationDetails = $find("<%= rgDestinationDetails.ClientID %>");
                    var filterRow = $telerik.$(rgDestinationDetails.get_element()).find(".rgFilterRow");
                    var GrpNum = $telerik.findElement(filterRow[0], "grp_num");
                    var GrpName = $telerik.findElement(filterRow[0], "grp_name");
                    var PlanNum = $telerik.findElement(filterRow[0], "pln_num");
                    var PlanType = $telerik.findElement(filterRow[0], "plan_type");
                    var PlanEffDate = $telerik.findElement(filterRow[0], "effective_date");
                    var PlanTermDate = $telerik.findElement(filterRow[0], "termination_date");

                    rgDestinationDetails.get_masterTableView().get_filterExpressions().clear();

                    if (GrpNum.value != "" || GrpName.value != "" || PlanNum.value != "" || PlanType.value != "" || PlanEffDate.value != "" || PlanTermDate.value != "") {
                        BindDestinationDetails();
                    }

                    GrpNum.value = "";
                    GrpName.value = "";
                    PlanNum.value = "";
                    PlanType.value = "";
                    PlanEffDate.value = "";
                    PlanTermDate.value = "";
                    return false;
                }

                function imgDestRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfPlanId.ClientID %>").value == "") {
                        BindDestinationDetails()
                    } else {
                        BindDestinationDetails();
                    }
                    return false;
                }

                function rbInverseAll_OnClientClicked(sender, args) {
                    var row = $find("<%= rgDestinationDetails.ClientID %>").get_masterTableView().get_dataItems();
                    if (row.length > 0) {
                        for (var item = 0; item < row.length; item++) {
                            if (row[item].get_selected()) {
                                row[item].set_selected(false);
                            }
                            else
                                row[item].set_selected(true);
                        }
                    }
                }

                function rbCopyAbstract_OnClientClicked(sender, args) {
                    var SelPlanId = "";
                    var rgDestinationDetails = $find('<%=rgDestinationDetails.ClientID %>').get_masterTableView().get_selectedItems()
                    for (var i = 0; i < rgDestinationDetails.length; i++) {
                        if (SelPlanId == "") {
                            SelPlanId = $find('<%=rgDestinationDetails.ClientID %>').get_masterTableView().get_selectedItems()[i].getDataKeyValue("pln_id");
                        }
                        else {
                            SelPlanId = SelPlanId + "," + $find('<%=rgDestinationDetails.ClientID %>').get_masterTableView().get_selectedItems()[i].getDataKeyValue("pln_id");
                        }
                    }

                    var PlnClmInfoId = document.getElementById("<%= hfPlnClmInfoId.CLientID %>").value;
                    var SrcPlnId = document.getElementById("<%= hfPlanId.CLientID %>").value;
                    var SrcAccLvlID = document.getElementById("<%= hfAcclvlId.CLientID %>").value;
                    var SrcBenID = document.getElementById("<%= hfBenId.CLientID %>").value;
                    PageMethods.CopyAbstract(PlnClmInfoId, SrcPlnId, SrcAccLvlID, SrcBenID, SelPlanId, GetDestinationDetailsSuccess, GetDestinationDetailsFailure);
                    function GetDestinationDetailsSuccess(retVal) {
                        if (retVal != "SUCCESS") {                            
                            alert(retVal);
                            $find("<%= rtbGrpNum.ClientID %>").set_value("");
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            $find("<%= rtbPlan.ClientID %>").set_value("");
                            $find("<%= rtbEffDate.ClientID %>").set_value("");
                            $find("<%= rtbTermDate.ClientID %>").set_value("");
                            $find("<%= rtbType.ClientID %>").set_value("");
                            $find("<%= rcbBenefitLevel.ClientID %>").clearSelection();
                            $find("<%= rcbBenefitCode.ClientID %>").clearSelection();
                            EmptyDestinationDetails();
                            return false;
                        }
                    }
                    function GetDestinationDetailsFailure(result) {
                        alert(retVal);
                    }
                }

                function rbCopyAbrtract_OnClientClicking(sender, args) {
                    var rgDestinationDetails = $find('<%=rgDestinationDetails.ClientID %>').get_masterTableView();
                    if (rgDestinationDetails.get_selectedItems().length == 0) {
                        alert("Please select atleast one record ");
                        args.set_cancel(true);
                    }
                }
                             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCopyPlanAbstract" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="padding-left: 12px">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Enter Value for Find" OnClientClick="return rbFind_OnClientClicked(this);" />
                            </td>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 110px;">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td style="width: 260px;">
                                        </td>
                                        <td style="width: 100px;">
                                            <asp:Label ID="lblPlanType" runat="server" Text="Plan"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 110px;">
                                            <telerik:RadTextBox ID="rtbGrpNum" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 260px;">
                                            <telerik:RadTextBox ID="rtbGrpName" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="250px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadTextBox ID="rtbPlan" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="90px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadTextBox ID="rtbType" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="90px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadTextBox ID="rtbEffDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="90px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadTextBox ID="rtbTermDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="90px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <uc:ucClaimPlanSearch ID="ucClaimPlanSearch" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblBenefitLevel" runat="server" Text="Benefit Level"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbBenefitLevel" runat="server" Width="150px" DropDownWidth="150px"
                                    AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                    TabIndex="1" DataValueField="acc_lvl_id" DataTextField="acc_lvl_code" OnClientSelectedIndexChanged="rcbBenefitLevel_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" OnClientItemsRequesting="rcbBenefitLevel_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbBenefitLevel_OnClientItemsRequested" ResolvedRenderMode="Classic">
                                    <WebServiceSettings Path="CopyPlanAbstract.aspx" Method="GetBenefitLevel">
                                    </WebServiceSettings>
                                    <ClientItemTemplate>
                                                                 #= Text#
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:Label ID="lblBenefitCode" runat="server" Text="Benefit Code"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbBenefitCode" runat="server" Width="150px" DropDownWidth="500px"
                                    AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                    TabIndex="2" OnClientSelectedIndexChanged="rcbBenefitCode_OnClientSelectedIndexChanged"
                                    DataValueField="ben_id" DataTextField="ben_code" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true" OnClientItemsRequested="rcbBenefitCode_OnClientItemsRequested"
                                    OnClientItemsRequesting="rcbBenefitCode_OnClientItemsRequesting" ResolvedRenderMode="Classic">
                                    <WebServiceSettings Path="CopyPlanAbstract.aspx" Method="GetBenefitCode">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 100px">
                                                    <asp:Label ID="lblBenCode" runat="server" Text="Benefit Code"></asp:Label>
                                                </td>
                                                <td style="width: 350px">
                                                    <asp:Label ID="lblBenDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>                                          
                                                <table width="100%">
                                                    <tr>
                                                        <td align="left" style="width: 100px;">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" style="width: 350px;">
                                                            #= Attributes.description #
                                                        </td>
                                                    </tr>
                                                </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                    <table runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgDestinationDetails" runat="server" HeaderStyle-Font-Bold="true"
                                    AllowMultiRowSelection="true" AllowSorting="True" AllowFilteringByColumn="true"
                                    Width="100%" EnableViewState="false" AllowPaging="true" PagerStyle-Mode="NextPrevAndNumeric"
                                    PagerStyle-Visible="true" PageSize="10" PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="15">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgDestinationDetails_OnGridCreated" OnCommand="rgDestinationDetails_OnCommand" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView ClientDataKeyNames="pln_id" DataKeyNames="pln_id" AutoGenerateColumns="false"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                There are no records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                                        <CommandItemTemplate>
                                            <table id="tblReprintTxn" runat="server" width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap; width: 60%;">
                                                        <asp:Label ID="lblDestinationDetails" runat="server" Text="Destination Details" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="right" style="width: 4.5%; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 3.8%; white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 1%;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgDestRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                            ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderText="Copy To" HeaderStyle-Width="35px" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" ItemStyle-Width="35px" HeaderStyle-Font-Bold="true"
                                                ItemStyle-Wrap="false">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="grp_num" HeaderText="Grp Num" FilterControlAltText="Filter grp_num column"
                                                SortExpression="grp_num" UniqueName="grp_num" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                                ItemStyle-Width="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="grp_name" HeaderText="Grp Name" FilterControlAltText="Filter grp_name column"
                                                SortExpression="grp_name" UniqueName="grp_name" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="250px"
                                                ItemStyle-Width="250px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="60%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pln_num" HeaderText="Pln Name" FilterControlAltText="Filter pln_num column"
                                                SortExpression="pln_num" UniqueName="pln_num" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="plan_type" HeaderText="Plan Type" FilterControlAltText="Filter plan_type column"
                                                SortExpression="plan_type" UniqueName="plan_type" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                FilterControlWidth="80%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="effective_date" HeaderText="Eff Date" FilterControlAltText="Filter effective_date column"
                                                SortExpression="effective_date" UniqueName="effective_date" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}"
                                                HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="termination_date" HeaderText="Term Date" FilterControlAltText="Filter termination_date column"
                                                SortExpression="termination_date" UniqueName="termination_date" HeaderStyle-HorizontalAlign="Center"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}"
                                                HeaderStyle-Width="80px" ItemStyle-Width="80px" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfPlanId" runat="server" />
                                <asp:HiddenField ID="hfGrpId" runat="server" />
                                <asp:HiddenField ID="hfPlnClmInfoId" runat="server" />
                                <asp:HiddenField ID="hfAcclvlId" runat="server" />
                                <asp:HiddenField ID="hfBenId" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table width="100%">
                        <tr>
                            <td width="100%" align="right">
                                <telerik:RadButton ID="rbInverseAll" runat="server" Text="Inverse All" AutoPostBack="false"
                                    TabIndex="3" OnClientClicked="rbInverseAll_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbCopyAbrtract" runat="server" TabIndex="4" Text="Copy Abstract"
                                    OnClientClicking="rbCopyAbrtract_OnClientClicking" OnClientClicked="rbCopyAbstract_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
