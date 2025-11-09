<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MBIGroupNum.aspx.vb" Inherits="Flex_MBIGroupNum" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="hdMBIGroupNum" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMBIGroupNum" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpMBIGrpNum" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptManager ID="rsmMBIGrpNum" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbMBIGrpNum" runat="server">
        <script language="javascript" type="text/javascript">
            var searchID = "";
            var alertFlag = "YES";
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                $find("<%=rcbGroup.ClientID %>").get_inputDomElement().focus();
                $telerik.findElement(document, "rbUpdate").style.display = 'none';
                $telerik.findElement(document, "rbCancel").style.display = 'none';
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

            function RestrictEnterKey(sender, args) {
                if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                    args.set_cancel(true);
                }
            }

            function ibFind_OnClientClick(sender) {
                ucSearchGroup("", "N");
                return false;
            }

            function ucSearchGroupResult(grpNum, grp_id, Name, context) {
                document.getElementById("<%= hfGrpId.ClientID %>").value = grp_id;
                $find("<%= rcbGroup.ClientID %>").set_text(grpNum);
                $find("<%= rtbName.ClientID %>").set_value(context);
                ValidatorEnable(document.getElementById("<%=rfvMBI.ClientID %>"), false);
                searchID = "N";
                BindMBIGrpNum();
                searchID = "";
                $telerik.findElement(document, "rbUpdate").style.display = '';
                $telerik.findElement(document, "rbCancel").style.display = '';
                $find("<%= rcbGroup.ClientID %>").clearItems();
                return false;
            }

            function BindMBIGrpNum() {
                $find("<%= ralpMBIGrpNum.ClientID %>").show("<%= tblMBIGrpNum.ClientID%>");
                if (searchID == "") {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = $find("<%=rcbGroup.ClientID %>").get_value();
                }
                PageMethods.FindMBIGrpNum(document.getElementById("<%= hfGrpId.ClientID %>").value, FindMBIGrpNumSuccess, FindMBIGrpNumFailure);
                return false;
            }
            function FindMBIGrpNumSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = result.split("|")[1];
                    if (result.split("|")[1] != "") {
                        $find("<%=rtbMBI.ClientID %>").set_value(result.split("|")[2]);
                    }
                    else {
                        $find("<%=rtbMBI.ClientID %>").set_value("");
                    }
                }
                else {
                    alert(result.split("|")[1]);
                    $find("<%= ralpMBIGrpNum.ClientID %>").hide("<%= tblMBIGrpNum.ClientID%>");
                    return false;
                }
                searchID = "";
                $find("<%= ralpMBIGrpNum.ClientID %>").hide("<%= tblMBIGrpNum.ClientID%>");
                return false;
            }

            function FindMBIGrpNumFailure(result) {
                $find("<%= ralpMBIGrpNum.ClientID %>").hide("<%= tblMBIGrpNum.ClientID%>");
                alert(result.get_message());
            }

            function rcbGroup_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }
            function rcbGroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%=rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpId.ClientID %>").value = sender.get_value();
                    ValidatorEnable(document.getElementById("<%=rfvMBI.ClientID %>"), false);
                    BindMBIGrpNum();
                }
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {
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
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                ValidatorEnable(document.getElementById("<%=rfvMBI.ClientID %>"), true);
                if (sender.get_value() == "") {
                    $find("<%= rcbGroup.ClientID %>").clearItems();
                    $find("<%= rcbGroup.ClientID %>").clearSelection();
                    $find("<%= rtbName.ClientID%>").set_value("");
                    $find("<%= rtbMBI.ClientID%>").set_value("");
                    document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                }
                else {
                    $telerik.findElement(document, "rbUpdate").style.display = '';
                    $telerik.findElement(document, "rbCancel").style.display = '';
                }
                return false;
            }

            function rbUpdate_OnClientClicking(sender, args) {
                if ($find("<%=rtbMBI.ClientID %>").get_value() == "") {
                    ValidatorEnable(document.getElementById("<%=rfvMBI.ClientID %>"), true);
                    args.set_cancel(true);
                }
                else {
                    searchID = "N";
                    var mbi_grp_num = $find("<%=rtbMBI.ClientID %>").get_value();
                    $find("<%= ralpMBIGrpNum.ClientID %>").show("<%= tblMBIGrpNum.ClientID%>");
                    PageMethods.GetMBIGroup(document.getElementById("<%= hfGrpId.ClientID %>").value, mbi_grp_num, GetMBIGroupSuccess, GetMBIGroupFailure);
                }
                return false;
            }

            function GetMBIGroupSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfGrpId.ClientID %>").value = result.split("|")[1];
                    $find("<%= ralpMBIGrpNum.ClientID %>").hide("<%= tblMBIGrpNum.ClientID%>");
                }
                else {
                    $find("<%= ralpMBIGrpNum.ClientID %>").hide("<%= tblMBIGrpNum.ClientID%>");
                    alert(result.split("|")[1]);
                }
                return false;
            }

            function GetMBIGroupFailure(result) {
                $find("<%= ralpMBIGrpNum.ClientID %>").hide("<%= tblMBIGrpNum.ClientID%>");
                alert(result.get_message());
            }

            function rbCancel_OnClientClicking(sender) {
                if (document.getElementById("<%= hfGrpId.ClientID %>").value != "") {
                    searchID = "N";
                    BindMBIGrpNum();
                    return false;
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblMBIGrpNum" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    <asp:HiddenField ID="hfGrpId" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset>
                        <legend>
                            <asp:Label ID="lblHdr" runat="server" Text="MBI Group Num"></asp:Label>
                        </legend>
                        <table id="Table1" runat="server">
                            <tr>
                                <td width="50px" height="30px" valign="middle">
                                </td>
                                <td style="width: 150px" valign="middle" align="left">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td width="20px">
                                </td>
                                <td style="width: 320px" valign="middle" align="left">
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td width="20px">
                                </td>
                                <td style="width: 320px" valign="middle" align="left">
                                    <asp:Label ID="lblMBI" runat="server" Text="MBI Group "></asp:Label>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td width="50px" valign="top" align="center">
                                    <asp:ImageButton ID="ibFind" runat="server" ImageUrl="~/Picture/FindImage.jpg" Width="22px"
                                        Height="22px" ToolTip="Find" OnClientClick=" return ibFind_OnClientClick(this);" />
                                </td>
                                <td style="width: 150px">
                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                        Width="150px" DropDownWidth="400px" EnableTextSelection="true" TabIndex="1" AutoPostBack="false"
                                        EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                        OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                        OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                        OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" Filter="StartsWith">
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                    <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                #= Text #
                                                            </td>
                                                            <td align="left" >
                                                                #= Attributes.name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:RequiredFieldValidator ID="rfvMBIGrpNum" runat="server" ErrorMessage="Please select Group"
                                        ValidationGroup="vgMBIGrpNum" ControlToValidate="rtbName" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                                <td width="20px">
                                </td>
                                <td style="width: 320px">
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td width="20px">
                                </td>
                                <td style="width: 250px">
                                    <telerik:RadTextBox ID="rtbMBI" runat="server" Width="320px" MaxLength="12" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2">
                                    </telerik:RadTextBox>
                                    </br>
                                    <asp:RequiredFieldValidator ID="rfvMBI" runat="server" ErrorMessage="Please enter MBI Group Num"
                                        ValidationGroup="vgMBIGrpNum" ControlToValidate="rtbMBI" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                            <tr align="center">
                                <td align="center" colspan="9" height="30px">
                                    <telerik:RadButton ID="rbUpdate" runat="server" CommandName="Update" ToolTip="Update"
                                        AutoPostBack="false" Text="Update" ValidationGroup="vgMBIGrpNum" TabIndex="3"
                                        OnClientClicking="rbUpdate_OnClientClicking">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancel" runat="server" CommandName="Cancel" ToolTip="Cancel"
                                        AutoPostBack="false" Text="Cancel" TabIndex="4" OnClientClicking="rbCancel_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
