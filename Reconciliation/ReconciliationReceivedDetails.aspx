<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconciliationReceivedDetails.aspx.vb"
    Inherits="Reconciliation_ReconciliationReceivedDetails" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmReconReceivedDetails" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpReconReceivedDetails" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmReconReceivedDetails" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbReconReceivedDetails" runat="server">
            <script type="text/jscript" language="javascript">
                var alertFlag = "YES";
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode) == "9" || (args.get_domEvent().keyCode) == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    var ECSBillDate = "";
                    args.get_context()["matchStr"] = sender.get_text();
                    if ($find("<%= rdpECSBillDate.ClientID%>").get_selectedDate() != null) {
                        ECSBillDate = $find("<%= rdpECSBillDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");
                    }
                    args.get_context()["ReconciliationReceivedDetails"] = ECSBillDate;
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        var rcbCarrier = $find("<%= rcbCarrier.ClientID %>");
                        rcbCarrier.clearSelection();
                        rcbCarrier.get_items().clear();
                        rcbCarrier.commitChanges();
                        $find("<%= rtbCarreirName.ClientID %>").set_value("");
                        document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        var rcbCarrier = $find("<%= rcbCarrier.ClientID %>");
                        rcbCarrier.clearSelection();
                        rcbCarrier.get_items().clear();
                        rcbCarrier.commitChanges();
                        $find("<%= rtbCarreirName.ClientID %>").set_value("");
                        document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                    }
                }

                function rcbCarrier_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    var CarECSBillDate = "";
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    if ($find("<%= rdpECSBillDate.ClientID%>").get_selectedDate() != null) {
                        CarECSBillDate = $find("<%= rdpECSBillDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");
                    }
                    args.get_context()["ReconciliationReceivedDetails"] = CarECSBillDate;
                }

                function rcbCarrier_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("err_msg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbCarreirName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfPtyID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbCarrier_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCarreirName.ClientID %>").set_value("");
                        document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                    }
                }

                function rdpECSBillDate_OnClientDateChanged(sender, args) {
                    var rcbGroup = $find("<%= rcbGroup.ClientID %>");
                    rcbGroup.clearSelection();
                    rcbGroup.get_items().clear();
                    rcbGroup.commitChanges();
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    var rcbCarrier = $find("<%= rcbCarrier.ClientID %>");
                    rcbCarrier.clearSelection();
                    rcbCarrier.get_items().clear();
                    rcbCarrier.commitChanges();
                    $find("<%= rtbCarreirName.ClientID %>").set_value("");
                    document.getElementById("<%= hfPtyID.ClientID %>").value = "";
                }

                function rbReport_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
                    }
                }

                function rbReport_OnClientClicked(sender, args) {
                    $find('<%= ralpReconReceivedDetails.ClientID %>').show('<%= tblReconReceivedDetails.ClientID %>');
                    var P_ECS_BILL_DATE = "";

                    if ($find("<%= rdpECSBillDate.ClientID %>").get_selectedDate() != null) {
                        P_ECS_BILL_DATE = $find("<%= rdpECSBillDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    var paramlist = "+P_ECS_BILL_DATE=" + P_ECS_BILL_DATE + "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value + "+P_CARRIER_PTY_ID=" + document.getElementById("<%= hfPtyID.ClientID %>").value;
                    wsBackStage.GetReportFileName("recon_bill_receipt_details", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                        $find('<%= ralpReconReceivedDetails.ClientID %>').hide('<%= tblReconReceivedDetails.ClientID %>');
                    }
                    else {
                        $find('<%= ralpReconReceivedDetails.ClientID %>').hide('<%= tblReconReceivedDetails.ClientID %>');
                        alert(retval.split("|")[0]);
                        return false;
                    }                    
                }

                function RunReportFailure(result) {
                    $find('<%= ralpReconReceivedDetails.ClientID %>').hide('<%= tblReconReceivedDetails.ClientID %>');
                    alert(result.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblReconReceivedDetails" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblECSBillDate" runat="server" Text="ECS Bill Date">
                                </asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadDatePicker ID="rdpECSBillDate" runat="server" Width="110px">
                                    <DateInput ID="diECSBillDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MinDate="01-01-1900" MaxDate="01-01-3000"
                                        OnClientDateChanged="rdpECSBillDate_OnClientDateChanged">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandECSBillDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvECSBillDate" runat="server" ControlToValidate="rdpECSBillDate"
                                    ValidationGroup="valDate" Display="Dynamic" ErrorMessage="<br/>Please Enter the ECS Bill Date"
                                    ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                    Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                    OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged" DataTextField="grp_num"
                                    OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                    TabIndex="2" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true"
                                    AutoPostBack="false">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px; vertical-align: top">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="vertical-align: top">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px; vertical-align:top">
                                                    #= Text #
                                                </td>
                                                <td align="left" style="vertical-align:top">
                                                    #= Attributes.name #     
                                                </td>                                               
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsReconciliation.asmx" Method="GetReconsReceiptGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                    Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                    OnClientDropDownClosed="rcbCarrier_OnClientDropDownClosed" DataTextField="pty_num"
                                    TabIndex="3" OnClientItemsRequesting="rcbCarrier_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbCarrier_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbCarrier_OnClientItemsRequested"
                                    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px; vertical-align: top">
                                                    <asp:Label ID="lblPtyNum" runat="server" Text="Carrier">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="vertical-align: top">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 100px;vertical-align:top">
                                                    #= Text #
                                                </td>
                                                <td align="left" style="vertical-align:top" >
                                                    #= Attributes.name #     
                                                </td>                                              
                                            </tr>
                                         </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsReconciliation.asmx" Method="GetReconsReceiptCarrier">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbCarreirName" runat="server" Width="300px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbReport" runat="server" Text="Report" TabIndex="4" AutoPostBack="false"
                                    ValidationGroup="valDate" OnClientClicking="rbReport_OnClientClicking" OnClientClicked="rbReport_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                                <asp:HiddenField ID="hfPtyID" runat="server" />
                                <asp:HiddenField ID="hfReportName" runat="server" />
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
