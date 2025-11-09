<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OpenEnrollmentReport.aspx.vb"
    Inherits="ReportsMenu_OpenEnrollmentReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmOpenEnrollmentReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmOpenEnrollmentReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpOpenEnrollmentReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsOpenEnrollmentReport" runat="server">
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });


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

                function Group_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                    }
                }

                function cvGroupForGrid_ClientValidationFunction(sender, args) {
                    var rcbGroups = $find(sender.id.replace("cvGroupForGrid", "ucGroupForGrid_rcbGroup"));
                    if (rcbGroups.get_value() == "") {
                        args.IsValid = false;
                        return false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rbPrint_OnClientClicked(sender, args) {
                    var rcbGroups = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                    if (($find("<%= rdpAsOfDate.ClientID%>").get_selectedDate() != null) & (rcbGroups != "")) {
                        $find('<%= ralpOpenEnrollmentReport.ClientID%>').show('<%= tblOpenEnrollmentReport.ClientID%>');
                        var AsOfDate = $find("<%= rdpAsOfDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var rcbgrp = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_text();
                        var param = "+P_ENROLLMENT_DATE=" + AsOfDate + "+P_GROUP_NUM=" + rcbgrp + "+P_FOR_EXCEL=N";
                        var paramlist = "+P_ENROLLMENT_DATE=" + AsOfDate + "+P_GROUP_NUM=" + rcbgrp ;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunOpenEnrollmentReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("Open_Enrollment", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("Open_Enrollment", "PDF", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                PageMethods.RunOpenEnrollmentReport(paramlist, RunReportSuccess, RunReportFailure);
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
                    $find('<%= ralpOpenEnrollmentReport.ClientID%>').hide('<%= tblOpenEnrollmentReport.ClientID%>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpOpenEnrollmentReport.ClientID%>').hide('<%= tblOpenEnrollmentReport.ClientID%>');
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblOpenEnrollmentReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                <asp:CustomValidator ID="cvGroupForGrid" runat="server" ErrorMessage="Please select the group"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="" ValidateEmptyText="true"
                                    ClientValidationFunction="cvGroupForGrid_ClientValidationFunction" ForeColor="Red"
                                    ValidationGroup="valOpenEnroll" Display="Dynamic"></asp:CustomValidator>
                            </td>
                            <td>
                                <asp:Label ID="lblrfvGrp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblAsOfDate" runat="server" Text="As of Date">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Width="105px">
                                    <DateInput ID="diAsof" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblManAsofDate" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ErrorMessage="<br/>Please enter the Date"
                                    ForeColor="Red" ControlToValidate="rdpAsOfDate" Display="Dynamic" ValidationGroup="valOpenEnroll"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td height="30px" valign="middle">
                                <telerik:RadButton ID="rbPrint" runat="server" TabIndex="3" AutoPostBack="false"
                                    ValidationGroup="valOpenEnroll" ToolTip="Enter value for Run Report" Text="Run Report"
                                    OnClientClicked="rbPrint_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfParam" runat="server" />
                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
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
