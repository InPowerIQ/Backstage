<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AppUsers.aspx.vb" Inherits="Support_AppUsers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAppUsers" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAppUsers" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpAppUsers" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbAppUsers" runat="server">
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

                    function rbGenReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgAppLogin")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            if ($find("<%= rcbAppName.ClientID%>").get_value != null) {
                                $find("<%=ralpAppUsers.ClientID%>").show("<%=tbAppUsers.ClientID%>");
                                var paramlist = "+P_APP_NAME=" + $find("<%= rcbAppName.ClientID %>").get_value();
                                PageMethods.RunAppUsersReport(paramlist, RunReportSuccess, RunReportFailure);
                                return false;
                            }
                        }
                    }

                    function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[1]);
                        }
                        $find("<%=ralpAppUsers.ClientID%>").hide("<%=tbAppUsers.ClientID%>");
                        return false;
                    }

                    function RunReportFailure(retVal) {
                        $find("<%=ralpAppUsers.ClientID%>").hide("<%=tbAppUsers.ClientID%>");
                        alert(retVal.get_message());
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tbAppUsers" style="white-space: nowrap" runat="server">
                <tr style="height: 30px" valign="top">
                    <td>
                        <asp:Label ID="lblAppName" runat="server" Text="App Name :" Width="70px"></asp:Label>
                    </td>
                    <td style="width: 200px" valign="top">
                        <telerik:RadComboBox ID="rcbAppName" runat="server" AppendDataBoundItems="true" Width="160px"
                            DropDownWidth="200px" AutoPostBack="false" EnableLoadOnDemand="true"
                            MarkFirstMatch="true" EmptyMessage="Select App Name" TabIndex="1" ChangeTextOnKeyBoardNavigation="true"
                            HighlightTemplatedItems="true">
                            <Items>
                                <telerik:RadComboBoxItem Text="All" Value="ALL" />
                                <telerik:RadComboBoxItem Text="KONGiQ" Value="KONGIQ_APP" />
                                <telerik:RadComboBoxItem Text="MyORCHR" Value="MYORCHR_APP" />
                                <telerik:RadComboBoxItem Text="KONGiQ Admin" Value="KONGIQ_ADMIN_APP" />
                                <telerik:RadComboBoxItem Text="MyORCHR Admin" Value="ORCHR_ADMIN_APP" />
                         </Items>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblAppNameReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvAppName" runat="server" Display="Dynamic" ValidationGroup="vgAppLogin"
                            ControlToValidate="rcbAppName" ErrorMessage="Please select App Name " ForeColor="Red">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td valign="top" align="center" style="padding-top: 15px; padding-right: 70px;" colspan="2">
                        <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" AutoPostBack="false"
                            OnClientClicking="rbGenReport_OnClientClicking" TabIndex="2">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
