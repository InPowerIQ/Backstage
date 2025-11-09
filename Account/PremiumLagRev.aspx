<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PremiumLagRev.aspx.vb" Inherits="Account_PremiumLagRev" %>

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
    <form id="fmPremRevLag" runat="server">
        <asp:ScriptManager ID="smPremRevLag" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPremRevLag" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPremRevLag" runat="server">
            <script type="text/javascript" language="javascript">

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

                var searchButton = "";
                function rcbGroup_SelectedIndexChanged(sender, args) {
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

                function rcbGroup_OnClientBlur(sender, args) {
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

                function rcbDisbType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function ucTreatyReturn(try_id) {
                    document.getElementById("<%= hfTryID.ClientID %>").value = try_id;
                }

                function imgSearchTreaty_OnClientClick(sender, args) {
                    ucTreaty();
                    return false;
                }

                function rbGenExcel_OnClientClicking(sender, args) {
                    var rcbFromGroup = $find("<%= ucFromGroupForGrid.ClientID %>_rcbGroup").get_text();
                    var rcbToGroup = $find("<%= ucToGroupForGrid.ClientID %>_rcbGroup").get_text();
                    if (rcbFromGroup != "" && rcbToGroup != "" && rcbFromGroup > rcbToGroup) {
                        alert("Please check the Group Number Range");
                        return false;
                    }
                    if (!Page_ClientValidate("valPremLagRev")) {
                        return false;

                    }
                    else {
                        $find('<%= ralpPremRevLag.ClientID %>').show('<%=tblPremium.ClientID %>');

                        var reportname;
                        var p_ernd_from_date;
                        var p_ernd_to_date;
                        var p_rec_from_date;
                        var p_rec_to_date;
                        if ($find("<%= rdpErndFromDate.ClientID %>").get_selectedDate() != null) {
                            p_ernd_from_date = $find("<%= rdpErndFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        else {
                            p_ernd_from_date = "";
                        }
                        if ($find("<%= rdpErndToDate.ClientID %>").get_selectedDate() != null) {
                            p_ernd_to_date = $find("<%= rdpErndToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        else {
                            p_ernd_to_date = "";
                        }
                        if ($find("<%= rdpRecFromDate.ClientID %>").get_selectedDate() != null) {
                            p_rec_from_date = $find("<%= rdpRecFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        else {
                            p_rec_from_date = "";
                        }
                        if ($find("<%= rdpRecToDate.ClientID %>").get_selectedDate() != null) {
                            p_rec_to_date = $find("<%= rdpRecToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        else {
                            p_rec_to_date = "";
                        }

                        var arblRepType;
                        if (document.getElementById("<%= arblRepType.ClientID %>_0").checked)
                            arblRepType = document.getElementById("<%= arblRepType.ClientID %>_0").value;
                        else if (document.getElementById("<%= arblRepType.ClientID %>_1").checked)
                            arblRepType = document.getElementById("<%= arblRepType.ClientID %>_1").value;
                        else if (document.getElementById("<%= arblRepType.ClientID %>_2").checked)
                            arblRepType = document.getElementById("<%= arblRepType.ClientID %>_2").value;
                        else if (document.getElementById("<%= arblRepType.ClientID %>_3").checked)
                            arblRepType = document.getElementById("<%= arblRepType.ClientID %>_3").value;
                        var hfTryID = document.getElementById("hfTryID").value;
                        var paramlist = "+P_FOR_EXCEL=Y+P_REP_TYPE=" + arblRepType + "+P_TREATY_ID=" + hfTryID + "+P_FROM_GROUP_NUM=" + rcbFromGroup
                            + "+P_TO_GROUP_NUM=" + rcbToGroup + "+P_FROM_EARNED_DATE=" + p_ernd_from_date + "+P_TO_EARNED_DATE=" + p_ernd_to_date
                            + "+P_FROM_RECV_DATE=" + p_rec_from_date + "+P_TO_RECV_DATE=" + p_rec_to_date;

                        var trdxParamlist = "+P_TREATY_ID=" + hfTryID + "+P_FROM_GROUP_NUM=" + rcbFromGroup
                            + "+P_TO_GROUP_NUM=" + rcbToGroup + "+P_FROM_EARNED_DATE=" + p_ernd_from_date + "+P_TO_EARNED_DATE=" + p_ernd_to_date
                            + "+P_FROM_RECV_DATE=" + p_rec_from_date + "+P_TO_RECV_DATE=" + p_rec_to_date;

                        if (arblRepType == "AR_SUMMARY") {
                            reportname = "premium_ar_summary";
                            // Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.PremiumArSummary(trdxParamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                                else {
                                    PageMethods.PremiumArSummary(trdxParamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                            }
                        }
                        else {
                            reportname = "premium_lag_reserve";
                            // Report Conversion
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.CallTRDXStoredProcedure(arblRepType, hfTryID, rcbFromGroup, rcbToGroup, p_ernd_from_date, p_ernd_to_date
                                                , p_rec_from_date, p_rec_to_date, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
                                else {
                                    PageMethods.CallTRDXStoredProcedure(arblRepType, hfTryID, rcbFromGroup, rcbToGroup, p_ernd_from_date, p_ernd_to_date
                                        , p_rec_from_date, p_rec_to_date, GetReportFileNameSuccess, GetReportFileNameFailure);
                                }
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
                    $find('<%= ralpPremRevLag.ClientID %>').hide('<%= tblPremium.ClientID %>');
                }

                function GetReportFileNameFailure(result) {
                    $find('<%= ralpPremRevLag.ClientID %>').hide('<%= tblPremium.ClientID %>');
                    alert(result.get_message());
                }

                function rcbTreaties_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                }

                function rcbTreaties_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById("<%= hfTryID.ClientID %>").value = "";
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
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblPremium" style="white-space: nowrap;" runat="server">
                <tr align="center">
                    <td colspan="5" style="font-size: 12px; font-family: Segoe UI; font-style: normal;">
                        <asp:RadioButtonList ID="arblRepType" runat="server" RepeatDirection="Horizontal">
                            <asp:ListItem Text="Lag" Value="LAG" Selected="True"></asp:ListItem>
                            <asp:ListItem Text="Reserve" Value="RESERVE"></asp:ListItem>
                            <asp:ListItem Text="Reserve Breakup" Value="RESERVE_FEE"></asp:ListItem>
                            <asp:ListItem Text="AR Summary" Value="AR_SUMMARY"></asp:ListItem>
                        </asp:RadioButtonList>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="imgSearchTreaty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            Height="18px" Width="18px" ToolTip="Search Treaty" OnClientClick="return imgSearchTreaty_OnClientClick(this)" />
                    </td>
                    <td>
                        <asp:Label ID="lblTreaty" runat="server" Text="For Treaty"></asp:Label>
                    </td>
                    <td colspan="3">
                        <uc:ucTreaties ID="ucTreaties" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:ImageButton ID="ibSearchFromGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <uc:ucSearchGroup ID="ucSearchFromGroup" runat="server" />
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
                        <uc:ucSearchGroup ID="ucToSearchGroup" runat="server" />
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
                <tr>
                    <td height="30px"></td>
                    <td>
                        <asp:Label ID="lblErndFromDate" runat="server" Text="Earned Date - From"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpErndFromDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diErndFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td>
                        <asp:Label ID="lblErndToDate" runat="server" Text="To"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpErndToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diErndToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="5">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td colspan="4"></td>
                    <td>
                        <asp:CompareValidator ID="cvErndDate" runat="server" Type="Date" ControlToValidate="rdpErndToDate"
                            ControlToCompare="rdpErndFromDate" ValidationGroup="valPremLagRev" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Earned Date Range" Font-Names="Segoe UI" Display="Dynamic"
                            Font-Bold="false" Font-Size="10pt" ForeColor="Red">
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
                                TabIndex="6">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td>
                        <asp:Label ID="lblRecToDate" runat="server" Text="To"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpRecToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                            Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diRecToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="7">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td colspan="4"></td>
                    <td>
                        <asp:CompareValidator ID="cvRecDate" runat="server" Type="Date" ControlToValidate="rdpRecToDate"
                            ControlToCompare="rdpRecFromDate" ValidationGroup="valPremLagRev" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Received Date Range" Font-Names="Segoe UI" Display="Dynamic"
                            Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td colspan="5" align="center">
                        <telerik:RadButton ID="rbGenExcel" Text="Generate Excel" runat="server" TabIndex="8"
                            OnClientClicking="rbGenExcel_OnClientClicking" ValidationGroup="valPremLagRev"
                            AutoPostBack="false">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" />
                        <asp:HiddenField ID="hfTryID" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
