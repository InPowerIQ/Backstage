<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UserScheduleReports.aspx.vb"
    Inherits="ReportsMenu_UserScheduleReports" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUserScheduleReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUserScheduleReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUserScheduleReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUserScheduleReport" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUserScheduleReport" runat="server">
            <script type="text/javascript" language="javascript">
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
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

                function rcbRepCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroupSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }
                function rbPrint_OnClientClicked(sender, args) {
                    $find("<%= ralpUserScheduleReport.ClientID %>").show("<%= tblUserScheduleReport.ClientID %>");
                    var p_grp_id = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                    var p_report_code = $find("<%=rcbReportCode.ClientID %>").get_text();
                    var rdfparam = "+P_grp_id=" + p_grp_id + "+p_type_flag=" + p_report_code + "+p_from_date=" + p_from_date + "+p_to_date=" + p_to_date;
                    var trdxparam = "+P_GRP_ID=" + p_grp_id + "+P_TYPE_FLAG=" + p_report_code + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date;
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunUserScheduleReports(trdxparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("user_scheduled_reports", "DELIMITEDDATA", rdfparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                            wsBackStage.GetReportFileName("user_scheduled_reports", "DELIMITEDDATA", rdfparam, RunReportSuccess, RunReportFailure);
                        else
                            PageMethods.RunUserScheduleReports(trdxparam, RunReportSuccess, RunReportFailure);
                    }
                }        
                 function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpUserScheduleReport.ClientID %>").hide("<%= tblUserScheduleReport.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpUserScheduleReport.ClientID %>").hide("<%= tblUserScheduleReport.CLientID %>");
                    alert(retval.get_messsage());
                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                        return false;
                    }
                    if ($find("<%=rdpCreationDate.ClientID%>").get_selectedDate() != null) {
                        p_from_date = $find("<%=rdpCreationDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        p_from_date = "";
                    }
                    if ($find("<%=rdpToDate.ClientID%>").get_selectedDate() != null) {
                        p_to_date = $find("<%=rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        p_to_date = "";  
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUserScheduleReport" runat="server" style="table-layout: fixed">
            <tr>
                <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                    <asp:Label ID="lblOptionalParameters" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblUserSchedule" runat="server" width="300px">
                        <tr>
                            <td valign="top" width="230px">
                                <asp:Label ID="lblReportCode" runat="server" Text="Report">
                                </asp:Label>
                            </td>
                            <td valign="top" width="300px">
                                <telerik:RadComboBox ID="rcbReportCode" runat="server" DataSourceID="sdsReportCode"
                                    EmptyMessage="" Height="350px" Filter="StartsWith" AppendDataBoundItems="true"
                                    DataTextField="REPORT_CODE" OnClientKeyPressing="rcbRepCode_OnClientKeyPressing"
                                    AllowCustomText="true" DataValueField="REPORT_CODE" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="1" Width="140px" DropDownWidth="180px" MarkFirstMatch="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblcode" runat="server" Text="Report Code"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsReportCode" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                             REPORT_CODE
                                       FROM 
                                            SCHEDULED_REPORTS"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                    <table id="tblUserScheduleReports" runat="server">
                        <tr>
                            <td valign="top" width="100px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="180px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top" width="100px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                    TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="100px" valign="top">
                                <asp:Label ID="lblCreationDate" runat="server" Text=" Creation Date"></asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadDatePicker ID="rdpCreationDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diCreationDate" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" width="27px">
                                <asp:Label ID="lblToDate" runat="server" Text="To">
                                </asp:Label>
                            </td>
                            <td valign="top" width="190px">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpCreationDate" Operator="GreaterThanEqual" ErrorMessage="<br/> Please check the Date Range"
                                    ForeColor="Red" ValidationGroup="valDate"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td height="30px" align="right" width="640px">
                                <telerik:RadButton ID="rbPrint" runat="server" TabIndex="5" ValidationGroup="valDate" AutoPostBack="false"
                                    Text="Print" OnClientClicked="rbPrint_OnClientClicked" OnClientClicking="rbPrint_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfParam" runat="server" />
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
