<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CignaC4DED600List.aspx.vb" Inherits="Claims_CignaC4DED600List" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register TagPrefix="telerik" Namespace="Telerik.Web.UI" Assembly="Telerik.Web.UI" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCignaC4DED600List" runat="server">
        <telerik:RadScriptManager ID="rsmCignaC4DED600List" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCignaC4DED600List" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCignaC4DED600List" runat="server">
            <script type="text/javascript" language="javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroupDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                    }
                }

                function rbGenerate_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgDate")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpCignaC4DED600List.ClientID %>").show('<%= tblCignaC4DED600List.ClientID %>');
                        var param = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_FROM_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_UPTO_DATE=" + $find("<%= rdpUptoDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        PageMethods.RunCignaC4DED600ListReport(param, RunReportSuccess, RunReportFailure);
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                    }
                    $find('<%= ralpCignaC4DED600List.ClientID %>').hide('<%= tblCignaC4DED600List.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpCignaC4DED600List.ClientID %>').hide('<%= tblCignaC4DED600List.ClientID %>');
                    alert(returnMsg.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblCignaC4DED600List" runat="server" style="table-layout: fixed; height: 50px">
                <tr>
                    <td style="width: 80px; white-space: nowrap" valign="top">
                        <asp:Label ID="lblGrp" runat="server" Text="Group Num :"></asp:Label>
                    </td>
                    <td style="width: 160px; white-space: nowrap" valign="top">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" TabIndex="1" />
                    </td>
                    <td style="width: 80px; white-space: nowrap" valign="top">
                        <asp:Label ID="lblName" runat="server" Text="Group Name :"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px" TabIndex="2"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblFromDate" runat="server" Text="From Date :" Width="100px"></asp:Label>
                    </td>
                    <td align="left" width="160px" valign="top">
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                            <DateInput ID="diFromdate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                ClientEvents-OnKeyPress=" RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandateFromDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                            Display="Dynamic" ErrorMessage="<br />Please enter From Date" ForeColor="Red"
                            ValidationGroup="vgDate">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <asp:Label ID="lblUptoDate" runat="server" Text="Upto Date :" Width="100px"></asp:Label>
                    </td>
                    <td align="left" width="160px" valign="top">
                        <telerik:RadDatePicker ID="rdpUptoDate" runat="server" Width="100px">
                            <DateInput ID="diUptodate" runat="server" TabIndex="4" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                ClientEvents-OnKeyPress=" RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMandateUptoDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        <asp:RequiredFieldValidator ID="rfvUptoDate" runat="server" ControlToValidate="rdpUptoDate"
                            Display="Dynamic" ErrorMessage="<br />Please enter Upto Date" ForeColor="Red"
                            ValidationGroup="vgDate">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvUptoDate" runat="server" ControlToValidate="rdpUptoDate"
                            ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                            ErrorMessage="<br/> Invalid date range" ValidationGroup="vgDate">
                        </asp:CompareValidator>

                    </td>
                </tr>
                <tr>
                    <td valign="top" colspan="4" align="center">
                        <telerik:RadButton ID="rbGenerate" runat="server" AutoPostBack="False" Text="Generate Excel" ToolTip="Generate Excel"
                            TabIndex="5" OnClientClicked="rbGenerate_OnClientClicked">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" Value="" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
