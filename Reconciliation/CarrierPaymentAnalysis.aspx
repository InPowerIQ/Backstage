<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CarrierPaymentAnalysis.aspx.vb"
    Inherits="Reconciliation_CarrierPaymentAnalysis" %>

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
    <form id="frmCarrierPaymentAnalysis" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPaymentAnalysis" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPaymentAnalysis" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPaymentAnalysis" runat="server">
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

                function rcbGrpNum_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = sender.get_selectedItem().get_value();
                        var rcbcarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                        rcbcarrier.clearSelection();
                        rcbcarrier.get_items().clear();
                        $find("<%= rtbCarrName.ClientID %>").set_value("");
                    }
                }

                function rcbGrp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = "";
                        var rcbcarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                        rcbcarrier.clearSelection();
                        rcbcarrier.get_items().clear();
                        $find("<%= rtbCarrName.ClientID %>").set_value("");
                    }
                }

                function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbCarrName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    }
                }

                function rcbCarrier_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        var rcbcarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                        rcbcarrier.clearSelection();
                        rcbcarrier.get_items().clear();
                        $find("<%= rtbCarrName.ClientID %>").set_value("");
                    }
                }

                function rbprint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgPaySummary")) {
                        args.set_cancel(true);
                    }
                    if (document.getElementById("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").value == "" && document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").value == "") {
                        alert("Please select the Group or Carrier");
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rbprint_OnClientClicked(sender, args) {
                    $find('<%= ralpPaymentAnalysis.ClientID %>').show('<%= tblCarrierPaymentAnalysis.ClientID %>');
                    var GrpId = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                    var CarPtyId = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                    var startdate = $find("<%= rdpstartdate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var enddate = $find("<%= rdpenddate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    var status = $find("<%= rcbstatus.ClientID%>").get_value();
                    var param = "+P_GRP_ID=" + GrpId + "+P_CARRIER_PTY_ID=" + CarPtyId + "+P_BILL_START_DATE=" + startdate + "+P_BILL_END_DATE=" + enddate + "+P_STATUS=" + status;
                    PageMethods.RunCarrierPremiumStatement(param, RunReportSuccess, RunReportFailure);
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= ralpPaymentAnalysis.ClientID%>").hide("<%= tblCarrierPaymentAnalysis.ClientID%>");
                        $find("<%=rbFile.ClientID %>").click();
                    }
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPaymentAnalysis.ClientID%>").hide("<%= tblCarrierPaymentAnalysis.CLientID%>");
                    alert(retval.get_message());
                }  
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCarrierPaymentAnalysis" runat="server">
            <tr>
                <td>
                    <table id="tblPaymentAnalysis" runat="server">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGroup" runat="server" Text="Group "></asp:Label>
                            </td>
                            <td valign="top" width="175px;">
                                <UC:ucReconciliationGroup ID="ucReconciliationGroup" runat="server" />
                            </td>
                            <td valign="top" width="300px;">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblcarrier" runat="server" Text="Carrier"></asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucReconciliationCarrier ID="ucReconciliationCarrier" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbCarrName" runat="server" ReadOnly="true" Width="300px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblstatus" runat="server" Text="Reconciliation Status"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbstatus" runat="server" EmptyMessage="Select" Width="150px"
                                    AllowCustomText="true" TabIndex="3" DataSourceID="sdsStatus" DataTextField="Status"
                                    DataValueField="status" MarkFirstMatch ="true" EnableLoadOnDemand ="true"  ChangeTextOnKeyBoardNavigation ="true" >
                                    <HeaderTemplate>
                                        <asp:Label ID="hdrStatus" runat="server" Text="Status"></asp:Label></HeaderTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                    <asp:SqlDataSource ID="sdsStatus" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT DISTINCT 
                                            Status 
                                        FROM 
                                            bill_reconciliation_hdrs 
                                        ORDER BY 
                                            Status
                                       "></asp:SqlDataSource>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblESCBill" runat="server" Text="ECS Bill Period"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="116px;">
                                <asp:Label ID="lblstartdate" runat="server" Text="Start Date"></asp:Label>
                            </td>
                            <td valign="top" width="177px;">
                                <telerik:RadDatePicker ID="rdpstartdate" runat="server" SkinID="NoBold" Width="151px"
                                    MinDate="01-01-1900" MaxDate="12-31-3000">
                                    <DateInput ID="distartdate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="4">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblstrtdate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvStartdate" runat="server" ControlToValidate="rdpstartdate"
                                    Display="Dynamic" ErrorMessage="<br>Please select Start Date" ForeColor="Red"
                                    ValidationGroup="vgPaySummary"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblenddate" runat="server" Text="End Date"></asp:Label>
                            </td>
                            <td colspan="2" valign="top">
                                <telerik:RadDatePicker ID="rdpenddate" runat="server" SkinID="NoBold" Width="151px"
                                    MinDate="01-01-1900" MaxDate="12-31-3000">
                                    <DateInput ID="dienddate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="5">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEnd" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvEndDate" runat="server" ControlToValidate="rdpenddate"
                                    Display="Dynamic" ErrorMessage="<br>Please select End Date" ForeColor="Red" ValidationGroup="vgPaySummary"></asp:RequiredFieldValidator>
                                <br />
                                <asp:CompareValidator ID="cvendate" runat="server" Text="Invalid date range" ValidationGroup="vgPaySummary"
                                    Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpstartdate" ControlToValidate="rdpenddate"
                                    ForeColor="Red">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td align="center" width="500px;">
                                <telerik:RadButton ID="rbprint" runat="server" Text="Print" ValidationGroup="vgPaySummary"
                                    TabIndex="6" OnClientClicking="rbprint_OnClientClicking" Width="15%" OnClientClicked="rbprint_OnClientClicked"
                                    ToolTip="Enter value for Print">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
