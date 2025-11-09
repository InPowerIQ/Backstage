<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PremiumRecon.aspx.vb" Inherits="Account_PremiumRecon" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucTreaties.ascx" TagName="ucTreaties" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style runat="server" type="text/css">
        .rbDecorated {
            width: 110px;
        }
    </style>
</head>
<body>
    <form id="fmPremRecon" runat="server">
        <asp:ScriptManager ID="smPremRecon" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPremRecon" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPremRecon" runat="server">
            <script type="text/javascript" language="javascript">
                var searchButton = "", alertFlag = "YES";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function Group_SelectedIndexChanged(sender, args) {
                    var rtbFromGroupName = $find("<%= rtbFromGroupName.ClientID %>");
                    var rtbToGroupName = $find("<%= rtbToGroupName.ClientID %>");
                    var grpname;
                    if (sender.get_text() != "")
                        grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    else
                        grpname = "";
                    if (sender.get_id().toString().indexOf("ucFromGroupForGrid") == -1) {
                        rtbToGroupName.set_value(grpname);
                    }
                    else {
                        rtbFromGroupName.set_value(grpname);
                    }
                }

                function Group_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        if (sender.get_id().toString().indexOf("ucFromGroupForGrid") == -1) {
                            $find("<%= rtbToGroupName.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbFromGroupName.ClientID %>").set_value("");
                        }
                        sender.clearSelection();
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function ibSearchGroup_OnClientClick(sender) {
                    if (sender.id.toString().indexOf("ibSearchFromGroup") != -1) {
                        searchButton = "FROM";
                    }
                    else
                        searchButton = "TO";
                    ucSearchGroup('', 'N');
                    return false;
                }

                function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                    if (searchButton == "FROM") {
                        $find("<%= rtbFromGroupName.ClientID %>").set_value(grp_name);
                        var rcbGroup = $find("<%= ucFromGroupForGrid.ClientID %>_rcbGroup");
                        rcbGroup.set_text(grp_num);
                    }
                    else {
                        $find("<%= rtbToGroupName.ClientID %>").set_value(grp_name);
                        var rcbGroup = $find("<%= ucToGroupForGrid.ClientID %>_rcbGroup");
                        rcbGroup.set_text(grp_num);
                    }
                }

                function ucTreatyReturn(try_id) {
                    var rcbParties = $find("<%= rcbParties.ClientID %>");
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    document.getElementById("<%= hfTryID.ClientID %>").value = try_id;
                    rtbName.set_value("");
                    rcbParties.clearSelection();
                    rcbParties.get_items().clear();
                    rcbParties.enable();
                    document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                }

                function imgSearchTreaty_OnClientClick(sender, args) {
                    ucTreaty();
                    return false;
                }

                 function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function rbGenExcel_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valPremRecon")) {
                        return false;
                    }

                    var rcbFromGroup = $find("<%= ucFromGroupForGrid.ClientID %>_rcbGroup").get_text();
                    var rcbToGroup = $find("<%= ucToGroupForGrid.ClientID %>_rcbGroup").get_text();
                    if (rcbFromGroup != "" && rcbToGroup != "" && rcbFromGroup > rcbToGroup) {
                        alert("Please check the Group Number Range");
                        return false;
                    }

                    var p_try_id = document.getElementById("<%= hfTryID.ClientID %>").value;
                    var p_carr_pty_id = document.getElementById("<%= hfPtyId.ClientID %>").value;
                    var p_from_earn_date = $find("<%= rdpErndFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    var p_to_earn_date = $find("<%= rdpErndToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    var p_rec_from_date = $find("<%= rdpRecFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    var p_rec_to_date = $find("<%= rdpRecToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

                    $find('<%= ralpPremRecon.ClientID %>').show('<%= divControl.ClientID %>');

                    var param;
                    if (sender.get_id().toString().indexOf("rbGenExcel") == -1) {
                        param = "+P_FOR_EXCEL=N+P_TREATY_ID=" + p_try_id + "+P_CARRIER_PTY_ID=" + p_carr_pty_id + "+P_CARRIER_NAME=+P_FROM_GRP_NUM=" + rcbFromGroup +
                            "+P_TO_GRP_NUM=" + rcbToGroup + "+P_FROM_EARN_DATE=" + p_from_earn_date + "+P_TO_EARN_DATE=" + p_to_earn_date + "+P_FROM_RECV_DATE=" + p_rec_from_date + "+P_TO_RECV_DATE=" + p_rec_to_date;

                         paramList = "+P_FOR_EXCEL=N+P_TREATY_ID=" + p_try_id + "+P_CARRIER_PTY_ID=" + p_carr_pty_id +
                            "+P_FROM_GRP_NUM=" + rcbFromGroup + "+P_TO_GRP_NUM=" + rcbToGroup +
                            "+P_FROM_EARN_DATE=" + $find("<%= rdpErndFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                            "+P_TO_EARN_DATE=" + $find("<%= rdpErndToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                            "+P_FROM_RECV_DATE=" + $find("<%= rdpRecFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                            "+P_TO_RECV_DATE=" + $find("<%= rdpRecToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.GetPremReconRpt("PremReconcileRpt01", paramList, "PDF", GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("prem_reconcile_rpt_01", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("prem_reconcile_rpt_01", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.GetPremReconRpt("PremReconcileRpt01", paramList, "PDF", GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                    else {
                        param = "+P_FOR_EXCEL=Y+CG$P_P_TREATY_ID=" + p_try_id + "+CG$P_P_FROM_GRP_NUM=" + rcbFromGroup +
                            "+CG$P_P_TO_GRP_NUM=" + rcbToGroup + "+CG$P_P_FROM_EARN_DATE=" + p_from_earn_date + "+CG$P_P_TO_EARN_DATE=" + p_to_earn_date + "+CG$P_P_FROM_RECV_DATE=" + p_rec_from_date + "+CG$P_P_TO_RECV_DATE=" + p_rec_to_date;
                        // Added by Muthukaalai on 05-Aug-2020 - To change the report calling method
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.CallTRDXStoredProcedure(p_try_id, rcbFromGroup, rcbToGroup, p_from_earn_date, p_to_earn_date, p_rec_from_date, p_rec_to_date, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("prem_reconcile_xls", "DELIMITEDDATA+DELIMITED_HDR=NO", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("prem_reconcile_xls", "DELIMITEDDATA+DELIMITED_HDR=NO", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.CallTRDXStoredProcedure(p_try_id, rcbFromGroup, rcbToGroup, p_from_earn_date, p_to_earn_date, p_rec_from_date, p_rec_to_date, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find('<%= ralpPremRecon.ClientID %>').hide('<%= divControl.ClientID %>');
                }

                function GetReportFileNameFailure(result) {
                    $find('<%= ralpPremRecon.ClientID %>').hide('<%= divControl.ClientID %>');
                    alert(result.get_message());
                }

                function rcbPartySearch_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["try_id"] = document.getElementById("<%= hfTryId.ClientID %>").value;
                }

                function rcbPartySearch_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            var err_msg = sender.get_items().getItem(0).get_attributes().getAttribute("err_msg");
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(err_msg);
                                return false;
                            }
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
                    }
                }


                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());

                        }
                    }
                }

                function rcbTreaties_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById("<%= hfTryID.ClientID %>").value = "";
                        sender.clearSelection();
                        var rtbName = $find("<%= rtbName.ClientID %>");
                        rtbName.set_value("");
                        var rcbParties = $find("<%= rcbParties.ClientID %>");
                        rcbParties.clearSelection();
                        rcbParties.get_items().clear();
                        rcbParties.disable();
                        document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                    }
                }

                function rcbTreaties_OnClientSelectedIndexChanged(sender, args) {
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    var rcbParties = $find("<%= rcbParties.ClientID %>");
                    var name;
                    if (sender.get_text() != "") {
                        name = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                        rcbParties.enable();
                    }
                    else {
                        name = "";
                        rcbParties.disable();
                    }
                    document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                    rtbName.set_value("");
                    rcbParties.clearSelection();
                    rcbParties.get_items().clear();
                }

                function cvTreaty_ClientValidationFunction(sender, args) {
                    var hfTryID = document.getElementById("<%= hfTryID.ClientID %>").value;
                    if (hfTryID == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    var rtbName = $find("<%= rtbName.ClientID %>");
                    var name;
                    if (sender.get_text() != "")
                        name = sender.get_selectedItem().get_attributes().getAttribute("name");
                    else
                        name = "";
                    rtbName.set_value(name);
                    document.getElementById("<%= hfPtyId.ClientID %>").value = sender.get_value();
                }

                function rcbParties_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                        sender.clearSelection();
                    }
                }

                function cvParties_ClientValidationFunction(sender, args) {
                    var hfPtyId = document.getElementById("<%= hfPtyId.ClientID %>").value;
                    if (hfPtyId == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                //Carrier search option
                function ibSearchCarrier_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfTryID.ClientID %>").value == "") {
                        alert("Please select Treaty");
                    }
                    else {
                        var grid = $find("<%= rgCarrier.ClientID %>");
                        $find("<%= rtbPartyNum.ClientID %>").set_value("");
                        $find("<%= rtbPartyName.ClientID %>").set_value("");
                        BindEmptyGrid();
                        $find("<%= rwCarrier.ClientID %>").show();
                    }
                    return false;
                }

                function BindEmptyGrid() {
                    var rgCarrier = $find("<%= rgCarrier.ClientID %>").get_masterTableView();
                    rgCarrier.clearSelectedItems();
                    rgCarrier.set_dataSource(new Array());
                    rgCarrier.dataBind();
                    rgCarrier_OnGridCreated($find("<%= rgCarrier.ClientID %>"), '');
                }

                function rbFndButton_OnClientClicking(sender, args) {
                    var rtbPartyNum = $find("<%= rtbPartyNum.ClientID %>").get_value();
                    var rtbPartyName = $find("<%= rtbPartyName.ClientID %>").get_value();
                    if (rtbPartyNum == "" && rtbPartyName == "") {
                        alert("Please enter Search Condition");
                    }
                    else
                        BindCarrierGrid();
                    args.set_cancel(true);
                }

                function BindCarrierGrid() {
                    var rtbPartyNum = $find("<%= rtbPartyNum.ClientID %>").get_value();
                    var rtbPartyName = $find("<%= rtbPartyName.ClientID %>").get_value();
                    var sortExpressions = $find("<%= rgCarrier.ClientID %>").get_masterTableView().get_sortExpressions();
                    var filterExpression = "";
                    if (rtbPartyNum != "")
                        filterExpression = "AND p.pty_num like '" + rtbPartyNum + "%'";
                    if (rtbPartyName != "") {
                        filterExpression = filterExpression + "AND p.name like '" + rtbPartyName + "%'";
                    }
                    sortExpressionsAsSQL = sortExpressions.toString();
                    $find("<%= ralpPremRecon.ClientID %>").show("<%= tblFind.ClientID %>");
                    PageMethods.GetPartiesList(sortExpressionsAsSQL, filterExpression, document.getElementById("<%= hfTryID.ClientID %>").value, GetPartiesListSuccess, GetPartiesListFailure);
                    return false;
                }

                function GetPartiesListSuccess(CarrierList) {
                    var rgCarrier = $find("<%= rgCarrier.ClientID %>").get_masterTableView();
                    if (CarrierList.length > 0) {
                        if (CarrierList[0].ErrMsg == "SUCCESS") {
                            rgCarrier.clearSelectedItems();
                            rgCarrier.set_virtualItemCount(CarrierList[0].RowCount);
                            rgCarrier.set_dataSource(CarrierList)
                            rgCarrier.dataBind();

                            //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                            var grid = $find("<%= rgCarrier.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }
                            rgCarrier_OnGridCreated($find('<%= rgCarrier.ClientID %>'), '');
                        }
                        else {
                            alert(CarrierList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGrid();
                    }

                    $find("<%= rwCarrier.ClientID %>").set_height(document.getElementById("<%= tblFind.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= rwCarrier.ClientID %>").set_width(document.getElementById("<%= rgCarrier.ClientID %>").clientWidth + 30 + "px");
                    $find("<%= ralpPremRecon.ClientID %>").hide("<%= tblFind.ClientID %>");
                }

                function GetPartiesListFailure(result) {
                    alert(result.get_message());
                }

                function rgCarrier_OnGridCreated(sender, args) {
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
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = browserWinHeight / 2;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rgCarrier_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rtbPartyNum = $find("<%= rtbPartyNum.ClientID %>").get_value();
                    var rtbPartyName = $find("<%= rtbPartyName.ClientID %>").get_value();
                    if (rtbPartyNum == "" && rtbPartyName == "") {
                        BindEmptyGrid();
                    }
                    else
                        BindCarrierGrid();
                }

                function rgCarrier_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfPtyId.ClientID %>").value = $find("<%= rgCarrier.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pty_id");
                    var rcbParties = $find("<%= rcbParties.ClientID %>");
                    rcbParties.set_text(args.get_item()._dataItem.pty_num);
                    $find("<%= rtbName.ClientID %>").set_value(args.get_item()._dataItem.Name);
                    $find("<%= rwCarrier.ClientID %>").close();
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            </script>
        </telerik:RadScriptBlock>
        <div id="divControl" runat="server" style="width: 700px;">
            <table>
                <tr>
                    <td colspan="5">
                        <asp:Label ID="lblMand" runat="server" Text="Mandatory Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="height: 30px;">
                        <asp:ImageButton ID="imgSearchTreaty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            Height="18px" Width="18px" ToolTip="Search Treaty" OnClientClick="return imgSearchTreaty_OnClientClick(this)" />
                    </td>
                    <td>
                        <asp:Label ID="lblTreaty" runat="server" Text="For Treaty"></asp:Label>
                    </td>
                    <td colspan="3">
                        <uc:ucTreaties ID="ucTreaties" runat="server" />
                        <asp:Label ID="lblMandTreaty" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <telerik:RadTextBox ID="rtbHiddenText" runat="server" Style="display: none;">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="2"></td>
                    <td>
                        <asp:CustomValidator ID="cvTreaty" runat="server" Display="Dynamic" ControlToValidate="rtbHiddenText"
                            ValidateEmptyText="true" ErrorMessage="Please select Treaty" ValidationGroup="valPremRecon"
                            Font-Size="12px" ForeColor="Red" ClientValidationFunction="cvTreaty_ClientValidationFunction"></asp:CustomValidator>
                    </td>
                    <td colspan="2"></td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="ibSearchCarrier" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            Height="18px" Width="18px" ToolTip="Search Carrier" OnClientClick="return ibSearchCarrier_OnClientClick(this)" />
                    </td>
                    <td>
                        <asp:Label ID="lblPremCarr" runat="server" Text="Net Premium Carrier"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbParties" runat="server" EmptyMessage="" OnClientBlur="rcbParties_OnClientBlur"
                            MarkFirstMatch="true" HighlightTemplatedItems="true" Width="150px" AppendDataBoundItems="true"
                            TabIndex="2" OnClientKeyPressing="OnClientKeyPressing" Filter="Contains" ChangeTextOnKeyBoardNavigation="true"
                            EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPartySearch_OnClientItemsRequesting"
                            OnClientSelectedIndexChanged="rcbParties_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbPartySearch_OnClientItemsRequested"
                            DropDownWidth="350px">
                            <WebServiceSettings Path="PremiumRecon.aspx" Method="GetParties">
                            </WebServiceSettings>
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 150px;">
                                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 150px;">
                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            #= Text #
                                        </td>
                                       
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblMandParties" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <telerik:RadTextBox ID="rtbHiddenParties" runat="server" Style="display: none;">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="2"></td>
                    <td>
                        <asp:CustomValidator ID="cvParties" runat="server" Display="Dynamic" ControlToValidate="rtbHiddenParties"
                            ValidateEmptyText="true" ErrorMessage="Please select Carrier" ValidationGroup="valPremRecon"
                            Font-Size="12px" ForeColor="Red" ClientValidationFunction="cvParties_ClientValidationFunction"></asp:CustomValidator>
                    </td>
                    <td colspan="2"></td>
                </tr>
                <tr>
                    <td height="30px"></td>
                    <td>
                        <asp:Label ID="lblErndFromDate" runat="server" Text="Earned Date - From"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpErndFromDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diErndFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandErndFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblErndToDate" runat="server" Text="To"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpErndToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diErndToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandErndToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td colspan="2"></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvErndFromDate" runat="server" ControlToValidate="rdpErndFromDate"
                            ValidationGroup="valPremRecon" InitialValue="" ErrorMessage="Please select Earned from Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvErndToDate" runat="server" ControlToValidate="rdpErndToDate"
                            ValidationGroup="valPremRecon" InitialValue="" ErrorMessage="Please select Earned To Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvErndDate" runat="server" Type="Date" ControlToValidate="rdpErndToDate"
                            ControlToCompare="rdpErndFromDate" ValidationGroup="valPremRecon" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Earned<br/> Date Range" Font-Names="Segoe UI"
                            Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td height="30px"></td>
                    <td>
                        <asp:Label ID="lblRecFromDate" runat="server" Text="Received Date - From"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpRecFromDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diRecFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="5">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandRecFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblRecToDate" runat="server" Text="To"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpRecToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diRecToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="6">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandRecToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td colspan="2"></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvRecFromDate" runat="server" ControlToValidate="rdpRecFromDate"
                            ValidationGroup="valPremRecon" InitialValue="" ErrorMessage="Please select From Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvRecToDate" runat="server" ControlToValidate="rdpRecFromDate"
                            ValidationGroup="valPremRecon" InitialValue="" ErrorMessage="Please select To Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvRecDate" runat="server" Type="Date" ControlToValidate="rdpRecToDate"
                            ControlToCompare="rdpRecFromDate" ValidationGroup="valPremRecon" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Received<br/> Date Range" Font-Names="Segoe UI"
                            Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td colspan="5">
                        <asp:Label ID="lblOpt" runat="server" Text="Optional Parameters"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="ibSearchFromGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <uc:ucsearchgroup id="ucSearchFromGroup" runat="server" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblGrpNum" runat="server" Text="From Group"></asp:Label>
                    </td>
                    <td width="160px" align="left">
                        <uc:ucGroupForGrid ID="ucFromGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblFromGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbFromGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="ibToSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <uc:ucsearchgroup id="ucToSearchGroup" runat="server" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblToGroup" runat="server" Text="To Group"></asp:Label>
                    </td>
                    <td width="160px" align="left">
                        <uc:ucGroupForGrid ID="ucToGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblToGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbToGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td style="width: 185px;"></td>
                    <td>
                        <telerik:RadButton ID="rbGenExcel" Text="Generate Excel" runat="server" TabIndex="9"
                            OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valPremRecon" AutoPostBack="false"
                            ToolTip="Enter value for Generate Excel">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbGenReport" Text="Generate Report" runat="server" TabIndex="10"
                            OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valPremRecon" AutoPostBack="false"
                            ToolTip="Enter value for Generate Report">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfTryID" runat="server" Value="" />
                        <asp:HiddenField ID="hfPtyId" runat="server" Value="" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwCarrier" runat="server" AutoSize="True" Behaviors="Close, Move"
                Modal="True" Title="Carrier" VisibleStatusbar="false" KeepInScreenBounds="true">
                <ContentTemplate>
                    <table id="tblFind" runat="server" width="100%" style="white-space: nowrap; table-layout: fixed;">
                        <tr>
                            <td style="width: 20px;"></td>
                            <td style="width: 70px;">
                                <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                            </td>
                            <td style="width: 140px;">
                                <telerik:RadTextBox ID="rtbPartyNum" runat="server" TabIndex="31" Width="100px">
                                </telerik:RadTextBox>
                            </td>
                            <td style="width: 50px;">
                                <asp:Label ID="Label1" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td style="width: 120px;">
                                <telerik:RadTextBox ID="rtbPartyName" runat="server" TabIndex="32">
                                </telerik:RadTextBox>
                            </td>
                            <td></td>
                        </tr>
                        <tr align="center">
                            <td colspan="6">
                                <telerik:RadButton ID="rbFndButton" Text="Find Carrier" runat="server" OnClientClicking="rbFndButton_OnClientClicking"
                                    TabIndex="33">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="6">
                                <telerik:RadGrid ID="rgCarrier" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                    AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                    Width="500px" AllowMultiRowSelection="false">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings ClientEvents-OnCommand="rgCarrier_OnCommand" ClientEvents-OnRowSelected="rgCarrier_OnRowSelected"
                                        ClientEvents-OnGridCreated="rgCarrier_OnGridCreated">
                                        <Selecting AllowRowSelect="True" EnableDragToSelectRows="false" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="200px" FrozenColumnsCount="0" />
                                    </ClientSettings>
                                    <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                        TableLayout="Fixed" ClientDataKeyNames="pty_id" Width="480px">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                HeaderText="Party Num" SortExpression="pty_num" UniqueName="pty_num">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name column"
                                                HeaderText="Name" SortExpression="Name" UniqueName="Name">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="True" />
                                                <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                        <EditFormSettings>
                                            <EditColumn FilterControlAltText="Filter EditCommandColumn column">
                                            </EditColumn>
                                        </EditFormSettings>
                                    </MasterTableView>
                                    <HeaderContextMenu EnableImageSprites="true" CssClass="GridContextMenu GridContextMenu_Default">
                                    </HeaderContextMenu>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
