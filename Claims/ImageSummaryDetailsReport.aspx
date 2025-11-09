<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ImageSummaryDetailsReport.aspx.vb"
    Inherits="Claims_ImageSummaryDetailsReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSummaryReport" runat="server">
        <telerik:RadScriptManager ID="rsmReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSummaryReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSummaryDetailsReport" runat="server">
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
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function rdpFrom_OnValueChanged(sender, args) {
                    $find("<%= rdpUpto.ClientID %>").set_selectedDate(new Date(sender.get_selectedDate()));

                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgSummaryReport")) {
                        args.set_cancel(true);
                    }

                    //Added by Freeda.S.N for Ajax Loading Panel
                    else {
                        $find('<%= ralpSummaryReport.ClientID %>').show('<%= tblSummaryReport.ClientID %>');
                        var Fromdate = $find("<%= rdpFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var Uptodate = $find("<%= rdpUpto.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var detailreport = document.getElementById("<%= cbShowDeatilReport.ClientId %>").checked == true ? "Y" : "N";
                        var repType = $find("<%= rcbReportBy.ClientID %>").get_value();
                        var param = "+P_FROM_RECEIVED_DATE=" + Fromdate + "+P_UPTO_RECEIVED_DATE=" + Uptodate + "+P_REP_TYPE=" + $find("<%= rcbReportBy.ClientID %>").get_value() + "+P_REP_DETAIL_FLAG=" + detailreport;
                        var trdxParam = "+P_FROM_RECEIVED_DATE=" + Fromdate + "+P_UPTO_RECEIVED_DATE=" + Uptodate + "+P_REP_TYPE=" + $find("<%= rcbReportBy.ClientID %>").get_value() + "+P_REP_DETAIL_FLAG=" + detailreport + "|" + "+P_FROM_RECEIVED_DATE=" + Fromdate + "+P_UPTO_RECEIVED_DATE=" + Uptodate + "+P_REP_DETAIL_FLAG=" + detailreport;
                        // Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunImageSummaryDetailsReport("AttReport|AttSubReport",trdxParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("att_report", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }

                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("att_report", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunImageSummaryDetailsReport("AttReport|AttSubReport",trdxParam, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                    }
                    $find('<%= ralpSummaryReport.ClientID %>').hide('<%= tblSummaryReport.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpSummaryReport.ClientID %>').hide('<%= tblSummaryReport.ClientID %>');
                    alert(returnMsg.get_message());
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
            <table id="tblSummaryReport" runat="server">
                <tr>
                    <td width="130px">
                        <asp:Label ID="lblDateFrom" runat="server" Text="Received Date FROM:">
                        </asp:Label>
                    </td>
                    <td width="150px">
                        <telerik:RadDatePicker ID="rdpFrom" runat="server" Width="110px">
                            <DateInput ID="diFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnValueChanged="rdpFrom_OnValueChanged">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblManFrom" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                    <td width="50px">
                        <asp:Label ID="lblUpto" runat="server" Text="UPTO:">
                        </asp:Label>
                    </td>
                    <td width="150px">
                        <telerik:RadDatePicker ID="rdpUpto" runat="server" Width="110px">
                            <DateInput ID="diupto" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblManTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpFrom"
                            ValidationGroup="vgSummaryReport" InitialValue="" ErrorMessage="Please enter From Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                    <td></td>
                    <td>
                        <asp:RequiredFieldValidator ID="rfvUpto" runat="server" ControlToValidate="rdpUpto"
                            ValidationGroup="vgSummaryReport" InitialValue="" ErrorMessage="Please enter To Date"
                            ForeColor="Red" Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td></td>
                    <td></td>
                    <td>
                        <asp:CompareValidator ID="cvDate" runat="server" ControlToCompare="rdpFrom" ControlToValidate="rdpUpto"
                            Operator="GreaterThanEqual" Type="Date" ForeColor="Red" Display="Dynamic" ErrorMessage="Please check the Date Range"
                            ValidationGroup="vgSummaryReport">
                        </asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblReportBy" runat="server" Text="Report By">
                        </asp:Label>
                    </td>
                    <td width="150px">
                        <telerik:RadComboBox ID="rcbReportBy" runat="server" ResolvedRenderMode="Classic"
                            TabIndex="3" Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                            HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                            <Items>
                                <telerik:RadComboBoxItem runat="server" Value="R" Text="Received Date" />
                                <telerik:RadComboBoxItem runat="server" Value="B" Text="Received Date & Batch" />
                            </Items>
                        </telerik:RadComboBox>
                    </td>
                    <td colspan="2">
                        <asp:CheckBox ID="cbShowDeatilReport" runat="server" Text="Show Detail Report" TabIndex="4" />
                    </td>
                </tr>
                <tr>
                    <td></td>
                    <td></td>
                    <td>
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgSummaryReport"
                            TabIndex="5" OnClientClicking="rbPrint_OnClientClicking">
                        </telerik:RadButton>
                    </td>
                    <td></td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
