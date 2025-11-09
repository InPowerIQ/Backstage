<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CashReport.aspx.vb" Inherits="Account_CashReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucTreaties.ascx" TagName="ucTreaties" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCashReport" runat="server">
        <telerik:RadScriptManager ID="rsmCashReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCashRep" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCashReport" runat="server">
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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                    var grpname;
                    if (sender.get_text() != "")
                        grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    else
                        grpname = "";
                    rtbGroupName.set_value(grpname);
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                    }
                }

                function ibSearchGroup_OnClientClick(sender) {
                    ucSearchGroup('', 'N');
                    return false;
                }

                function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                    $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                    rcbGroup.set_text(grp_num);
                }

                function ucTreatyReturn(try_id) {
                    document.getElementById("<%= hfTryID.ClientID %>").value = try_id;
                }

                function ibSearchTreaty_OnClientClick(sender, args) {
                    ucTreaty();
                    return false;
                }

                function rcbTreaty_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfTryID.ClientID %>").value = sender.get_value();
                }

                function rcbTreaty_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        document.getElementById("<%= hfTryID.ClientID %>").value = "";
                    }
                }

                function rbGenerateExcel_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valCashRep")) {
                        return false;
                    }
                    var p_grp_num = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup").get_text();
                    var p_rep_type = $find("<%= rcbRepType.ClientID %>").get_value();
                    var p_try_id = document.getElementById("<%= hfTryID.ClientID %>").value;
                    var p_from_date = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    var p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");

                    var format = "", p_for_excel = "", trdxformat = "";
                    if (sender.get_id().toString().indexOf("rbGenerateExcel") == -1) {
                        format = "PDF";
                        trdxformat = "pdf";
                        p_for_excel = "N";
                    }
                    else {
                        format = "DELIMITEDDATA";
                        trdxformat = "xlsx";
                        p_for_excel = "Y";
                    }

                    $find('<%= ralpCashRep.ClientID %>').show('<%= divControl.ClientID %>');
                    var param = "+P_FOR_EXCEL=" + p_for_excel + "+P_REP_TYPE=" + p_rep_type + "+P_TREATY_ID=" + p_try_id + "+P_GROUP_NUM=" + p_grp_num +
                        "+P_FROM_RECV_DATE=" + p_from_date + "+P_TO_RECV_DATE=" + p_to_date;
                    //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCashReport(trdxformat, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("cash_report", format, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("cash_report", format, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunCashReport(trdxformat, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }


                }


                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[0]);
                }
                $find('<%= ralpCashRep.ClientID %>').hide('<%= divControl.ClientID %>');
                }

                function GetReportFileNameFailure(result) {
                    $find('<%= ralpCashRep.ClientID %>').hide('<%= divControl.ClientID %>');
                    alert(result.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (Window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            </script>
        </telerik:RadScriptBlock>
        <div id="divControl" runat="server" style="width: 730px;">
            <table style="white-space: nowrap;">
                <tr>
                    <td></td>
                    <td>
                        <asp:Label ID="lblReportType" runat="server" Text="Report Type"></asp:Label>
                    </td>
                    <td colspan="3">
                        <telerik:RadComboBox ID="rcbRepType" runat="server" TabIndex="1">
                            <Items>
                                <telerik:RadComboBoxItem Text="Summary & Details" Value="D" />
                                <telerik:RadComboBoxItem Text="Summary Only" Value="S" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;">
                        <asp:ImageButton ID="ibSearchTreaty" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Treaty" Width="18px" Height="18px" OnClientClick="return ibSearchTreaty_OnClientClick(this);" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblTreaty" runat="server" Text="For Treaty"></asp:Label>
                    </td>
                    <td colspan="3">
                        <UC:ucTreaties ID="ucTreaties" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;">
                        <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblGroup" runat="server" Text="For Group"></asp:Label>
                    </td>
                    <td width="170px">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td style="width: 313px">
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td height="30px">
                        <asp:Label ID="lblFromDate" runat="server" Text="Received Date - From"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                            Width="100px">
                            <DateInput ID="diAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                            ValidationGroup="valCashRep" InitialValue="" ErrorMessage="Please select From Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                            DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="5">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="Label2" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        <br />
                        <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                            ValidationGroup="valCashRep" InitialValue="" ErrorMessage="Please select To Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvToDate" runat="server" Type="Date" ControlToValidate="rdpToDate"
                            ControlToCompare="rdpFromDate" ValidationGroup="valCashRep" Operator="GreaterThanEqual"
                            ErrorMessage="Please check the Date Range" Font-Names="Segoe UI" Display="Dynamic"
                            Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                        </asp:CompareValidator>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td style="width: 210px;"></td>
                    <td align="center">
                        <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" ValidationGroup="valCashRep"
                            TabIndex="6" OnClientClicking="rbGenerateExcel_OnClientClicking" AutoPostBack="false">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="valCashRep"
                            TabIndex="7" OnClientClicking="rbGenerateExcel_OnClientClicking" AutoPostBack="false">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfTryID" runat="server" Value="" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
