<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillReconciliationSummary.aspx.vb"
    Inherits="Reconciliation_BillReconciliationSummary" %>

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
    <form id="frmBillReconSummary" runat="server">
    <telerik:RadScriptManager ID="rsmBillReconProd" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBillReconProd" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbNotificationReport" runat="server">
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
                }
            }

            function rcbGrp_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrp.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = "";
                    var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                    rcbCarrier.clearSelection();
                    rcbCarrier.get_items().clear();                   
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                }
            }

            function Carrier_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbCarrier.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfPtyId.ClientID %>").value = sender.get_selectedItem().get_value();
                    document.getElementById("<%=ucReconciliationCarrier.ClientID %>_hfGroupID").value = document.getElementById("<%=hfGrpID.ClientID %>").value;
                }
            }

            function Carrier_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyId.ClientID %>").value = "";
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
                if (document.getElementById("<%= hfGrpID.ClientID %>").value == "" && document.getElementById("<%= hfPtyId.ClientID %>").value == "") {
                    alert("Please select the Group Or Carrier");
                    args.set_cancel(true);
                }
            }

            function rbPrint_OnClientClicked(sender, args) {
                $find('<%= ralpBillReconProd.ClientID %>').show('<%= tblBillReconSummary.ClientID%>');
                var groupid = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                var carrierid = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                var startdate = $find("<%= rdpStartDate.ClientID %>").get_selectedDate();
                var endDate = $find("<%= rdpEndDate.ClientID %>").get_selectedDate();
                var status = $find("<%= rcbStatus.ClientID %>").get_value();
                var param = "+P_GRP_ID=" + groupid + "+P_CARRIER_PTY_ID=" + carrierid + "+P_BILL_START_DATE=" + startdate.format("MM-dd-yyyy") + "+P_BILL_END_DATE=" + endDate.format("MM-dd-yyyy") + "+P_BRH_STATUS=" + status;
                wsBackStage.GetReportFileName("carrier_premium_stmt", "PDF", param, RunReportSuccess, RunReportFailure);
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];                   
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[0]);
                    return false;
                }
                $find('<%= ralpBillReconProd.ClientID %>').hide('<%= tblBillReconSummary.ClientID%>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpBillReconProd.ClientID %>').hide('<%= tblBillReconSummary.ClientID%>');
                alert(retval.get_message());
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblBillReconSummary" runat="server">
            <tr>
                <td>
                    <table style="table-layout: fixed">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblGrp" runat="server" Text="Group" Width="130px" Style="height: 19px"></asp:Label>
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
                                            <asp:Label ID="lblCarrier" runat="server" Text="Carrier" Width="130px"></asp:Label>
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
                                            <asp:Label ID="lblRecon" runat="server" Text="Reconciliation Status" Width="130px"></asp:Label>
                                        </td>
                                        <td valign="top" width="160px">
                                            <telerik:RadComboBox ID="rcbStatus" runat="server" Width="150px" TabIndex="3" Filter="StartsWith"
                                                MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbStatus_OnClientKeyPressing"
                                                EmptyMessage="Select" EnableLoadOnDemand="true" DataSourceID="sdsBillReconSummary"
                                                DataTextField="STATUS" DataValueField="STATUS">
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblMemoHdrs" Text="[ ECS Bill Period ]" runat="server"></asp:Label>
                                <table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" style="padding-left: 30px">
                                                        <asp:Label ID="lblStdate" runat="server" Text="Start Date" Width="80px"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="150px">
                                                        <telerik:RadDatePicker ID="rdpStartDate" runat="server" Calendar-ShowRowHeaders="false" MinDate ="01-01-1900" MaxDate ="12-31-3000"
                                                            Width="130px">
                                                            <DateInput ID="diStartDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="4">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblSDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvStartDate" runat="server" ControlToValidate="rdpStartDate"
                                                            Display="Dynamic" ErrorMessage="<br/> Please enter Start Date" ForeColor="Red"
                                                            ValidationGroup="valDate">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="padding-left: 40px">
                                                        <asp:Label ID="lblEndDate" runat="server" Text="End Date" Width="60px"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadDatePicker ID="rdpEndDate" runat="server" Calendar-ShowRowHeaders="false" MinDate ="01-01-1900" MaxDate ="12-31-3000"
                                                            Width="130px">
                                                            <DateInput ID="diEndDate" DateFormat="MM-dd-yyyy" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                TabIndex="5">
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
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td align="center" height="40px" valign="bottom">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" Width="100px" TabIndex="6"
                                    ToolTip="Enter value for Print" ValidationGroup="valDate" OnClientClicking="rbPrint_OnClientClicking"
                                    OnClientClicked="rbPrint_OnClientClicked">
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
                </td>
            </tr>
        </table>
        <asp:SqlDataSource ID="sdsBillReconSummary" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand=" SELECT distinct 
                                brh.status 
                            FROM 
                                bill_reconciliation_hdrs brh 
                            ORDER BY 
                                brh.status
                           "></asp:SqlDataSource>
        <asp:HiddenField ID="hfParam" runat="server" Value="" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
