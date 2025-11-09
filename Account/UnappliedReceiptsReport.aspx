<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnappliedReceiptsReport.aspx.vb"
    Inherits="Account_UnappliedReceiptsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUnappliedReceiptsReport" runat="server">
        <asp:ScriptManager ID="smUnappliedReceiptsReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUnappliedReceiptReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbUnappliedReceiptsReport" runat="server">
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

                function rbPdf_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("valUnappliedRecReport")) {
                        return false;
                    }
                    $find('<%= ralpUnappliedReceiptReport.ClientID %>').show('<%= tblControls.ClientID %>');
                    var p_from_date, p_to_date, trdx_p_from_date, trdx_p_to_date;

                    if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() == null) {
                        p_from_date = "";
                        trdx_p_from_date = "";
                    }
                    else {
                        p_from_date = $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("MM/dd/yy");
                        trdx_p_from_date = $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() == null) {
                        p_to_date = "";
                        trdx_p_to_date = "";
                    }
                    else {
                        p_to_date = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM/dd/yy");
                        trdx_p_to_date = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    // Added by Meena B on (07-09-2020)
                    var p_type = $find("<%= rcbRecType.ClientID %>").get_value();
                    var rdfParam = "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date + "+P_COBRA_FLAG=" + p_type;
                    var trdxParam = "+P_FROM_DATE=" + trdx_p_from_date + "+P_TO_DATE=" + trdx_p_to_date + "+P_COBRA_FLAG=" + p_type + "+P_FOR_EXCEL=N";
                    var format = "pdf";
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunUnappliedReport(format, trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("unapplied", "PDF", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("unapplied", "PDF", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunUnappliedReport(format, trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                }

                function rbExcel_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("valUnappliedRecReport")) {
                        return false;
                    }
                    $find('<%= ralpUnappliedReceiptReport.ClientID %>').show('<%= tblControls.ClientID %>');
                    var p_from_date, p_to_date;
                    if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() == null)
                        p_from_date = "";
                    else
                        p_from_date = $find("<%=rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() == null)
                        p_to_date = "";
                    else
                        p_to_date = $find("<%=rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                    var p_type = $find("<%= rcbRecType.ClientID %>").get_value();
                    var param = "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date + "+P_COBRA_FLAG=" + p_type + "+P_FOR_EXCEL=Y";
                    var format = "xlsx";
                    PageMethods.RunUnappliedReport(format, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find('<%= ralpUnappliedReceiptReport.ClientID %>').hide('<%= tblControls.ClientID %>');
                }

                function GetReportFileNameFailure(result) {
                    $find('<%= ralpUnappliedReceiptReport.ClientID %>').hide('<%= tblControls.ClientID %>');
                    alert(result.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblControls" style="white-space: nowrap;" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblFromDate" runat="server" Text="From Date"></asp:Label>
                    </td>
                    <td width="110px">
                        <telerik:RadDatePicker ID="rdpFromDate" runat="server" CssClass="rsAdvDatePicker"
                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                            Width="100px">
                            <DateInput ID="diFromDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td>
                        <asp:Label ID="lblToDate" runat="server" Text="To Date"></asp:Label>
                    </td>
                    <td width="110px">
                        <telerik:RadDatePicker ID="rdpToDate" runat="server" CssClass="rsAdvDatePicker" MinDate="1900-01-01"
                            DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false" Width="100px">
                            <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                    <td>
                        <asp:Label ID="lblRecType" runat="server" Text="Type"></asp:Label>
                    </td>
                    <td width="120px">
                        <telerik:RadComboBox ID="rcbRecType" runat="server" Width="100px" TabIndex="3">
                            <Items>
                                <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" Selected="true" />
                                <telerik:RadComboBoxItem runat="server" Text="NON_COBRA" Value="NON_COBRA" />
                                <telerik:RadComboBoxItem runat="server" Text="COBRA_ONLY" Value="COBRA_ONLY" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                    <td width="20px">
                        <telerik:RadButton ID="rbPdf" runat="server" Text="PDF" ValidationGroup="valUnappliedRecReport"
                            AutoPostBack="false" OnClientClicked="rbPdf_OnClientClicked" TabIndex="4">
                        </telerik:RadButton>
                    </td>
                    <td>
                        <telerik:RadButton ID="rbExcel" runat="server" Text="Excel" ValidationGroup="valUnappliedRecReport"
                            AutoPostBack="false" OnClientClicked="rbExcel_OnClientClicked" TabIndex="5">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr align="center">
                    <td colspan="7">
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    </td>
                </tr>
                <tr style="vertical-align: top;">
                    <td></td>
                    <td colspan="2" style="vertical-align: top;"></td>
                    <td style="vertical-align: top;" colspan="4">
                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                            Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="valUnappliedRecReport"
                            ControlToCompare="rdpFromDate" ErrorMessage="To Date should be<br> greater than or equal to From Date"></asp:CompareValidator>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
