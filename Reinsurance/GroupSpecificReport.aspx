<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupSpecificReport.aspx.vb"
    Inherits="Reinsurance_GroupSpecificReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucReinsuranceReport.ascx" TagName="ucReinsuranceReport"
    TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGrpSpecificReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGroupSpecificReport" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGrpSpecificReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbGrpSpecificReport" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rcbGroupNum_SelectedIndexChanged(sender, args) {                   
                    if (sender.get_selectedItem() != null) {
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rtbGrpName").set_value(args.get_item().get_attributes().getAttribute("name"));
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiIncEffDate").set_value(args.get_item().get_attributes().getAttribute("incurred_effective_date"));
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiIncTermDate").set_value(args.get_item().get_attributes().getAttribute("incurred_term_date"));
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiPaidEffDate").set_value(args.get_item().get_attributes().getAttribute("paid_effective_date"));
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiPaidTermDate").set_value(args.get_item().get_attributes().getAttribute("paid_term_date"));
                        PageMethods.GetCreationDetail(sender.get_value(), GetCreationSuccess, GetCreationFailure);
                    }
                }

                function GetCreationSuccess(retval) {
                    var RunBy = $find("<%= ucReinsuranceReport.ClientID%>" + "_rtbLastRunBy");
                    var RunDate = $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiLastRunDate");
                    if (retval[0] == "SUCCESS") {
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rtbLastRunBy").set_value(retval[1]);
                        $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiLastRunDate").set_value(retval[2]);
                    }
                    else {
                        alert(retval[0]);
                        return false;
                    }
                }

                function GetCreationFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function rbPrint_OnClientClicking(sender, args) {                
                    if (!Page_ClientValidate("valAggregate")) {
                        args.set_cancel(true);
                    }
                    else {
                        var chkRecalucate = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_chkRecalucate").checked;
                        var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                        var RAG_ID = $find("<%= ucReinsuranceReport.ClientID%>" + "_rcbGroupNum").get_value();
                        var rtbSpecific = $find("<%= rtbSpecific.ClientID %>").get_value();

                        if (chkRecalucate == true) {
                            if (RAG_ID == "") {
                                alert("Error : This Reinsurance Agreement type does have any Coverage defined.");
                                args.set_cancel(true);
                            }
                            else {
                                PageMethods.GetCount(RAG_ID, GetCountSuccess, GetCountFailure);
                            }
                        }
                        else {
                            $find("<%= ralpGrpSpecificReport.ClientID%>").show("<%= tblGroupSpecificReport.ClientID%>");
                            var param = "+cg$p_P_TRY_ID=" + TRY_ID + "+cg$p_P_RAG_ID=" + RAG_ID + "+cg$p_P_SPEC_PERCENT=" + rtbSpecific;
                            var paramlist = "+P_TRY_ID=" + TRY_ID + "+P_RAG_ID=" + RAG_ID + "+P_SPEC_PERCENT=" + rtbSpecific;
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunGroupSpecificReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("spec_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("spec_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunGroupSpecificReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }
                            
                        }
                    }
                }

                function GetCountSuccess(retval) {
                    var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                    var RAG_ID = $find("<%= ucReinsuranceReport.ClientID%>" + "_rcbGroupNum").get_value();
                    var AS_OF_DATE = $find("<%= ucReinsuranceReport.ClientID %>" + "_rdpAsOfDate").get_selectedDate();

                    if (retval[0] == "SUCCESS") {
                        if (retval[1] == "0") {
                            alert("Error : This Reinsurance Agreement type does have any Coverage defined.");
                            return false;
                        }
                        else {
                            $find("<%= ralpGrpSpecificReport.ClientID%>").show("<%= tblGroupSpecificReport.ClientID%>");
                            PageMethods.CreateTrans(TRY_ID, RAG_ID, AS_OF_DATE.format("dd-MMM-yyyy"), GetTransSuccess, GetTransFailure);
                        }
                    }
                    else {
                        alert(retval[0]);
                        return false;
                    }
                }

                function GetCountFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function GetTransSuccess(result) {                   
                    if (result == "SUCCESS") {
                        var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                        var RAG_ID = $find("<%= ucReinsuranceReport.ClientID%>" + "_rcbGroupNum").get_value();
                        var rtbSpecific = $find("<%= rtbSpecific.ClientID %>").get_value();

                        var param = "+cg$p_P_TRY_ID=" + TRY_ID + "+cg$p_P_RAG_ID=" + RAG_ID + "+cg$p_P_SPEC_PERCENT=" + rtbSpecific;
                        var paramlist = "+P_TRY_ID=" + TRY_ID + "+P_RAG_ID=" + RAG_ID + "+P_SPEC_PERCENT=" + rtbSpecific;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunGroupSpecificReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("spec_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("spec_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunGroupSpecificReport(paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else {
                        $find("<%= ralpGrpSpecificReport.ClientID%>").hide("<%= tblGroupSpecificReport.ClientID%>");
                        alert(result);
                        return false;
                    }
                }

                function GetTransFailure(result) {
                    $find("<%= ralpGrpSpecificReport.ClientID%>").hide("<%= tblGroupSpecificReport.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        document.getElementById('<%= rbFile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpGrpSpecificReport.ClientID%>").hide("<%= tblGroupSpecificReport.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpGrpSpecificReport.ClientID%>").hide("<%= tblGroupSpecificReport.ClientID%>");
                    alert(retval.get_message());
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
        <table id="tblGroupSpecificReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <uc:ucReinsuranceReport ID="ucReinsuranceReport" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="width: 136px; padding-left: 10px">
                                <asp:Label ID="lblSpecific" runat="server" Text="% of Specific"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbSpecific" runat="server" Width="100px" Style="text-align: right"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblReqSpecific" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvSpecific" runat="server" ControlToValidate="rtbSpecific"
                                    ErrorMessage="Please enter % of Specific" Display="Dynamic" ForeColor="Red" ValidationGroup="valAggregate"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Re-calculate and then Run the Report"
                                    OnClientClicking="rbPrint_OnClientClicking" TabIndex="6" ValidationGroup="valAggregate"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:Button ID="rbFile" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />  
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
