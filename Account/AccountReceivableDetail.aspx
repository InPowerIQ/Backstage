<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccountReceivableDetail.aspx.vb"
    Inherits="Account_AccountReceivableDetail" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAccRecDet" runat="server">
        <asp:ScriptManager ID="smAccRecDet" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </asp:ScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAccRecDet" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbAccRecDet" runat="server">
            <script type="text/javascript" language="javascript">

                function Page_Load() {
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
                    var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                    var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbGroupName.set_value(grpname);
                    var grp_id = sender.get_selectedItem().get_value();
                    document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        sender.clearSelection();
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

                function ibSearchGroup_OnClientClick(sender) {
                    ucSearchGroup('', 'N');
                    return false;
                }

                function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                    $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                    document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                    var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                    rcbGroup.set_text(grp_num);
                }

                function cbIngnoreUnExpTrans_onkeydown(sender, args) {
                    if (args.keyCode == 13) {
                        if (args.preventDefault)
                            args.preventDefault();
                    }
                    return false;
                }

                function rbBillDetails_OnClientClicked(sender, args) {
                    $find('<%= ralpAccRecDet.ClientID %>').show('<%= divControls.ClientID %>');
                    var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    var p_as_of_date = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate();
                    if (p_as_of_date == null)
                        p_as_of_date = "";
                    else
                        p_as_of_date = p_as_of_date.format("dd-MMM-yyyy");
                    var p_exported_only_flag;
                    if (document.getElementById("<%= cbIngnoreUnExpTrans.ClientID %>").checked)
                        p_exported_only_flag = "Y";
                    else
                        p_exported_only_flag = "N";

                    var p_rep_name;                    
                    if (sender.get_id().toString().indexOf("rbBillDetails") != -1) {                    
                        p_rep_name = "ecs_bills_ar";
                        var param = "+P_as_of_date=" + p_as_of_date + "+P_EXPORTED_ONLY_FLAG=" + p_exported_only_flag + "+P_grp_ID=" + p_grp_id;
                        wsBackStage.GetReportFileName(p_rep_name, "PDF", param, RunReportSuccess, RunReportFailure);
                    }
                    else {                        
                        rdfp_rep_name = "ecs_receipts_ar";
                        trdxp_rep_name = "EcsReceiptsAr";
                        var rdfparam = "+P_as_of_date=" + p_as_of_date + "+P_EXPORTED_ONLY_FLAG=" + p_exported_only_flag + "+P_grp_ID=" + p_grp_id;
                        var trdxparam = "+P_AS_OF_DATE=" + p_as_of_date + "+P_EXPORTED_ONLY_FLAG=" + p_exported_only_flag + "+P_GRP_ID=" + p_grp_id;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunAccountReceivableDetailReport(trdxp_rep_name, trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(rdfp_rep_name, "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(rdfp_rep_name, "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunAccountReceivableDetailReport(trdxp_rep_name, trdxparam, "PDF", RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find('<%= ralpAccRecDet.ClientID %>').hide('<%= divControls.ClientID %>');
                }

                function RunReportFailure(result) {
                    $find('<%= ralpAccRecDet.ClientID %>').hide('<%= divControls.ClientID %>');
                    alert(result.get_message());
                }

                function rbXLBillDetails_OnClientClicked(sender, args) {
                    $find('<%= ralpAccRecDet.ClientID %>').show('<%= divControls.ClientID %>');
                    var report="Bills_ar"
                    var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    var p_as_of_date = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate();
                    if (p_as_of_date == null)
                        p_as_of_date = "";
                    else
                        p_as_of_date = p_as_of_date.format("dd-MMM-yyyy");
                    var p_exported_only_flag;
                    if (document.getElementById("<%= cbIngnoreUnExpTrans.ClientID %>").checked)
                        p_exported_only_flag = "Y";
                    else
                        p_exported_only_flag = "N";

                    var param = "+P_as_of_date=" + p_as_of_date + "+P_EXPORTED_ONLY_FLAG=" + p_exported_only_flag + "+P_grp_ID=" + p_grp_id;
                    PageMethods.RunAccountReceivableDetailReport(report, param, "xlsx", RunReportSuccess, RunReportFailure);
                }

                function rbXLReceiptDetails_OnClientClicked(sender, args) {
                    $find('<%= ralpAccRecDet.ClientID %>').show('<%= divControls.ClientID %>');
                     var report="Receipts_ar"
                    var p_grp_id = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    var p_as_of_date = $find("<%= rdpAsOfDate.ClientID %>").get_selectedDate();
                    if (p_as_of_date == null)
                        p_as_of_date = "";
                    else
                        p_as_of_date = p_as_of_date.format("dd-MMM-yyyy");
                    var p_exported_only_flag;
                    if (document.getElementById("<%= cbIngnoreUnExpTrans.ClientID %>").checked)
                        p_exported_only_flag = "Y";
                    else
                        p_exported_only_flag = "N";

                    var param = "+P_as_of_date=" + p_as_of_date + "+P_EXPORTED_ONLY_FLAG=" + p_exported_only_flag + "+P_grp_ID=" + p_grp_id;
                    PageMethods.RunAccountReceivableDetailReport(report, param, "xlsx",RunReportSuccess, RunReportFailure);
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
        <div id="divControls" runat="server" style="width: 700px;">
            <table style="white-space: nowrap;">
                <tr>
                    <td></td>
                    <td height="30px">
                        <asp:Label ID="lblAsOfDate" runat="server" Text="As Of Date"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                            MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                            Width="100px">
                            <DateInput ID="diAsOfDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="1">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td style="width: 20px;">
                        <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                            ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                        <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                    </td>
                    <td height="30px">
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                    </td>
                    <td width="165px" align="left">
                        <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                    </td>
                    <td>
                        <asp:Label ID="lblGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                        </telerik:RadTextBox>
                    </td>
                </tr>
            </table>
            <table style="white-space: nowrap;">
                <tr>
                    <td width="173px" height="30px"></td>
                    <td>
                        <asp:CheckBox ID="cbIngnoreUnExpTrans" runat="server" TabIndex="3" Checked="false"
                            onkeydown="cbIngnoreUnExpTrans_onkeydown(this,event);" />
                    </td>
                    <td>
                        <asp:Label ID="lblIgnoreTrns" runat="server" Text="Ignore Un-Exported Transactions?"></asp:Label>
                    </td>
                </tr>
            </table>
            <table style="white-space: nowrap;">
                <tr>
                    <td width="100px" height="30px"></td>
                    <td>
                        <telerik:RadButton ID="rbBillDetails" runat="server" Text="Bill Details PDF" TabIndex="4"
                            OnClientClicked="rbBillDetails_OnClientClicked" AutoPostBack="false" Width="100px">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbReceiptDetails" runat="server" Text="Receipt Details PDF"
                            TabIndex="5" OnClientClicked="rbBillDetails_OnClientClicked" AutoPostBack="false"
                            Width="120px">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbXLBillDetails" runat="server" Text="Bill Details Excel"
                            TabIndex="6" AutoPostBack="false" Width="100px" OnClientClicked="rbXLBillDetails_OnClientClicked">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbXLReceiptDetails" runat="server" Text="Receipt Details Excel"
                            TabIndex="7" AutoPostBack="false" Width="120px" OnClientClicked="rbXLReceiptDetails_OnClientClicked">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfReportName" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
