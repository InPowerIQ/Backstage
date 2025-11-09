<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAExport.aspx.vb"
    Inherits="Groups_ACAExport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACAPlanBDownload" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpACAPlanBDownload" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramACAPlanBDownload" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAPlanBDownload">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAPlanBDownload" LoadingPanelID="ralpACAPlanBDownload" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACAPlanBDownload" runat="server">
            <script type="text/javascript">
                function rcbGroup_OnClientSelectedIndexChanged(sender, eventArgs) {
                    $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }

                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbACADownload") >= 0)) {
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
                function rbACADownload_OnClientClicking(sender, args) {
                    if ($find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() == "") {
                        alert("Please select a group.");
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tbACAPlanBDownload" runat="server" style="table-layout: fixed" width="550px"
            cellpadding="3">
            <tr>
                <td style="width: 30px;" valign="top">
                    <asp:Label ID="lblYearText" runat="server" Text="Year:"></asp:Label>
                </td>
                <td style="width: 50px" valign="top">
                    <asp:Label ID="lblYear" runat="server" Text="2015" SkinID="NoBold"></asp:Label>
                </td>
                <td valign="top" style="width: 50px;">
                    <asp:Label ID="lblGroup" runat="server" Text="Group :"></asp:Label>
                </td>
                <td style="width: 120px">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td valign="top" style="width: 50px;">
                    <asp:Label ID="lblName" runat="server" Text="Name :"></asp:Label>
                </td>
                <td valign="top" style="width: 300px;">
                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="6">
                    <telerik:RadButton ID="rbACADownload" runat="server" Text="Export File" OnClientClicking="rbACADownload_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
