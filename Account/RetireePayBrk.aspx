<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RetireePayBrk.aspx.vb" Inherits="Account_RetireePayBrk" %>

<%@ Register Src="~/Tools/ucLocationForGrid.ascx" TagName="ucLocationForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRetPayBrk" runat="server">
    <telerik:RadScriptManager ID="rsmRetPayBrk" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRetireePayBrk" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbRetPayBrk" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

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

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                var rcbParty = $find("<%= rcbParty.ClientID %>");
                var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>");
                var rtbName = $find("<%= rtbName.ClientID %>");
                var grpname;
                if (sender.get_text() != "") {
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rcbLocation.enable();
                    rcbParty.enable();
                }
                else {
                    grpname = "";
                    rcbLocation.disable();
                    rcbParty.disable();
                }
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                hfContextGrpID.value = sender.get_value();
                rcbLocation.clearSelection();
                document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                rtbLocDesc.set_value("");
                rcbLocation.get_items().clear();
                document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                rtbName.set_value("");
                rcbParty.clearSelection();
                rcbParty.get_items().clear();
            }

            function rcbLocation_OnClientSelectedIndexChanged(sender, args) {
                var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>");
                var desc;
                if (sender.get_text() != "") {
                    desc = sender.get_selectedItem().get_attributes().getAttribute("description");
                }
                else {
                    desc = "";
                }
                rtbLocDesc.set_value(desc);
                document.getElementById("<%= hfRepLocID.ClientID %>").value = sender.get_value();
            }

            function rcbGroup_OnClientBlur(sender, args) {
                var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                var rcbParty = $find("<%= rcbParty.ClientID %>");
                var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>");
                var rtbName = $find("<%= rtbName.ClientID %>");
                    if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                    hfContextGrpID.value = "";
                    rcbLocation.clearSelection();
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                    rtbLocDesc.set_value("");
                    rcbLocation.get_items().clear();
                    rcbLocation.disable();
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                    rtbName.set_value("");
                    rcbParty.clearSelection();
                    rcbParty.get_items().clear();
                    rcbParty.disable();
                }
            }

            function rcbLocation_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbLocDesc.ClientID %>").set_value("");
                    document.getElementById("<%= hfRepLocID.ClientID %>").value = "";
                }
            }

            function ibSearchGroup_OnClientClick(sender) {
                ucSearchGroup('', 'N');
                return false;
            }

            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                var rcbLocation = $find("<%= ucLocationForGrid.ClientID %>_rcbLocation");
                var rcbParty = $find("<%= rcbParty.ClientID %>");
                var rtbLocDesc = $find("<%= rtbLocDesc.ClientID %>");
                var rtbName = $find("<%= rtbName.ClientID %>");
                var hfContextGrpID = document.getElementById("<%= ucLocationForGrid.ClientID %>_hfContextGrpID");
                hfContextGrpID.value = grp_id;
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
                rcbLocation.clearSelection();
                rcbLocation.enable();
                document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                rtbLocDesc.set_value("");
                rcbLocation.get_items().clear();
                document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                rtbName.set_value("");
                rcbParty.clearSelection();
                rcbParty.get_items().clear();
                rcbParty.enable();
            }

            function rcbParty_OnClientItemsRequesting(sender, args) {
                var hfGrpId = document.getElementById("<%= hfGrpId.ClientID %>").value;
                var hfRepLocId = document.getElementById("<%= hfRepLocId.ClientID %>").value;
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grp_id"] = hfGrpId;
                args.get_context()["rep_loc_id"] = hfRepLocId;
            }

            function rcbParty_OnClientItemsRequested(sender, args) {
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
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                        }
                        sender.get_items().clear();
                    }
                }
            }

            function rcbParty_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rcbParty_OnClientSelectedIndexChanged(sender, args) {
                var rtbName = $find("<%= rtbName.ClientID %>");
                var name;
                if (sender.get_text() != "") 
                    name = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    name = "";
                rtbName.set_value(name);
                document.getElementById("<%= hfPtyID.ClientID %>").value = sender.get_value();
            }

            function rcbParty_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                }
            }

            function rbGeneratePDF_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valRetPayBrk")) {
                    return false;
                }
                var grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
                var rep_loc_id = document.getElementById("<%= hfRepLocId.ClientID %>").value;
                var pty_id = document.getElementById("<%= hfPtyID.ClientID %>").value;
                var app_date_from = $find("<%= rdpAppDateFrom.ClientID %>").get_selectedDate();
                var app_date_to = $find("<%= rdpAppDateTo.ClientID %>").get_selectedDate();
                var chk_date_from = $find("<%= rdpCheckDateFrom.ClientID %>").get_selectedDate();
                var chk_date_to = $find("<%= rdpCheckDateTo.ClientID %>").get_selectedDate();
                var P_For_Excel = "";
                 var trdxFormat = "";
                if (grp_id == "") {
                    alert("Please select the Group");
                    return false;
                }
                else if (chk_date_from == null && app_date_from == null) {
                    alert("Please select either Applied date or check received date");
                    return false;
                }
                else if ((app_date_from != null && app_date_to == null) || (app_date_from == null && app_date_to != null)) {
                    alert("Please check the Applied date range");
                    return false;
                }
                else if ((chk_date_from != null && chk_date_to == null) || (chk_date_from == null && chk_date_to != null)) {
                    alert("Please check the Check date range");
                    return false;
                }
                if (app_date_from == null)
                    app_date_from = "";
                else
                    app_date_from = app_date_from.format("MM-dd-yyyy");

                if (app_date_to == null)
                    app_date_to = "";
                else
                    app_date_to = app_date_to.format("MM-dd-yyyy");

                if (chk_date_from == null)
                    chk_date_from = "";
                else
                    chk_date_from = chk_date_from.format("MM-dd-yyyy");

                if (chk_date_to == null)
                    chk_date_to = "";
                else
                    chk_date_to = chk_date_to.format("MM-dd-yyyy");

                var format = "";
                if (sender.get_id().toString().indexOf("rbGeneratePDF") != -1) {
                    format = "PDF";
                     trdxFormat = "PDF";
                    P_For_Excel = "N";
                }
                else {
                    format = "EXCEL";
                     trdxFormat = "xlsx";
                    P_For_Excel = "Y";
                }
                $find('<%= ralpRetireePayBrk.ClientID %>').show('<%= divControls.ClientID %>');
                var param = "+P_grp_id=" + grp_id + "+p_rep_loc_id=" + rep_loc_id + "+p_pty_id=" + pty_id + "+p_from_date=" + app_date_from + "+p_End_date=" + app_date_to + "+p_rec_from_date=" + chk_date_from + "+p_rec_End_date=" + chk_date_to;
                var trdxParam = "+P_GRP_ID=" + grp_id + "+P_REP_LOC_ID=" + rep_loc_id + "+P_PTY_ID=" + pty_id + "+P_FROM_DATE=" + app_date_from + "+P_END_DATE=" + app_date_to + "+P_REC_FROM_DATE=" + chk_date_from + "+P_REC_END_DATE=" + chk_date_to + "+P_FOR_EXCEL=" + P_For_Excel;
                 //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunRetireePayBrk(trdxParam, trdxFormat , GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                   wsBackStage.GetReportFileName("retiree_pym_brk", format, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                           wsBackStage.GetReportFileName("retiree_pym_brk", format, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunRetireePayBrk(trdxParam, trdxFormat , GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                
            

            }
            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }
            function GetReportFileNameSuccess(retVal) {
                retVal = retVal.split("|");
                if (retVal[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[0]);
                }
                $find('<%= ralpRetireePayBrk.ClientID %>').hide('<%= divControls.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpRetireePayBrk.ClientID %>').hide('<%= divControls.ClientID %>');
                alert(result.get_message());
            }

            function ibSearchLocation_OnClientClick(sender, args) {
                if (document.getElementById("<%= hfGrpId.ClientID %>").value == "") {
                    alert("Please select Group");
                }
                else
                    ucLocation();
                return false;
            }

            function ucLocationReturn(rep_loc_id, description) {
                document.getElementById("<%= hfRepLocID.ClientID %>").value = rep_loc_id;
                $find("<%= rtbLocDesc.ClientID %>").set_value(description);
            }

            // SSN search option
            function ibSearchSSN_OnClientClick(sender, args) {
                var grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                if (grp_id == "") {
                    alert("Please select group");
                }
                else {
                    var rgParties = $find("<%= rgParties.ClientID %>");
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%= rtbPtyNum.ClientID %>").set_value("");
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbPtyName.ClientID %>").set_value("");
                    BindEmptyPartiesGrid();
                    $find("<%= rwParties.ClientID %>").show();
                }
                return false;
            }

            function BindEmptyPartiesGrid() {
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                rgParties.clearSelectedItems();
                rgParties.set_dataSource(new Array());
                rgParties.dataBind();
                rgParties_OnGridCreated($find("<%= rgParties.ClientID %>"), '');
            }

            function rbFndParties_OnClientClicking(sender, args) {
                var rtbSSN = $find("<%= rtbSSN.ClientID %>").get_value();
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>").get_value();
                var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                var rtbPtyName = $find("<%= rtbPtyName.ClientID %>").get_value();
                if (rtbSSN == "" && rtbPtyNum == "" && rtbFirstName == "" && rtbPtyName == "") {
                    alert("Please enter Search Condition");
                }
                else
                    BindPartiesGrid();
                args.set_cancel(true);
            }

            function BindPartiesGrid() {
                var rtbSSN = $find("<%= rtbSSN.ClientID %>").get_value();
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>").get_value();
                var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                var rtbPtyName = $find("<%= rtbPtyName.ClientID %>").get_value();
                var sortExpressions = $find("<%= rgParties.ClientID %>").get_masterTableView().get_sortExpressions();
                var filterExpression = "";
                if (rtbSSN != "") {
                    if (rtbSSN.trim().charAt(0) == "%" || rtbSSN.trim().charAt(rtbSSN.length - 1) == "%") {
                        filterExpression = filterExpression + " AND ( p.fid_ssn like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "' OR member_id like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "')";
                    } else {
                        filterExpression = filterExpression + " AND ( p.fid_ssn like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%' OR member_id like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%')";
                    }
                }
                if (rtbPtyNum != "") {
                    filterExpression = filterExpression + "AND p.pty_num like '" + rtbPtyNum + "%'";
                }
                if (rtbFirstName != "") {
                    filterExpression = filterExpression + "AND p.first_name like '" + rtbFirstName + "%'";
                }
                if (rtbPtyName != "") {
                    filterExpression = filterExpression + "AND p.name like '" + rtbPtyName + "%'";
                }
                sortExpressionsAsSQL = sortExpressions.toString();
                $find("<%= ralpParties.ClientID %>").show("<%= tblFindParties.ClientID %>");
                PageMethods.GetPartyList(sortExpressionsAsSQL, filterExpression, document.getElementById("<%= hfGrpID.ClientID %>").value, document.getElementById("<%= hfRepLocID.ClientID %>").value, GetPartyListSuccess, GetPartyListFailure);
                return false;
            }

            function GetPartyListSuccess(PartiesList) {
                var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                if (PartiesList.length > 0) {
                    if (PartiesList[0].ErrMsg == "SUCCESS") {
                        rgParties.clearSelectedItems();
                        rgParties.set_virtualItemCount(PartiesList[0].RowCount);
                        rgParties.set_dataSource(PartiesList)
                        rgParties.dataBind();

                        //Set alternative row background color - while binding grid in clientside with scrollbar, alternate row color is not set for all the alternative rows.
                        var grid = $find("<%= rgParties.ClientID %>");
                        var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                        for (var i = 0; i < altRow.length; i++) {
                            altRow[i].style.background = "#E0E0E0";
                        }
                        rgParties_OnGridCreated($find('<%= rgParties.ClientID %>'), '');
                    }
                    else {
                        alert(PartiesList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyPartiesGrid();
                }

                $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblFindParties.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rwParties.ClientID %>").set_width(document.getElementById("<%= rgParties.ClientID %>").clientWidth + 30 + "px");
                $find("<%= ralpParties.ClientID %>").hide("<%= tblFindParties.ClientID %>");
            }

            function GetPartyListFailure(result) {
                alert(result.get_message());
            }

            function rgParties_OnGridCreated(sender, args) {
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

            function rgParties_OnCommand(sender, args) {
                args.set_cancel(true);
                var rtbSSN = $find("<%= rtbSSN.ClientID %>").get_value();
                var rtbPtyNum = $find("<%= rtbPtyNum.ClientID %>").get_value();
                var rtbFirstName = $find("<%= rtbFirstName.ClientID %>").get_value();
                var rtbPtyName = $find("<%= rtbPtyName.ClientID %>").get_value();
                if (rtbSSN == "" && rtbPtyNum == "" && rtbFirstName == "" && rtbPtyName == "") {
                    BindEmptyPartiesGrid();
                }
                else
                    BindPartiesGrid();
            }

            function rgParties_OnRowSelected(sender, args) {
                var rcbParty = $find("<%= rcbParty.ClientID %>");
                rcbParty.set_text(args.get_item()._dataItem.fid_ssn);              
                document.getElementById("<%= hfPtyID.ClientID %>").value = $find("<%= rgParties.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("pty_id");
                $find("<%= rtbName.ClientID %>").set_value(args.get_item()._dataItem.name);
                $find("<%= rwParties.ClientID %>").close();
            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divControls" runat="server" style="width: 945px;">
        <table>
            <tr>
                <td colspan="5">
                    <asp:Label ID="lblMand" runat="server" Text="Mandatory Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td style="width: 20px;">
                    <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                </td>
                <td style="width: 170px;">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                </td>
                <td style="width: 313px">
                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:ImageButton ID="ibSearchLocation" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Location" Width="18px" Height="18px" OnClientClick="return ibSearchLocation_OnClientClick(this);" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                </td>
                <td>
                    <UC:ucLocationForGrid ID="ucLocationForGrid" runat="server" />
                </td>
                <td>
                    <asp:Label ID="lblLocDesc" runat="server" Text="Description"></asp:Label>
                </td>
                <td style="width: 313px">
                    <telerik:RadTextBox ID="rtbLocDesc" runat="server" Width="300px" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:ImageButton ID="ibSearchSSN" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Party" Width="18px" Height="18px" OnClientClick="return ibSearchSSN_OnClientClick(this);" />
                </td>
                <td height="30px">
                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbParty" runat="server" EmptyMessage="" ChangeTextOnKeyBoardNavigation="true"
                        EnableVirtualScrolling="true" Width="150px" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbParty_OnClientSelectedIndexChanged"
                        OnClientKeyPressing="rcbParty_OnClientKeyPressing" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                        OnClientBlur="rcbParty_OnClientBlur" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbParty_OnClientItemsRequesting"
                        TabIndex="3" OnClientItemsRequested="rcbParty_OnClientItemsRequested" DropDownWidth="625px" >
                        <WebServiceSettings Path="RetireePayBrk.aspx" Method="GetParties">
                        </WebServiceSettings>
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 80px;">
                                        <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width:100px;">
                                    <asp:Label ID="lblMemberID" runat="server" Text="Member ID">
                                    </asp:Label>
                                    </td>
                                    <td align="left" style="width: 80px;">
                                        <asp:Label ID="lblPtyNum" runat="server" Text="Party Num">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 140px;">
                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name">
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
                                              <td align="left" style="width:100px;">
                                                #= Attributes.member_id #
                                              </td>
                                              <td align="left" style="width: 80px;">
                                                    #= Attributes.pty_num #     
                                               </td>
                                               <td align="left" style="width: 140px;">
                                                    #= Attributes.firstName #     
                                               </td>
                                               <td align="left" >
                                                    #= Attributes.name #     
                                               </td>                                               
                                       </tr>
                                 </table>
                        </ClientItemTemplate>
                    </telerik:RadComboBox>
                </td>
                <td>
                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                </td>
                <td style="width: 313px">
                    <telerik:RadTextBox ID="rtbName" runat="server" Width="300px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td> 
                  </tr>
            <tr>
                <td colspan="5">
                    <asp:Label ID="lblOpt" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td height="30px">
                    <asp:Label ID="lblAppFromDate" runat="server" Text="Applied Date - From"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpAppDateFrom" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diAppDateFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="4">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td height="30px">
                    <asp:Label ID="lblAppDateTo" runat="server" Text="To"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpAppDateTo" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diAppDateTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="5">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <br />
                    <asp:CompareValidator ID="cvAppDateTo" runat="server" ControlToValidate="rdpAppDateTo"
                        Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valRetPayBrk"
                        ControlToCompare="rdpAppDateFrom" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td height="30px">
                    <asp:Label ID="lblChkDateFrom" runat="server" Text="Check Date - From"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpCheckDateFrom" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diCheckDateFrom" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="6">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td height="30px">
                    <asp:Label ID="lblChkDateTo" runat="server" Text="To"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpCheckDateTo" runat="server" CssClass="rsAdvDatePicker"
                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                        Width="100px">
                        <DateInput ID="diCheckDateTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="7">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <br />
                    <asp:CompareValidator ID="cvCheckDateTo" runat="server" ControlToValidate="rdpCheckDateTo"
                        Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valRetPayBrk"
                        ControlToCompare="rdpCheckDateFrom" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td style="width: 160px;">
                </td>
                <td>
                    <telerik:RadButton ID="rbGeneratePDF" runat="server" Text="Generate Report (pdf)"
                        OnClientClicking="rbGeneratePDF_OnClientClicking" ValidationGroup="valRetPayBrk"
                        TabIndex="8" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Report (xls)"
                        OnClientClicking="rbGeneratePDF_OnClientClicking" ValidationGroup="valRetPayBrk"
                        TabIndex="9" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                    <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                    <asp:HiddenField ID="hfRepLocID" runat="server" Value="" />
                    <asp:HiddenField ID="hfPtyID" runat="server" Value="" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwParties" runat="server" AutoSize="True" Behaviors="Close, Move"
            Modal="True" Title="Parties" VisibleStatusbar="false" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblFindParties" runat="server" width="100%" style="white-space: nowrap;
                    table-layout: fixed;">
                    <tr>
                        <td style="width: 52px;">
                        </td>
                        <td style="width: 100px;">
                            <asp:Label ID="lblSearchSSN" runat="server" Text="SSN/ Member ID"></asp:Label>
                        </td>
                        <td style="width: 130px;">
                            <telerik:RadTextBox ID="rtbSSN" runat="server" TabIndex="31" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                        </td>
                        <td style="width: 120px;">
                            <telerik:RadTextBox ID="rtbPtyNum" runat="server" TabIndex="32">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbFirstName" runat="server" TabIndex="33" Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <asp:Label ID="lblPtyName" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbPtyName" runat="server" TabIndex="34">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr align="center">
                        <td colspan="6">
                            <telerik:RadButton ID="rbFndParties" Text="Find Parties" runat="server" OnClientClicking="rbFndParties_OnClientClicking"
                                TabIndex="35">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgParties" runat="server" AllowFilteringByColumn="false" AllowPaging="false"
                                AllowSorting="true" AutoGenerateColumns="false" GridLines="None" PageSize="1"
                                Width="600px" AllowMultiRowSelection="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" ClientEvents-OnRowSelected="rgParties_OnRowSelected"
                                    ClientEvents-OnGridCreated="rgParties_OnGridCreated">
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
                                        <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                            HeaderText="SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="member_id" FilterControlAltText="Filter member_id column" HeaderText="Member ID" 
                                            SortExpression="member_id" UniqueName="member_id">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true"  Width="100px"/>
                                            <ItemStyle HorizontalAlign="Left" />
                                            </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                            HeaderText="Party Num" SortExpression="pty_num" UniqueName="pty_num">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="100px" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="first_name" FilterControlAltText="Filter first_name column"
                                            HeaderText="First Name" SortExpression="first_name" UniqueName="first_name">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width = "120px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="name" FilterControlAltText="Filter name column"
                                            HeaderText="Name" SortExpression="name" UniqueName="name">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="120px" />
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
                            <telerik:RadAjaxLoadingPanel ID="ralpParties" runat="server">
                            </telerik:RadAjaxLoadingPanel>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
