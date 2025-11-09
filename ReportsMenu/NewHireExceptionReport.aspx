<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NewHireExceptionReport.aspx.vb"
    Inherits="ReportsMenu_NewHireExceptionReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmNewHireExceptionReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmNewHireExceptionReport" runat="server" EnablePageMethods="true">          
          <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpNewHireExceptionReport" runat="server" BackgroundPosition="Center"  
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramNewHireExceptionReport" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbNewHireExceptionReport" runat="server">
            <script language="javascript" type="text/javascript">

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

                function Group_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");
                    }
                }

                function Group_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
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

                function rbReport_onClientClicking(sender,args) {
                    if (!Page_ClientValidate("valNewHireReport")) {
                        args.set_cancel(true);
                    }
                    else {

                        $find('<%= ralpNewHireExceptionReport.ClientID %>').show('<%= tblNewHire.ClientID %>');
                        var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        var PeriodFrom = $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var PeriodTo = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var paramlist = "+P_GRP_ID=" + rcbGroup + "+P_FROM_DATE=" + PeriodFrom + "+P_TO_DATE=" + PeriodTo;
                                        
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunNewHireReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                         wsBackStage.GetReportFileName("party_new_hire_report", "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }

                        }

                        // If Show_Report_Button="N" and Default_to_trdx ="Y (or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("party_new_hire_report", "DELIMITEDDATA", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunNewHireReport(paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
            }

            function RunReportSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retVal.split("|")[1];
                    $find("<%=rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal.split("|")[1]);
                    return false;
                }
                $find("<%= ralpNewHireExceptionReport.ClientID %>").hide("<%= tblNewHire.ClientID %>");
            }

            function RunReportFailure(retVal) {
                $find("<%= ralpNewHireExceptionReport.ClientID %>").hide("<%= tblNewHire.ClientID %>");
                alert(retVal.get_message());
            }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblNewHire" runat="server">
        <tr><td>
        <table id="tblNewHireExceptionReport" runat="server" style="table-layout: fixed">
            <tr>
                <td align="left" width="80px" valign="top">
                    <asp:Label ID="lblFromDate" runat="server" Text="From date"></asp:Label>
                </td>
                <td align="left" width="160px" valign="top">
                    <telerik:RadDatePicker ID="rdpFromdate" runat="server" Width="100px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFromdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="1" ClientEvents-OnKeyPress=" RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManFromdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvFromdate" runat="server" ControlToValidate="rdpFromdate"
                        ValidationGroup="valNewHireReport" Display="Dynamic" ErrorMessage="<br />Please enter from date"
                        ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
                <td align="left" width="60px" valign="top">
                    <asp:Label ID="lblToDate" runat="server" Text="To date"></asp:Label>
                </td>
                <td align="left" valign="top">
                    <telerik:RadDatePicker ID="rdptodate" runat="server" Width="100px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diTodate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                            TabIndex="2" ClientEvents-OnKeyPress=" RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvTodate" runat="server" ControlToValidate="rdptodate"
                        ValidationGroup="valNewHireReport" Display="Dynamic" ErrorMessage="<br/> Please enter to date"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="CVDate" runat="server" Type="Date" ControlToValidate="rdptodate"
                        ValidationGroup="valNewHireReport" ControlToCompare="rdpFromdate" Operator="GreaterThan"
                        ErrorMessage="<br/>Please Check the Date Range" Display="Dynamic" Font-Bold="false"
                        ForeColor="Red">             
                    </asp:CompareValidator>
                </td>
            </tr>
        </table>
        <table style="table-layout: fixed">
        
            <tr>
                <td align="left" width="80px" valign="top">
                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                </td>
                <td align="left" width="160px" valign="top">
                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="300px"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td align="right" valign="top" width="600px">
                    <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="4"
                        ValidationGroup="valNewHireReport" OnClientClicking="rbReport_onClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        </td></tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
