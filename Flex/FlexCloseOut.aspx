<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexCloseOut.aspx.vb" Inherits="Flex_FlexCloseOut" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucCbPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFlxClseOut" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmFlxClsOut" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpFlxClsOut" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbFlxClsOut" runat="server">
                <script language="javascript" type="text/javascript">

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
                    function rcbGroup_SelectedIndexChanged(sender, args) {
                        var rtbFlxClsGrpName = $find("<%= rtbFlxClsGrpName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbFlxClsGrpName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        else {
                            rtbFlxClsGrpName.set_value("");
                        }
                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();

                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                        $find("<%= rtbFlxClsPlnNme.ClientID %>").set_value("");
                        $find("<%= rdpFlxClsDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxClsTo.ClientID %>").set_selectedDate("");
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbFlxClsGrpName.ClientID %>").set_value("");
                            document.getElementById("<%=ucCbPlanSearch.ClientID %>" + "_hfGrpID").value = "";
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbFlxClsPlnNme.ClientID %>").set_value("");
                            $find("<%= rdpFlxClsDate.ClientID %>").set_selectedDate("");
                            $find("<%= rdpFlxClsTo.ClientID %>").set_selectedDate("");
                        }
                    }

                    function rcbPlansOnClientSelectedIndexChanged(sender, args) {
                        var rtbFlxClsPlnNme = $find("<%= rtbFlxClsPlnNme.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbFlxClsPlnNme.set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                            $find("<%= rdpFlxClsDate.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("effective_date")));
                            $find("<%= rdpFlxClsTo.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("termination_date")));
                        }
                        else {
                            rtbFlxClsPlnNme.set_value("");
                        }
                    }

                    function rcbGroup_OnClientTextChange(sender, args) {
                        var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup");

                        if (rcbGroup.get_value() == "") {
                            $find("<%= rtbFlxClsGrpName.ClientID %>").set_value("");
                            document.getElementById("<%=ucCbPlanSearch.ClientID %>" + "_hfGrpID").value = "";
                            $find("<%= rtbFlxClsGrpName.ClientID %>").set_value("");
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbFlxClsPlnNme.ClientID %>").set_value("");
                            $find("<%= rdpFlxClsDate.ClientID %>").set_selectedDate("");
                            $find("<%= rdpFlxClsTo.ClientID %>").set_selectedDate("");
                        }
                    }

                    function rcbPlans_OnClientTextChange(sender, args) {
                        var rcbPlans = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans");
                        var rtbFlxClsPlnNme = $find("<%= rtbFlxClsPlnNme.ClientID %>");

                        if (rcbPlans.get_value() == "") {
                            rcbPlans.set_value("");
                            rtbFlxClsPlnNme.set_value("");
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

                    function cvFlxGroup_ClientValidationFunction(sender, args) {
                        var rcbGroup = $find(sender.id.replace("cvFlxGroup", "ucGroupForGrid_rcbGroup"));
                        if (rcbGroup.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function cvFlxPlanNum_ClientValidationFunction(sender, args) {
                        var rcbPlans = $find(sender.id.replace("cvFlxPlanNum", "ucCbPlanSearch_rcbPlans"));
                        if (rcbPlans.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                            args.set_cancel(true);
                        }
                    }

                    //Added by R.Surendar on (11-14-2016) To generate the Report.
                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valFlexClaimsStatusReport")) {
                            args.set_cancel(true);
                        }
                        else {
                            var Group = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                            var rdpFlxClsDate = ($find("<%= rdpFlxClsDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFlxClsDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                            var rdpFlxClsTo = ($find("<%= rdpFlxClsTo.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpFlxClsTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                            $find("<%=ralpFlxClsOut.ClientID%>").show("<%=tb1FlxClsOut.ClientID%>");
                            var format = "";
                            var ParamList = "+P_GRP_ID=" + Group + "+P_START_DATE=" + rdpFlxClsDate + "+P_END_DATE=" + rdpFlxClsTo;
                            if (sender.get_text() == "Print (PDF)") {
                                ParamList = ParamList + "+P_FOR_EXCEL=N";
                                format = "pdf";
                                //Report Conversion
                                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                // If NewTechnolgy and rdf radio buttons are created
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunFlexCloseoutReport(ParamList, format, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("flex_closeout", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("flex_closeout", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunFlexCloseoutReport(ParamList, format, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                            else {
                                ParamList = ParamList + "+P_FOR_EXCEL=Y";
                                format = "xlsx";
                                PageMethods.RunFlexCloseoutReport(ParamList, format, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(returnMsg.split("|")[1]);
                        }
                        $find("<%= ralpFlxClsOut.ClientID %>").hide("<%= tb1FlxClsOut.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpFlxClsOut.ClientID %>").hide("<%= tb1FlxClsOut.ClientID %>");
                        alert(returnMsg.get_message());
                    }
                    function getRadWindow() {
                        var oWindow = null;
                        if (Window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tb1FlxClsOut" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblFlxClsGrp" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                    <asp:CustomValidator ID="cvFlxGroup" runat="server" ControlToValidate="rtbFlxClsGrpName"
                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                        ValidationGroup="valFlexClaimsStatusReport" ClientValidationFunction="cvFlxGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblGroup" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <telerik:RadTextBox ID="rtbFlxClsGrpName" runat="server" Width="250px" ReadOnly="true"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblFlxClsPlan" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />
                                    <asp:CustomValidator ID="cvFlxPlanNum" runat="server" ControlToValidate="rtbFlxClsPlnNme"
                                        Display="Dynamic" Font-Size="12px" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="<br />Please select the Plan"
                                        ValidationGroup="valFlexClaimsStatusReport" ClientValidationFunction="cvFlxPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblPlan" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <telerik:RadTextBox ID="rtbFlxClsPlnNme" runat="server" Width="250px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblFlxClsPerFrm" runat="server" Text="Closeout Period From"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpFlxClsDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                        Width="100px" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000">
                                        <DateInput ID="diFlxClsDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            DisplayDateFormat="MM-dd-yyyy" TabIndex="3">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblFlxClsTo" runat="server" Text="To"></asp:Label>
                                    <telerik:RadDatePicker ID="rdpFlxClsTo" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                        Width="100px" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01/01/3000">
                                        <DateInput ID="diFlxClsTo" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            DisplayDateFormat="MM-dd-yyyy" TabIndex="4">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                            <tr>
                                <td colspan="2" style="padding-left: 150px">
                                    <telerik:RadButton ID="rbFlxClsPrt" runat="server" ToolTip="Enter value for Print"
                                        Text="Print (PDF)" TabIndex="5" ValidationGroup="valFlexClaimsStatusReport" OnClientClicking="rbPrint_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbFlxClsPrtExcel" runat="server" ToolTip="Enter value for Print"
                                        Text="Print (Excel)" TabIndex="6" ValidationGroup="valFlexClaimsStatusReport"
                                        OnClientClicking="rbPrint_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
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
