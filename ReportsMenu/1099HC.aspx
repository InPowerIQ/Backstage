<%@ Page Language="VB" AutoEventWireup="false" CodeFile="1099HC.aspx.vb" Inherits="ReportsMenu_1099HC" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frm1099HC" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsm1099HC" runat="server" AsyncPostBackTimeout="9000" 
        EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralp1099HC" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsb1099HC" runat="server">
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

                function HCRpt_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbPayrollStates_OnClientDropDownClosing(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbPayrollStates.ClientID %>").set_value("");
                    }
                }

                function rcbPayrollStates_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rcbPayrollStates.ClientID %>").set_value(sender.get_value());
                    }
                }

                function rbGenerateReport_OnClientClicking(sender, args) {
                    var FromDate = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate();
                    var ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                    if (!Page_ClientValidate("vg1099HCReport")) {
                        args.set_cancel(true);
                    }
                    else if (ToDate != null && FromDate != null) {
                        PageMethods.CalculatePeriod(ToDate.format("dd-MMM-yyyy"), FromDate.format("dd-MMM-yyyy"), CalculateMonthPeriod_Success, CalulateMonthPeriod_Failure);
                    }

                }

                function CalculateMonthPeriod_Success(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] > 12) {
                            alert("DOS From and DOS To Date should not exceed one year");
                            return false;
                        }
                        else{
                            $find("<%= ralp1099HC.ClientID %>").show("<%= tbl1099HC.ClientID %>");
                            var RepFromDate = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var RepToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var StateCode = $find("<%= rcbPayrollStates.ClientID %>").get_text();
                            var CLIFlag = (document.getElementById("<%= cbCLI.ClientID %>").checked == true) ? "Y" : "N";
                            var FSLFlag = (document.getElementById("<%= cbFSL.ClientID %>").checked == true) ? "Y" : "N";
                            var DEP_Flag = (document.getElementById("<%= rbDep.ClientID %>").checked == true) ? "Y" : "N";
                            var paramlist = "+P_STATE_CODE=" + StateCode + "+P_FROM_DATE=" + RepFromDate + "+P_TO_DATE=" + RepToDate + "+P_CLI_TRY_FLAG=" + CLIFlag + "+P_FSL_TRY_FLAG=" + FSLFlag + "+P_DEP_FLAG=" + DEP_Flag;
                            PageMethods.RunForm1099HCReport(paramlist, RunReportSuccess, RunReportFailure);
                        }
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
                    $find('<%= ralp1099HC.ClientID %>').hide('<%= tbl1099HC.ClientID %>');
                }

                function RunReportFailure(retVal) {
                    $find('<%= ralp1099HC.ClientID %>').hide('<%= tbl1099HC.ClientID %>');
                    alert(retVal.get_message());
                }

                function CalulateMonthPeriod_Failure(result) {
                    $find('<%= ralp1099HC.ClientID %>').hide('<%= tbl1099HC.ClientID %>');
                    alert(result.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tbl1099HC" runat="server">
            <tr>
                <td>
                    <table>
                        <tr style="height:10px" />
                        <tr>
                            <td>
                                <asp:Label ID="lblRptType" runat="server" Text="Report Type"></asp:Label>
                            </td>
                        </tr>
                        <tr style="height:10px" />
                        <tr>
                            <td valign="top" style="white-space: nowrap; width: auto">
                                <asp:RadioButton ID="rbDep" runat="server" Checked="true" GroupName="Rpt" Text="Employee With Dependents"
                                    Font-Size="12px" Font-Names="Segoe UI" TabIndex="1" />
                            </td>
                            <td valign="top" style="white-space: nowrap; width: auto">
                                <asp:RadioButton ID="rbEmp" runat="server" GroupName="Rpt" Text="Employee Only" Font-Size="12px"
                                    Font-Names="Segoe UI" TabIndex="2" />
                            </td>
                        </tr>
                        <tr style="height:10px"/>
                    </table>
                    <table>
                        <tr>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lbl1099HC" runat="server" Text="1099 - HC"></asp:Label>
                            </td>
                        </tr>
                        <tr style="height:10px">
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" width="90px">
                                <asp:Label ID="lblPayrollStates" runat="server" Text="By State:"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbPayrollStates" runat="server" DataSourceID="sdsPayrollStates"
                                    EmptyMessage="Select" Height="350px" Filter="StartsWith" AppendDataBoundItems="true"
                                    DataTextField="STATE_CODE" OnClientKeyPressing="HCRpt_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbPayrollStates_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosing="rcbPayrollStates_OnClientDropDownClosing" TabIndex="3"
                                    Width="210px" DataValueField="PAYROLL_STATE_ID" DropDownWidth="250px" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                    </Items>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px; white-space: nowrap">
                                                    <asp:Label ID="lblHdrStateCode" runat="server" Text="State Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblHdrStateName" runat="server" Text="State Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblGrpStateCode" runat="server" SkinID="NoBold" Text='<%# Eval("state_code") %>'></asp:Label>
                                                </td>
                                                <td style="width: 200px;">
                                                    <asp:Label ID="lblStateName" runat="server" SkinID="NoBold" Text='<%# Eval("state_name") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox> 
                                 <asp:Label ID="lblrfvState" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rcbPayrollStates"
                                        Display="Dynamic" ErrorMessage="Please select State" ForeColor="Red" ValidationGroup="vg1099HCReport"></asp:RequiredFieldValidator>                               
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="90px" valign="top">
                                <asp:Label ID="lblDateFrom" runat="server" Text=" From Date"></asp:Label>
                            </td>
                            <td valign="top" width="130px">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    MinDate="01-01-1800" MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diDateFrom" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                                    Display="Dynamic" ErrorMessage="<br/> Please select From Date" ForeColor="Red"
                                    ValidationGroup="vg1099HCReport">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="46px">
                                <asp:Label ID="lblToDate" runat="server" Text="To Date">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    MinDate="01-01-1800" MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="5">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please select To Date" ForeColor="Red"
                                    ValidationGroup="vg1099HCReport">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpDateFrom" Operator="GreaterThanEqual" ErrorMessage=" <br/> To Date should be greater than From Date"
                                    ForeColor="Red" ValidationGroup="vg1099HCReport"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" width="87px">
                                <asp:Label ID="lblTreaty" runat="server" Text="Treaty:"></asp:Label>
                            </td>
                            <td valign="top" width="98px">
                                <asp:CheckBox ID="cbCLI" runat="server" TabIndex= "6" Text="CLI"></asp:CheckBox>
                            </td>
                            <td valign="top" width="98px">
                                <asp:CheckBox ID="cbFSL" runat="server" Checked="true" TabIndex= "7" Text="FSL"></asp:CheckBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="380px">
                                <table align="center">
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="vg1099HCReport"
                                                ToolTip="Generate Report" TabIndex="8" AutoPostBack="false" Font-Bold="true"
                                                Width="110px" OnClientClicking="rbGenerateReport_OnClientClicking">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfParam" runat="server" />
                                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
         <asp:SqlDataSource ID="sdsPayrollStates" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                     payroll_state_id
                                     , state_code
                                     , state_name
                                    FROM
                                     payroll_states
                                    ORDER BY
                                        state_code"></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
