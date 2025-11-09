<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ExpirationReport.aspx.vb"
    Inherits="PM_ExpirationReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmExpRpt" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmExpirationReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpExpirationReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbExpirationReport" runat="server">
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

                function rcbExpRepFor_OnClientItemsRequested(sender, args) {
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
                }

                function rbExpirationReport_OnClientClicking(sender, args) {
                    if (($find("<%= rcbExpRepFor.ClientID %>").get_value() == "") || ($find("<%= rdpDateFrom.ClientID %>").get_selectedDate() == null) || ($find("<%= rdpDateTo.ClientID %>").get_selectedDate() == null)) {
                        ValidatorEnable(rfvExpRepFor, true);
                        ValidatorEnable(rfvDateFrom, true);
                        ValidatorEnable(rfvDateTo, true);
                        return false;
                    }
                    if (($find("<%= rdpDateFrom.ClientID %>").get_selectedDate() != null) && ($find("<%= rdpDateTo.ClientID %>").get_selectedDate() != null)) {
                        if (($find("<%=rdpDateFrom.ClientID %>").get_selectedDate()) > ($find("<%=rdpDateTo.ClientID %>").get_selectedDate())) {
                            alert("To Date should be greater than or equal to From Date");
                            return false;
                        }                       
                    }
                    $find("<%=ralpExpirationReport.ClientID %>").show("<%=tblExpirationReport.ClientID %>");
                    var fromdate = $find("<%=rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var todate = $find("<%=rdpDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var param = "+P_REPORT_FOR=" + $find("<%= rcbExpRepFor.ClientID %>").get_value() + "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate;
                    PageMethods.RunExpirationReport(param, RunExpirationReportSuccess, RunExpirationReportFailure);
                    return false;
                }

                function RunExpirationReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find("<%=ralpExpirationReport.ClientID %>").hide("<%=tblExpirationReport.ClientID %>");
                    return false;
                }

                function RunExpirationReportFailure(retVal) {
                    $find("<%=ralpExpirationReport.ClientID %>").hide("<%=tblExpirationReport.ClientID %>");
                    alert(retVal.get_message());                    
                }
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblExpirationReport" runat="server">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblExpRptfor" runat="server" Width="130px" Text="Expiration Report For: "></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbExpRepFor" runat="server" AppendDataBoundItems="true"
                        Width="180px" DropDownWidth="200px" AutoPostBack="false" EnableLoadOnDemand="true"
                        DataValueField="" DataTextField="" EnableTextSelection="true" MarkFirstMatch="true"
                        TabIndex="1" OnClientItemsRequested="rcbExpRepFor_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                        HighlightTemplatedItems="true">
                        <Items>
                            <telerik:RadComboBoxItem Text="All" Value="ALL" />
                            <telerik:RadComboBoxItem Text="CSR Licence" Value="CSR_LIC" />
                            <telerik:RadComboBoxItem Text="DEA" Value="DEA" />
                            <telerik:RadComboBoxItem Text="Medical Licence" Value="MED_LIC" />
                            <telerik:RadComboBoxItem Text="Reattestation" Value="ATTEST_DATE" />
                            <telerik:RadComboBoxItem Text="Trainer Licence" Value="TRAINER_LIC" />
                        </Items>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblExpRep" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvExpRepFor" runat="server" Display="Dynamic" ValidationGroup="vgExpirationReport"
                        ControlToValidate="rcbExpRepFor" ErrorMessage="Please select Expiration Report for"
                        ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblDateFrom" runat="server" Text="Date From: ">
                    </asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="120px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diDateFrom" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" Display="Dynamic" ValidationGroup="vgExpirationReport"
                        ControlToValidate="rdpDateFrom" ErrorMessage="Please select Date From" ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="top" style="width: 70px;">
                    <asp:Label ID="lblDateTo" runat="server" Text="Date To: ">
                    </asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpDateTo" runat="server" Width="120px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diDateTo" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" Display="Dynamic" ValidationGroup="vgExpirationReport"
                        ControlToValidate="rdpDateTo" ErrorMessage="Please select Date To" ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td colspan="3" valign="top" align="center" style="padding-top: 15px;">
                    <telerik:RadButton ID="rbExpirationReport" runat="server" Text="Generate Report"
                        AutoPostBack="false" OnClientClicking="rbExpirationReport_OnClientClicking" TabIndex="4"
                        ToolTip="Generate Report" ValidationGroup="vgExpirationReport">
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
