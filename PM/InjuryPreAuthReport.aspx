<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InjuryPreAuthReport.aspx.vb"
    Inherits="PM_InjuryPreAuthReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmInjuryPreAuthReport" runat="server">
    <telerik:RadScriptManager ID="rsmInjuryPreAuthReport" runat="server" EnablePageMethods="true"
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
    <telerik:RadAjaxLoadingPanel ID="ralpInjuryPreAuthReport" runat="server" />
    <telerik:RadScriptBlock ID="rsbInjuryPreAuthReport" runat="server">
        <script type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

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


            function rcbSDesc_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }

            function rcbUsers_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["username"] = '<%= Session("Username")%>';
            }

            function rcbUsers_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text("ALL USERS");
                    comboItem.set_value("0");
                    sender.get_items().insert(0, comboItem);
                    sender.commitChanges();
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
            }

            function rcbOnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RunTelerikReportWithButtonOffSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = result.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(result.split("|")[0]);
                }
                $find('<%= ralpInjuryPreAuthReport.ClientID %>').hide('<%= tblInjuryPreAuthReport.ClientID %>');
            }

            function RunTelerikReportWithButtonOffFailure(result) {
                $find('<%= ralpInjuryPreAuthReport.ClientID %>').hide('<%= tblInjuryPreAuthReport.ClientID %>');
                alert(result.get_message());
            }

            function rbExpWReminder_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgInjuryPreAuth")) {
                    args.set_cancel(true);
                }
                else {
                    var FromDate = $find("<%= rdpReminderDate.ClientID %>").get_selectedDate();
                    var ToDate = $find("<%= rdpReminderToDate.ClientID %>").get_selectedDate();
                    if (ToDate != null && FromDate != null) {
                        PageMethods.CalculatePeriod(ToDate.format("dd-MMM-yyyy"), FromDate.format("dd-MMM-yyyy"), CalculateMonthPeriod_Success, CalulateMonthPeriod_Failure);
                    }
                }
            }

            function CalculateMonthPeriod_Success(result) {               
                if (result[0] != "SUCCESS") {
                    alert(result[0]);
                    return false;
                }
                if (result[1] > 12 && ($find("<%=rcbUsers.ClientID %>").get_value() == "0" || $find("<%=rcbUsers.ClientID %>").get_value() == "")) {
                    alert("From and To Date should not exceed one year");
                    return false;
                }
                else {
                    $find('<%= ralpInjuryPreAuthReport.ClientID %>').show('<%= tblInjuryPreAuthReport.ClientID %>');
                    var rcbUsers = $find("<%=rcbUsers.ClientID %>").get_value();
                    var paramList = "";
                    if (rcbUsers == "0") {
                        paramList = "";
                    }
                    if (rcbUsers != "" && rcbUsers != "0") {
                        paramList = "+P_PRE_AUTH_ORG_USR_ID=" + rcbUsers;
                    }
                    var paramList = paramList + "+P_FROM_DATE=" + $find("<%= rdpReminderDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                        "+P_TO_DATE= " + $find("<%= rdpReminderToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    PageMethods.RunInjuryPriothReport(paramList, RunTelerikReportWithButtonOffSuccess, RunTelerikReportWithButtonOffFailure);                   
                    return false;
                }
            }


            function CalulateMonthPeriod_Failure(result) {
                alert(result.get_message());
            }     

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblInjuryPreAuthReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 140px;" valign="top">
                                <asp:Label ID="lblUser" runat="server" Text="User Name:"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbUsers" runat="server" DataValueField="org_usr_id" OnClientItemsRequesting="rcbUsers_OnClientItemsRequesting"
                                    DataTextField="username" Width="300px" AutoPostBack="false" AppendDataBoundItems="true"
                                    EnableLoadOnDemand="true" OnClientItemsRequested="rcbUsers_OnClientItemsRequested"
                                    MarkFirstMatch="true" OnClientKeyPressing="rcbOnClientKeyPressing" TabIndex="1">
                                    <WebServiceSettings Path="InjuryPreAuthReport.aspx" Method="GetUsers">
                                    </WebServiceSettings>
                                    <ClientItemTemplate>
                                        #= Text #                                        
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td style="width: 140px;" valign="top">
                                <asp:Label ID="lblReminderDate" runat="server" Text="Reminder From Date: "></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpReminderDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="120px" TabIndex="2">
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateStar" Text="*" runat="server" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvReminderDate" runat="server" ControlToValidate="rdpReminderDate"
                                    ValidationGroup="vgInjuryPreAuth" ErrorMessage="</br>Please enter From Date"
                                    ForeColor="Red" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblReminderToDate" runat="server" Text="To Date: "></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpReminderToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="120px" TabIndex="3">
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblReminderToDateReq" Text="*" runat="server" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvReminderToDate" runat="server" ControlToValidate="rdpReminderToDate"
                                    ValidationGroup="vgInjuryPreAuth" ErrorMessage="</br>Please enter To Date" ForeColor="Red"
                                    Display="Dynamic">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpReminderDate"
                                    ControlToValidate="rdpReminderToDate" Operator="GreaterThanEqual" Type="Date"
                                    ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please check the Date Range"
                                    ValidationGroup="vgInjuryPreAuth">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td style="width: 200px;" valign="top">
                            </td>
                            <td align="left" valign="top">
                                <telerik:RadButton ID="rbExpWReminder" runat="server" ToolTip="Export to Excel" TabIndex="4"
                                    Text="Export" ValidationGroup="vgInjuryPreAuth" AutoPostBack="false" OnClientClicking="rbExpWReminder_OnClientClicking" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:HiddenField runat="server" ID="hfParam" />
    </div>
    </form>
</body>
</html>
