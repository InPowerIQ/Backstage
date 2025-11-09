<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ListofBills.aspx.vb" Inherits="Reconciliation_ListofBills" %>

<%@ Register Src="~/Tools/ucReconciliationGroup.ascx" TagName="ucReconciliationGroup"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReconciliationCarrier.ascx" TagName="ucReconciliationCarrier"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmListofBills" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmBodyAreaInjury" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpListofBills" runat="server" BackgroundPosition="Center"
                IsSticky="false">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbDebitMemo" runat="server">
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

                    function Group_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGrp.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                            var grp_id = sender.get_selectedItem().get_value();
                            document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                            document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = grp_id;
                            var combo = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                            combo.clearSelection();
                            combo.get_items().clear();
                            $find("<%= rtbCarrier.ClientID %>").set_value("");
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrp.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                            document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = "";
                            var combo = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                            combo.clearSelection();
                            combo.get_items().clear();
                            $find("<%= rtbCarrier.ClientID %>").set_value("");
                        }
                    }

                    function Carrier_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbCarrier.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                            var pty_id = sender.get_selectedItem().get_value();
                            document.getElementById("<%= hfPtyId.ClientID %>").value = pty_id;
                            document.getElementById("<%=ucReconciliationCarrier.ClientID %>_hfGroupID").value = document.getElementById("<%=hfGrpID.ClientID %>").value;
                        }
                    }

                    function Carrier_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbCarrier.ClientID %>").set_value("");
                            document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                        }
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

                    function rbPrint_OnClientClicked(sender, args) {
                        $find('<%= ralpListofBills.ClientID %>').show('<%= tblListofBills.ClientID %>');
                        var groupid = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                        var carrierid = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                        var ECSBillDate = $find("<%= rdpEcsBillDate.ClientID %>").get_selectedDate();
                        if (ECSBillDate == null) {
                            ECSBillDate = "";
                        }
                        else {
                            ECSBillDate = $find("<%= rdpEcsBillDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        var param = "+P_GRP_ID=" + groupid + "+P_CARRIER_PTY_ID=" + carrierid + "+P_ECS_BILL_DATE=" + ECSBillDate;
                        // Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunBillReconApprList(param, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call  
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("bill_recon_appr_list", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("bill_recon_appr_list", "PDF", param, RunReportSuccess, RunReportFailure);
                                // To Call  rdf report
                            }
                            else {
                                PageMethods.RunBillReconApprList(param, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
                            }
                        }
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find('<%= ralpListofBills.ClientID %>').hide('<%= tblListofBills.ClientID%>');
                            $find("<%= rbFile.ClientID %>").click();
                        }
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpListofBills.ClientID %>').hide('<%= tblListofBills.ClientID%>');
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
            <table id="tblListofBills" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblGrp" runat="server" Text="Group" Width="110px"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucReconciliationGroup ID="ucReconciliationGroup" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbGrp" runat="server" ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblCarrier" runat="server" Text="Carrier" Width="110px"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucReconciliationCarrier ID="ucReconciliationCarrier" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbCarrier" runat="server" ReadOnly="true" Width="300px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblBillDate" runat="server" Text="ECS Bill Date"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpEcsBillDate" runat="server" SkinID="NoBold" Width="130px">
                                        <DateInput ID="diBilldate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td align="center" width="505px">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="4" OnClientClicked="rbPrint_OnClientClicked"
                            ToolTip="Enter value for Print">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfPtyId" runat="server" />
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
