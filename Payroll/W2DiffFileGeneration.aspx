<%@ Page Language="VB" AutoEventWireup="false" CodeFile="W2DiffFileGeneration.aspx.vb"
    Inherits="Payroll_W2DiffFileGeneration" %>

<%@ Register Src="~/Tools/Payroll/ucGroupsPayroll.ascx" TagName="ucGroupsPayroll"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmW2DiffFileGeneration" runat="server">
    <div>
        <telerik:RadScriptManager ID="rgW2DiffFileGeneration" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpW2DiffFileGeneration" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramW2DiffFileGeneration" runat="server" AsyncPostBackTimeout="9000">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbW2DiffFileGeneration" runat="server">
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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackspaceTemp(sender, e) {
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

                function FromGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfFromGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function FromGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");
                        sender.set_value("");
                        document.getElementById("<%= hfFromGroupId.ClientID %>").value = "";
                    }
                }

                function ToGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupNum.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfToGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function ToGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupNum.ClientID %>").set_value("");
                        sender.set_value("");
                        document.getElementById("<%= hfToGroupId.ClientID %>").value = "";
                    }
                }

                // Added by Yogesh on 24-Mar-2016
                function rbReport_OnClientClicking(sender, args) {
                    var FromGrpNum = $find(sender.get_id().replace("rbReport", "FromGroups_rcbPayrollGroups")).get_text().trim();
                    var ToGrpNum = $find(sender.get_id().replace("rbReport", "ToGroups_rcbPayrollGroups")).get_text().trim();

                    if (FromGrpNum != "" && ToGrpNum != "" && FromGrpNum.localeCompare(ToGrpNum) == 1) {
                        alert("Please check the Group Number Range");
                        args.set_cancel(true);
                    }

                    var rntbRpYrCount = $find(sender.get_id().replace("rbReport", "rntbReportYear")).get_value().length;
                    if (rntbRpYrCount == 0) {
                        alert("Please enter payroll year");
                        sender.focus();
                        args.set_cancel(true);
                    }
                }

                function rntbReportYear_OnBlur(sender, args) {                   
                    var count = sender.get_value().length;
                    if (count < 4) {
                        alert("Please enter payroll year");   
                        return false;
                    }
                }

                function numberOnly(sender, eventArgs) {
                    var k = eventArgs.get_keyCode()
                    if (!(k >= 48 && k <= 57)) {
                        eventArgs.set_cancel(true);
                    }
                }

                // Added by Reshma on 06-Oct-2016 Start---
                function rbReport_OnClientClicked(sender, args) {
                    $find("<%=ralpW2DiffFileGeneration.ClientID %>").show("<%=tblW2DiffFileGeneration.ClientID %>");
                    if (document.getElementById("<%=hfFromGroupId.ClientID%>").value != "") {
                        PageMethods.GetCount(document.getElementById("<%=hfFromGroupId.ClientID%>").value, document.getElementById("<%=hfToGroupId.ClientID%>").value, GetAttSuccess, GetAlertFailure);
                    }
                    else
                        CallReport()

                }


                function GetAttSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        if (retval.split("|")[1] != "0" && document.getElementById("<%=hfusername.ClientID%>").value != "ECS" && document.getElementById("<%=hfusername.ClientID%>").value != "YourRepName" && document.getElementById("<%=hfusername.ClientID%>").value != "TLBICHLER") {
                            alert("You do not have access to this group");
                            return false;
                        }
                        else
                            CallReport()
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                }

                function GetAlertFailure(result) {
                    alert(result.get_message());
                    args.set_cancel(true);
                }

                // Function to get Report File Name using webservice function
                function CallReport() {
                    if ($find("<%=rntbReportYear.ClientID %>").get_value() != null) {
                        var year = $find("<%=rntbReportYear.ClientID %>").get_value();
                        var FromGroup = $find("<%=FromGroups.ClientID%>" + "_rcbPayrollGroups").get_text();
                        var ToGroup = $find("<%=ToGroups.ClientID%>" + "_rcbPayrollGroups").get_text();
                        var paramlist = "+P_TAX_YEAR=" + year + "+P_FROM_GRP_NUM=" + FromGroup + "+P_TO_GRP_NUM=" + ToGroup;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunW2DiffFileGenerationReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        paramlist = paramlist + "+P_PTY_ID=";
                                        wsBackStage.GetReportFileName("w2_prep_calc_diff", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                paramlist = paramlist + "+P_PTY_ID=";
                                wsBackStage.GetReportFileName("w2_prep_calc_diff", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);

                            }
                            else {
                                PageMethods.RunW2DiffFileGenerationReport(paramlist, RunReportSuccess, RunReportFailure);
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
                    $find("<%= ralpW2DiffFileGeneration.ClientID%>").hide("<%= tblW2DiffFileGeneration.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpW2DiffFileGeneration.ClientID%>").hide("<%= tblW2DiffFileGeneration.ClientID%>");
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
                /// -- End 
            </script>
        </telerik:RadScriptBlock>
        <table id="tblW2DiffFileGeneration" runat="server">
            <tr>
                <td>
                    <table style="table-layout: fixed;">
                        <tr>
                            <td>
                                <table style="width: 700px">
                                    <tr>
                                        <td align="left" width="80px" valign="middle" style="white-space: nowrap; vertical-align: top">
                                            <asp:Label ID="lblReportYear" runat="server" Text="Report Year" Width="70px"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 120px; vertical-align: top">
                                            <telerik:RadTextBox ID="rntbReportYear" runat="server" MaxLength="4" TabIndex="1"
                                                Width="50px" ClientEvents-OnBlur="rntbReportYear_OnBlur" NumberFormat-GroupSeparator=""
                                                NumberFormat-DecimalDigits="0" onkeydown="PreventBackspaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                <ClientEvents OnKeyPress="numberOnly" />
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblMandreportyear" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        </td>
                                        <td width="90px" align="left" style="vertical-align: top">
                                            <asp:Label ID="lblFromGroup" runat="server" Text="From Group:"></asp:Label>
                                        </td>
                                        <td align="left" width="100px" style="vertical-align: top">
                                            <uc:ucGroupsPayroll ID="FromGroups" runat="server" />
                                        </td>
                                        <td align="left" width="200px" style="vertical-align: top">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="275px"
                                                MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table style="width: 700px">
                                    <tr>
                                        <td width="240px" align="right" valign="middle">
                                        </td>
                                        <td align="left" width="65px" style="vertical-align: top">
                                            <asp:Label ID="lblToGroup" runat="server" Text="To Group:"></asp:Label>
                                        </td>
                                        <td width="40px" align="left" style="vertical-align: top">
                                            <uc:ucGroupsPayroll ID="ToGroups" runat="server" />
                                        </td>
                                        <td style="width: 100px; vertical-align: top" align="left">
                                            <telerik:RadTextBox ID="rtbGroupNum" runat="server" ReadOnly="true" Width="275px"
                                                MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td align="right">
                                <telerik:RadButton ID="rbReport" runat="server" AutoPostBack="false" Text="Generate Report"
                                    OnClientClicking="rbReport_OnClientClicking" Font-Bold="true" TabIndex="6" OnClientClicked="rbReport_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfFromGroupId" runat="server" />
                    <asp:HiddenField ID="hfToGroupId" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfusername" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
