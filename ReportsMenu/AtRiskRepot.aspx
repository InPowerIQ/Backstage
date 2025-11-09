<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AtRiskRepot.aspx.vb" Inherits="ReportsMenu_AtRiskRepot" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRiskReport" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpAtRiskReport" runat="server" />
    <telerik:RadScriptManager ID="rsmAtRiskReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbAtRiskReport" runat="server">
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function AtRiskReport_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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
                            sender.get_items().clear();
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

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rbPrint_OnClientClicked(sender, args) {
                $find("<%= ralpAtRiskReport.ClientID %>").show("<%=tblAtRiskReport.ClientID %>");
                var DOSFrom = "";
                var grpID = "";
                var DOSTo = "";
                var DatePaidFrom = "";
                var DatePaidTo = "";
                var amountCharged = $find("<%=rntbAmtCharged.ClientID %>").get_value();
                var planTypeCode = $find("<%=rcbPlanFundTypeCode.ClientID %>").get_value();
                var rcbPaid = $find("<%=rcbPaid.ClientID %>").get_value();
                var printOrder = $find("<%=rcbPrintingOrder.ClientID %>").get_value();
                
                if ($find("<%=rdpDOSFrom.ClientID %>").get_selectedDate() != null) {
                     DOSFrom = $find("<%=rdpDOSFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("<%=rdpDOSTo.ClientID %>").get_selectedDate() != null) {
                    DOSTo = $find("<%=rdpDOSTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("<%=rdpDatePaidFrom.ClientID %>").get_selectedDate() != null) {
                    DatePaidFrom = $find("<%=rdpDatePaidFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("<%=rdpTo.ClientID %>").get_selectedDate() != null) {
                    DatePaidTo = $find("<%=rdpTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("<%=rcbGroup.ClientID %>").get_value() != "") {
                    grpID = $find("<%=rcbGroup.ClientID %>").get_value();
                }                
                var paramList = "+P_DOS_FROM=" + DOSFrom + "+P_DOS_TO=" + DOSTo + "+P_PAID_FROM=" + DatePaidFrom + "+P_PAID_TO=" + DatePaidTo + "+P_THRESHOLD_AMOUNT=" + amountCharged
                + "+P_PLN_FND_ID=" + planTypeCode + "+P_CLM_STA_ID=+P_PAID_STATUS=" + rcbPaid + "+P_GRP_ID=" + grpID + "+P_ORDERBY=" + printOrder;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {                               
                                PageMethods.RunATRiskReport(paramList, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call                                
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("at_risk", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call  rdf report
                        wsBackStage.GetReportFileName("at_risk", "PDF", paramList, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunATRiskReport(paramList, RunReportSuccess, RunReportFailure);
                        // To call new trdx report via webservice call
                    }
                }

            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                    return false;
                }                
                $find('<%= ralpAtRiskReport.ClientID %>').hide('<%= tblAtRiskReport.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpAtRiskReport.ClientID %>').hide('<%= tblAtRiskReport.ClientID %>');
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
        <table id="tblAtRiskReport" runat="server" width="490px">
            <tr>
                <td colspan="2">
                    <asp:Label ID="lblServiceText" runat="server" Text="Service"></asp:Label>
                </td>
                <td colspan="2">
                    <asp:Label ID="lblPaidText" runat="server" Text="Paid"></asp:Label>
                </td>
            </tr>
            <tr>
                <td width="120px" valign="top">
                    <asp:Label ID="lblDOSFrom" runat="server" Text="DOS From">
                    </asp:Label>
                </td>
                <td width="120px" valign="top">
                    <telerik:RadDatePicker ID="rdpDOSFrom" runat="server" Width="110px">
                        <DateInput ID="diDOSFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td width="125px" valign="top" >
                    <asp:Label ID="lblDatePaidFrom" runat="server" Text="Date Paid From">
                    </asp:Label>
                </td>
                <td width="120px">
                    <telerik:RadDatePicker ID="rdpDatePaidFrom" runat="server" Width="110px">
                        <DateInput ID="diDatePaidFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td width="120px" valign="top">
                    <asp:Label ID="lblDOSTo" runat="server" Text="DOS To">
                    </asp:Label>
                </td>
                <td width="120px" valign="top">
                    <telerik:RadDatePicker ID="rdpDOSTo" runat="server" Width="110px">
                        <DateInput ID="diDOSTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:CompareValidator runat ="server" ID="cvPOSTo" ControlToValidate="rdpDOSTo" ControlToCompare="rdpDOSFrom" Display="Dynamic" Operator="GreaterThanEqual" ErrorMessage="<br/> Please Check the date range" ForeColor="Red" ValidationGroup="valDate">
                    </asp:CompareValidator>
                </td>
                <td width="125px" valign="top">
                    <asp:Label ID="lblTO" runat="server" Text="To">
                    </asp:Label>
                </td>
                <td width="120px" valign="top">
                    <telerik:RadDatePicker ID="rdpTo" runat="server" Width="110px">
                        <DateInput ID="diTO" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:CompareValidator runat="server" ID="cvTo" ControlToValidate="rdpTo" ControlToCompare="rdpDatePaidFrom" Display="Dynamic" Operator="GreaterThanEqual" ErrorMessage="<br/> Please Check the date range" ForeColor="Red" ValidationGroup="valDate"/>
                </td>
            </tr>
            <tr height="20px">
            </tr>
            <tr>
                <td colspan="2" valign="top">
                    <asp:Label ID="lblThreshold" runat="server" Text="Threshold"></asp:Label>
                </td>
                <td>
                    <asp:Label ID="lblFundingTypeText" runat="server" Text="Funding Type"></asp:Label>
                </td>
                <td>
                    <asp:Label ID="lblPaid" runat="server" Text="Paid ?"></asp:Label>
                </td>
            </tr>
            <tr>
                <td width="120px" valign="top">
                    <asp:Label ID="lblAmtCharged" runat="server" Text="Amount Charged"></asp:Label>
                </td>
                <td width="120px">
                    <telerik:RadNumericTextBox ID="rntbAmtCharged" NumberFormat-DecimalDigits="0" runat="server"
                        Value="0" TabIndex="5" EnabledStyle-HorizontalAlign="Right" Width="110px" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadNumericTextBox>
                </td>
                <td width="125px">
                    <telerik:RadComboBox ID="rcbPlanFundTypeCode" runat="server" DataSourceID="sdsPlnFndTyp"
                        AppendDataBoundItems="true" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" TabIndex="6" DataTextField="pln_fnd_typ_code"
                        DataValueField="pln_fnd_id" MarkFirstMatch="True" Width="100px" EmptyMessage="Select"
                        Filter="StartsWith" OnClientKeyPressing="AtRiskReport_OnClientKeyPressing">
                    </telerik:RadComboBox>
                </td>
                <td width="120px">
                    <telerik:RadComboBox ID="rcbPaid" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                        Width="110px" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                        TabIndex="7" OnClientKeyPressing="AtRiskReport_OnClientKeyPressing">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Value="PAID" Text="PAID" Selected="true" />
                            <telerik:RadComboBoxItem runat="server" Value="UNPAID" Text="UNPAID" />
                            <telerik:RadComboBoxItem runat="server" Value="" Text="" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr height="20px">
            </tr>
            <tr>
                <td colspan="4">
                    <asp:Label ID="lblOptioanl" runat="server" Text="Optional"></asp:Label>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadComboBox ID="rcbGroup" runat="server" EmptyMessage="Select" EnableLoadOnDemand="true"
                        DropDownWidth="520" TabIndex="8" AppendDataBoundItems="true" MarkFirstMatch="true"
                        Filter="StartsWith" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                        OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                        Width="120px" OnClientKeyPressing="AtRiskReport_OnClientKeyPressing">
                        <HeaderTemplate>
                            <table style="width: 505px">
                                <tr>
                                    <td style="width: 150px;" align="left">
                                        <asp:Label ID="lblHeaderGroupNum" runat="server" Width="100px" Text="Group Num"></asp:Label>
                                    </td>
                                    <td style="width: 350px;" align="left">
                                        <asp:Label ID="lblHeaderName" runat="server" Width="100px" Text="Name"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                                                <table style="width: 505px">
                                                    <tr>
                                                        <td style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td style="width: 350px;">
                                                             #= Attributes.name # 
                                                        </td>
                                                    </tr>
                                                </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbGetGrp">
                        </WebServiceSettings>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblPrintingOrder" runat="server" Text="Printing Order"></asp:Label>
                </td>
                <td colspan="3">
                    <telerik:RadComboBox ID="rcbPrintingOrder" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                        Width="120px" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                        TabIndex="9" OnClientKeyPressing="AtRiskReport_OnClientKeyPressing">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Value="Patient SSN" Text="Patient SSN" />
                            <telerik:RadComboBoxItem runat="server" Value="Patient Name" Text="Patient Name" />
                            <telerik:RadComboBoxItem runat="server" Value="Insured Name" Text="Insured Name" />
                            <telerik:RadComboBoxItem runat="server" Value="Provider Name" Text="Provider Name" />
                            <telerik:RadComboBoxItem runat="server" Value="Claim Number" Text="Claim Number" />
                            <telerik:RadComboBoxItem runat="server" Value="Claim Date" Text="Claim Date" />
                            <telerik:RadComboBoxItem runat="server" Value="Group Number" Text="Group Number"
                                Selected="true" />
                            <telerik:RadComboBoxItem runat="server" Value="Group Name" Text="Group Name" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr height="10px">
            </tr>
            <tr>
                <td colspan="4">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="10" ToolTip="Enter value for Print " AutoPostBack="false" OnClientClicked="rbPrint_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:SqlDataSource ID="sdsPlnFndTyp" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
	                                            pln_fnd_id
                                                , pln_fnd_typ_code
                                            FROM
	                                            Plan_funding_types
	                                        ORDER BY
                                                pln_fnd_typ_code "></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
