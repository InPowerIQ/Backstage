<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PredecessorWagesReport.aspx.vb"
    Inherits="Payroll_PredecessorWagesReport" %>

<%@ Register Src="~/Tools/Payroll/ucCbPayrollLegalGroups.ascx" TagName="ucCbPayrollLegalGroups"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmWagesReports" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpPreWagesReport" runat="server" />
    <telerik:RadScriptManager ID="rsmPreWagesReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbPreWagesReport" runat="server">
        <script language="javascript" type="text/javascript">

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

            function rbGetReports_OnClientClicked(sender, args) {
                var taxYear = $find("<%=rtbYear.ClientID %>").get_value();
                var buttonID = sender._uniqueID;
                var paramList = "+P_TAX_YEAR=" + taxYear + "+P_CLIENT_PAY_INFO_ID=" + document.getElementById("<%= hfClientPayInfoID.ClientID %>").value;

                if (taxYear != "") {
                    $find("<%= ralpPreWagesReport.ClientID%>").show("<%= tblWagesReport.ClientId %>");
                    PageMethods.GetReportFileName(taxYear, document.getElementById("<%=hfGrpId.ClientID %>").value, RunReportSuccess, RunReportFailure)
                }
            }
            function RunReportSuccess(retval) {

                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find('<%= ralpPreWagesReport.ClientID %>').hide('<%= tblWagesReport.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpPreWagesReport.ClientID %>').hide('<%= tblWagesReport.ClientID %>');
                alert(retval.get_message());
            }

            function rcbPayrollGroups_OnSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("legalName"));
                    document.getElementById("<%=hfGrpId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("grp_id");
                    var Client_info_id = sender.get_value();
                    document.getElementById("<%= hfClientPayInfoID.ClientID %>").value = Client_info_id;
                }
            }

            function rcbPayrollGroups_OnDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%=hfGrpId.ClientID %>").value = "";
                    document.getElementById("<%= hfClientPayInfoID.ClientID %>").value = "";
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function rtbYear_OnValueChanged(sender, args) {
                var rtbName = $find("<%= rtbName.ClientID %>");
                var rcbGroup = $find("<%= ucCbPayrollLegalGroups.ClientID %>" + "_rcbPayrollGroups");
                if (args.get_oldValue() != args.get_newValue()) {
                    rcbGroup.clearSelection();
                    rtbName.set_value("");
                    rcbGroup.get_items().clear();

                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblWagesReport" runat="server">
            <tr>
                <td>
                    <table runat="server" id="tblReportsYear">
                        <tr>
                            <td valign="top" height="20px">
                                <asp:Label ID="lblTax" runat="server" Text="Tax Year:"></asp:Label>
                            </td>
                            <td valign="top" align="left" width="95px">
                                <telerik:RadNumericTextBox ID="rtbYear" runat="server" Width="80px" MaxLength="4"
                                    TabIndex="1" ClientEvents-OnValueChanged="rtbYear_OnValueChanged" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                    <NegativeStyle Resize="None" />
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblErrYear" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rtbYear"
                                    ForeColor="Red" ValidationGroup="valYear" ErrorMessage="Please enter Tax Year"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                <asp:RegularExpressionValidator ID="rfvYears" runat="server" ControlToValidate="rtbYear"
                                    ForeColor="Red" ValidationExpression="^[0-9]{4}$" Style="text-align: left;" Display="Dynamic"
                                    ValidationGroup="valYear" Font-Size="13px" ErrorMessage="Field must be of form 'yyyy'">
                                </asp:RegularExpressionValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblGrp" runat="server" Text="Group:"></asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucCbPayrollLegalGroups ID="ucCbPayrollLegalGroups" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" align="left" width="255px">
                                <telerik:RadButton ID="rbGetReports" runat="server" Text="Generate Report" Width="110px"
                                    CausesValidation="true" ValidationGroup="valYear" TabIndex="3" AutoPostBack="false"
                                    Style="text-align: center" OnClientClicked="rbGetReports_OnClientClicked" ToolTip="Enter TaxYear to Get Reports">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
                <td>
                    <asp:HiddenField ID="hfClientPayInfoID" runat="server" />
                    <asp:HiddenField ID="hfGrpId" runat="server" />
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
