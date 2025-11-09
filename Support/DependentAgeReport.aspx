<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DependentAgeReport.aspx.vb"
    Inherits="Support_DependentAgeReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmDependentAgeReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmDependentAgeReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDependentAgeReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbDependentAgeReport" runat="server">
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

                function rbReporting_OnClientClicked(sender, args) {
                    if ($find("<%= rdpDate.ClientID %>").get_selectedDate() == null) {
                        ValidatorEnable(rfvDate, true);
                        return false;
                    }
                    else {
                        $find('<%= ralpDependentAgeReport.ClientID %>').show('<%= tblDependentAgeReport.ClientID %>');
                        var param = "+P_AS_OF_DATE=" + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.RunDependentAgeReport(param, RunReportSuccess, RunReportFailure)
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralpDependentAgeReport.ClientID %>').hide('<%= tblDependentAgeReport.ClientID %>');
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        $find('<%= ralpDependentAgeReport.ClientID %>').hide('<%= tblDependentAgeReport.ClientID %>');
                    }
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpDependentAgeReport.ClientID %>').hide('<%= tblDependentAgeReport.ClientID %>');
                    alert(retval.get_message());
                }
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblDependentAgeReport" runat="server">
            <tr>
                <td width="50px" valign="top">
                    <asp:Label ID="lblDate" runat="server" Text="Date :"></asp:Label>
                </td>
                <td valign="top" width="110px">
                    <telerik:RadDatePicker ID="rdpDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                        Width="100px" MinDate="01-01-1800" MaxDate="01-01-3000">
                        <DateInput ID="diDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpDate"
                        Display="Dynamic" ErrorMessage="<br />Please enter Date" ForeColor="Red"
                        ValidationGroup="vgDate">
                        </asp:RequiredFieldValidator>
                </td>        
                <td style="padding-left:13px; vertical-align:top; width: 60px; height:35px">
                    <telerik:RadButton ID="rbReporting" runat="server" TabIndex="2" Text="Print" ToolTip="Enter value for Print" AutoPostBack="false"
                     OnClientClicked="rbReporting_OnClientClicked">
                    </telerik:RadButton>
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
