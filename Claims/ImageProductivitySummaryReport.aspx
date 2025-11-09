<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ImageProductivitySummaryReport.aspx.vb"
    Inherits="Claims_ImageProductivitySummaryReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmProSummaryReport" runat="server">
    <telerik:RadScriptManager ID="rsmReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpProSummaryDetailsReport" runat="server" />
    <telerik:RadScriptBlock ID="rsbProSummaryDetailsReport" runat="server">
        <script type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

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

            // Added by Vignesh Babu.S.S on 10-06-2016 for Client Validation Check and Report Generation  -- Start
            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgProSummaryReport")) {
                    args.set_cancel(true);
                }
                else {                    
                    $find("<%= ralpProSummaryDetailsReport.ClientID %>").show("<%= tblProSummaryReport.ClientID %>");
                    var toDate = $find("<%= rdpUpto.ClientID%>").get_selectedDate();
                    toDate.setDate(toDate.getDate() + 1);
                    var paramList = "+P_FROM_RECEIVED_DATE=" + $find("<%= rdpFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_UPTO_RECEIVED_DATE=" + toDate.format("MM-dd-yyyy") + "+P_REP_TYPE=R" + "+P_REP_DETAIL_FLAG=N";
                    var trdxParamList = "+P_FROM_RECEIVED_DATE=" + $find("<%= rdpFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_UPTO_RECEIVED_DATE=" + toDate.format("MM-dd-yyyy");                    
                     //Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunImageProductivitySummaryReport(trdxParamList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("att_productivity", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }

                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("att_productivity", "PDF", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunImageProductivitySummaryReport(trdxParamList, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                }
                $find('<%= ralpProSummaryDetailsReport.ClientID %>').hide('<%= tblProSummaryReport.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpProSummaryDetailsReport.ClientID %>').hide('<%= tblProSummaryReport.ClientID %>');
                alert(retval.get_message());
            }
            // --End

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
        <table id="tblProSummaryReport" runat="server" width="555px">
            <tr>
                <td width="100px" valign="top">
                    <asp:Label ID="lblDateFrom" runat="server" Text="Txn Date FROM">
                    </asp:Label>
                </td>
                <td width="175px" valign="top">
                    <telerik:RadDatePicker ID="rdpFrom" runat="server" Width="110px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpFrom"
                        ValidationGroup="vgProSummaryReport" ErrorMessage="</br>Please select From Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                </td>
                <td width="50px" valign="top">
                    <asp:Label ID="lblUpto" runat="server" Text="UPTO">
                    </asp:Label>
                </td>
                <td width="175px" valign="top">
                    <telerik:RadDatePicker ID="rdpUpto" runat="server" Width="110px" MinDate="01-01-1900"
                        MaxDate="01-01-3000">
                        <DateInput ID="diupto" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvUpto" runat="server" ControlToValidate="rdpUpto"
                        ValidationGroup="vgProSummaryReport" ErrorMessage="</br>Please select UPTO Date"
                        ForeColor="Red" Display="Dynamic">
                    </asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpFrom" ControlToValidate="rdpUpto"
                        Operator="GreaterThanEqual" Type="Date" ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please check the Date Range"
                        ValidationGroup="vgProSummaryReport">
                    </asp:CompareValidator>
                </td>
                            
                <td colspan="4" valign="top" align="right">
                    <telerik:RadButton ID="rbPrint" runat="server" ValidationGroup="vgProSummaryReport"
                        TabIndex="3" Text="Print" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:HiddenField runat="server" ID="hfParam" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
