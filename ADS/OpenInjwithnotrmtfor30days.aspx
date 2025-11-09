<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OpenInjWithnotrmtfor30days.aspx.vb"
    Inherits="ADS_OpenInjWithnotrmtfor30days" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmOpenInjuries" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpOpenInjuries" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbOpenInjuries" runat="server">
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
                            if (keyCode === 8 || keyCode === 13) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                        sender.showDropDown();
                    }
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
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
                        else if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                sender.get_items().clear();
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                return false;
                            }
                        }

                    }
                }


                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%=rtbGrpName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                    }
                }

                function rbPrint_onClientClicking(sender, args) {
                    if ($find("<%= rcbGroup.ClientID%>").get_value() == "") {
                        alert("Please select a group");
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%=ralpOpenInjuries.ClientID %>").show("<%=tblOpenInjuries.ClientID %>");
                        var paramlist = "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value();
                        PageMethods.RunOpenInjuries(paramlist, RunReportSuccess, RunReportFailure);
                        return false;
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
                    $find("<%=ralpOpenInjuries.ClientID %>").hide("<%=tblOpenInjuries.ClientID %>");
                    return false;
                }

                function RunReportFailure(retVal) {
                    $find("<%=ralpOpenInjuries.ClientID %>").hide("<%=tblOpenInjuries.ClientID %>");
                    alert(retVal.get_message());
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblOpenInjuries" runat="server">
            <tr>
                <td style="width: 80px">
                    <asp:Label ID="lblGroup" runat="server" Text="Group Num :" Height="20px"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbGroup" runat="server" Width="160px" DropDownWidth="370px"
                        AppendDataBoundItems="true" Height="200px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Filter="StartsWith"
                        OnClientKeyPressing="rcbGroup_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" AutoPostBack="false"
                        TabIndex="1">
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
                                         <td  align="left" style="width: 80px;">
                                             #= Text #
                                         </td>                                         
                                         <td align="left">
                                              #= Attributes.name # 
                                         </td>
                                     </tr>
                                 </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="OpenInjWithnotrmtfor30days.aspx" Method="GetGroups">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                    <asp:Label ID="Label1" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td style="padding-left: 30px;">
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top" align="center" height="30px" colspan="3" style="padding-right: 70px;">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" OnClientClicking="rbPrint_onClientClicking">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
    </div>
    </form>
</body>
</html>
