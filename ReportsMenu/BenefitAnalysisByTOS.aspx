<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BenefitAnalysisByTOS.aspx.vb"
    Inherits="ReportsMenu_BenefitAnalysisByTOS" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBenefitAnalysisByTOS" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBenefitAnalysisByTOS" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBenefitAnalysisByTOS" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBenefitAnalysisByTOS" runat="server">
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

                function rcbGroupSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").clear();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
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
                            var keyCode = evt.charcode || evt.keyCode; 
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

                function rbprint_onClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpBenefitAnalysisByTOS.ClientID %>').show('<%= tblBenefitAnalysisByTOS.ClientID %>');
                        var PeriodFrom = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                        var PeriodTo = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                        var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        var rntAmountCharged = $find("<%= rntAmountCharged.ClientID %>").get_value();
                        var rntAmountPaid = $find("<%= rntAmountPaid.ClientID %>").get_value();
                        var param = "+P_GRP_ID=" + rcbGroup + "+P_FROM_DATE=" + PeriodFrom.format("MM-dd-yyyy") + "+P_TO_DATE=" + PeriodTo.format("MM-dd-yyyy") + "+P_AMOUNT_CHARGED=" + rntAmountCharged + "+P_AMOUNT_PAID=" + rntAmountPaid;                        
                        var format;
                        if (document.getElementById("<%=cbExcel.ClientID %>").checked == true) {
                            param = param + "+P_FOR_EXCEL=Y";
                            format = "xlsx";
                        }
                        else {
                            param = param + "+P_FOR_EXCEL=N";
                            format = "pdf";
                        }
                        if ((document.getElementById("<%=cbExcFlex.ClientID %>").checked == true) && (document.getElementById("<%=cbExcHRA.ClientID %>").checked == true)) {
                            param = param + "+P_FRM_TYP_CODE=FLEX,HRAPLUS";
                        }
                        else if (document.getElementById("<%=cbExcFlex.ClientID %>").checked == true) {
                            param = param + "+P_FRM_TYP_CODE=FLEX";
                        }
                        else if (document.getElementById("<%=cbExcHRA.ClientID %>").checked == true) {
                            param = param + "+P_FRM_TYP_CODE=HRAPLUS";
                        }
                        else {
                            param = param + "+P_FRM_TYP_CODE=";
                        }
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunBenAnaByBenTypeReport(param, format, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("ben_ana_by_ben_type", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("ben_ana_by_ben_type", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunBenAnaByBenTypeReport(param, format, RunReportSuccess, RunReportFailure);
                            }
                            // To call new trdx report via webservice call                            
                        }
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                        return false;
                          }
                    $find('<%= ralpBenefitAnalysisByTOS.ClientID %>').hide('<%= tblBenefitAnalysisByTOS.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpBenefitAnalysisByTOS.ClientID %>').hide('<%= tblBenefitAnalysisByTOS.ClientID %>');
                    alert(returnMsg.get_message());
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
        <table id="tblBenefitAnalysisByTOS" runat="server">
            <tr>
                <td>
                    <table id="tblBenefitAnalysis" runat="server">
                        <tr>
                            <td valign="top" width="100px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top" width="80px">
                                <asp:Label ID="lblName" runat="server" Text=" Name "></asp:Label>
                            </td>
                            <td valign="top" width="390px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblGroupName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvGroup" runat="server" ControlToValidate="rtbGroupName" ErrorMessage="Please select Group"
                                Display="Dynamic" ValidationGroup="valDate" Font-Bold="false" Font-Size="8pt" Font-Names="Verdana" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                        </tr>
                    </table>
                    <table runat="server">
                        <tr>
                            <td width="100px" valign="top">
                                <asp:Label ID="lblFromDate" runat="server" Text=" From date"></asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diFromDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter from date" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="80px">
                                <asp:Label ID="lblToDate" runat="server" Text="To date ">
                                </asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Calendar-ShowRowHeaders="false" Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter to date" ForeColor="Red" ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="<br/> Please check the date range"
                                    ForeColor="Red" ValidationGroup="valDate"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" width="100px">
                                <asp:Label ID="lblAmountCharged" runat="server" Text="Amount charged">
                                </asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadNumericTextBox ID="rntAmountCharged" runat="server" Width="75px" Wrap="false"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="4" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="top" width="80px">
                                <asp:Label ID="lblAmountPaid" runat="server" Text="Amount paid">
                                </asp:Label>
                            </td>
                            <td valign="top" width="120px">
                                <telerik:RadNumericTextBox ID="rntAmountPaid" runat="server" Width="75px" Wrap="false"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5"
                                    NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td>
                            </td>
                        </tr>
                        <tr>
                             <td valign="top">
                                <asp:CheckBox ID="cbExcel" runat="server" Text="View in Excel?" Checked="false"
                                TabIndex="6" AutoPostBack="false" />
                            </td>
                            <td valign="top" align="center">
                                <asp:CheckBox ID="cbExcFlex" runat="server" Text="Exclude Flex" Checked="false"
                                TabIndex="7" AutoPostBack="false"/>
                            </td>
                            <td valign="top" colspan="2">
                                <asp:CheckBox ID="cbExcHRA" runat="server" Text="Exclude HRA" Checked="false"
                                TabIndex="8" AutoPostBack="false"/>
                            </td>
                            <td height="30px" align="right">
                                <telerik:RadButton ID="rbprint" runat="server" TabIndex="9" ValidationGroup="valDate"
                                    Text="Print" OnClientClicking ="rbprint_onClientClicking" AutoPostBack="false" >
                                </telerik:RadButton>
                            </td>                            
                        </tr>
                    </table>
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
