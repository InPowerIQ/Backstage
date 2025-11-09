<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Top30Diagnosis.aspx.vb"
    Inherits="ReportsMenu_Top30Diagnosis" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="Top30DiagnosisReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmTop30DiagnosisReport" runat="server" EnablePageMethods="true"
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
        <telerik:RadAjaxLoadingPanel ID="ralTop30DiagnosisReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbTop30DiagnosisReport" runat="server">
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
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

                function cvGroup_ClientValidationFunction(sender, args) {
                    var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));

                    if (rcbGroup.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rbGenerateReport_OnClientClicking(sender, args) {
                    var FromDate = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate();
                    var ToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                    if (!Page_ClientValidate("vgTopProvider")) {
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
                        else {
                            $find("<%= ralTop30DiagnosisReport.ClientID %>").show("<%= tblTop30DiagnosisReport.ClientID %>");
                            var groupID = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                            var GrpNum = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_text();
                            var RepFromDate = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var RepToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var UB92Flag = (document.getElementById("<%= cbUB92.ClientID %>").checked == true) ? "Y" : "N";
                            var HCFAFlag = (document.getElementById("<%= cbHCFA.ClientID %>").checked == true) ? "Y" : "N";
                            var SUPERFlag = (document.getElementById("<%= cbSuper.ClientID %>").checked == true) ? "Y" : "N";
                            var paramlist = "+P_GRP_ID=" + groupID + "+P_DOS_FROM=" + RepFromDate + "+P_DOS_TO=" + RepToDate + "+P_HCFA_FLAG=" + HCFAFlag + "+P_UB92_FLAG=" + UB92Flag + "+P_SUPER_FLAG=" + SUPERFlag;
                            PageMethods.RunTop30DiagnosisReport(paramlist, RunReportSuccess, RunReportFailure)
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                        return (false);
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
                    $find('<%= ralTop30DiagnosisReport.ClientID %>').hide('<%= tblTop30DiagnosisReport.ClientID %>');
                }

                function RunReportFailure(retVal) {
                    $find('<%= ralTop30DiagnosisReport.ClientID %>').hide('<%= tblTop30DiagnosisReport.ClientID %>');
                    alert(retVal.get_message());
                }

                function CalulateMonthPeriod_Failure(result) {
                    alert(result.get_message());
                }
                             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblTop30DiagnosisReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" width="70px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbGroupName"
                                    ValidationGroup="vgTopProvider" Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Group"
                                    Font-Size="8pt" Font-Bold="false" Font-Names="verdana" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td valign="top" width="280px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="70px" valign="top">
                                <asp:Label ID="lblDateFrom" runat="server" Text=" DOS From"></asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    MinDate="01-01-1800" MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diDateFrom" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                                    Display="Dynamic" ErrorMessage="<br/> Please select DOS From" ForeColor="Red"
                                    ValidationGroup="vgTopProvider">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="46px">
                                <asp:Label ID="lblToDate" runat="server" Text="DOS To">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    MinDate="01-01-1800" MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please select DOS To" ForeColor="Red" ValidationGroup="vgTopProvider">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpDateFrom" Operator="GreaterThanEqual" ErrorMessage=" <br/> DOS To should be greater than DOS From"
                                    ForeColor="Red" ValidationGroup="vgTopProvider"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" width="67px">
                                <asp:Label ID="lblForms" runat="server" Text="Forms">
                                </asp:Label>
                            </td>
                            <td valign="top" width="100px">
                                <asp:CheckBox ID="cbUB92" runat="server" Checked="true" TabIndex="4" Text="UB92">
                                </asp:CheckBox>
                            </td>
                            <td valign="top" width="100px">
                                <asp:CheckBox ID="cbHCFA" runat="server" Checked="true" TabIndex="5" Text="HCFA">
                                </asp:CheckBox>
                            </td>
                            <td valign="top" width="100px">
                                <asp:CheckBox ID="cbSuper" runat="server" Checked="true" TabIndex="6" Text="SUPER">
                                </asp:CheckBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="510px">
                                <table align="center">
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="vgTopProvider"
                                                ToolTip="Generate Report" TabIndex="6" AutoPostBack="false" Font-Bold="true"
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
    </div>
    </form>
</body>
</html>
