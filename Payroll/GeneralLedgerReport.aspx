<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GeneralLedgerReport.aspx.vb"
    Inherits="PayrollGeneralLedgerReport" %>

<%@ Register Src="~/Tools/Payroll/ucGroupsPayroll.ascx" TagName="ucGroupsPayroll"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGeneralLedgerReport" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpGeneralLedgerReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmGeneralLedgerReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbGeneralLedgerReport" runat="server">
            <script type="text/javascript">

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

                function PreventBackspaceTemp(sender, e) {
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

                function rcbPayrollGroups_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfAddGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbPayrollGroups_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");
                        document.getElementById("<%= hfAddGroupId.ClientID %>").value = "";
                    }
                }

                var alertFlag = "YES";
                function rcbGlRange_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGlRange_OnClientItemRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }

                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGlRange_OnClientKeyPressing(sender, args) {                   
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            args.get_domEvent().target.value = sender.get_highlightedItem().get_attributes().getAttribute("gl_account");
                        }
                    }
                }

                function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valReport")) {
                        args.set_cancel(true);
                    }
                }

                function rbReport_OnClientClicked(sender, args) {
                    $find('<%= ralpGeneralLedgerReport.ClientID %>').show('<%= tblGeneralLedgerReport.ClientID %>');
                    var reportName = "";
                    var reportFormat = "";
                    var P_START_DATE = "";
                    var P_END_DATE = "";
                    var p_for_excel = "";
                    var trdxreportName = "";
                    var trdxreportFormat = "";

                    if (document.getElementById("<%= rbinvoice.ClientID %>").checked == true) {
                        if (document.getElementById("<%= rbpdf.ClientID %>").checked == true) {
                            reportName = "payroll_bill_summary";
                            trdxreportName = "PayrollBillSummary";
                            reportFormat = "PDF";
                            trdxreportFormat = "pdf";
                            p_for_excel = "N";
                        }
                        else {
                            reportName = "payroll_bill_summary_excel";
                            trdxreportName = "PayrollBillSummary";
                            reportFormat = "DELIMITEDDATA_ONLY";
                            trdxreportFormat = "xlsx";
                            p_for_excel = "Y";
                        }
                    }
                    else if (document.getElementById("<%= rbledger.ClientID %>").checked == true) {
                        if (document.getElementById("<%= rbpdf.ClientID %>").checked == true) {
                            reportName = "payroll_bill_detail";
                            trdxreportName = "PayrollBillDetail";
                            trdxreportFormat = "pdf";
                            reportFormat = "PDF";
                            p_for_excel = "N";
                        }
                        else {
                            reportName = "payroll_bill_detail_excel";
                            trdxreportName = "PayrollBillDetail";
                            trdxreportFormat = "xlsx";
                            reportFormat = "DELIMITEDDATA_ONLY";
                            p_for_excel = "Y";
                        }
                    }

                    if ($find("<%= rdpFromdate.ClientID %>").get_selectedDate() != null) {
                        P_START_DATE = $find("<%= rdpFromdate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpTodate.ClientID %>").get_selectedDate() != null) {
                        P_END_DATE = $find("<%= rdpTodate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    var paramlist = "+P_GRP_ID=" + document.getElementById("<%= hfAddGroupId.ClientID %>").value + "+P_START_DATE=" + P_START_DATE + "+P_END_DATE=" + P_END_DATE + "+P_GL_RANGE_FROM=" + $find("<%= rcbGLFromRange.ClientID %>").get_text() + "+P_GL_RANGE_TO=" + $find("<%= rcbGlToRange.ClientID %>").get_text();
                    var trdxparamlist;
                    if (p_for_excel == "Y") {
                        trdxparamlist = paramlist + "+P_FOR_EXCEL=Y";
                    }
                    else if (p_for_excel == "N") {
                        trdxparamlist = paramlist + "+P_FOR_EXCEL=N";
                    }

                    //If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created

                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunGeneralLedgerReport(trdxreportName, trdxparamlist, trdxreportFormat, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName(reportName, reportFormat, paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName(reportName, reportFormat, paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunGeneralLedgerReport(trdxreportName, trdxparamlist, trdxreportFormat, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
               
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralpGeneralLedgerReport.ClientID %>').hide('<%= tblGeneralLedgerReport.ClientID %>');
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        $find('<%= ralpGeneralLedgerReport.ClientID %>').hide('<%= tblGeneralLedgerReport.ClientID %>');
                        alert(retval.split("|")[1]);
                    }
                }

                function RunReportFailure(result) {
                    $find('<%= ralpGeneralLedgerReport.ClientID %>').hide('<%= tblGeneralLedgerReport.ClientID %>');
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
        <table id="tblGeneralLedgerReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <table width="285px">
                                    <tr>
                                        <td align="left" width="130px" valign="top">
                                            <asp:Label ID="lblReportOutput" runat="server" Text="Report Output:"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td align="left" width="100px" valign="top">
                                                        <asp:RadioButton ID="rbpdf" runat="server" Checked="true" GroupName="Export" Text="PDF"
                                                            Font-Size="12px" Font-Names="Segoe UI" TabIndex="1" />
                                                    </td>
                                                    <td width="70px" align="left" valign="top">
                                                        <asp:RadioButton ID="rbexcel" runat="server" Text="Excel" GroupName="Export" Font-Size="12px"
                                                            Font-Names="Segoe UI" TabIndex="2" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top">
                                <table width="300px">
                                    <tr>
                                        <td align="left" width="150px" valign="top">
                                            <asp:Label ID="lblReportForChangesin" runat="server" Text="Report For Changes in:"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td align="left" width="100px" valign="top">
                                                        <asp:RadioButton ID="rbinvoice" runat="server" GroupName="Workers" Checked="true"
                                                            Text="Invoice" Font-Size="12px" Font-Names="Segoe UI" TabIndex="3" />
                                                    </td>
                                                    <td width="100px" valign="top">
                                                        <asp:RadioButton ID="rbledger" runat="server" Text="Ledger" GroupName="Workers" Font-Size="12px"
                                                            Font-Names="Segoe UI" TabIndex="4" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="670px" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td width="110px" valign="top">
                                            <asp:Label ID="lblFromdate" runat="server" Text="Check From Date"></asp:Label>
                                        </td>
                                        <td width="170px" valign="top" style="white-space: nowrap;">
                                            <telerik:RadDatePicker ID="rdpFromdate" runat="server" Width="110px" MinDate="01-01-1800"
                                                MaxDate="01-01-3000">
                                                <DateInput ID="diFromdate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="5">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td width="20px" valign="top">
                                            <asp:Label ID="lblTodate" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td align="left" width="150px" valign="top" style="white-space: nowrap">
                                            <telerik:RadDatePicker ID="rdpTodate" runat="server" Width="110px" MinDate="01-01-1800"
                                                MaxDate="01-01-3000">
                                                <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    TabIndex="6">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:CompareValidator ID="CVDate" runat="server" Type="Date" ControlToValidate="rdpTodate"
                                                ControlToCompare="rdpFromdate" Operator="GreaterThanEqual" ErrorMessage="<br/>Please Check the Date Range"
                                                Display="Dynamic" Font-Bold="false" ForeColor="Red" ValidationGroup="valReport">             
                                            </asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td width="110px" valign="top">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td width="170px" valign="top">
                                            <uc:ucGroupsPayroll ID="ucGroupsPayroll" runat="server" />
                                        </td>
                                        <td width="20px">
                                        </td>
                                        <td width="190px" align="right" valign="top">
                                            <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="250px"
                                                ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td width="110px" valign="top">
                                            <asp:Label ID="lblGlFromRange" runat="server" Text="GL From Range"></asp:Label>
                                        </td>
                                        <td align="left" width="170px" valign="top">
                                            <telerik:RadComboBox ID="rcbGLFromRange" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                Width="140px" DropDownWidth="450px" AutoPostBack="false" OnClientKeyPressing="rcbGlRange_OnClientKeyPressing"
                                                OnClientItemsRequesting="rcbGlRange_OnClientItemsRequesting" TabIndex="8" Filter="StartsWith"
                                                EnableLoadOnDemand="true" OnClientItemsRequested="rcbGlRange_OnClientItemRequested"
                                                ChangeTextOnKeyBoardNavigation="true" runat="server">
                                                <WebServiceSettings Path="GeneralLedgerReport.aspx" Method="GetPayrollInterfacegl">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblGLAccount" runat="server" Text="GL Account"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left">
                                                                #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td width="20px" valign="top">
                                            <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td width="190px" valign="top">
                                            <telerik:RadComboBox ID="rcbGlToRange" AppendDataBoundItems="true" MarkFirstMatch="true"
                                                Width="140px" DropDownWidth="450px" AutoPostBack="false" OnClientKeyPressing="rcbGlRange_OnClientKeyPressing"
                                                OnClientItemsRequesting="rcbGlRange_OnClientItemsRequesting" TabIndex="9" Filter="StartsWith"
                                                ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" OnClientItemsRequested="rcbGlRange_OnClientItemRequested"
                                                runat="server">
                                                <WebServiceSettings Path="GeneralLedgerReport.aspx" Method="GetPayrollInterfacegl">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblGLAccount" runat="server" Text="GL Account"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left">
                                                                #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                   </table>

                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="570px">
                        <tr>
                            <td align="center" valign="top">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" ValidationGroup="valReport"
                                    TabIndex="10" AutoPostBack="false" OnClientClicked="rbReport_OnClientClicked"
                                    Font-Bold="true" OnClientClicking="rbReport_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfAddGroupId" runat="server" />
        <asp:HiddenField ID="hfReportName" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
    </div>
    </form>
</body>
</html>
