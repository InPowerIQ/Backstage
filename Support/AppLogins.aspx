<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AppLogins.aspx.vb" Inherits="Support_AppLogins" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAppLoginReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAppLoginReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAppLoginReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbAppLoginReport" runat="server">
            <script type="text/javascript">


                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                   
                }                
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                function rbGenReport_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgAppLogin")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        $find("<%=ralpAppLoginReport.ClientID %>").show("<%=tblAppLogin.ClientID %>");
                        var FromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var paramlist = "+P_APP_NAME=" + $find("<%= rcbAppName.ClientID %>").get_value() + "+P_FROM_DATE=" + FromDate + "+P_TO_DATE=" + ToDate + "+P_OPTION=" + $find("<%= rcbOption.ClientID %>").get_value();
                        PageMethods.RunAppLoginReport(paramlist, RunReportSuccess, RunReportFailure);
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
                    $find("<%=ralpAppLoginReport.ClientID %>").hide("<%=tblAppLogin.ClientID %>");
                    return false;
                }

                function RunReportFailure(retVal) {
                    $find("<%=ralpAppLoginReport.ClientID %>").hide("<%=tblAppLogin.ClientID %>");
                    alert(retVal.get_message());
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAppLogin" style="white-space: nowrap" runat="server">
            <tr style="height: 30px">
                <td valign="top">
                    <asp:Label ID="lblAppName" runat="server" Text="App Name :" Width="50px"></asp:Label>
                </td>
                <td valign="top" colspan="3" style="width: 200px">
                    <telerik:RadComboBox ID="rcbAppName" runat="server" AppendDataBoundItems="true" Width="160px"
                        DropDownWidth="200px" AutoPostBack="false" EnableLoadOnDemand="true" EnableTextSelection="true"
                        MarkFirstMatch="true" EmptyMessage="Select App Name" TabIndex="1" ChangeTextOnKeyBoardNavigation="true"
                        HighlightTemplatedItems="true">
                        <Items>
                            <telerik:RadComboBoxItem Text="All" Value="ALL" />
                            <telerik:RadComboBoxItem Text="KONGiQ" Value="KONGIQ_APP" />
                            <telerik:RadComboBoxItem Text="MyOrchr" Value="MYORCHR_APP" />
                            <telerik:RadComboBoxItem Text="KONGiQ Admin" Value="KONGIQ_ADMIN_APP" />
                            <telerik:RadComboBoxItem Text="MyOrchr Admin" Value="ORCHR_ADMIN_APP" />
                        </Items>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblAppNameReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvAppName" runat="server" Display="Dynamic" ValidationGroup="vgAppLogin"
                        ControlToValidate="rcbAppName" ErrorMessage="Please select App Name " ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblFrom" runat="server" Text="From Date :"></asp:Label>
                </td>
                <td valign="top" style="width:170px">
                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="120px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                            DisplayDateFormat="MM-dd-yyyy" TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblReqFrmDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td valign="top" style="width:50px">
                    <asp:Label ID="lblToDate" runat="server" Text="To Date :"></asp:Label>
                </td>
                <td valign="top" style="width: 70px;">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="120px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            onkeydown="PreventBackSpaceTemp(this, event)" DateInput-DateFormat="MM-dd-yyyy"
                            DisplayDateFormat="MM-dd-yyyy" TabIndex="3">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblReqToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
            </tr>
            <tr>
                <td colspan="2" style="white-space: nowrap; vertical-align: top; padding-left: 70px">
                    <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ControlToValidate="rdpFromDate"
                        ErrorMessage="Please enter from date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgAppLogin">
                    </asp:RequiredFieldValidator>
                </td>
                <td colspan="2" style="white-space: nowrap; vertical-align: top; padding-left: 55px">
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                        ErrorMessage="Please enter to date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgAppLogin">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                        ControlToCompare="rdpFromDate" ValidationGroup="vgAppLogin" Operator="GreaterThanEqual"
                        ErrorMessage="To Date should be</br> greater than from Date" Display="Dynamic" Font-Bold="false"
                        Font-Size="10pt" ForeColor="Red">
                    </asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblOption" runat="server" Text="Option :"></asp:Label>
                </td>
                <td valign="top" colspan="3">
                    <telerik:RadComboBox ID="rcbOption" runat="server" AppendDataBoundItems="true" EmptyMessage="Select Option"
                        Width="160px" DropDownWidth="200px" AutoPostBack="false" EnableLoadOnDemand="true"
                        EnableTextSelection="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                        HighlightTemplatedItems="true" TabIndex="4">
                        <Items>
                            <telerik:RadComboBoxItem Text="By Month" Value="MONTH" />
                            <telerik:RadComboBoxItem Text="By Total" Value="TOTAL" />
                        </Items>
                    </telerik:RadComboBox>
                    <asp:Label ID="lblOptionReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </br>
                    <asp:RequiredFieldValidator ID="rfvOption" runat="server" Display="Dynamic" ValidationGroup="vgAppLogin"
                        ControlToValidate="rcbOption" ErrorMessage="Please select Option " ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td valign="top" colspan="5" align="center" style="padding-top: 15px;">
                    <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" AutoPostBack="false"
                        OnClientClicking="rbGenReport_OnClientClicking" TabIndex="5">
                    </telerik:RadButton>
                </td>
                <td>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
