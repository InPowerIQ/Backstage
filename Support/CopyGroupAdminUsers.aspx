<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyGroupAdminUsers.aspx.vb" Inherits="CopyGroupAdminUsers" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCopyGrpUserLocations" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCopyGrpUserLocations" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCopyGrpUserLocations" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbCopyGrpUserLocations" runat="server">
                <script language="javascript" type="text/javascript">

                    var UserNameFlag = "N";
                    var alertFlag = "YES";

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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
                                    $find("<%= ralpCopyGrpUserLocations.ClientID%>").show("<%= dvUserLocations.ClientID%>");
                                    UserNameFlag = "Y";
                                }
                            }
                        }
                    }

                    function rcbUser_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();

                    }

                    function rcbDestUserName_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["Port_user_id"] = document.getElementById("<%= hfPortUserId.ClientID %>").value;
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
                        $find("<%= ralpCopyGrpUserLocations.ClientID%>").hide("<%= dvUserLocations.ClientID%>")
                    }

                    function rbCopyGrpUser_OnClientClicking(sender, args) {
                        args.set_cancel(true);
                        ValidatorEnable(document.getElementById("<%= rfvSourceUserNameApps.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDestinationUserName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvSourceUserName.ClientID %>"), true);
                        if (!Page_ClientValidate("vgCopyGroupAdminUser")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else if ($find("<%= rcbSourceUser.ClientID %>").get_value() == $find("<%= rcbDestUserName.ClientID %>").get_value()) {
                            alert("Source and Destination Username cannot be equal.");
                        }
                        else {
                            $find("<%= ralpCopyGrpUserLocations.ClientID%>").show("<%= dvUserLocations.ClientID%>");
                            PageMethods.CopyGrpAdmUserLocations($find("<%= rcbSourceUser.ClientID %>").get_value(), $find("<%= rcbSourceApplication.ClientID %>").get_value(), $find("<%= rcbDestUserName.ClientID %>").get_value(), CopyPortalRepLocationsSuccess, CopyPortalRepLocationsFailure);
                        }
                    }

                    function CopyPortalRepLocationsSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= ralpCopyGrpUserLocations.ClientID%>").hide("<%= dvUserLocations.ClientID%>");
                            alert("Group Admin User copied successfully.");
                        }
                        else {
                            $find("<%= ralpCopyGrpUserLocations.ClientID%>").hide("<%= dvUserLocations.ClientID%>");
                            alert(result.split("|")[1]);
                        }
                    }

                    function CopyPortalRepLocationsFailure(result) {
                        $find("<%= ralpCopyGrpUserLocations.ClientID%>").hide("<%= dvUserLocations.ClientID%>");
                        alert(result.get_message());
                    }


                    function rcbSourceUser_OnClientSelectedIndexChanged(sender, args) {
                        document.getElementById("<%= hfPortUserId.ClientID %>").value = sender.get_value();
                        var rcbDestUserName = $find("<%= rcbDestUserName.ClientID%>");
                        rcbDestUserName.clearSelection();
                        rcbDestUserName.clearItems();
                        var rcbDestUserName = $find("<%= rcbSourceApplication.ClientID%>");
                        rcbDestUserName.clearSelection();
                        rcbDestUserName.clearItems();
                        ValidatorEnable(document.getElementById("<%= rfvSourceUserNameApps.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDestinationUserName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvSourceUserName.ClientID %>"), false);
                    }

                    function rcbSourceApplication_OnClientItemsRequesting(sender, args) {
                        args.get_context()["Port_user_id"] = document.getElementById("<%= hfPortUserId.ClientID %>").value;
                    }

                    function rcbSourceApplication_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rcbSourceUser.ClientID %>").get_value() == "") {
                            alert("Please select Source Username");
                            args.set_cancel(true);
                        }
                    }

                    function rcbDestUserName_OnClientDropDownOpening(sender, args) {

                        if (($find("<%= rcbSourceUser.ClientID %>").get_value() == "") && ($find("<%= rcbSourceApplication.ClientID %>").get_value() == "")) {
                            alert("Please select Source Username and Source Application");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rcbSourceUser.ClientID %>").get_value() == "") {
                            alert("Please select Source Username");
                            args.set_cancel(true);
                        }
                        else if ($find("<%= rcbSourceApplication.ClientID %>").get_value() == "") {
                            alert("Please select Source Application");
                            args.set_cancel(true);
                        }

                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    function rcbSourceApplication_OnClientLoad(sender, args) {
                        sender.get_inputDomElement().readOnly = "true";
                    }

                    function rcbSourceUser_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            var rcbDestUserName = $find("<%= rcbDestUserName.ClientID%>");
                                rcbDestUserName.clearSelection();
                                rcbDestUserName.clearItems();
                                var rcbDestUserName = $find("<%= rcbSourceApplication.ClientID%>");
                            rcbDestUserName.clearSelection();
                            rcbDestUserName.clearItems();
                        }
                    }

                </script>
            </telerik:RadScriptBlock>
            <div id="dvUserLocations" runat="server">
                <table style="border-style: solid; border-width: 2px">


                    <tr style="padding-top: 5px; line-height: 12px">
                        <td valign="top" style="width: 110px; padding-top: 12px; padding-left: 20px">
                            <asp:Label ID="lblSourceName" runat="server" TabIndex="1" Text="Source Username :"></asp:Label>
                        </td>
                        <td valign="top" style="width: 220px; padding-top: 8px">
                            <telerik:RadComboBox ID="rcbSourceUser" runat="server"  Width="200px" TabIndex="2" DropDownWidth="600px"
                                AppendDataBoundItems="true"  HighlightTemplatedItems="true" CssClass="combo"
                                EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"  OnClientDropDownClosed="rcbSourceUser_OnClientDropDownClosed"
                                OnClientItemsRequesting="rcbUser_OnClientItemsRequesting" EmptyMessage="" OnClientSelectedIndexChanged="rcbSourceUser_OnClientSelectedIndexChanged"
                                MarkFirstMatch="true" OnClientItemsRequested="rcbUser_OnClientItemsRequested" ClientEvents-OnKeyPress="RestrictEnterKey">
                                <WebServiceSettings Path="CopyGroupAdminUsers.aspx" Method="GetUsername">
                                </WebServiceSettings>
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td style="width: 200px; vertical-align: top; text-align: left">
                                                <asp:Label ID="lblSrcUser" runat="server" Text="Source UserName"></asp:Label>
                                            </td>
                                            <td style="width: 200px; vertical-align: top; text-align: left">
                                                <asp:Label ID="lblScrLastName" runat="server" Text="Last Name"></asp:Label>
                                            </td>
                                            <td  style="vertical-align: top; text-align: left">
                                                <asp:Label ID="lblScrFirstName" runat="server" Text="First Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 200px; vertical-align:top; text-align:left">
                                                                                #= Text #
                                                                            </td>
                                                                            <td style="width: 200px;vertical-align:top; text-align:left">
                                                                                #= Attributes.name #
                                                                            </td>
                                                                            <td style="vertical-align:top; text-align:left">
                                                                                #= Attributes.first_name #
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                </ClientItemTemplate>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblSourceUserNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        </td>
                        <td valign="top" style="width: 110px; padding-left: 45px; padding-top: 12px">
                            <asp:Label ID="lblSourceUserApps" runat="server" TabIndex="3" Text="Source Application:"></asp:Label>
                        </td>

                        <td valign="top" style="width: 220px; padding-left: 5px; padding-top: 8px">
                            <telerik:RadComboBox ID="rcbSourceApplication" runat="server"  Width="200px"  AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true" Filter="StartsWith"  OnClientItemsRequesting="rcbSourceApplication_OnClientItemsRequesting"
                                OnClientDropDownOpening="rcbSourceApplication_OnClientDropDownOpening" EmptyMessage="" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" OnClientLoad="rcbSourceApplication_OnClientLoad">
                                <WebServiceSettings Path="CopyGroupAdminUsers.aspx" Method="GetSourceApplication"></WebServiceSettings>
                                <HeaderTemplate>
                                    <table runat="server">
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblSourceApps" runat="server" Text="Source Application"></asp:Label>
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
                            <asp:Label ID="lblSourceAppsMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        </td>

                        <td valign="top" style="width: 140px; padding-left: 19px; padding-top: 12px">
                            <asp:Label ID="lblDestUserName" runat="server" TabIndex="5" Text="Destination Username :"></asp:Label>
                        </td>
                        <td valign="top" style="width: 210px; padding-top: 8px; padding-right: 20px">
                            <telerik:RadComboBox ID="rcbDestUserName" runat="server"  Width="200px" TabIndex="6" DropDownWidth="600px"
                                AppendDataBoundItems="true"  HighlightTemplatedItems="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" OnClientDropDownOpening="rcbDestUserName_OnClientDropDownOpening"
                                OnClientItemsRequesting="rcbDestUserName_OnClientItemsRequesting" EmptyMessage="" MarkFirstMatch="true" OnClientItemsRequested="rcbUser_OnClientItemsRequested">
                                <WebServiceSettings Path="CopyGroupAdminUsers.aspx" Method="GetDestUserName">
                                </WebServiceSettings>
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td style="width: 200px; vertical-align: top; text-align: left">
                                                <asp:Label ID="lblDestUser" runat="server" Text="Destination UserName"></asp:Label>
                                            </td>
                                            <td style="width: 200px; vertical-align: top; text-align: left">
                                                <asp:Label ID="lblDestLastName" runat="server" Text="Last Name"></asp:Label>
                                            </td>
                                            <td style="vertical-align: top; text-align: left">
                                                <asp:Label ID="lblDestFirstName" runat="server" Text="First Name"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 200px; vertical-align:top; text-align:left">
                                                        #= Text #
                                                    </td>
                                                    <td style="width: 200px;vertical-align:top; text-align:left">
                                                        #= Attributes.name #
                                                    </td>
                                                    <td style="vertical-align:top; text-align:left">
                                                        #= Attributes.first_name #
                                                    </td>
                                                </tr>
                                            </table>
                                </ClientItemTemplate>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblDestinationUserMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td></td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvSourceUserName" runat="server" ControlToValidate="rcbSourceUser" Display="Dynamic"
                                ErrorMessage="Please select Source Username" ForeColor="Red" ValidationGroup="vgCopyGroupAdminUser"></asp:RequiredFieldValidator>
                        </td>
                        <td></td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvSourceUserNameApps" runat="server" ControlToValidate="rcbSourceApplication" Display="Dynamic"
                                ErrorMessage="Please select Source Application" ForeColor="Red" ValidationGroup="vgCopyGroupAdminUser"></asp:RequiredFieldValidator>
                        </td>
                        <td></td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvDestinationUserName" runat="server" ControlToValidate="rcbDestUserName" Display="Dynamic"
                                ErrorMessage="Please select Destination Username" ForeColor="Red" ValidationGroup="vgCopyGroupAdminUser"></asp:RequiredFieldValidator>
                        </td>

                    </tr>
                    <tr style="padding-top: 5px; line-height: 47px;">
                        <td></td>
                        <td></td>
                        <td></td>
                        <td valign="top" align="center" style="padding-right: 70px">
                            <telerik:RadButton ID="rbCopyGrpUser" runat="server" Text="Copy Group Admin User" TabIndex="7" ValidationGroup="vgCopyGroupAdminUser"
                                OnClientClicking="rbCopyGrpUser_OnClientClicking" AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
                <asp:HiddenField ID="hfPortUserId" runat="server" />

            </div>
        </div>
    </form>
</body>
</html>
