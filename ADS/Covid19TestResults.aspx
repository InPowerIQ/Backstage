<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Covid19TestResults.aspx.vb" Inherits="Covid19TestResults" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCov19Results" runat="server">
        <telerik:RadScriptManager ID="rsmAthInfo" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCovid19testResults" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsCovid19TestResults" runat="server">
            <script type="text/javascript" language="javascript">

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 38) || (args.get_keyCode() == 40)) {
                        args.set_cancel(true);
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroupsList_OnClientItemsRequesting(sender, args) {
                    if (sender.get_text() == "All Groups") {
                        args.get_context()["matchStr"] = "";
                    }
                    else {
                        args.get_context()["matchStr"] = sender.get_text();
                    }
                }

                function rcbGroupsList_OnClientItemsRequested(sender, args) {                    
                    if (sender.get_items().get_count() != 0) {
                        sender.trackChanges();
                        if (sender.get_items().get_count() == 1) {
                            sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("name"));
                            sender.set_value(sender.get_items().getItem(0).get_value());
                        }
                        else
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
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
                    $find("<%= ralpCovid19testResults.ClientID  %>").hide("<%= tblCovid19TestResults.ClientID %>");
                }

                function rcbGroupsList_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rcbSportList.ClientID %>").set_value("");
                        $find("<%= rcbSportList.ClientID %>").set_text("All Sports");
                        $find("<%= rcbSportList.ClientID %>").clearItems();
                    }
                }

                function rcbSportlist_OnClientItemsRequesting(sender, args) {
                    if ($find("<%= rcbGroupsList.ClientID %>").get_value() != "") {
                        args.get_context()["GrpID"] = $find("<%= rcbGroupsList.ClientID %>").get_value();
                    }
                    else {
                        args.get_context()["GrpID"] = "";
                    }
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbSportsList_OnClientItemsRequested(sender, args) {                    
                    if (sender.get_items().get_count() != 0) {
                        sender.trackChanges();
                        if (sender.get_items().get_count() == 1) {
                            sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("description"));
                            sender.set_value(sender.get_items().getItem(0).get_value());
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
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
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
                    $find("<%= ralpCovid19testResults.ClientID  %>").hide("<%= tblCovid19TestResults.ClientID %>");
                }

                function rbGenerate_OnClientClicking(sender, args) {
                    if (Page_ClientValidate("vgCovidTestResults") == false) {
                        args.set_cancel(true);
                        return false;
                    }
                    args.set_cancel(true);
                    var ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var FromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    if (ToDate != null && FromDate != "") {
                        PageMethods.CalculatePeriod(ToDate, FromDate, CalculatePeriodSuccess, CalulatePeriodFailure);
                    }
                }

                function CalculatePeriodSuccess(result) {
                    if (result[0] != "SUCCESS") {
                        alert(result[0]);
                    }
                    else if (result[1] > 3) {
                        alert("From and To Date should not exceed three months");
                        return false;
                    }
                    else {
                        var grpId = $find("<%= rcbGroupsList.ClientID%>").get_value();
                        var sportId = $find("<%= rcbSportList.ClientID%>").get_value();
                        var param = "+P_GRP_ID=" + grpId + "+P_SPORT_ID=" + sportId + "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_TO_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        $find("<%= ralpCovid19testResults.ClientID %>").show("<%=tblCovid19TestResults.ClientID %>");
                        PageMethods.RunCovid19TestResultsReport(param, RunReportSuccess, RunReportFailure);
                        return false;
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                    }
                    $find('<%= ralpCovid19testResults.ClientID %>').hide('<%= tblCovid19TestResults.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpCovid19testResults.ClientID %>').hide('<%= tblCovid19TestResults.ClientID %>');
                    alert(returnMsg.get_message());
                }

                function CalulatePeriodFailure(result) {
                    alert(result.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblCovid19TestResults" runat="server" width="75%">
                <tr>
                    <td>
                        <asp:Label ID="lblGroup" runat="server" Text="Group :"></asp:Label>
                    </td>
                    <td align="left" style="width: 20px">
                        <telerik:RadComboBox ID="rcbGroupsList" runat="server" EmptyMessage="All Groups" Width="375px" TabIndex="1" AppendDataBoundItems="true"
                            DropDownWidth="375px" AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbGroupsList_OnClientItemsRequested"
                            EnableLoadOnDemand="true" Filter="StartsWith" DataTextField="name" DataValueField="grp_id"
                            OnClientSelectedIndexChanged="rcbGroupsList_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbGroupsList_OnClientItemsRequesting">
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
                            <WebServiceSettings Path="Covid19TestResults.aspx" Method="GetGroupsList">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td style="padding-left: 75px">
                        <asp:Label ID="lblSport" runat="server" Text="Sport :" Width="40px"></asp:Label>
                    </td>
                    <td align="left" style="width: 20px">
                        <telerik:RadComboBox ID="rcbSportList" runat="server" Width="190px" DataTextField="description" DataValueField="sport_id"
                            TabIndex="2" EmptyMessage="All Sports" AutoPostBack="false" Filter="StartsWith" AppendDataBoundItems="true"
                            DropDownWidth="190px" OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true"
                            OnClientItemsRequesting="rcbSportlist_OnClientItemsRequesting" OnClientItemsRequested="rcbSportsList_OnClientItemsRequested">
                            <ClientItemTemplate>
                                #=Text #
                            </ClientItemTemplate>
                            <WebServiceSettings Path="Covid19TestResults.aspx" Method="GetSportsList">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr></tr>
                <tr>
                    <td style="width: 80px;">
                        <asp:Label ID="lblFrom" runat="server" Text="From Date :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReqFrmDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                    <td style="padding-left: 75px; width: 60px;">
                        <asp:Label ID="lblToDate" runat="server" Text="To Date :"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px" MinDate="01-01-1900"
                            MaxDate="01-01-3000">
                            <DateInput ID="diToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                DisplayDateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReqToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td colspan="2" style="padding-left: 84px">
                        <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ControlToValidate="rdpFromDate"
                            ErrorMessage="Please enter from date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCovidTestResults">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td colspan="2" style="padding-left: 140px">
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            ErrorMessage="Please enter to date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCovidTestResults">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                            ControlToCompare="rdpFromDate" ValidationGroup="vgCovidTestResults" Operator="GreaterThanEqual"
                            ErrorMessage="To Date should be greater than from Date" Display="Dynamic" Font-Bold="false"
                            Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td colspan="4" align="center" style="width: 654px">
                        <telerik:RadButton ID="rbGenReport" runat="server" Text="Print" ValidationGroup="vgCovidTestResults"
                            OnClientClicking="rbGenerate_OnClientClicking" AutoPostBack="false"
                            TabIndex="5">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
