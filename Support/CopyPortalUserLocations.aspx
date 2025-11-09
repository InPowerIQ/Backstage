<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyPortalUserLocations.aspx.vb"
    Inherits="Support_CopyPortalUserLocations" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCopyPortalUserLocation" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCopyPortalUserLocations" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCopyUser" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <%--<telerik:RadAjaxManager ID="ramCopyUser" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCopyUser">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCopyUser" LoadingPanelID="ralpCopyUser" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>--%>
        <telerik:RadScriptBlock ID="rsbADSGrplist" runat="server">
            <script type="text/javascript" language="javascript">

                var UserNameFlag = "N";
                var alertFlag = "YES";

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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            if (sender.get_text() != "") {
                                sender.requestItems("", true);
                                $find("<%= ralpCopyUser.ClientID%>").show("<%= tblCopyUser.ClientID%>");
                                UserNameFlag = "Y";
                            }
                        }
                    }
                }

                function rcbUser_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbUser_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Error") {
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                        else if (UserNameFlag == "Y") {
                            if (sender.get_items().get_count() == 1) {
                                sender.get_items().getItem(0).select();
                                sender.hideDropDown();
                            }
                            else {
                                sender.get_inputDomElement().focus();
                            }
                        }
                    }

                    else {
                        if (sender.get_id() == "rcbSourceUser") {
                            var rcbSourceUser = $find("<%= rcbSourceUser.ClientID%>");
                            rcbSourceUser.clearSelection();
                            rcbSourceUser.clearItems();
                        }
                        else {
                            var rcbDestUserName = $find("<%= rcbDestUserName.ClientID%>");
                            rcbDestUserName.clearSelection();
                            rcbDestUserName.clearItems();
                        }
                    }
                    UserNameFlag = "N";
                    $find("<%= ralpCopyUser.ClientID%>").hide("<%= tblCopyUser.ClientID%>")
                }

                function rbCopyUserLoc_OnClientClicking(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rcbSourceUser.ClientID %>").get_value() == "" && $find("<%= rcbDestUserName.ClientID %>").get_value() == "") {
                        alert("Please enter the Source Username and Destination Username.");
                    }
                    else if ($find("<%= rcbSourceUser.ClientID %>").get_value() == "") {
                        alert("Please enter the Source Username.");
                    }
                    else if ($find("<%= rcbDestUserName.ClientID %>").get_value() == "") {
                        alert("Please enter the Destination Username.");
                    }
                    else if ($find("<%= rcbSourceUser.ClientID %>").get_value() == $find("<%= rcbDestUserName.ClientID %>").get_value()) {
                        alert("Username cannot be equal.");
                    }
                    else {
                        $find("<%= ralpCopyUser.ClientID%>").show("<%= tblCopyUser.ClientID%>");
                        PageMethods.CopyPortalRepLocations($find("<%= rcbSourceUser.ClientID %>").get_text(), $find("<%= rcbDestUserName.ClientID %>").get_text(), CopyPortalRepLocationsSuccess, CopyPortalRepLocationsFailure);
                    }
                }

                function CopyPortalRepLocationsSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpCopyUser.ClientID%>").hide("<%= tblCopyUser.ClientID%>");
                        alert("User Location copied successfully");
                        var rcbSourceUser = $find("<%= rcbSourceUser.ClientID%>");
                        rcbSourceUser.clearSelection();
                        rcbSourceUser.clearItems();
                        var rcbDestUserName = $find("<%= rcbDestUserName.ClientID%>");
                        rcbDestUserName.clearSelection();
                        rcbDestUserName.clearItems();
                    }
                    else {
                        $find("<%= ralpCopyUser.ClientID%>").hide("<%= tblCopyUser.ClientID%>");
                        alert(result.split("|")[1]);
                        var rcbSourceUser = $find("<%= rcbSourceUser.ClientID%>");
                        rcbSourceUser.clearSelection();
                        rcbSourceUser.clearItems();
                        var rcbDestUserName = $find("<%= rcbDestUserName.ClientID%>");
                        rcbDestUserName.clearSelection();
                        rcbDestUserName.clearItems();
                    }
                }

                function CopyPortalRepLocationsFailure(result) {
                    $find("<%= ralpCopyUser.ClientID%>").hide("<%= tblCopyUser.ClientID%>");
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCopyUser" runat="server" width="50%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblSourceName" runat="server" Text="Source Username :"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbSourceUser" runat="server" Height="250px" Width="200px"
                                    AppendDataBoundItems="true" TabIndex="1" DropDownWidth="200px" HighlightTemplatedItems="true"
                                    EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    OnClientItemsRequesting="rcbUser_OnClientItemsRequesting" EmptyMessage=""
                                    ItemRequestTimeout="1000" MarkFirstMatch="true" OnClientItemsRequested="rcbUser_OnClientItemsRequested">
                                    <WebServiceSettings Path="CopyPortalUserLocations.aspx" Method="GetUsername">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table id="tblHdrSourceUser" runat="server">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblSourceUser" runat="server" Text="Source User Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td>
                                                    #= Text#
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblDestUsername" runat="server" Text="Destination Username :"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbDestUsername" runat="server" Height="250px" Width="200px"
                                    AppendDataBoundItems="true" TabIndex="1" DropDownWidth="200px" HighlightTemplatedItems="true"
                                    EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    OnClientItemsRequesting="rcbUser_OnClientItemsRequesting" EmptyMessage=""
                                    ItemRequestTimeout="1000" MarkFirstMatch="true" OnClientItemsRequested="rcbUser_OnClientItemsRequested">
                                    <WebServiceSettings Path="CopyPortalUserLocations.aspx" Method="GetUsername">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table id="tblHdrDestUser" runat="server">
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblDestUser" runat="server" Text="Destination User Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td>
                                                    #= Text#
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" colspan="2" align="center">
                                <telerik:RadButton ID="rbCopyUserLoc" runat="server" Text="Copy User Locations" TabIndex="3"
                                    OnClientClicking="rbCopyUserLoc_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" colspan="2">
                                <asp:Label ID="lblErrMsg" runat="server" SkinID="clserror"></asp:Label>
                                <%--<asp:SqlDataSource ID="sdsPlnFeeTypes" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT 
                        port_user_id
                        , username 
                FROM 
                        portal_users 
                WHERE 
                        internal_user='Y'
                ORDER BY
                        username"></asp:SqlDataSource>--%>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
