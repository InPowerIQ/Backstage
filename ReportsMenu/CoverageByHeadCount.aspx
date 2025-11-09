<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CoverageByHeadCount.aspx.vb"
    Inherits="ReportsMenu_CoverageByHeadCount" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formCovByHC" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCovByHC" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCoverageByHC" runat="server" BackgroundPosition="Center">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCoverageByHC" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCoverageByHC" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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


                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function GroupSelectedIndexChange(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rdpFromDate_OnValueChanged(sender, args) {
                    if (sender.get_selectedDate() != null) {
                        var Lastdate = new Date(sender.get_selectedDate().getFullYear(), sender.get_selectedDate().getMonth() + 1, 0);
                        $find("<%= rdpToDate.ClientID %>").set_selectedDate(Lastdate);
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    }
                }


                function rbGenRpt_OnClientClicked(sender, args) {

                    if (!Page_ClientValidate("ValCovByHCRpt")) {                      
                        return false;  
                    }
                    else {
                        $find("<%= ralpCoverageByHC.ClientID %>").show("<%=tblCoverageByHC.ClientID %>");
                        PageMethods.GetPlanTypeCode(GetPlanTypeCodeSuccess, GetPlanTypeCodeFailure);
                    }
                }

                function GetPlanTypeCodeSuccess(result) {
                    if (result.split("|")[0] != "ERROR") {
                        var PlnTypID = result;
                        RunBackStageReport(PlnTypID);
                        $find("<%= ralpCoverageByHC.ClientID %>").hide("<%= tblCoverageByHC.ClientID %>");
                    }
                    else {
                        alert(result.split("|")[1]);                      
                        return false;
                    }
                }

                function GetPlanTypeCodeFailure(result) {
                    $find("<%= ralpCoverageByHC.ClientID %>").hide("<%= tblCoverageByHC.ClientID %>");
                    alert(result.get_message());
                    return false;
                }


                function RunBackStageReport(PlnTypID) {
                    if ($find("<%= rdpFromDate.ClientID%>").get_selectedDate() != null && $find("<%=rdpToDate.ClientID %>").get_selectedDate() != null && PlnTypID != "") {
                        var p_from_date = $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var p_to_date = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var p_grp_id = document.getElementById("<%= hfGroupId.ClientID %>").value;
                        var paramlist = "+P_GRP_ID=" + p_grp_id + "+P_PLN_TYP_ID=" + PlnTypID + "+P_START_DATE=" + p_from_date + "+P_END_DATE=" + p_to_date;
                        // if Show_Report_Button="Y" and Default_to_trdx="Y(or)N"
                        // If NewTechnology and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunCoverageByHeadcountReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("coverage_by_headcount", "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("coverage_by_headcount", "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCoverageByHeadcountReport(paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                       
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    
                }

                function RunReportFailure(retval) {
                    alert(retval.get_message());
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCoverageByHC" runat="server" style="table-layout: fixed">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblGroup" runat="server" Text="Group "></asp:Label>
                </td>
                <td valign="top">
                    <UC:ucGroupForGrid ID="ucGrpForGrid" runat="server" />
                </td>
                <td>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="350px" ReadOnly="true"
                        onkeyDown="PreventBackSpaceTemp(this,event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblFromdte" runat="server" Text="Period From Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                        Width="100px">
                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            ClientEvents-OnValueChanged="rdpFromDate_OnValueChanged" TabIndex="3">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManFromdte" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                        ForeColor="Red" ErrorMessage="</br>Please select From Date" Display="Dynamic"
                        ValidationGroup="ValCovByHCRpt"></asp:RequiredFieldValidator>
                </td>
                <td valign="top">
                    <asp:Label ID="lblToDate" runat="server" Text="To Date "></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                        Calendar-ShowRowHeaders="false" Width="100px">
                        <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="4">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        ForeColor="Red" ErrorMessage="</br>Please select To Date" Display="Dynamic" ValidationGroup="ValCovByHCRpt"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvtodate" runat="server" ControlToValidate="rdpToDate"
                        Operator="GreaterThanEqual" Display="Dynamic" ControlToCompare="rdpFromDate"
                        Type="Date" ForeColor="Red" ErrorMessage="<br/>Please check the Date Range"
                        ValidationGroup="ValCovByHCRpt"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
            </tr>
            <tr>
                <td valign="top" colspan="4">
                    <telerik:RadButton ID="rbGenRpt" runat="server" Text="Generate Report" ValidationGroup="ValCovByHCRpt"
                        AutoPostBack="false" OnClientClicked="rbGenRpt_OnClientClicked" TabIndex="5"
                        ToolTip="Enter value for Generate Report">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                     <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
