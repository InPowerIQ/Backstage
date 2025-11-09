<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpcomingCommissionPlan.aspx.vb"
    Inherits="Commission_UpcomingCommissionPlan" %>
<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUpCommPlan" runat="server">
    <telerik:RadScriptManager ID="rsmUpcomingPlans" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpUpcommingPlans" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramUpcommingPlans" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblUpcommingPlans">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblUpcommingPlans" LoadingPanelID="ralpUpcommingPlans" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbUpcommingPlans" runat="server">
            <script type="text/javascript">
                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbCarrier.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                    if (sender.get_text() == "Select") {
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rcbGroupParties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
                }

                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbPrintPDF") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("rbPrintExcell") >= 0)) {
                        args.set_enableAjax(false);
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

                //Added by Poorna.K (10-24-2016) --- Begin
                function rbPrint_OnClientClicked(sender, args) {                    
                    $find("<%= ralpUpcommingPlans.ClientID%>").show("<%= tblUpcommingPlans.ClientID%>");
                    var days = "";
                    var startdate = "";
                    var partyId = $find("<%= ucParties.ClientID%>" + "_rcbParties").get_value();                    
                    if ($find("<%= rntbdays.ClientID%>").get_value() != "") {
                        days = $find("<%= rntbdays.ClientID%>").get_value();
                    }
                    if ($find("<%= rdpStartDate.ClientID%>").get_selectedDate() != null) {
                        startdate = $find("<%= rdpStartDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    if (sender._uniqueID == "rbPrintPDF") {                       
                        var paramList = "+P_AS_OF_DATE=" + startdate + "+P_CARRIER_PTY_ID=" + partyId + "+P_DAYS=" + days + "+P_EXCEL_FLAG=N";
                        //Added By Sruthi V (10-29-2019) for report path calling via new web service ----- Begin
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;                             
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunUpcomingCommissionPlan(paramList, "PDF", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("comm_upcoming_plan", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("comm_upcoming_plan", "PDF", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunUpcomingCommissionPlan(paramList, "PDF", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    if (sender._uniqueID == "rbPrintExcell") {                       
                        var paramList = "+P_AS_OF_DATE=" + startdate + "+P_CARRIER_PTY_ID=" + partyId + "+P_DAYS=" + days + "+P_EXCEL_FLAG=Y";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;                            
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunUpcomingCommissionPlan(paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("comm_upcoming_plan", "DELIMITEDDATA", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                         //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("comm_upcoming_plan", "DELIMITEDDATA", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunUpcomingCommissionPlan(paramList, "xlsx", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                 //Added By Sruthi V (10-29-2019) for report path calling via new web service ----- End
                    
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                        $find("<%= rbfile.ClientID%>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpUpcommingPlans.ClientID%>").hide("<%= tblUpcommingPlans.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpUpcommingPlans.ClientID%>").hide("<%= tblUpcommingPlans.ClientID%>");
                    alert(retval.get_message());
                }              

                 // --- End

                //Added By Sruthi V (10-29-2019) for report path calling via new web service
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
        <table id="tblUpcommingPlans" runat="server" cellspacing="5">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                </td>
                <td style="width: 100px">
                    <UC:ucParties ID="ucParties" runat="server" />
                </td>
                <td align="right" valign="top">
                    <telerik:RadTextBox ID="rtbCarrier" runat="server" Width="300px" Wrap="false" TabIndex="22"
                        ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblStatinDate" runat="server" Text="Statement Start Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpStartDate" runat="server" Width="100px" MinDate="1800-01-01"
                        MaxDate="3000-01-01">
                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblDays" runat="server" Text="Upcoming Days" Wrap="false"></asp:Label>
                </td>
                <td>
                    <telerik:RadNumericTextBox ID="rntbdays" runat="server" Width="100px" Wrap="false"
                        TabIndex="3" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" MaxLength="7">
                    </telerik:RadNumericTextBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <telerik:RadButton ID="rbPrintPDF" runat="server" Text="Print (pdf)" Wrap="false" TabIndex="4"
                        OnClientClicked="rbPrint_OnClientClicked" ToolTip="Enter value for Print (pdf)">
                    </telerik:RadButton>
                </td>
                <td>
                    <telerik:RadButton ID="rbPrintExcell" runat="server" Text="Print (Excel)" Wrap="false"
                        ToolTip="Enter value for Print (Excel)" TabIndex="5" OnClientClicked="rbPrint_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />       
        <telerik:RadButton ID="rbfile" runat="server" Style="display: none">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
