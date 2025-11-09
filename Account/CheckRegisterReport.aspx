<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckRegisterReport.aspx.vb"
    Inherits="Account_CheckregisterReport" %>

<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
    <style runat="server" type="text/css">
        .rbDecorated
        {
            width: 110px;
        }
    </style>
</head>
<body>
    <form id="frmCheckRegisterReport" runat="server">  
    <telerik:RadScriptManager ID="smCheckRegisterReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
      <telerik:RadAjaxLoadingPanel ID="ralpChkRegRep" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbQualifyingEventReport" runat="server">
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

            function Group_SelectedIndexChanged(sender, args) {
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

            function Group_OnClientDropDownClosed(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    sender.clearSelection();
                }
            }

            function rcbBankAcc_OnClientDropDownClosed(sender, args) {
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

            function ibSearchBnkAcc_OnClientClick(sender) {
                ucSearchBank('');
                return false;
            }

            function ucFindBnkAcctsReturn(bnk_acc_id, bnk_acc_code, desc) {
                $find("<%= rtbDescription.ClientID %>").set_value(desc);
                document.getElementById("<%= hfBankAccID.ClientID %>").value = bnk_acc_id;
                var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>_rcbBankAcc");
                rcbBankAcc.set_text(bnk_acc_code);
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

            function rbGenerateReport_OnClientClicked(sender, args) {
                if (!Page_ClientValidate("valChkRegReport")) {
                    return false;
                }
                $find('<%= ralpChkRegRep.ClientID %>').show('<%= tblControls.ClientID %>');

                var p_bnk_acc_id = document.getElementById("<%= hfBankAccID.ClientID %>").value;
                var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                var p_strt_chk_num = $find("<%= rntbStartChkNum.ClientID %>").get_value();
                var p_end_chk_num = $find("<%= rntbEndingChkNum.ClientID %>").get_value();

                var p_from_date, p_to_date, p_rep_name, rdfformat,trdxformat,p_for_excel;
                if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() == null)
                    p_from_date = "";
                else
                    p_from_date = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() == null)
                    p_to_date = "";
                else
                    p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                if (sender.get_id().toString().indexOf("rbGenerateReport") != -1) {
                    p_rep_name = "chk_reg_acc";
                    rdfformat = "PDF";
                    trdxformat = "PDF";
                   p_for_excel = "N";

                }
                else {
                    p_rep_name = "chk_reg_acc_xls";
                    rdfformat = "DELIMITEDDATA";
                    trdxformat = "xlsx";
                    p_for_excel = "Y";

                }

                var rdfparam = "+P_P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_P_GRP_ID=" + p_grp_id + "+P_P_FROM_DATE=" + p_from_date + "+P_P_TO_DATE=" + p_to_date + "+P_P_START_CHK=" + p_strt_chk_num + "+P_P_END_CHK=" + p_end_chk_num;
                var trdxparam = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_GRP_ID=" + p_grp_id + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date + "+P_START_CHK=" + p_strt_chk_num + "+P_END_CHK=" + p_end_chk_num + "+P_FOR_EXCEL=" + p_for_excel;
                // wsBackStage.GetReportFileName(p_rep_name, p_format, param, GetReportFileNameSuccess, GetReportFileNameFailure);               
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCheckRegisterReport(trdxparam, trdxformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName(p_rep_name, rdfformat, rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                break;
                            }
                        }

                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName(p_rep_name, rdfformat, rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                    else {
                        PageMethods.RunCheckRegisterReport(trdxparam, trdxformat, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                      alert(retval.split("|")[1]);
                }
                $find('<%= ralpChkRegRep.ClientID %>').hide('<%= tblControls.ClientID %>');
            }

            function GetReportFileNameFailure(result) {
                $find('<%= ralpChkRegRep.ClientID %>').hide('<%= tblControls.ClientID %>');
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
                                <asp:ImageButton ID="ibSearchBnkAcc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Bank" Width="18px" Height="18px" OnClientClick="return ibSearchBnkAcc_OnClientClick(this);" />
                                <uc:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                            </td>
                            <td height="30px">
                                <asp:Label ID="lblBnkCode" runat="server" Text="Bank Code"></asp:Label>
                            </td>
                            <td width="180px" align="left">
                                <uc:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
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
                            <td>
                                <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                                <uc:ucSearchGroup ID="ucSearchGroup" runat="server" />
                            </td>
                            <td height="30px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td width="180px" align="left">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td>
                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td height="30px">
                                <asp:Label ID="lblFrmDate" runat="server" Text="From Date"></asp:Label>
                            </td>
                            <td width="180px" align="left">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                    Width="100px">
                                    <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                                    DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                            </td>
                            <td>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valChkRegReport"
                                    ControlToCompare="rdpFromDate" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td height="30px">
                                <asp:Label ID="lblSrtChkNum" runat="server" Text="Starting Chk Num"></asp:Label>
                            </td>
                            <td width="180px" align="left">
                                <telerik:RadNumericTextBox ID="rntbStartChkNum" runat="server" Width="150px" TabIndex="5">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblEndChkNum" runat="server" Text="Ending Chk Num"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadNumericTextBox ID="rntbEndingChkNum" runat="server" Width="150px" TabIndex="6">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                        <tr valign="top">
                            <td colspan="4">
                            </td>
                            <td>
                                <asp:CompareValidator ID="cvQryEndChkNo" runat="server" ControlToValidate="rntbEndingChkNum"
                                    Type="Integer" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual"
                                    ValidationGroup="valChkRegReport" ControlToCompare="rntbStartChkNum" ErrorMessage="Check End number must be greater than <br>or equal to Start check number"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="175px">
                            </td>
                            <td>
                                <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ValidationGroup="valChkRegReport"
                                    TabIndex="7" OnClientClicked="rbGenerateReport_OnClientClicked" AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" ValidationGroup="valChkRegReport"
                                    TabIndex="8" OnClientClicked="rbGenerateReport_OnClientClicked" AutoPostBack="false">
                                </telerik:RadButton>                               
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                                <asp:HiddenField ID="hfBankAccID" runat="server" Value="" />  
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />                              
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
