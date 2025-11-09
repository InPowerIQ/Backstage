<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CignaClaimsReport.aspx.vb"
    Inherits="Support_CignaClaimsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCignaClaimReports" runat="server">
    <div>
    <telerik:RadAjaxLoadingPanel ID="ralpcignaclaimsrep" runat="server" />
        <telerik:RadScriptManager ID="rsmCignaClaimReports" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbCignaClaimsReport" runat="server">
            <script type="text/javascript" language="javascript">

               
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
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
      
                function rbtnPrint_OnClientClicking(sender, args) {                    
                    if ($find("<%= rdpMonth.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpcignaclaimsrep.ClientID %>").show("<%= tblCignaClaimReports.ClientID %>");
                        var fromDate = $find("<%= rdpMonth.ClientID %>").get_selectedDate();
                        var fromcignadate = new Date(fromDate.getFullYear(), fromDate.getMonth(), 1).format("dd-MMM-yy");
                        var ToCignaDate = new Date(fromDate.getFullYear(), fromDate.getMonth() + 1, 0).format("dd-MMM-yy");
                        var ParamList = "+P_REP_PERIOD_START_DATE=" + fromcignadate + "+P_REP_PERIOD_END_DATE=" + ToCignaDate;
                        PageMethods.RunCignaClaimsReport(ParamList, RunReportSuccess, RunReportFailure);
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
                    $find("<%= ralpcignaclaimsrep.ClientID %>").hide("<%= tblCignaClaimReports.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpcignaclaimsrep.ClientID %>").hide("<%= tblCignaClaimReports.ClientID %>");
                    alert(retval.get_message());
                }
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCignaClaimReports" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblClaimReport" runat="server" Text="Report Month and Year :"></asp:Label>
                </td>
                <td style="padding-left: 12px" valign="top">
                    <telerik:RadDatePicker ID="rdpMonth" runat="server">
                        <DateInput ID="diMonth" runat="server" DateFormat="MMM-yyyy" DisplayDateFormat="MMM-yyyy"
                            MaxLength="11" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);">
                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                        </DateInput>
                        <DatePopupButton Visible="false" />
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblRevisMont" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvRevisMont" runat="server" Text="Please Enter Report Month and Year"
                        ForeColor="Red" Display="Dynamic" ControlToValidate="rdpMonth" ValidationGroup="vgCobra"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td style="padding-left: 13px" align="center" height="50px" colspan="2">
                    <telerik:RadButton ID="rbtnPrint" runat="server" Text="Generate Report" ValidationGroup="vgCobra"
                        TabIndex="2" AutoPostBack="false" OnClientClicking="rbtnPrint_OnClientClicking" ToolTip="Enter Value for Generate Report">
                    </telerik:RadButton>
                </td>
                <td></td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
       </div>
    </form>
</body>
</html>
