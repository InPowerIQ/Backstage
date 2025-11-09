<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexReceiptList.aspx.vb" Inherits="Account_FlexReceiptList" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rbDecorated {
            width: 100px;
        }
    </style>
</head>
<body>
    <form id="fmFlexRecList" runat="server">
        <asp:ScriptManager ID="smFlexRecList" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexRecList" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbFlexRecList" runat="server">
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

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                var grpname;
                if (sender.get_text() != "")
                    grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                else
                    grpname = "";
                rtbGroupName.set_value(grpname);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                }

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    var rtbDescription = $find("<%= rtbDescription.ClientID %>");
                var accName;
                if (sender.get_text() != "")
                    accName = sender.get_selectedItem().get_attributes().getAttribute("Description");
                else
                    accName = "";
                rtbDescription.set_value(accName);
                document.getElementById("<%= hfBankAccID.ClientID %>").value = sender.get_value();
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        sender.clearSelection();
                    }
                }

                function rcbBankAcc_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                    document.getElementById("<%= hfBankAccID.ClientID %>").value = "";
                        sender.clearSelection();
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function ibSearchGroup_OnClientClick(sender) {
                    ucSearchGroup('', 'N');
                    return false;
                }

                function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                    $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                    rcbGroup.set_text(grp_num);
                }

                function ibSearchBnkAcc_OnClientClick(sender) {
                    ucSearchBank('', '');
                    return false;
                }

                function ucFindBnkAcctsReturn(bnk_acc_id, bnk_acc_code, desc) {
                    $find("<%= rtbDescription.ClientID %>").set_value(desc);
                document.getElementById("<%= hfBankAccID.ClientID %>").value = bnk_acc_id;
                var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>_rcbBankAcc");
                    rcbBankAcc.set_text(bnk_acc_code);
                }

                function rbGenerateReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valFlexRecList")) {
                        return false;
                    }
                    $find('<%= ralpFlexRecList.ClientID %>').show('<%= tblControls.ClientID %>');

                var p_bnk_acc_id = document.getElementById("<%= hfBankAccID.ClientID %>").value;
                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;

                var p_from_date, p_to_date, p_rdfFormat, p_for_excel, p_trdxFormat;
                if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() == null)
                    p_from_date = "";
                else
                    p_from_date = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() == null)
                    p_to_date = "";
                else
                    p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                if (sender.get_id().toString().indexOf("rbGenerateReport") != -1) {
                    p_rdfFormat = "PDF";
                    p_for_excel = "N";
                    p_trdxFormat = "pdf";
                }
                else {
                    p_rdfFormat = "DELIMITEDDATA";
                    p_for_excel = "Y";
                    p_trdxFormat = "xlsx";
                }

                var rdfparam = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_GRP_ID=" + p_grp_id + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date;
                var trdxparam = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_GRP_ID=" + p_grp_id + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date + "+P_FOR_EXCEL=" + p_for_excel;
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnology and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunFlexReceiptListReport(trdxparam, p_trdxFormat, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("flex_receipt_list", p_rdfFormat, rdfparam, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("flex_receipt_list", p_rdfFormat, rdfparam, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunFlexReceiptListReport(trdxparam, p_trdxFormat, RunReportSuccess, RunReportFailure);
                        }
                    }

                }

                function RunReportSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal[1]);
                }
                $find('<%= ralpFlexRecList.ClientID %>').hide('<%= tblControls.ClientID %>');
                }

                function RunReportFailure(result) {
                    $find('<%= ralpFlexRecList.ClientID %>').hide('<%= tblControls.ClientID %>');
                    alert(result.get_message());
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
            <table id="tblControls" runat="server" style="white-space: nowrap;">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="ibSearchBnkAcc" runat="server" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Bank"
                                        Width="18px" Height="18px" OnClientClick="return ibSearchBnkAcc_OnClientClick(this);" />
                                    <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                                </td>
                                <td height="30px">
                                    <asp:Label ID="lblBnkCode" runat="server" Text="Bank Code"></asp:Label>
                                </td>
                                <td width="170px" align="left">
                                    <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                                </td>
                                <td>
                                    <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg" ToolTip="Search Group"
                                        Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                </td>
                                <td height="30px">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td width="170px" align="left">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td>
                                    <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td height="30px">
                                    <asp:Label ID="lblFrmDate" runat="server" Text="From Date"></asp:Label>
                                </td>
                                <td width="170px" align="left">
                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                        Width="100px">
                                        <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td>
                                    <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                        DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                        <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="4"></td>
                                <td>
                                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                        Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valFlexRecList"
                                        ControlToCompare="rdpFromDate" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td style="width: 147px;"></td>
                                <td>
                                    <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="valFlexRecList" TabIndex="5"
                                        AutoPostBack="false" OnClientClicking="rbGenerateReport_OnClientClicking">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" ValidationGroup="valFlexRecList" TabIndex="6"
                                        OnClientClicking="rbGenerateReport_OnClientClicking" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                                    <asp:HiddenField ID="hfBankAccID" runat="server" Value="" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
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

