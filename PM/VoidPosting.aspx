<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VoidPosting.aspx.vb" Inherits="PM_VoidPosting" %>

<%@ Register Src="~/Tools/ucPostedClaims.ascx" TagName="ucPostedClaims" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmVoidPosting" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpVoidPosting" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramVoidPosting" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblVoidPosting">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblVoidPosting" LoadingPanelID="ralpVoidPosting" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbVoidPosting" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
                if (args.get_item() != null) {
                    args.get_item().set_text(args.get_item().get_attributes().getAttribute("name"));
                }
            }

            function SelectedIndexChanged(sender, args) {

                if (sender.get_selectedItem() != null) {
                    $find("<%=rtbGrpID.ClientID %>").set_value(sender.get_selectedItem().get_value());
                    var rtbGroupName = $find("<%= rtbGrpName.ClientID %>");
                    var grpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbGroupName.set_value(grpName);
                    var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                    var grpNum = sender.get_selectedItem().get_attributes().getAttribute("grpnum");
                    rcbGroup.set_text(grpNum);
                    $find("<%=rbGetClaims.ClientID %>").click();
                }
            }

            function DropDownClosed(sender, args) {
                if (sender.get_text() == "") {
                    sender.set_text("");
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    $find("<%=rtbGrpID.ClientID %>").set_value("");
                    $find("<%=rbGetClaims.ClientID %>").click();
                }
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {
                            // item.select();
                        }
                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "40" || args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "9") {
                        args.get_domEvent().target.value = sender.get_highlightedItem().get_attributes().getAttribute("name");
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblVoidPosting" runat="server" width="100%">
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" Width="200px"
                                EmptyMessage="" DropDownWidth="400px" EnableLoadOnDemand="true" OnClientKeyPressing="OnClientKeyPressing"
                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging"
                                OnClientSelectedIndexChanged="SelectedIndexChanged" OnClientDropDownClosed="DropDownClosed" 
                                OnClientItemsRequested="rcbGroup_OnClientItemsRequested" AutoPostBack="false" HighlightTemplatedItems ="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 80px;">
                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                </asp:Label>
                                            </td>
                                            <td align="left">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                             <table>
                                                 <tr>
                                                    <td align="left" style="width: 80px;">
                                                        #= Attributes.grpnum #  
                                                    </td>
                                                    <td align="left">
                                                        #= Text #     
                                                    </td>
                                                </tr>
                                             </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroups">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <telerik:RadButton ID="rbGetClaims" runat="server" Text="Get Claims" Style="display: none;">
                            </telerik:RadButton>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbGrpID" runat="server" Style="display: none;">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
                <table>
                    <tr>
                        <td>
                            <UC:ucPostedClaims ID="ucPostedClaims" runat="server" />
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
