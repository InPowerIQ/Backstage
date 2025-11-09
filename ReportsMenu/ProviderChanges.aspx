<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ProviderChanges.aspx.vb"
    Inherits="ReportsMenu_ProviderChanges" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmProviderChanges" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmProviderChanges" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpProviderChanges" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbProviderChanges" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rcbUser_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbUser_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbUser_OnClientItemsRequested(sender, args) {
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function rbPrint_OnClientClicked(sender, args) {
                        if ($find("<%= rdpFromDate.ClientID%>").get_selectedDate() != null && $find("<%= rdpToDate.CLientID%>").get_selectedDate() != null) {
                        $find("<%= ralpProviderChanges.ClientID%>").show("<%= tblproviderservice.ClientID%>");
                        var fromdate = $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var todate = $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var user = $find("<%= rcbUser.ClientID%>").get_text();
                        var param = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate + "+P_USERNAME=" + user;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunProviderChangesReport(param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("provider_changes", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("provider_changes", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunProviderChangesReport(param, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find('<%= ralpProviderChanges.ClientID %>').hide('<%= tblproviderservice.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpProviderChanges.ClientID %>').hide('<%= tblproviderservice.ClientID %>');
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblproviderservice" runat="server">
            <tr>
                <td>
                    <table id="tblProviderServices" runat="server" style="table-layout: fixed">
                        <tr>
                            <td width="65px" valign="top">
                                <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                            </td>
                            <td valign="top" width="120px">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                   Width="100px">
                                    <DateInput ID="diFromDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                    Display="Dynamic" ErrorMessage="<br/> Invalid date range !" ForeColor="Red" ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="50px">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date ">
                                </asp:Label>
                            </td>
                            <td valign="top" width="120px">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                   Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Invalid date range !" ForeColor="Red" ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="<br/> Invalid date range !"
                                    ForeColor="Red" ValidationGroup="valDate"></asp:CompareValidator>
                            </td>
                            <td valign="top" style="width: 40px">
                                <asp:Label ID="lblUser" runat="server" Text="User"></asp:Label>
                            </td>
                            <td valign="top" style="width: 170px">
                                <telerik:RadComboBox ID="rcbUser" runat="server" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    EmptyMessage="" Filter="StartsWith" AppendDataBoundItems="true" Width="160px"
                                    TabIndex="3" EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="450px"
                                    MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbUser_OnClientItemsRequesting"
                                    OnClientDropDownClosed="rcbUser_OnClientDropDownClosed" OnClientItemsRequested="rcbUser_OnClientItemsRequested">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 150px;">
                                                    <asp:Label ID="lblHdrUserName" runat="server" Text="Username">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 150px;">
                                                    <asp:Label ID="lblHdrLastName" runat="server" Text="Last Name">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" valign="top">
                                                    <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" valign="top" style="width: 150px;">
                                                #= Text #
                                            </td>
                                            <td align="left" valign="top" style="width: 150px;">
                                                #= Attributes.first_name #
                                            </td>
                                            <td align="left" valign="top">
                                                #= Attributes.last_name #
                                            </td>
                                        </tr>
                                    </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="../wsClaims.asmx" Method="GetOrganizationUser">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                            </td>
                            <td height="30px" align="right">
                                <telerik:RadButton ID="rbPrint" runat="server" TabIndex="4" ValidationGroup="valDate" AutoPostBack ="false"
                                    OnClientClicked="rbPrint_OnClientClicked" OnClientClicking="rbPrint_OnClientClicking"
                                    Text="Print">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
                <td>
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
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
