<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DependentAgeReportFlex.aspx.vb"
    Inherits="Support_DependentAgeReportFlex" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/Backstage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmDependentAgeReportFlex" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmDependentAgeReportFlex" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDependentAgeReportFlex" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbDependentAgeReportFlex" runat="server">
            <script type="text/javascript" language="javascript">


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

                function rbPrint_OnClientClicked(sender, args) {
                    if ($find("<%= rntbYear.ClientID %>").get_value() == "") {
                        ValidatorEnable(rfvYear, true);
                        return false;
                    }
                    else {
                        var param = "+P_YEAR=" + $find("<%= rntbYear.ClientID %>").get_value();
                        $find('<%= ralpDependentAgeReportFlex.ClientID %>').show('<%= tblDependentAgeReportFlex.ClientID %>');
                        PageMethods.RunDependentAgeReportFlex(param, RunReportSuccess, RunReportFailure);
                        return false;
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralpDependentAgeReportFlex.ClientID %>').hide('<%= tblDependentAgeReportFlex.ClientID %>');
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        $find('<%= ralpDependentAgeReportFlex.ClientID %>').hide('<%= tblDependentAgeReportFlex.ClientID %>');
                    }
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpDependentAgeReportFlex.ClientID %>').hide('<%= tblDependentAgeReportFlex.ClientID %>');
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblDependentAgeReportFlex" runat="server">
            <tr>
                <td align="left" style="width: 45px;" valign="top">
                    <asp:Label ID="lblYear" runat="server" Text="Year :">
                    </asp:Label>
                </td>
                <td style="width: 95px;">        
                    <telerik:RadNumericTextBox ID ="rntbYear" runat="server" Width="55px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);" AutoCompleteType = "Disabled" MaxLength= "4" 
                       NumberFormat-DecimalDigits ="0" NumberFormat-GroupSeparator="">
                        </telerik:RadNumericTextBox>
                    <asp:Label ID="lblYearMan" runat="server" Text="*" ForeColor="Red"></asp:Label>                    
                    <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgYear" ErrorMessage="Please enter Year">
                    </asp:RequiredFieldValidator>
                </td>
                <td align="center" style="width: 50px;" valign="top" colspan="2">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Print" AutoPostBack="false"
                        OnClientClicked="rbPrint_OnClientClicked">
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
