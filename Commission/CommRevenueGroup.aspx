<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommRevenueGroup.aspx.vb"
    Inherits="Commission_CommRevenueGroup" %>

<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommRevenueGroup" runat="server">
        <telerik:RadScriptManager ID="rsmCommRevenueGroup" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommRevenueGroup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCommRevenueGroup" runat="server">
            <ClientEvents OnRequestStart="ramCommRevenueGroup_OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCommRevenueGroup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCommRevenueGroup" LoadingPanelID="ralpCommRevenueGroup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCommRevenueGroup" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }

                function ramCommRevenueGroup_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbExportToExcel") >= 0) {
                        args.set_enableAjax(false);
                    }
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

                function cvCommGroups_ClientValidationFunction(sender, args) {

                    var rcbGroup = $find(sender.id.replace("cvCommGroups", "ucCommGroupForGrid_rcbCommGroups"));

                    if (rcbGroup.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {

                        args.IsValid = true;
                    }
                }

                //Added By Reshma.R On 20-Oct-2016 --------------Start

                function rbExportToExcel_OnClientClicking(sender, args) {                    
                    if (!Page_ClientValidate("vgCommGroup")) {
                        args.set_cancel(true);
                    }
                    else {                        
                        if ($find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value() != "") {
                        $find("<%= ralpCommRevenueGroup.ClientID %>").show("<%= tblCommRevenueGroup.ClientID%>");                        
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) { 
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        var paramList = "+P_FROM_DATE=" + $find("<%= rdpPeriodFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                                            "+P_TO_DATE=" + $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                            "+P_COMM_GRP_ID=" + $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value();
                                        PageMethods.RunCommRevenueByGroupRpt(paramList,RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        var paramList = "+P_FROM_DATE=" + $find("<%= rdpPeriodFrom.ClientID%>").get_selectedDate().format("dd-MMM-yy") +
                                            "+P_TO_DATE=" + $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate().format("dd-MMM-yy") +
                                            "+P_COMM_GRP_ID=" + $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value();
                                        wsBackStage.GetReportFileName("comm_revenue_by_group", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    var paramList = "+P_FROM_DATE=" + $find("<%= rdpPeriodFrom.ClientID%>").get_selectedDate().format("dd-MMM-yy") +
                                            "+P_TO_DATE=" + $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate().format("dd-MMM-yy") +
                                            "+P_COMM_GRP_ID=" + $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value();
                                    wsBackStage.GetReportFileName("comm_revenue_by_group", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                                }
                            else {
                                   var paramList = "+P_FROM_DATE=" + $find("<%= rdpPeriodFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy") +
                                        "+P_TO_DATE=" + $find("<%= rdpPeriodTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                        "+P_COMM_GRP_ID=" + $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value();
                                   PageMethods.RunCommRevenueByGroupRpt(paramList,RunReportSuccess, RunReportFailure);   
                                }
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpCommRevenueGroup.ClientID %>").hide("<%= tblCommRevenueGroup.ClientID %>");  
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCommRevenueGroup.ClientID %>").hide("<%= tblCommRevenueGroup.ClientID %>");
                    alert(retval.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            // End

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCommRevenueGroup" runat="server" cellspacing="5">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="white-space: nowrap" width="80px">
                                <asp:Label ID="lblCommGroup" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td style="white-space: nowrap">
                                <UC:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                                <asp:TextBox ID="txtCommGrpIDHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                <asp:CustomValidator ID="cvCommGroups" runat="server" ControlToValidate="txtCommGrpIDHidden"
                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select Group"
                                    ValidationGroup="vgCommGroup" ClientValidationFunction="cvCommGroups_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblPartyStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" width="80px">
                                <asp:Label ID="lblPeriodfrom" runat="server" Text="Period From"></asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadDatePicker ID="rdpPeriodFrom" runat="server" Width="100px">
                                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvPeriodFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvPeriodFrom" runat="server" ErrorMessage="Please select Period From"
                                    Display="Dynamic" ControlToValidate="rdpPeriodFrom" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblPeriodTo" runat="server" Text="Period To"></asp:Label>
                                <telerik:RadDatePicker ID="rdpPeriodTo" runat="server" Width="100px">
                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvPeriodTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvPeriodTo" runat="server" ErrorMessage="Please select Period To"
                                    Display="Dynamic" ControlToValidate="rdpPeriodTo" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpPeriodFrom"
                                    ValidationGroup="vgCommGroup" ErrorMessage="To Date on or after the From date."
                                    ForeColor="Red" ControlToValidate="rdpPeriodTo" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="right" colspan="1" style="padding-left: 18%">
                    <telerik:RadButton ID="rbExportToExcel" runat="server" Text="Export to Excel" TabIndex="4"
                        ValidationGroup="vgCommGroup" OnClientClicking="rbExportToExcel_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfParam" runat="server" />
    </form>
</body>
</html>
