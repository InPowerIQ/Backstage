<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupCustormerServiceCallsSummary.aspx.vb"
    Inherits="ReportsMenu_GroupCustormerServiceCallsSummary" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmGroupCustomerServiceCallsSummary" runat="server">
    <telerik:RadScriptManager ID="rsmGroupCustomerServiceCallSummary" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCustomerServiceCallSummary" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbGroupCustomerServiceCallSummary" runat="server">
            <script type="text/jscript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                //Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];

                    }

                    window.top.location.href = urlparts[0] + "/" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function GroupCustormerServiceCallsSummary_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }

                }

                function rbReportinPdfandExcel_OnClientClicking(sender, args) {
                    var rdtpFROM = $find("<%= rdtpFROM.clientID %>").get_selectedDate();
                    var rdtpCallsDateTimeUpto = $find("<%= rdtpCallsDateTimeUpto.clientID %>").get_selectedDate();
                    if (rdtpFROM == null) {
                        alert('Please enter From Date');
                        args.set_cancel(true);
                    }
                    else if (rdtpCallsDateTimeUpto == null) {
                        alert('Please enter To Date');
                        args.set_cancel(true);
                    }
                    else if (rdtpFROM > rdtpCallsDateTimeUpto) {
                        alert('Please check the Date Range');
                        args.set_cancel(true);
                    }
                }

                function rdtpCallsDateTimeUpto_OnValueChanged(sender, args) {
                    if ($find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate() != null) {
                        var time = $find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate().format("HH:mm:ss");
                        var date = $find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate().format("MM-dd-yyyy");
                        if (time == "00:00:00") {
                            var DateAndTime = date + " 23:59:59"
                            $find("<%= rdtpCallsDateTimeUpto.clientId %>").set_selectedDate(new Date(DateAndTime));
                        }
                    }
                }

                function rbReportinPdf_OnClientClicked(sender, args) {

                    $find("<%= ralpCustomerServiceCallSummary.ClientID %>").show("<%=tblGroupCustormerServiceCallsSummary.ClientID %>");
                    var fromdate = "";

                    if ($find("<%= rdtpFROM.clientId %>").get_selectedDate() != null) {
                        fromdate = $find("<%= rdtpFROM.clientId %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
                    }

                    var todate = "";

                    if ($find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate() != null) {
                        todate = $find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
                    }

                    var GroupRow = $find("<%= rcbGroupingRowby.ClientID %>").get_value();
                    var GroupColumn = $find("<%= rcbGroupingColumn1by.ClientID%>").get_value();
                    var GroupColumns = $find("<%= rcbGroupingColumn2by.ClientID%>").get_value();
                    var paramlist = "+P_FROM_DATETIME=" + fromdate + "+P_UPTO_DATETIME=" + todate + "+P_ROW_NAME=" + GroupRow + "+P_COL1_NAME=" + GroupColumn + "+P_COL2_NAME=" + GroupColumns + "+P_FOR_EXCEL=N"
                    wsBackStage.GetReportFileName("cust_serv_summary", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                }


                function rbReportinExcel_OnClientClicked(sender, args) {

                    $find("<%= ralpCustomerServiceCallSummary.ClientID %>").show("<%=tblGroupCustormerServiceCallsSummary.ClientID %>");
                    var fromdate = "";

                    if ($find("<%= rdtpFROM.clientId %>").get_selectedDate() != null) {
                        fromdate = $find("<%= rdtpFROM.clientId %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
                    }

                    var todate = "";

                    if ($find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate() != null) {
                        todate = $find("<%= rdtpCallsDateTimeUpto.clientId %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
                    }

                    var GroupRow = $find("<%= rcbGroupingRowby.ClientID %>").get_value();
                    var GroupColumn = $find("<%= rcbGroupingColumn1by.ClientID%>").get_value();
                    var GroupColumns = $find("<%= rcbGroupingColumn2by.ClientID%>").get_value();
                    var paramlist = "+P_FROM_DATETIME=" + fromdate + "+P_UPTO_DATETIME=" + todate + "+P_ROW_NAME=" + GroupRow + "+P_COL1_NAME=" + GroupColumn + "+P_COL2_NAME=" + GroupColumns + "+P_FOR_EXCEL=Y"
                    wsBackStage.GetReportFileName("cust_serv_summary", "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                }


                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();

                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }

                    $find('<%= ralpCustomerServiceCallSummary.ClientID %>').hide('<%= tblGroupCustormerServiceCallsSummary.ClientID %>');
                }


                function GetReportFileNameFailure(retVal) {
                    $find('<%= ralpCustomerServiceCallSummary.ClientID %>').hide('<%= tblGroupCustormerServiceCallsSummary.ClientID %>');
                    alert(retVal.get_message());
                }                      

            </script>
        </telerik:RadScriptBlock>
        <table id="tblGroupCustormerServiceCallsSummary" runat="server">
            <tr>
                <td valign="top" align="right">
                    <asp:Label ID="lblCallDateTimeFrom" runat="server" Text="Calls DateTime FROM:" Width="130px"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDateTimePicker ID="rdtpFROM" runat="server" DateInput-DateFormat="MM-dd-yyyy HH:mm:ss"
                        DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" Width="170px" MaxDate="01-01-3000" MinDate="01-01-1800"
                        DateInput-TabIndex="1">
                        <TimePopupButton Visible="false" />
                    </telerik:RadDateTimePicker>
                </td>
                <td valign="top">
                    <asp:Label ID="lblCallsDateTimeUpto" runat="server" Text="Calls DateTime UPTO:"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDateTimePicker ID="rdtpCallsDateTimeUpto" runat="server" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey"
                        DateInput-TabIndex="2" MinDate="01-01-1800" MaxDate="01-01-3000" DateInput-ClientEvents-OnValueChanged="rdtpCallsDateTimeUpto_OnValueChanged"
                        DateInput-DateFormat="MM-dd-yyyy HH:mm:ss" Width="170px">
                        <TimePopupButton Visible="false" />
                    </telerik:RadDateTimePicker>
                </td>
            </tr>
            <tr>
                <td valign="top" align="right">
                    <asp:Label ID="lblGroupingRowby" runat="server" Text="Grouping Row by:" Width="130px"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbGroupingRowby" runat="server" Width="155px" Filter="StartsWith"
                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="GroupCustormerServiceCallsSummary_OnClientKeyPressing"
                        TabIndex="3">
                        <Items>
                            <telerik:RadComboBoxItem Text="Call Rep Name" Value="C" Selected="true" />
                            <telerik:RadComboBoxItem Text="Call Date" Value="D" />
                            <telerik:RadComboBoxItem Text="Call Type" Value="T" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td valign="top" align="right">
                    <asp:Label ID="lblGroupingColumn1by" runat="server" Text="Grouping Column1 by:"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbGroupingColumn1by" runat="server" OnClientKeyPressing="GroupCustormerServiceCallsSummary_OnClientKeyPressing"
                        Width="155px" Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true"
                        TabIndex="4">
                        <Items>
                            <telerik:RadComboBoxItem Text="Call Rep Name" Value="C" />
                            <telerik:RadComboBoxItem Text="Call Date" Value="D" Selected="true" />
                            <telerik:RadComboBoxItem Text="Call Type" Value="T" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <asp:Label ID="lblGroupingColumn2by" runat="server" Text="Grouping Column2 by:"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbGroupingColumn2by" runat="server" HighlightTemplatedItems="true"
                        OnClientKeyPressing="GroupCustormerServiceCallsSummary_OnClientKeyPressing" MarkFirstMatch="true"
                        Filter="StartsWith" TabIndex="5">
                        <Items>
                            <telerik:RadComboBoxItem Text="Call Rep Name" Value="C" />
                            <telerik:RadComboBoxItem Text="Call Date" Value="D" />
                            <telerik:RadComboBoxItem Text="Call Type" Value="T" Selected="true" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr align="center">
                <td valign="top" align="right" colspan="2">
                    <telerik:RadButton ID="rbReportinPdf" runat="server" Text="Report in PDF" OnClientClicking="rbReportinPdfandExcel_OnClientClicking"
                        ToolTip="Report in PDF" TabIndex="6" OnClientClicked="rbReportinPdf_OnClientClicked">
                    </telerik:RadButton>
                </td>
                <td valign="top" align="left" colspan="2">
                    <telerik:RadButton ID="rbReportinExcel" runat="server" Text="Report in Excel" ToolTip="Report in Excel"
                        OnClientClicked="rbReportinExcel_OnClientClicked" TabIndex="7" OnClientClicking="rbReportinPdfandExcel_OnClientClicking">
                    </telerik:RadButton>
                </td>
                <td>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
