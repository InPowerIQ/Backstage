<%@ Page Language="VB" AutoEventWireup="false" CodeFile="npfClaimsReport.aspx.vb"
    Inherits="Support_npfClaimsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmNPFClaimsReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmNPFClaimsReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNPFClaimsReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbNPFClaimsReport" runat="server" />
        <script type="text/javascript" language="javascript">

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

            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("VgNPFClaims")) {
                    args.set_cancel(true);
                }
                else {
                    $find('<%= ralpNPFClaimsReport.ClientID %>').show('<%= tblNPFClaimsReport.ClientID %>');
                    var param = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.RunNPFClaimsReport(param,"PDF" ,RunReportSuccess, RunReportFailure);
                      
                    }
                }
            

            function rbPrintxls_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("VgNPFClaims")) {
                    args.set_cancel(true);
                }
                else {
                    $find('<%= ralpNPFClaimsReport.ClientID %>').show('<%= tblNPFClaimsReport.ClientID %>');
                var param = "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.RunNPFClaimsReport(param,"xlsx", RunReportSuccess, RunReportFailure);
                      
                    }
                }
            

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%= ralpNPFClaimsReport.ClientID %>').hide('<%= tblNPFClaimsReport.ClientID %>');
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpNPFClaimsReport.ClientID %>').hide('<%= tblNPFClaimsReport.ClientID %>');
                    alert(retval.split("|")[0]);
                    return false;
                }
            }

            function RunReportFailure(retval) {
                $find('<%= ralpNPFClaimsReport.ClientID %>').hide('<%= tblNPFClaimsReport.ClientID %>');
                alert(retval.get_message());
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

        </script>
        <table id="tblNPFClaimsReport" runat="server" width="500px">
            <tr>  
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 120px;">
                                <asp:Label ID="lblFromDate" runat="server" Text=" Received Date From:"></asp:Label>
                            </td>
                            <td valign="top" style="width: 120px;">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="110px">
                                    <DateInput ID="dirdpFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                        onkeydown="PreventBackSpaceTemp(this, event)" ClientEvents-OnKeyPress=" RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lbRFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" Text="Please enter Received Date From" 
                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpFromDate" ValidationGroup="VgNPFClaims"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 25px; padding-left: 10px;">
                                <asp:Label ID="lblToDate" runat="server" Text="To:"></asp:Label>
                            </td>
                            <td valign="top" style="width: 200px;">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="110px">
                                    <DateInput ID="dirdpToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event)"
                                        ClientEvents-OnKeyPress=" RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lbRToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDate" runat="server" Text="Please enter To Date"
                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpToDate" ValidationGroup="VgNPFClaims"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                                    ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="To Date should be greater than Received Date From"
                                    ValidationGroup="VgNPFClaims" Display="Dynamic" Font-Size="8pt" ForeColor="Red"
                                    Font-Bold="false">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr align="center">
                            <td style="padding-left: 70px;vertical-align: top; height: 35px" >
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Generate Report (pdf)" TabIndex="3"
                                    ValidationGroup="VgNPFClaims" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                    ToolTip="Enter value for Generate Report (pdf)">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbPrintxls" runat="server" Text="Generate Report (excel)"
                                    TabIndex="4" ValidationGroup="VgNPFClaims" AutoPostBack="false" OnClientClicking="rbPrintxls_OnClientClicking"
                                    ToolTip="Enter value for Generate Report (excel)">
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
