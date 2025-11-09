<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CLILifeDetails.aspx.vb"
    Inherits="Support_CLI_Life_Details" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmCLILifeDetails" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpCLILifeDetails" runat="server" />
        <telerik:RadScriptManager ID="rsmCLILifeDetails" runat="server" EnablePageMethods ="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbCLILifeDetails" runat="server">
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

                function rbtnPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("VgCliLife")) {
                        args.set_cancel(true);
                    }
                    else {
                        if (($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null) && ($find("<%= rdpToDate.ClientID %>").get_selectedDate() != null)) {
                            $find("<%= ralpCLILifeDetails.ClientID %>").show("<%=tblCLILifeDetails.ClientID %>");
                                var PeriodFrom = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                                var PeriodTo = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                                var param = "+P_FROM_DATE=" + PeriodFrom.format("dd-MMM-yy") + "+P_TO_DATE=" + PeriodTo.format("dd-MMM-yy");
                                PageMethods.RunCLILifeDetails(param, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpCLILifeDetails.ClientID %>").hide("<%=tblCLILifeDetails.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCLILifeDetails.ClientID %>").hide("<%=tblCLILifeDetails.ClientID %>");
                    alert(retval.get_message());
                } 
                         		
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCLILifeDetails" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 35px;">
                                <asp:Label ID="lblFromDate" runat="server" Text="From"></asp:Label>
                            </td>
                            <td valign="top" style="width: 200px;">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="150px">
                                    <DateInput ID="dirdpFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                        onkeydown="PreventBackSpaceTemp(this, event)" ClientEvents-OnKeyPress=" RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lbRFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvGetrate" runat="server" Text="Please enter From date"
                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpFromDate" ValidationGroup="VgCliLife"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 25px;">
                                <asp:Label ID="lblToDate" runat="server" Text="To" ToolTip="Please enter To date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="150px">
                                    <DateInput ID="dirdpToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event)"
                                        ClientEvents-OnKeyPress=" RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lbRToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDate" runat="server" Text="Please enter To date"
                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpToDate" ValidationGroup="VgCliLife"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                                    ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="To date should be greater than From date"
                                    ValidationGroup="VgCliLife" Display="Dynamic" Font-Size="8pt" ForeColor="Red"
                                    Font-Bold="false">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td style="padding-left: 195px">
                                <telerik:RadButton ID="rbtnPrint" runat="server" Text="Run Report" ValidationGroup="VgCliLife"
                                    ToolTip="Enter value for Run Report" TabIndex="3" AutoPostBack="false" OnClientClicking="rbtnPrint_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
