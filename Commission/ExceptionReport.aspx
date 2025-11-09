<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ExceptionReport.aspx.vb"
    Inherits="Commission_ExceptionReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommExcReport" runat="server">
    <telerik:RadScriptManager ID="rsmExcpReport" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpExcpReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramExcpReport" runat="server">
        <ClientEvents OnRequestStart="ramExcpReport_OnRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblExcpReport">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblExcpReport" LoadingPanelID="ralpExcpReport" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbExcpReport" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                function ramExcpReport_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbView") >= 0) {
                        args.set_enableAjax(false);
                    }

                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rcbException_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                //Added by Poorna.K (10-19-2016) --- Begin
                function rbView_OnClientClicking(sender, args) {                   
                    $find("<%= ralpExcpReport.ClientID%>").show("<%= tblExcpReport.ClientID%>");
                    var reportNameTrdx = "";
                    var reportNameRdf = "";
                    var StartDate = "";
                    var EndDate = "";
                    var paramlist = "";
                    var paramlistTrdx = "";
                    var exception = $find("<%= rcbException.ClientID%>").get_value();
                    if ($find("<%= rdpPerStartDate.ClientID%>").get_selectedDate() != null) {
                        StartDate = $find("<%= rdpPerStartDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    if ($find("<%= rdpPerEndDate.ClientID%>").get_selectedDate() != null) {
                        EndDate = $find("<%= rdpPerEndDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    paramlist = "+P_REPORT_TYPE=" + exception +
                        "+P_FROM_DATE=" + StartDate +
                        "+P_END_DATE=" + EndDate;

                    // Remove a parameter (p_report_type) from  paramlist  By Sathish kumar S, Uma Maheswari K (26-Jul-2019 )                   

                    if (exception == "UNAPPLIED") {
                        reportNameRdf = "unapplied_commission";
                        reportNameTrdx = "UnappliedCommission"
                        paramlistTrdx = "+P_FROM_DATE=" + StartDate + "+P_END_DATE=" + EndDate;
                    }
                    else if (exception == "PARTIAL_ALLOC") {
                        reportNameRdf = "comm_partial_fund_alloc";
                        reportNameTrdx = "CommPartialFundAlloc"
                        paramlistTrdx = "+P_FROM_DATE=" + StartDate + "+P_END_DATE=" + EndDate;
                    }
                    //Added by Sruthi V on (17-dec-2019) for Trdx Report Calling
                    else {
                        reportNameRdf = "comm_exception_report";
                        reportNameTrdx = "CommExceptionReport"
                        paramlistTrdx = "+P_REPORT_TYPE=" + exception + "+P_FROM_DATE=" + StartDate + "+P_END_DATE=" + EndDate;
                    }
                
                    //Change report calling path via new webservice By Sathish kumar S, Uma Maheswari K (26-Jul-2019 )

                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {                          
                                    PageMethods.RunExceptionReport(reportNameTrdx, paramlistTrdx, RunReportSuccess, RunReportFailure);
                                    break;
                                  
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName(reportNameRdf, "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName(reportNameRdf, "PDF", paramlist, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunExceptionReport(reportNameTrdx, paramlistTrdx, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID%>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpExcpReport.ClientID%>").hide("<%= tblExcpReport.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpExcpReport.ClientID%>").hide("<%= tblExcpReport.ClientID%>");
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
        <table id="tblExcpReport" runat="server">
            <tr>
                <td>
                    <asp:Label ID="lblPerStartDate" runat="server" Text="Period Start Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpPerStartDate" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diPerStartDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblPerEndDate" runat="server" Text="End Date"></asp:Label>
                    <telerik:RadDatePicker ID="rdpPerEndDate" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diEndDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpPerStartDate"
                        ValidationGroup="vgExcepRep" ErrorMessage="End Date should be greater than Period Start Date."
                        ForeColor="Red" ControlToValidate="rdpPerEndDate" Operator="GreaterThanEqual"
                        Display="Dynamic"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblExceptions" runat="server" Text="Exceptions"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbException" runat="server" Width="200px" TabIndex="3"
                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                        OnClientKeyPressing="rcbException_OnClientKeyPressing">
                        <Items>
                            <telerik:RadComboBoxItem Text="All Exceptions" Value="ALL" />
                            <telerik:RadComboBoxItem Text="Receipt WO Attachment " Value="NO_ATTACHMENT" />
                            <telerik:RadComboBoxItem Text="Un Assigned Agents" Value="UNASSIGNED" />
                            <telerik:RadComboBoxItem Text="Un Applied Receipts" Value="UNAPPLIED" />
                            <telerik:RadComboBoxItem Text="Un Resolved Receivables " Value="UNRESOLVED" />
                            <telerik:RadComboBoxItem Text="Partial Fund Allocations" Value="PARTIAL_ALLOC" />
                            <telerik:RadComboBoxItem Text="Partial Fund Allocations-Details" Value="NO_ALLOCATION" />
                        </Items>
                    </telerik:RadComboBox>
                    <telerik:RadButton ID="rbView" runat="server" Text="View" ValidationGroup="vgExcepRep"
                        AutoPostBack="false" ToolTip="Enter value for View" OnClientClicking="rbView_OnClientClicking"
                        TabIndex="4">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
