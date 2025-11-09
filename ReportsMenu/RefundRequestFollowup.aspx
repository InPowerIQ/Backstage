<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RefundRequestFollowup.aspx.vb"
    Inherits="ReportsMenu_RefundRequestFollowup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="FrmRefundReqFollowup" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpRefundReqFollowup" runat="server" />
    <div>
        <telerik:RadScriptManager ID="rsmRefundReqFollowup" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbRefundReqFollowup" runat="server">
            <script type="text/javascript" language="javascript">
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

                function rbGenerateReport_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        return false;
                    }
                    else {
                        $find("<%= ralpRefundReqFollowup.ClientID %>").show("<%=tblRefundReqFollowup.ClientID %>");
                        var rdfParamList = "+P_REQ_DATE_FROM=" + new Date($find("<%=rdpDateFrom.ClientID %>").get_selectedDate()).format("MM-dd-yyyy") + "+P_REQ_DATE_UPTO=" + new Date($find("<%=rdpDateTo.ClientID %>").get_selectedDate()).format("MM-dd-yyyy");
                        var trdxParamList = "+P_REQ_DATE_FROM=" + new Date($find("<%=rdpDateFrom.ClientID %>").get_selectedDate()).format("MM-dd-yyyy") + "+P_REQ_DATE_UPTO=" + new Date($find("<%=rdpDateTo.ClientID %>").get_selectedDate()).format("MM-dd-yyyy") + "+P_FOR_EXCEL=N";
                        var format = "PDF";

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunRefundRequestFollowupReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("refund_req_followup", format, rdfParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("refund_req_followup", format, rdfParamList, RunReportSuccess, RunReportFailure);
                             }
                             else {
                                PageMethods.RunRefundRequestFollowupReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
                             }
                         }
                       
                    }
                }

                function rbExcel_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        return false;
                    }
                    else {
                        $find("<%= ralpRefundReqFollowup.ClientID %>").show("<%=tblRefundReqFollowup.ClientID %>");
                        var trdxParamList = "+P_REQ_DATE_FROM=" + new Date($find("<%=rdpDateFrom.ClientID %>").get_selectedDate()).format("MM-dd-yyyy") + "+P_REQ_DATE_UPTO=" + new Date($find("<%=rdpDateTo.ClientID %>").get_selectedDate()).format("MM-dd-yyyy") + "+P_FOR_EXCEL=Y";
                        var format = "xlsx";
                        PageMethods.RunRefundRequestFollowupReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
                    }
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpRefundReqFollowup.ClientID %>').hide('<%= tblRefundReqFollowup.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpRefundReqFollowup.ClientID %>').hide('<%= tblRefundReqFollowup.ClientID %>');
                    alert(retval.get_message());
                }

                // For Custom validation of From date and To date Added by Shabitha 08-Sep-2017


                function cvTermDate_ClientValidationFunction(sender, args) {
                    var ToDate = $find("<%=rdpDateTo.ClientID %>").get_selectedDate();
                    var FromDate = $find("<%=rdpDateFrom.ClientID %>").get_selectedDate();
                    if (ToDate != null) {
                        if (FromDate > ToDate) {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }
                }

                // to Restrict Enter Key

                function rdpDate_OnKeyPress(sender, args) {
                    if (args.get_domEvent() != null) {
                        // when the keybord event is Enter key event             
                        if (args._keyCode == 13) {
                            args.set_cancel(true);
                        }
                    }
                }


            </script>
        </telerik:RadScriptBlock>
        <table id="tblRefundReqFollowup" runat="server" style="table-layout: fixed" width="150px"
            height="50px">
            <tr>
                <td valign="top" style="width: 80px;">
                    <asp:Label ID="lblDateFrom" Width="70px" runat="server" Text="From Date"></asp:Label>
                </td>
                <td valign="top" style="width: 130px;">
                    <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px">
                        <DateInput ID="diDateFrom" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy">
                            <ClientEvents OnKeyPress="rdpDate_OnKeyPress" />
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblErrFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvFromdate" runat="server" ControlToValidate="rdpDateFrom"
                        ForeColor="Red" ValidationGroup="valDate" ErrorMessage="Please enter From Date"
                        Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:CustomValidator ID="cvFromDate" runat="server" ForeColor="Red" ControlToValidate="rdpDateFrom"
                        Display="Dynamic" ErrorMessage="From Date should be less than To Date. " Style="font-size: 11px;
                        font-family: Verdana;" ValidationGroup="valDate" ClientValidationFunction="cvTermDate_ClientValidationFunction">
                    </asp:CustomValidator>
                </td>
                <td valign="top" style="width: 70px;">
                    <asp:Label ID="lblDateTo" Width="65px" runat="server" Text="To Date"></asp:Label>
                </td>
                <td valign="top" style="width: 120px;">
                    <telerik:RadDatePicker ID="rdpDateTo" runat="server" Width="100px">
                        <DateInput ID="diDateTo" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy">
                            <ClientEvents OnKeyPress="rdpDate_OnKeyPress" />
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblErrToDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpDateTo"
                        ForeColor="Red" ValidationGroup="valDate" ErrorMessage="Please enter To Date"
                        Display="Dynamic"></asp:RequiredFieldValidator>
                    <asp:CustomValidator ID="cvToDate" runat="server" ForeColor="Red" ControlToValidate="rdpDateTo"
                        Display="Dynamic" ErrorMessage="To Date should be greater than From Date. " Style="font-size: 11px;
                        font-family: Verdana;" ValidationGroup="valDate" ClientValidationFunction="cvTermDate_ClientValidationFunction">
                    </asp:CustomValidator>
                </td>
            </tr>
            <tr>
            </tr>
            <tr>
            </tr>
            <tr>
                <td style="padding-left: 13px" valign="top" colspan="4" align="center">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" ToolTip="Enter value for Generate PDF Report"
                        Text="Report(PDF)" OnClientClicked="rbGenerateReport_OnClientClicked" TabIndex="3"
                        AutoPostBack="false" />
                    <telerik:RadButton ID="rbExcel" runat="server" Text="Report(Excel)" ToolTip="Enter value for Generate Excel Report"
                        AutoPostBack="false" OnClientClicked="rbExcel_OnClientClicked" TabIndex="4">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
