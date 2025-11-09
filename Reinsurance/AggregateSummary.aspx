<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AggregateSummary.aspx.vb"
    Inherits="Reinsurance_AggregateSummary" %>

<%@ Register Src="~/Tools/ucReinsuranceReport.ascx" TagName="ucReinsuranceReport"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAggSumm" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAggSumm" runat="server" EnablePageMethods="true"
                AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpAggSumm" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbReinsReport" runat="server">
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

                    function rcbGroupNum_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= ucReinsuranceReport.ClientID%>" + "_rtbGrpName").set_value(args.get_item().get_attributes().getAttribute("name"));
                            $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiIncEffDate").set_value(args.get_item().get_attributes().getAttribute("incurred_effective_date"));
                            $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiIncTermDate").set_value(args.get_item().get_attributes().getAttribute("incurred_term_date"));
                            $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiPaidEffDate").set_value(args.get_item().get_attributes().getAttribute("paid_effective_date"));
                            $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiPaidTermDate").set_value(args.get_item().get_attributes().getAttribute("paid_term_date"));
                            var Rag_id = sender.get_selectedItem().get_value();
                            document.getElementById("<%= ucReinsuranceReport.ClientID%>" + "_hfRagID").value = Rag_id;
                            PageMethods.GetCreationDetail(Rag_id, GetCreationSuccess, GetCreationFailure);
                        }
                    }

                    function GetCreationSuccess(retval) {
                        var RunBy = $find("<%= ucReinsuranceReport.ClientID%>" + "_rtbLastRunBy");
                        var RunDate = $find("<%= ucReinsuranceReport.ClientID%>" + "_rdiLastRunDate");
                        if (retval[0] == "SUCCESS") {
                            RunBy.set_value(retval[1]);
                            RunDate.set_value(retval[2]);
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

                    function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valAggregate")) {
                            args.set_cancel(true);
                        }
                        else {
                            var chkRecalucate = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_chkRecalucate").checked;
                            var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                            var RAG_ID = document.getElementById("<%= ucReinsuranceReport.ClientID%>" + "_hfRagID").value;
                            var AS_OF_DATE = $find("<%= ucReinsuranceReport.ClientID %>" + "_rdpAsOfDate").get_selectedDate();

                            if (TRY_ID == "" || $find("<%= ucReinsuranceReport.ClientID %>" + "_rcbGroupNum").get_value() == "") {       // Added by ArunPrasad on 08-18-2020
                                alert("Please select Carrier Name and Group Num");
                                args.set_cancel(true);
                            }
                            else {
                                if (chkRecalucate == true) {
                                    if (RAG_ID == "") {
                                        alert("Error : This Reinsurance Agreement type does have any Coverage defined.");
                                        args.set_cancel(true);
                                    }
                                    else {
                                        PageMethods.GetCount(RAG_ID, GetAttSuccess, GetAlertFailure);
                                    }
                                }
                                else {
                                    $find("<%= ralpAggSumm.ClientID%>").show("<%= tblAggSumm.ClientID%>");
                                var param = "+cg$p_P_TRY_ID=" + TRY_ID + "+cg$p_P_RAG_ID=" + RAG_ID + "+cg$p_p_as_of_date=" + AS_OF_DATE.format("dd-MMM-yyyy");
                                var paramTrdx = "+P_TRY_ID=" + TRY_ID + "+P_RAG_ID=" + RAG_ID + "+P_AS_OF_DATE=" + AS_OF_DATE.format("MM-dd-yyyy");
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunAggSumm(paramTrdx, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("agg_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("agg_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunAggSumm(paramTrdx, RunReportSuccess, RunReportFailure);
                                    }
                                }
                            }
                        }
                    }
                }

                function GetAttSuccess(retval) {
                    var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                    var RAG_ID = document.getElementById("<%= ucReinsuranceReport.ClientID%>" + "_hfRagID").value;
                    var AS_OF_DATE = $find("<%= ucReinsuranceReport.ClientID %>" + "_rdpAsOfDate").get_selectedDate();
                    if (retval[0] == "SUCCESS") {
                        if (retval[1] == "0") {
                            alert("Error : This Reinsurance Agreement type does have any Coverage defined.");
                            return false;
                        }
                        else {
                            $find("<%= ralpAggSumm.ClientID%>").show("<%= tblAggSumm.ClientID%>");
                            PageMethods.CreateTrans(TRY_ID, RAG_ID, AS_OF_DATE.format("dd-MMM-yyyy"), GetTransSuccess, GetTransFailure);
                        }
                    }
                    else {
                        alert(retval[0]);
                        return false;
                    }
                }

                function GetAlertFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function GetTransSuccess(result) {
                    if (result == "SUCCESS") {
                        var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                        var RAG_ID = document.getElementById("<%= ucReinsuranceReport.ClientID%>" + "_hfRagID").value;
                        var AS_OF_DATE = $find("<%= ucReinsuranceReport.ClientID %>" + "_rdpAsOfDate").get_selectedDate();
                        var param = "+cg$p_P_TRY_ID=" + TRY_ID + "+cg$p_P_RAG_ID=" + RAG_ID + "+cg$p_p_as_of_date=" + AS_OF_DATE.format("dd-MMM-yyyy");
                        var paramTrdx = "+P_TRY_ID=" + TRY_ID + "+P_RAG_ID=" + RAG_ID + "+P_AS_OF_DATE=" + AS_OF_DATE.format("MM-dd-yyyy");
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunAggSumm(paramTrdx, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("agg_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("agg_summ", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunAggSumm(paramTrdx, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    else {
                        $find("<%= ralpAggSumm.ClientID%>").hide("<%= tblAggSumm.ClientID%>");
                        alert(result);
                        return false;
                    }
                }

                function GetTransFailure(result) {
                    $find("<%= ralpAggSumm.ClientID%>").hide("<%= tblAggSumm.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        document.getElementById('<%= rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                        $find("<%= ralpAggSumm.ClientID%>").hide("<%= tblAggSumm.ClientID%>");
                        return false;
                    }
                    $find("<%= ralpAggSumm.ClientID%>").hide("<%= tblAggSumm.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpAggSumm.ClientID%>").hide("<%= tblAggSumm.ClientID%>");
                    alert(retval.get_message());
                }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblAggSumm" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <uc:ucReinsuranceReport ID="ucReinsuranceReport" runat="server" />
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="valAggregate"
                                        TabIndex="5" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking"
                                        ToolTip="Re-calculate and then Run the Report">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <asp:HiddenField ID="hfParam" runat="server" />
                            <asp:Button ID="rbfile" runat="server" Style="display: none;" />
                        </table>
                    </td>
                    <td>
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
