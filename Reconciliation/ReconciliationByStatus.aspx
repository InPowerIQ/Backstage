<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconciliationByStatus.aspx.vb"
    Inherits="Reconciliation_ReconciliationByStatus" %>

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
    <form id="frmReconciliationByStatus" runat="server">
    <telerik:RadScriptManager ID="rsmReconcByStatus" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpReconcByStatus" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbReconcByStatus" runat="server">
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
                    document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = sender.get_selectedItem().get_value();
                    var carrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                    carrier.clearSelection();
                    carrier.get_items().clear();
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                }
            }
            function Group_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrp.ClientID %>").set_value("");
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
                }
            }

            function Carrier_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                }
            }

            function rcbStatus_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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
                else {
                    $find('<%= ralpReconcByStatus.ClientID %>').show('<%= tblReconciliationByStatus.ClientID %>');
                    var rcbGroup = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                    var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                    var startDate = $find("<%= rdpStartDate.ClientID %>").get_selectedDate();
                    var endDate = $find("<%= rdpEndDate.ClientID %>").get_selectedDate();
                    var rcbStatus = $find("<%= rcbStatus.ClientID %>").get_value();
                    var param = "+P_GRP_ID=" + rcbGroup + "+P_CARRIER_PTY_ID=" + rcbCarrier + "+P_BILL_START_DATE=" + startDate.format("MM-dd-yyyy") + "+P_BILL_END_DATE=" + endDate.format("MM-dd-yyyy") + "+P_BRH_STATUS=" + rcbStatus;
                    
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunReconciliationByStatusReport(param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("bill_reconciliation_by_status", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("bill_reconciliation_by_status", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunReconciliationByStatusReport(param, RunReportSuccess, RunReportFailure);
                        }
                    }
                }                
            }
            
            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%= ralpReconcByStatus.ClientID %>').hide('<%= tblReconciliationByStatus.ClientID %>');
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    $find('<%= ralpReconcByStatus.ClientID %>').hide('<%= tblReconciliationByStatus.ClientID %>');
                    alert(retval.split("|")[1]);
                }
            }

            function RunReportFailure(retval) {
                $find('<%= ralpReconcByStatus.ClientID %>').hide('<%= tblReconciliationByStatus.ClientID %>');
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
    <div>
        <table id="tblReconciliationByStatus" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:Label ID="lblMandParam" Text=" Mandatory Parameters" runat="server"></asp:Label>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblStdate" runat="server" Text="ECS Bill Start Date" Width="106px"></asp:Label>
                            </td>
                            <td valign="top" width="130px">
                                <telerik:RadDatePicker ID="rdpStartDate" runat="server" Calendar-ShowRowHeaders="false"
                                    MinDate="01-01-1900" MaxDate="12-31-3000" Width="100px">
                                    <DateInput ID="diStartDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="1">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblSDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvStartDate" runat="server" ControlToValidate="rdpStartDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter Start Date" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblEndDate" runat="server" Text="End Date" Width="60px"></asp:Label>
                            </td>
                            <td valign="top" width="130px">
                                <telerik:RadDatePicker ID="rdpEndDate" runat="server" Calendar-ShowRowHeaders="false"
                                    MinDate="01-01-1900" MaxDate="12-31-3000" Width="100px">
                                    <DateInput ID="diEndDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="2">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvEndDate" runat="server" ControlToValidate="rdpEndDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter End Date" ForeColor="Red"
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
                <td>
                    <asp:Label ID="lbloptionalparam" Text="Optional Parameters" runat="server"></asp:Label>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGrp" runat="server" Text="Group" Width="60px"></asp:Label>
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
                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier" Width="60px"></asp:Label>
                            </td>
                            <td>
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
                                <asp:Label ID="lblRecon" runat="server" Text="Status" Width="60px"></asp:Label>
                            </td>
                            <td valign="top" width="160px">
                                <telerik:RadComboBox ID="rcbStatus" runat="server" Width="150px" TabIndex="5" Filter="StartsWith"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbStatus_OnClientKeyPressing"
                                    EmptyMessage="Select" EnableLoadOnDemand="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="NEW" Value ="NEW" />
                                        <telerik:RadComboBoxItem runat="server" Text="APPROVED"  Value="APPROVED"/>
                                        <telerik:RadComboBoxItem runat="server" Text="PAID" Value ="PAID" />
                                        <telerik:RadComboBoxItem runat="server" Text="RECONCILED"  Value ="RECONCILED"/>
                                        <telerik:RadComboBoxItem runat="server" Text="CANCEL" Value ="CANCEL" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td align="center" height="40px" valign="bottom">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" Width="100px" TabIndex="6"
                        ValidationGroup="valDate" ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
