<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsPayByThreshold.aspx.vb"
    Inherits="ReportsMenu_ClaimsPayByThreshold" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimsPayByThershold" runat="server">
    <telerik:RadScriptManager ID="rsmClaimsPayByThershold" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimsPayByThershold" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramClaimsPayByThershold" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbClaimsPayByThershold" runat="server">
        <script type="text/javascript" language="javascript">

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

        
            function rdpPeriodFromDate_OnValueChanged(sender, args) {
                var rdpPeriodFromDate = sender.get_value();
                rdpPeriodFromDate = new Date(rdpPeriodFromDate);
                var Lastdate = new Date(rdpPeriodFromDate.getFullYear(), rdpPeriodFromDate.getMonth() + 1, 0);
                $find(sender.get_id().replace("rdpPeriodFromDate", "rdpToDate")).set_value(Lastdate);
            }

                function rbReport_OnClientClicked(sender, args) {                    
                    if ($find("<%= rdpPeriodFromDate.ClientID %>").get_selectedDate() != null && $find("<%=rdpToDate.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpClaimsPayByThershold.ClientID %>").show("<%=tblClaimsPayByThershold.ClientID %>");
                        var p_period_from = $find("<%= rdpPeriodFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var p_period_to = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy"); 
                        var p_as_of_date = document.getElementById("<%= lblAsOfDate.ClientID%>").innerHTML;                        
                        var p_only_for_muzzy = "";
                        var p_threshold_amount = "";
                        var paramlist = "+P_RUN_THRU_ECSMENU=Y+P_FROM_DATE=" + p_period_from + "+P_TO_DATE=" + p_period_to;
                        var trdxparamlist = "+P_AS_OF_DATE=" + p_as_of_date + "+P_ONLY_FOR_MUZZY=N" + p_only_for_muzzy + "+P_THRESHOLD_AMOUNT=10000" + p_threshold_amount;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created   
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimsPayByThresholdReport(trdxparamlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("claims_pay_over_threshold", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claims_pay_over_threshold", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunClaimsPayByThresholdReport(trdxparamlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpClaimsPayByThershold.ClientID %>").hide("<%= tblClaimsPayByThershold.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpClaimsPayByThershold.ClientID %>").hide("<%= tblClaimsPayByThershold.ClientID %>");
                    alert(retval.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblClaimsPayByThershold" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" align="left" width="130px">
                                <asp:Label ID="lblPeriodFromDate" runat="server" Text="Period From Date"></asp:Label>
                            </td>
                            <td valign="top" align="left" width="140px">
                                <telerik:RadDatePicker ID="rdpPeriodFromDate" runat="server" Width="110px">
                                    <DateInput ID="diPeriodFromDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ClientEvents-OnValueChanged="rdpPeriodFromDate_OnValueChanged" TabIndex="1">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManFromdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPeriodFromDate" runat="server" ControlToValidate="rdpPeriodFromDate"
                                    ValidationGroup="valClaimsPayByThershold" Display="Dynamic" ErrorMessage="<br />Please select From Date"
                                    ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="110px">
                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ValidationGroup="valClaimsPayByThershold" Display="Dynamic" ErrorMessage="<br />Please select To Date"
                                    ForeColor="Red">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                                    ValidationGroup="valClaimsPayByThershold" ControlToCompare="rdpPeriodFromDate"
                                    Operator="GreaterThanEqual" ErrorMessage="<br/>Please check the Date Range" Display="Dynamic"
                                    Font-Bold="false" ForeColor="Red">             
                                </asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" align="left">
                                <asp:Label ID="lblThersholdAmt" runat="server" Text="Thershold Amount"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbThersholdAmt" runat="server" Width="83" TabIndex="3" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="display:none">                              
                                <asp:Label ID ="lblAsOfDate" runat="server"> </asp:Label>
                            </td>                            
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="left" valign="top">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="4"
                                    ToolTip="Enter value for Generate Report" ValidationGroup="valClaimsPayByThershold"
                                    OnClientClicked="rbReport_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfParam" runat="server"/>
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
