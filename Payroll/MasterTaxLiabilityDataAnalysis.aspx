<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MasterTaxLiabilityDataAnalysis.aspx.vb"
    Inherits="Payroll_MasterTaxLiabilityDataAnalysis" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <style type="text/css">
        div.RadUpload .ruFakeInput
        {
            visibility: hidden;
            width: 0;
            padding: 0;
        }
        div.RadUpload .ruFileInput
        {
            width: 1;
        }
        div .RadUpload .ruBrowse
        {
            font-weight: bold;
        }
    </style>
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMasterTaxLiabilityDataAnalysis" runat="server">
    <telerik:RadScriptManager ID="rsmMasterTaxLiabilityDataAnalysis" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpMasterTaxLiabilityDataAnalysis" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramMasterTaxLiabilityDataAnalysis" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbTax" runat="server">
        <script type="text/javascript">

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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                    args.set_cancel(true);
                }
            }

            function rauImport_OnClientFileUploaded(sender, args) {
                document.getElementById("<%=btnImport.ClientID %>").click();
            }

            function rbFormat_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgMasterTaxDataAnalysis")) {
                    args.set_cancel(true);
                }
            }

            //Added by Poorna.K (10-03-2016) -- Started

                            function rbFormat_OnClientClicked(sender, args) {
                    var trdxFormat, trdxReportName;
                    if ($find("<%= rcbReconcilationType.ClientID%>").get_value() != null) {
                        $find("<%= ralpMasterTaxLiabilityDataAnalysis.ClientID%>").show("<%= tblMasterTaxLiabilityDataAnalysis.ClientID%>");
                        var recType = $find("<%= rcbReconcilationType.ClientID%>").get_value();
                        var sessid = document.getElementById("<%= hfUserName.ClientID%>").value;
                        var paramlist;
                        var format = sender.get_value();
                        if ($find("<%= rdpDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpTo.ClientID%>").get_selectedDate() != null) {
                            var datefrom = $find("<%= rdpDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var dateto = $find("<%= rdpTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            var datefrom = "";
                            var dateto = "";
                        }
                        if (format == "EXCEL") {
                            trdxFormat = "xlsx";
                            if (recType == "INVOICE") {
                                var reportname = "mt_invoice_analysis_xls";
                                trdxReportName = "MtInvoiceAnalysis";
                            }
                            else {
                                var reportname = "mt_accumulator_analysis_xls";
                                trdxReportName = "MTAccumulatorAnalysis";
                            }
                        }
                        else {
                            trdxFormat = "pdf";
                            if (recType == "INVOICE") {
                                var reportname = "mt_invoice_analysis";
                                trdxReportName = "MtInvoiceAnalysis";
                            }
                            else {
                                var reportname = "mt_accumulator_analysis";
                                trdxReportName = "MTAccumulatorAnalysis";
                            }
                        }
                        if (format == "EXCEL") {
                            paramlist = "+P_USER=" + sessid + "+P_START_DATE=" + datefrom + "+P_END_DATE=" + dateto + "+P_FOR_EXCEL=Y";
                        }
                        else {
                            paramlist = "+P_USER=" + sessid + "+P_START_DATE=" + datefrom + "+P_END_DATE=" + dateto + "+P_FOR_EXCEL=N";
                        }
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnology and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunMtInvoiceAnalysisReport(trdxReportName,trdxFormat, paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(reportname, format, paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(reportname, format, paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunMtInvoiceAnalysisReport(trdxReportName,trdxFormat, paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbFile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find('<%= ralpMasterTaxLiabilityDataAnalysis.ClientID %>').hide('<%= tblMasterTaxLiabilityDataAnalysis.ClientID %>');
                }
                function RunReportFailure(retval) {
                    $find('<%= ralpMasterTaxLiabilityDataAnalysis.ClientID %>').hide('<%= tblMasterTaxLiabilityDataAnalysis.ClientID %>');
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
            // --- End

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblMasterTaxLiabilityDataAnalysis" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadAsyncUpload ID="rauImport" runat="server" OnClientFileUploaded="rauImport_OnClientFileUploaded"
                                    Localization-Select="Import" ToolTip="Enter value for Import MasterTax Data"
                                    Width="50px">
                                </telerik:RadAsyncUpload>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblReconcilationType" runat="server" Text="Reconciliation Type"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="200px" align="left">
                                <telerik:RadComboBox ID="rcbReconcilationType" runat="server" Width="170px" EmptyMessage="Select"
                                    TabIndex="1" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="INVOICE" Value="INVOICE" />
                                        <telerik:RadComboBoxItem runat="server" Text="ACCUMULATOR" Value="ACCUMULATOR" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReconType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvReconciliation" runat="server" ErrorMessage="Please select Reconciliation Type"
                                    ValidationGroup="vgMasterTaxDataAnalysis" ControlToValidate="rcbReconcilationType"
                                    Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="130px" align="left">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px" MinDate="01/01/1900"
                                    MaxDate="01/01/3000">
                                    <DateInput ID="diDateFrom" DateFormat="MM-dd-yyyy" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" width="140px" align="left">
                                <telerik:RadDatePicker ID="rdpTo" runat="server" Width="100px" MinDate="01/01/1900"
                                    MaxDate="01/01/3000">
                                    <DateInput ID="diTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <br />
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToCompare="rdpDateFrom"
                                    ForeColor="Red" ControlToValidate="rdpTo" Display="Dynamic" ErrorMessage="Please enter the To Date <br>greater than From Date"
                                    Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgMasterTaxDataAnalysis">
                                </asp:CompareValidator>
                            </td>
                            <td valign="top" width="110px" align="left">
                                <telerik:RadButton ID="rbPDFFormat" runat="server" Text="PDF Format" Font-Bold="True"
                                    Value="PDF" TabIndex="4" ToolTip="Enter value for PDF Format" Width="100px" ValidationGroup="vgMasterTaxDataAnalysis" AutoPostBack="false"
                                    OnClientClicking="rbFormat_OnClientClicking" OnClientClicked="rbFormat_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbExcelFormat" runat="server" Text="Excel Format" Font-Bold="True"
                                    Value="EXCEL" TabIndex="5" ToolTip="Enter value for Excel Format" Width="100px"
                                    ValidationGroup="vgMasterTaxDataAnalysis" OnClientClicking="rbFormat_OnClientClicking" AutoPostBack="false"
                                    OnClientClicked="rbFormat_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:Button ID="btnImport" runat="server" Text="Button" Style="display: none;" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfUserName" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
