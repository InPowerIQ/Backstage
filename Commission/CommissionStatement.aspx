<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionStatement.aspx.vb"
    Inherits="Commission_CommissionStatement" %>

<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommStmt" runat="server">
    <telerik:RadScriptManager ID="rsmCommStatement" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCommStatement" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCommStatement" runat="server">
        <ClientEvents OnRequestStart="ramCommStatement_OnRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblramCommStatement">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblramCommStatement" LoadingPanelID="ralpCommStatement" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbramCommStatement" runat="server">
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

                function ramCommStatement_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbViewinPDF") >= 0) {
                        args.set_enableAjax(false);
                    }

                    if (args.get_eventTarget().indexOf("rbViewinXLS") >= 0) {
                        args.set_enableAjax(false);
                    }

                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }


                function rcbParties_OnClientSelectedIndexChanged(sender, args) {

                    if (sender.get_value() != "") {
                        $find("<%= rtbAgent.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                    if (sender.get_text() == "Select") {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                    }

                }
                function rcbParties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                        sender.clearSelection();
                    }
                }


                function rcbReportType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }

                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                // Added By Reshma.R On Oct-19-2016 ----------------Start

                function rbViewinXLS_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCommState")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%=rdpStateStartDate.ClientID %>").get_selectedDate() != null && $find("<%=rdpStateEndDate.ClientID %>").get_selectedDate() != null) {
                            $find("<%=ralpCommStatement.ClientID %>").show("<%=tblramCommStatement.ClientID %>");
                            var start_date = $find("<%= rdpStateStartDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var end_date = $find("<%= rdpStateEndDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var party_id = $find("<%= ucParties.ClientID %>" + "_rcbParties").get_value();
                            var CommGrpId = $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value();
                            if ($find("<%= rcbReportType.ClientID %>").get_value() == "D") {
                                if ($find("<%= ucParties.ClientID %>" + "_rcbParties").get_value() == "") {
                                    $find("<%= ralpCommStatement.ClientID%>").hide("<%= tblramCommStatement.ClientID%>");
                                    alert("Please select Agent");
                                    args.set_cancel(true);
                                    return false;
                                }
                                else {
                                    var reportname = "CommSalesCommission";
                                    var trdxParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId + "+P_FOR_TRDX_EXCEL=Y";
                                    var rdfParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId;
                                    var destFormat = "XLSX";
                                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                    // If NewTechnolgy and rdf radio buttons are created

                                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                        var i;
                                        for (i = 0; i < radioLength; i++) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                    PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);
                                                    break;
                                                }
                                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                    wsBackStage.GetReportFileName("comm_sales_commission_xls", "DELIMITEDDATA+DELIMITED_HDR=NO", rdfParam, RunReportSuccess, RunReportFailure);
                                                    break;
                                                }
                                            }
                                        }
                                    }
                                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                    else {
                                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                            wsBackStage.GetReportFileName("comm_sales_commission_xls", "DELIMITEDDATA+DELIMITED_HDR=NO", rdfParam, RunReportSuccess, RunReportFailure);
                                        }
                                        else {
                                            PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }
                            else {
                                var reportname = "CommStatementSummary";
                                var trdxParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId + "+P_FOR_EXCEL=Y";
                                var destFormat = "XLSX";
                                PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);                              
                            }
                        }
                    }
                }

                function rbViewinPDF_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCommState")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%=rdpStateStartDate.ClientID %>").get_selectedDate() != null && $find("<%=rdpStateEndDate.ClientID %>").get_selectedDate() != null) {
                            $find("<%=ralpCommStatement.ClientID %>").show("<%=tblramCommStatement.ClientID %>");
                            var start_date = $find("<%= rdpStateStartDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            var end_date = $find("<%= rdpStateEndDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var party_id = $find("<%= ucParties.ClientID %>" + "_rcbParties").get_value();
                            var CommGrpId = $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_value();
                            if ($find("<%= rcbReportType.ClientID %>").get_value() == "D") {
                                if ($find("<%= ucParties.ClientID %>" + "_rcbParties").get_value() == "") {
                                    $find("<%= ralpCommStatement.ClientID%>").hide("<%= tblramCommStatement.ClientID%>");
                                    alert("Please select Agent");
                                    args.set_cancel(true);
                                    return false;
                                }
                                else {
                                    var reportname = "CommSalesCommission";
                                    var trdxParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId + "+P_FOR_TRDX_EXCEL=N";
                                    var rdfParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId;
                                    var destFormat = "PDF";
                                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                    // If NewTechnolgy and rdf radio buttons are created

                                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                        var i;
                                        for (i = 0; i < radioLength; i++) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                    PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);
                                                    break;
                                                }
                                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                    wsBackStage.GetReportFileName("comm_sales_commission", destFormat, rdfParam, RunReportSuccess, RunReportFailure);
                                                    break;
                                                }
                                            }
                                        }
                                    }
                                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                    else {
                                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                            wsBackStage.GetReportFileName("comm_sales_commission", destFormat, rdfParam, RunReportSuccess, RunReportFailure);
                                        }
                                        else {
                                            PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);
                                        }
                                    }
                                }
                            }
                            else {
                                var reportname = "CommStatementSummary";
                                var rdfParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId;
                                var trdxParam = "+P_START_DATE=" + start_date + "+P_END_DATE=" + end_date + "+P_RECIPIENT_PTY_ID=" + party_id + "+P_COMM_GRP_ID=" + CommGrpId + "+P_FOR_EXCEL=N";
                                var destFormat = "PDF";
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnolgy and rdf radio buttons are created

                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("comm_statement_summary", destFormat, rdfParam, RunReportSuccess, RunReportFailure);
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("comm_statement_summary", destFormat, rdfParam, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunCommStatementSummaryRpt(trdxParam, reportname, destFormat, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpCommStatement.ClientID%>").hide("<%= tblramCommStatement.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCommStatement.ClientID%>").hide("<%= tblramCommStatement.ClientID%>");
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
                // ------End
                                                    
            </script>
        </telerik:RadScriptBlock>
        <table id="tblramCommStatement" runat="server" width="50%" cellpadding="5">
            <tr>
                <td valign="top" style="white-space: nowrap; width: 150px">
                    <asp:Label ID="lblReportType" runat="server" Text="Report Type"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbReportType" runat="server" Width="200px" TabIndex="1"
                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                        OnClientKeyPressing="rcbReportType_OnClientKeyPressing">
                        <Items>
                            <telerik:RadComboBoxItem Text="Statement Summary" Value="S" />
                            <telerik:RadComboBoxItem Text="Statement Details" Value="D" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblCommGrp" runat="server" Text="Commission Group"></asp:Label>
                </td>
                <td>
                    <uc:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblAgent" runat="server" Text="Agent"></asp:Label>
                </td>
                <td style="width: 200px">
                    <uc:ucParties ID="ucParties" runat="server" />
                </td>
                <td style="padding-left: 1px">
                    <telerik:RadTextBox ID="rtbAgent" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="20" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblStateStartDate" runat="server" Text="Statement Start Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpStateStartDate" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diStateStartDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblrfvStateStartDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvStateStartDate" runat="server" ErrorMessage="Please enter the Statement period"
                        Display="Dynamic" ControlToValidate="rdpStateStartDate" ForeColor="Red" ValidationGroup="vgCommState"></asp:RequiredFieldValidator>
                </td>
                <td>
                    <asp:Label ID="lblStateEndDate" runat="server" Text="End Date"></asp:Label>
                    &nbsp;
                    <telerik:RadDatePicker ID="rdpStateEndDate" runat="server" Width="100px">
                        <DateInput ID="diStateEndDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6"
                            ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblrfvStateEndDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvStateEndDate" runat="server" ErrorMessage="Please select End Date"
                        Display="Dynamic" ControlToValidate="rdpStateEndDate" ForeColor="Red" ValidationGroup="vgCommState"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpStateStartDate"
                        ValidationGroup="vgCommState" ErrorMessage="Please Enter the Correct  Statement  Period ."
                        ForeColor="Red" ControlToValidate="rdpStateEndDate" Operator="GreaterThanEqual"
                        Display="Dynamic"></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td align="center" colspan="2" style="padding-left: 200px">
                    <telerik:RadButton ID="rbViewinPDF" runat="server" Text="View(in PDF)" ValidationGroup="vgCommState"
                        OnClientClicking="rbViewinPDF_OnClientClicking" AutoPostBack="false" ToolTip="Enter value for View(in PDF)"
                        TabIndex="7">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbViewinXLS" runat="server" Text="View(in XLS)" ValidationGroup="vgCommState"
                        OnClientClicking="rbViewinXLS_OnClientClicking" AutoPostBack="false" ToolTip="Enter value for View(in XLS)"
                        TabIndex="8">
                    </telerik:RadButton>
                </td>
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
