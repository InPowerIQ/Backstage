<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NetworkStatusReport.aspx.vb"
    Inherits="PM_NetworkStatusReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmNetworkStatusReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNetworkStatusReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbReport" runat="server">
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.clientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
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
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        sender.trackChanges();
                        if (sender.get_items().get_count() == 1) {
                            sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("name"));
                            sender.set_value(sender.get_items().getItem(0).get_value());                            
                        }                      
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
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    return false;
                                }
                                sender.get_items().clear();
                                sender.hideDropDown();
                            }
                        }

                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID%>").set_value("");
                    }
                }

                function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbCarrierDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("wf_carr_name"));
                    }
                }

                function rcbCarrier_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        sender.trackChanges();
                        if (sender.get_items().get_count() == 1) {
                            sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("name"));
                            sender.set_value(sender.get_items().getItem(0).get_value());                         
                        }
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
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    return false;
                                }
                                sender.get_items().clear();
                                sender.hideDropDown();
                            }
                        }

                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                    }
                }

                function rcbCarrier_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCarrierDesc.ClientID%>").set_value("");
                    }
                }

                function rbGenReport_OnClientClicking(sender, args) {
                    $find("<%=ralpNetworkStatusReport.ClientID %>").show("<%=tblReport.ClientID %>");                    
                    var param = "+P_GRP_ID=" + $find("<%= rcbGroup.ClientID %>").get_value() + "+P_WF_CARR_ID=" + $find("<%= rcbCarrier.ClientID %>").get_value();
                    PageMethods.RunNetworkStatusReport(param, RunReportSuccess, RunReportFailure)                   
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%=ralpNetworkStatusReport.ClientID %>").hide("<%=tblReport.ClientID %>");
                    return false;
                }

                function RunReportFailure(retVal) {
                    $find("<%=ralpNetworkStatusReport.ClientID %>").hide("<%=tblReport.ClientID %>");
                    alert(retVal.get_message());
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReport" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblGroup" runat="server" Text="School :" Width="45px"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbGroup" runat="server" DropDownWidth="400px" AppendDataBoundItems="true" MarkFirstMatch="true" AutoPostBack="false" EnableLoadOnDemand ="true"
                    ChangeTextOnKeyBoardNavigation ="true" TabIndex="1" Width="150px" DataValueField="grp_id" DataTextField="grp_num" OnClientItemsRequested="rcbGroup_OnClientItemsRequested" 
                       OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                       EmptyMessage ="All Schools">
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
                                                            #= Text #
                                                        </td>
                                                        <td align="left" >
                                                            #= Attributes.name #     
                                                        </td>
                                                    </tr>
                                                </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="NetworkStatusReport.aspx" Method="GetGroup">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                        ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event;)">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblCarrier" runat="server" Text="Carrier :" Width="45px"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" Width="150px" DropDownWidth="400px" AutoPostBack="false" EnableLoadOnDemand="true" DataValueField="wf_carr_id"
                        DataTextField="wf_carr_code" EnableTextSelection="true"  MarkFirstMatch="true" TabIndex="2" EmptyMessage="All Carriers" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbCarrier_OnClientItemsRequested" 
                         HighlightTemplatedItems="true" OnClientDropDownClosed="rcbCarrier_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbCarrier_OnClientSelectedIndexChanged">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblcarrcode" runat="server" Text="Code">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 200px;">
                                        <asp:Label ID="lblCarrName" runat="server" Text="Name">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" style="width: 200px;">
                                                            #= Attributes.wf_carr_name #
                                                        </td>
                                                    </tr>
                                                    </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="NetworkStatusReport.aspx" Method="GetCarrier">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
                <td valign="top" style="width: 180px">
                    <telerik:RadTextBox ID="rtbCarrierDesc" runat="server" ReadOnly="true" Width="300px"
                        ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event;)">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="3" valign="top" align="center" style="padding-top: 15px;">
                    <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" TabIndex="3"
                        OnClientClicking="rbGenReport_OnClientClicking" ToolTip="Generate Report">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
