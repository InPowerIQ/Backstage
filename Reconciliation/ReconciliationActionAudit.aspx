<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconciliationActionAudit.aspx.vb"
    Inherits="Reconciliation_ReconciliationActionAudit" %>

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
    <form id="frmReconActionAudit" runat="server">
    <telerik:RadScriptManager ID="rsmReconAuditAction" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpReconActionAudit" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbReconActionAudit" runat="server">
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

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGrp.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = sender.get_value();
                    var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                    rcbCarrier.clearSelection();
                    rcbCarrier.get_items().clear();
                    rcbCarrier.commitChanges();
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrp.ClientID %>").set_value("");
                    document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = "";
                    var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                    rcbCarrier.clearSelection();
                    rcbCarrier.get_items().clear();
                    rcbCarrier.commitChanges();
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                }
            }

            function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbCarrier.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                }
            }

            function rcbCarrier_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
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

            function rbPrint_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("valDate")) {
                    args.set_cancel(true);
                }
            }
            // Changes made by Siva Parvathy S on 10-Aug-2020 - To change the report calling method
            function rbPrint_OnClientClicked(sender, args) {
                $find('<%= ralpReconActionAudit.ClientID %>').show('<%= tblReconActionAudit.ClientID %>');
                var GroupId = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                var CarrierPtyId = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                var SSN = $find("<%= rtbSSN.ClientID %>").get_value().toUpperCase();
                var P_BILL_START_DATE = "";
                var P_BILL_END_DATE = "";
                if ($find("<%= rdpStartDate.ClientID %>").get_selectedDate() != null) {
                    var BillStartDate = $find("<%= rdpStartDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    P_BILL_START_DATE = $find("<%= rdpStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                if ($find("<%= rdpEndDate.ClientID %>").get_selectedDate() != null) {
                    var BillEndDate = $find("<%= rdpEndDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    P_BILL_END_DATE = $find("<%= rdpEndDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                }
                var paramlist = "+P_GRP_ID=" + GroupId + "+P_CARRIER_PTY_ID=" + CarrierPtyId + "+P_BILL_START_DATE=" + P_BILL_START_DATE + "+P_BILL_END_DATE=" + P_BILL_END_DATE + "+P_SSN=" + SSN;

                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.CallTRDXStoredProcedure(GroupId, CarrierPtyId, BillStartDate, BillEndDate, SSN, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("carrier_bill_recon_action_audit", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("carrier_bill_recon_action_audit", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.CallTRDXStoredProcedure(GroupId, CarrierPtyId, BillStartDate, BillEndDate, SSN, RunReportSuccess, RunReportFailure);
                    }
                }
            }

            function RunReportSuccess(retVal) {
                if (retVal.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retVal);
                }
                $find('<%= ralpReconActionAudit.ClientID %>').hide('<%= tblReconActionAudit.ClientID %>');
            }

            function RunReportFailure(result) {
                $find('<%= ralpReconActionAudit.ClientID %>').hide('<%= tblReconActionAudit.ClientID %>');
                alert(result.get_message());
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
    <div>
        <table id="tblReconActionAudit" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblMand" runat="server" Text="Mandatory Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="padding-left: 20px">
                                <asp:Label ID="lblStartDate" runat="server" Text="ECS Bill Start Date"></asp:Label>
                            </td>
                            <td valign="top" width="150px">
                                <telerik:RadDatePicker ID="rdpStartDate" runat="server" Width="115px">
                                    <DateInput ID="diStartDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="1" MaxDate="01-01-3000" MinDate="01-01-1900">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblSDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvStartDate" runat="server" ControlToValidate="rdpStartDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please select Start Date" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="padding-left: 40px">
                                <asp:Label ID="lblEndDate" runat="server" Text="End Date" Width="60px"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpEndDate" runat="server" Width="115px">
                                    <DateInput ID="diEndDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2" MaxDate="01-01-3000" MinDate="01-01-1900">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvEndDate" runat="server" ControlToValidate="rdpEndDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please select End Date" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpEndDate"
                                    ForeColor="Red" Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpStartDate"
                                    ErrorMessage="<br/> Invalid date range" ValidationGroup="valDate">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="width: 120px">
                    <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="padding-left: 20px">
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
                            <td valign="top" style="padding-left: 20px">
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
                            <td valign="top" style="padding-left: 20px">
                                <asp:Label ID="lblSSN" runat="server" Text="Employee SSN" Width="110px">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbSSN" runat="server" Width="100px" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="7" ToolTip="Enter value for Print"
                        ValidationGroup="valDate" Font-Bold="true" OnClientClicked="rbPrint_OnClientClicked"
                        OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfReportName" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
