<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CancelApprovedPMInvoice.aspx.vb" Inherits="Support_CancelApprovedPMInvoice" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCancelInvoice" runat="server">
        <div>
        </div>
        <telerik:RadScriptManager ID="rsmCancelInvoice" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCancelInvoice" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCancelInvoice" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblInvoice">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblInvoice" LoadingPanelID="ralpCancelInvoice" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCancelInvoice" runat="server">
            <script>
                var alertFlag = "N";

                function pageload() {

                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbGroupWithHC_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "N") {
                                alertFlag = "Y";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "N") {
                                    alertFlag = "Y";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                // when the tab select
                function rcbGroupWithHC_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                // Group Combobox Starts
                function rcbGroupWithHC_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroupWithHC_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("grp_id");
                        document.getElementById("<%= hfHcId.ClientID %>").value = args.get_item().get_attributes().getAttribute("hcID");
                        $find("<%= rcbHealthCenter.ClientID %>").clearSelection();
                        $find("<%= rcbHealthCenter.ClientID %>").get_items().clear();
                        $find("rcbHealthCenter").set_value(args.get_item().get_attributes().getAttribute("hcID"));
                        $find("rcbHealthCenter").set_text(sender.get_selectedItem().get_attributes().getAttribute("HCName"));
                    }
                }

                function rcbGroupWithHC_OnClientdropDownClosed(sender, args) {
                    var rcbInvoiceName = $find("<%= rcbInvoiceName.ClientID %>");
                    var rcbHealthCenter = $find("<%= rcbHealthCenter.ClientID %>");
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                        document.getElementById("<%= hfHcId.ClientID %>").value = "";
                        rcbHealthCenter.clearSelection();
                        rcbHealthCenter.get_items().clear();
                        rcbHealthCenter.set_value("");
                    }
                    rcbInvoiceName.clearSelection();
                    rcbInvoiceName.get_items().clear();
                    rcbInvoiceName.set_value("");

                    $find("<%= rtbInvAmt.ClientID %>").set_value("");
                    $find("<%= rtbChkAmt.ClientID %>").set_value("");
                    $find("<%= rtbChkNo.ClientID %>").set_value("");
                    $find("<%= rtbReason.ClientID %>").set_value("");
                }

                // Group Combobox Ends

                // HealthCenter Combobox Starts
                function rcbHealthCenter_OnClientDropDownOpening(sender, args) {                          
                    if ($find("<%= rcbGroupWithHC.ClientID %>").get_value() == "") {
                        alert("Please select Group");
                        args.set_cancel(true);
                    }
                }

                function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["GrpID"] =  document.getElementById("<%= hfGrpId.ClientID %>").value;
                }

                function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        document.getElementById("<%= hfHcId.ClientID %>").value = sender.get_value();
                        $find("<%= rcbInvoiceName.ClientID %>").clearSelection();
                        $find("<%= rcbInvoiceName.ClientID %>").clearItems();
                        $find("<%= rtbInvAmt.ClientID %>").set_value("");
                        $find("<%= rtbChkAmt.ClientID %>").set_value("");
                        $find("<%= rtbChkNo.ClientID %>").set_value("");
                        $find("<%= rtbReason.ClientID %>").set_value("");
                    }
                }

                function rcbHealthCenter_OnClientdropDownClosed(sender, args) {
                    var rcbInvoiceName = $find("<%= rcbInvoiceName.ClientID %>");
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfHcId.ClientID %>").value = "" ;
                        rcbInvoiceName.clearSelection();
                        rcbInvoiceName.get_items().clear();
                        rcbInvoiceName.set_value("");
                        $find("<%= rtbInvAmt.ClientID %>").set_value("");
                        $find("<%= rtbChkAmt.ClientID %>").set_value("");
                        $find("<%= rtbChkNo.ClientID %>").set_value("");
                        $find("<%= rtbReason.ClientID %>").set_value("");
                    }
                    else {
                        if (sender.get_highlightedItem() != null) {
                            document.getElementById("<%= hfHcId.ClientID %>").value = sender.get_value();
                        }
                    }
                }
                // HealthCenter Combobox Ends

                // Invoice Combobox Starts
                function rcbInvoiceName_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rcbGroupWithHC.ClientID %>").get_value() == "") {
                        alert("Please select Health Center");
                        args.set_cancel(true);
                    }
                }

                function rcbInvoiceName_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["hcID"] =  document.getElementById("<%= hfHcId.ClientID %>").value;
                }

                function rcbInvoiceName_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        $find("rtbInvAmt").set_value(args.get_item().get_attributes().getAttribute("InvAmount"));
                        $find("rtbChkAmt").set_value(args.get_item().get_attributes().getAttribute("ChkAmount"));
                        $find("rtbChkNo").set_value(args.get_item().get_attributes().getAttribute("ChkNo"));
                    }
                }

                function rcbInvoiceName_OnClientdropDownClosed(sender, args) {
                    if (sender.get_highlightedItem() == null) {
                        $find("<%= rtbInvAmt.ClientID %>").set_value("");
                        $find("<%= rtbChkAmt.ClientID %>").set_value("");
                        $find("<%= rtbChkNo.ClientID %>").set_value("");
                        $find("<%= rtbReason.ClientID %>").set_value("");
                    }
                }
                // Invoice ComboBox Ends

                // CancelInvoice Button
                function rbCancel_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCancelInvoice")) {
                        args.set_cancel(true);
                    }
                    else if ($find("<%= rcbInvoiceName.ClientID %>").get_value() == "") {
                        alert("Invalid Invoice");
                        args.set_cancel(true);
                    }

                    else {
                        if (!confirm("Are you sure you want to cancel this Invoice?"))
                            args.set_cancel(true);
                     
                    }                    
                }


            </script>
        </telerik:RadScriptBlock>
        <table id="tblInvoice" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="vertical-align: top; width: 100px">
                                <asp:Label ID="lblGrp" Text="Group" runat="server"></asp:Label>
                            </td>
                            <td style="vertical-align: top; width: 270px">
                                <telerik:RadComboBox ID="rcbGroupWithHC" runat="server" Width="250px" Filter="Contains" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select"
                                    HighlightTemplatedItems="true" MarkFirstMatch="true" EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="620px" AppendDataBoundItems="true"
                                    OnClientSelectedIndexChanged="rcbGroupWithHC_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbGroupWithHC_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested" OnClientKeyPressing="rcbGroupWithHC_OnClientKeyPressing"
                                    OnClientDropDownClosed="rcbGroupWithHC_OnClientdropDownClosed" DataTextField="grp_num" >
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="text-align: left; width: 80px;">
                                                    <asp:Label ID="lblGrpNumber" runat="server" Text="Group #">
                                                    </asp:Label>
                                                </td>
                                                <td style="text-align: left; width: 250px;">
                                                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name">
                                                    </asp:Label>
                                                </td>
                                                <td style="text-align: left; width: 250px;">
                                                    <asp:Label ID="lblHCName" runat="server" Text="Health Center">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 80px;">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top" style="width: 250px; white-space: normal;">
                                                    #= Attributes.GrpName #
                                                </td>
                                                <td align="left" valign="top" style="width: 280px; white-space: normal;">
                                                    #= Attributes.HCName #
                                                </td>
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="CancelApprovedPMInvoice.aspx" Method="BindGroup">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblSelectGroup" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvGroupWithHC" runat="server" ErrorMessage="<br/>Please select Group"
                                    ForeColor="Red" ControlToValidate="rcbGroupWithHC" Display="Dynamic" ValidationGroup="vgCancelInvoice"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td style="vertical-align: top; width: 80px;">
                                <asp:Label ID="lblHealthCenter" runat="server" Text="Health Center" Width="80px"></asp:Label>
                            </td>
                            <td style="vertical-align: top;">
                                <telerik:RadComboBox ID="rcbHealthCenter" runat="server" Width="270px" ChangeTextOnKeyBoardNavigation="true"
                                    EmptyMessage="Select" EnableLoadOnDemand="true" AutoPostBack="false" DropDownWidth="270px" AppendDataBoundItems="false"
                                    OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting" OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested"
                                    OnClientSelectedIndexChanged="rcbHealthCenter_OnClientSelectedIndexChanged" DataValueField="hc_id" DataTextField="hc_name"
                                    OnClientDropDownOpening="rcbHealthCenter_OnClientDropDownOpening" OnClientDropDownClosed="rcbHealthCenter_OnClientdropDownClosed"
                                    OnClientKeyPressing="rcbGroupWithHC_OnClientKeyPressing">
                                    <WebServiceSettings Path="CancelApprovedPMInvoice.aspx" Method="BindHealthCenter">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblSelectHC" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvHealthCenter" runat="server" ErrorMessage="<br/>Please select Health Center"
                                    ForeColor="Red" ControlToValidate="rcbHealthCenter" Display="Dynamic" ValidationGroup="vgCancelInvoice"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="vertical-align: top; width: 100px">
                                <asp:Label ID="lblInvoice" runat="server" Text="Invoice #"></asp:Label>
                            </td>
                            <td style="vertical-align: top;">
                                <telerik:RadComboBox ID="rcbInvoiceName" runat="server" Width="250px" Filter="Contains" ChangeTextOnKeyBoardNavigation="true"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" EnableLoadOnDemand="true" AutoPostBack="false" EmptyMessage="Select"
                                    DropDownWidth="730px" AppendDataBoundItems="true" OnClientItemsRequesting="rcbInvoiceName_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbInvoiceName_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcbGroupWithHC_OnClientKeyPressing" OnClientDropDownOpening="rcbInvoiceName_OnClientDropDownOpening"
                                    DataValueField="pm_inv_id" DataTextField="pm_inv_id" OnClientDropDownClosed="rcbInvoiceName_OnClientdropDownClosed">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 70px; text-align: right;">
                                                    <asp:Label ID="lblInvHdr" runat="server" Text="Invoice #"></asp:Label>
                                                </td>
                                                <td style="width: 100px; text-align: center;">
                                                    <asp:Label ID="lblInvDte" runat="server" Text="Date"></asp:Label>
                                                </td>
                                                <td style="width: 100px; text-align: left;">
                                                    <asp:Label ID="lblInvStat" runat="server" Text="Status"></asp:Label>
                                                </td>
                                                <td style="width: 80px; text-align: left;">
                                                    <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                                </td>
                                                <td style="width: 90px; text-align: right; padding-right: 30px;">
                                                    <asp:Label ID="lblAmt" runat="server" Text="Invoice Amt"></asp:Label>
                                                </td>
                                                <td style="width: 80px; text-align: left;">
                                                    <asp:Label ID="lblChkNoHdr" runat="server" Text="Check #"></asp:Label>
                                                </td>
                                                <td style="width: 120px; text-align: right;">
                                                    <asp:Label ID="lblChkAmtHdr" runat="server" Text="Check Amt"></asp:Label>
                                                </td>

                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="text-align:right; vertical-align:top; width: 70px; ">
                                                    #= Text #
                                                </td>
                                                <td style="text-align:center; vertical-align:top; width: 100px; ">
                                                    #= Attributes.InvDate #
                                                </td>
                                                <td style="text-align:left; vertical-align:top; width: 100px; ">
                                                    #= Attributes.InvStatus #
                                                </td>
                                                <td style=" text-align:left; vertical-align:top; width: 80px; ">
                                                    #= Attributes.InvType #
                                                </td>
                                                <td style="text-align:right; vertical-align:top; width: 90px; padding-right:30px;">
                                                    #= Attributes.InvAmount #
                                                </td>
                                                <td style="text-align:left; vertical-align:top; width: 80px;">
                                                    #= Attributes.ChkNo #
                                                </td>
                                                <td style="text-align:right; vertical-align:top; width: 120px;">
                                                    #= Attributes.ChkAmount #
                                                </td>                                    
                                            </tr>
                                       </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="CancelApprovedPMInvoice.aspx" Method="BindInvoices"></WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblShowInvoice" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvInvoiceName" runat="server" ErrorMessage="<br/>Please select Invoice"
                                    ForeColor="Red" ControlToValidate="rcbInvoiceName" Display="Dynamic" ValidationGroup="vgCancelInvoice"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="vertical-align: top; width: 100px">
                                <asp:Label ID="lblInvoiceAmt" runat="server" Text="Invoice Amount"></asp:Label>
                            </td>
                            <td style="vertical-align: top; width: 140px">
                                <telerik:RadTextBox ID="rtbInvAmt" runat="server" Width="120px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                </telerik:RadTextBox>
                            </td>
                            <td style="vertical-align: top;">
                                <asp:Label ID="lblChkNum" runat="server" Text="Check #" Width="50px"></asp:Label>
                            </td>
                            <td style="vertical-align: top; width: 140px;">
                                <telerik:RadTextBox ID="rtbChkNo" runat="server" Width="120px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td style="vertical-align: top; width: 90px;">
                                <asp:Label ID="lblChkAmt" runat="server" Text="Check Amount" Width="90px"></asp:Label>
                            </td>
                            <td style="vertical-align: top; width: 130px;">
                                <telerik:RadTextBox ID="rtbChkAmt" runat="server" Width="120px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 100px; vertical-align: top;">
                                <asp:Label ID="lblReason" runat="server" Text="Reason"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbReason" runat="server" MaxLength="80" Width="630px">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblReasonRFV" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvReason" runat="server" ErrorMessage="<br/>Please enter Reason"
                                    ForeColor="Red" ControlToValidate="rtbReason" Display="Dynamic" ValidationGroup="vgCancelInvoice"
                                    Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="text-align: center" colspan="6">
                    <br />
                    <telerik:RadButton ID="rbCancelInvoice" runat="server" AutoPostBack="true" Text="Cancel Invoice" OnClientClicking="rbCancel_OnClientClicking"
                        ValidationGroup="vgCancelInvoice" Width="100px ">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGrpId" runat="server" />
                    <asp:HiddenField ID="hfHcId" runat="server" />
                </td>
            </tr>            
        </table>
    </form>
</body>
</html>
