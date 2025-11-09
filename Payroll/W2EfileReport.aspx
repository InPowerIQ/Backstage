<%@ Page Language="VB" AutoEventWireup="false" CodeFile="W2EfileReport.aspx.vb" Inherits="W2EfileReport" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCommDisReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpW2EfileReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbAdhocUpcomingRenewalRpt" runat="server">
                <script type="text/javascript" language="javascript">
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    // Redirect to WelcomeScreen.aspx
                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/")
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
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
                    
                    function rbGenerateReport_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("vgBatchId")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpW2EfileReport.ClientID %>").show("<%= tblW2EfileReport.ClientID %>");
                            var BatchId = $find("<%= rntbBatchId.ClientID %>").get_value();
                            PageMethods.RunW2EfileReport(BatchId, RunW2EfileReportSuccess, RunW2EfileReportfailure);
                        }
                    }

                    function RunW2EfileReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                            $find("<%= rbfile.ClientID%>").click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        $find("<%= ralpW2EfileReport.ClientID %>").hide("<%= tblW2EfileReport.ClientID %>");
                    }

                    function RunW2EfileReportfailure(retval) {
                        $find("<%= ralpW2EfileReport.ClientID %>").hide("<%= tblW2EfileReport.ClientID %>");
                        alert(retval.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblW2EfileReport" runat="server">
                <tr>
                    <td style="white-space: nowrap; vertical-align: middle; width: 65px">
                        <asp:Label ID="lblBatchID" runat="server" Text="Batch ID"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadNumericTextBox ID="rntbBatchId" runat="server" Width="100px" Wrap="false" NumberFormat-DecimalDigits="0" 
                            NumberFormat-GroupSeparator="" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadNumericTextBox>
                        <asp:Label ID="lblBatch" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td style="vertical-align: top"></td>
                    <td style="vertical-align: top">
                        <asp:RequiredFieldValidator ID="rfvBatchId" runat="server" ControlToValidate="rntbBatchId" Display="Dynamic"
                            ErrorMessage="Please enter Batch ID" ForeColor="Red" ValidationGroup="vgBatchId">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td aria-label="center" colspan="2">
                        <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" Width="120px" AutoPostBack="false"
                             OnClientClicking="rbGenerateReport_OnClientClicking" TabIndex="2">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
