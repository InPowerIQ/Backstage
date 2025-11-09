<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupByAgentReport.aspx.vb"
    Inherits="Commission_GroupByAgentReport" %>

<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGrpByAgent" runat="server">
        <telerik:RadScriptManager ID="rsmGroupAgtReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGroupByAgent" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbGroupByAgentReport" runat="server">
                <script type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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
                    function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbAgent.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                    if (sender.get_text() == "Select") {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                        }

                    }

                    function rcbParties_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbAgent.ClientID %>").set_value("");

                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                    // Added by Vignesh Babu.S.S on 10-24-2016 To Generate the Report File and Client Validation Checking -- Start
                    function rbGroupByAgentPrintPdf_OnClientClicking(sender, args) {                        
                        if (!Page_ClientValidate("vgCommGroupByAgentReport"))
                            args.set_cancel(true);
                        else {
                            $find('<%= ralpGroupByAgent.ClientID %>').show('<%= tblCommGroupByAgentReport.ClientID %>');
                        var trdxparam = "+P_AS_OF_DATE=" + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                            "+P_AGENT_PTY_ID=" + $find("<%= ucParties.ClientID %>" + "_rcbParties").get_value() + "+P_FOR_EXCEL=N";
                        var rdfparam = "+P_AS_OF_DATE=" + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                            "+P_AGENT_PTY_ID=" + $find("<%= ucParties.ClientID %>" + "_rcbParties").get_value();
                        var destFormat = "PDF";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunGroupByAgentReport(trdxparam, destFormat, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("comm_group_by_agent", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("comm_group_by_agent", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunGroupByAgentReport(trdxparam, destFormat, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                    function rbGroupByAgentPrintExcel_OnClientClicking(sender, args) {                        
                        if (!Page_ClientValidate("vgCommGroupByAgentReport"))
                            args.set_cancel(true);
                        else {
                            $find('<%= ralpGroupByAgent.ClientID %>').show('<%= tblCommGroupByAgentReport.ClientID %>');
                            var trdxparam = "+P_AS_OF_DATE=" + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_AGENT_PTY_ID=" + $find("<%= ucParties.ClientID %>" + "_rcbParties").get_value() + "+P_FOR_EXCEL=Y";
                            var destFormat = "XLSX";
                            PageMethods.RunGroupByAgentReport(trdxparam, destFormat, RunReportSuccess, RunReportFailure);
                        }
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find('<%= ralpGroupByAgent.ClientID %>').hide('<%= tblCommGroupByAgentReport.ClientID %>');
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpGroupByAgent.ClientID %>').hide('<%= tblCommGroupByAgentReport.ClientID %>');
                        alert(retval.get_message())
                    }

                    function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }
                // -- End

                </script>
            </telerik:RadScriptBlock>
            <table id="tblCommGroupByAgentReport" runat="server" cellspacing="5">
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblAgent" runat="server" Text="Agent"></asp:Label>
                    </td>
                    <td style="width: 100px" valign="top">
                        <UC:ucParties ID="ucParties" runat="server" />
                    </td>
                    <td width="30px"></td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbAgent" runat="server" Width="330px" Wrap="false" ReadOnly="true"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblDate" runat="server" Text="As Of Date"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpDate" runat="server" MinDate="01-01-1800" Width="100px"
                            MaxDate="01-01-3000">
                            <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpDate" ValidationGroup="vgCommGroupByAgentReport"
                            Display="Dynamic" ErrorMessage="Please select As Of Date" ForeColor="Red"></asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>                    
                    <td colspan="4" align="center">
                        <telerik:RadButton ID="rbGroupByAgentPrintPdf" runat="server" Text="Print (PDF)" Wrap="false"
                            ToolTip="Enter value for Print (PDF)" TabIndex="3" ValidationGroup="vgCommGroupByAgentReport" OnClientClicking="rbGroupByAgentPrintPdf_OnClientClicking">
                        </telerik:RadButton>                    
                        <telerik:RadButton ID="rbGroupByAgentPrintExcel" runat="server" Text="Print (EXCEL)" Wrap="false"
                            ToolTip="Enter value for Print (EXCEL)" TabIndex="4" ValidationGroup="vgCommGroupByAgentReport" OnClientClicking="rbGroupByAgentPrintExcel_OnClientClicking">
                        </telerik:RadButton>
                    </td>                    
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
