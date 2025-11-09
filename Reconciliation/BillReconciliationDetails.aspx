<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillReconciliationDetails.aspx.vb"
    Inherits="Reconciliation_BillReconciliationDetails" %>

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
    <form id="form1" runat="server">
        <telerik:RadScriptManager ID="rsmBilReconDtls" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBilReconDtls" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbBillReconciliationDetails" runat="server">
            <script type="text/javascript" language="javascript">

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
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbReconGroup.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                        document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = grp_id;
                        var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                        rcbCarrier.clearSelection();
                        rcbCarrier.get_items().clear();
                        $find("<%= rtbReconCarrier.ClientID %>").set_value("");
                        $find("<%= rcbReconPlnTyp.ClientID %>").clearSelection();
                        $find("<%= rcbReconPlnTyp.ClientID %>").get_items().clear();
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbReconGroup.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%= ucReconciliationCarrier.ClientID %>" + "_hfGroupID").value = "";
                        var rcbCarrier = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier");
                        rcbCarrier.clearSelection();
                        rcbCarrier.get_items().clear();
                        $find("<%= rtbReconCarrier.ClientID %>").set_value("");
                        $find("<%= rcbReconPlnTyp.ClientID %>").clearSelection();
                        $find("<%= rcbReconPlnTyp.ClientID %>").get_items().clear();

                    }
                }

                function Carrier_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbReconCarrier.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        var pty_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfPtyId.ClientID %>").value = pty_id;
                        document.getElementById("<%=ucReconciliationCarrier.ClientID %>_hfGroupID").value = document.getElementById("<%=hfGrpID.ClientID %>").value;
                        $find("<%= rcbReconPlnTyp.ClientID %>").clearSelection();
                        $find("<%= rcbReconPlnTyp.ClientID %>").get_items().clear();
                    }
                }

                function Carrier_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbReconCarrier.ClientID %>").set_value("");
                        document.getElementById("<%= hfPtyId.ClientID %>").value = "";
                        $find("<%= rcbReconPlnTyp.ClientID %>").clearSelection();
                        $find("<%= rcbReconPlnTyp.ClientID %>").get_items().clear();
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbReconPlnTyp_OnClientItemsRequesting(sender, args) {
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["pty_id"] = document.getElementById("<%= hfPtyId.ClientID %>").value;
                }

                function rcbReconPlnTyp_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "select") {
                        sender.set_value("");
                    }
                }

                function rcbRecChgCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var Desc = args.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                        $find(sender.get_id().replace("rcbRecChgCode", "rtbRecChgDesc")).set_value(Desc.replace("<em>", "").replace("</em>", ""));
                    }
                    else {
                        $find("<%= rtbRecChgDesc.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                function rbRecDtls_OnClientClicking(sender, args) {
                    // Added by B.Renuka  on 03-Mar-2020 for Rdf to Trdx conversion
                    if (!Page_ClientValidate("VgRecBillDtls")) {
                        args.set_cancel(true);
                    }
                    else if ($find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value() == "" && $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value() == "" && $find("<%= rdpRecStartDate.ClientID %>").get_selectedDate() == null && $find("<%= rcbReconPlnTyp.ClientID %>").get_value() == "" && $find("<%= rdpRecEndDate.ClientID %>").get_selectedDate() == null && $find("<%= rcbReconStatus.ClientID %>").get_value() == "" && $find("<%= rcbRecChgCode.ClientID %>").get_value() == "" && $find("<%= rcbUsrActStatus.ClientID %>").get_value() == "" && $find("<%= rcbReconECSBilTyp.ClientID %>").get_value() == "" && $find("<%= rtbRecFirstName.ClientID %>").get_value() == "" && $find("<%= rtbRecLastName.ClientID %>").get_value() == "") {
                        alert("Please select any one criteria");
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpBilReconDtls.ClientID %>').show('<%= tblBillReconciliationDetails.ClientID %>');
                        var GrpId = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                        var CarPtyId = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                        var PlnTypId = $find("<%= rcbReconPlnTyp.ClientID %>").get_value();
                        var StartDate;
                        if ($find("<%= rdpRecStartDate.ClientID %>").get_selectedDate() != null) {
                            StartDate = $find("<%= rdpRecStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            StartDate = "";
                        }

                        var EndDate;
                        if ($find("<%= rdpRecEndDate.ClientID %>").get_selectedDate() != null) {
                            EndDate = $find("<%= rdpRecEndDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            EndDate = "";
                        }
                        var status = $find("<%= rcbReconStatus.ClientID %>").get_value();
                        var BilRecChgId = $find("<%= rcbRecChgCode.ClientID %>").get_value();
                        var UsrActStatus = $find("<%= rcbUsrActStatus.ClientID %>").get_value();
                        var ECSBilType = $find("<%= rcbReconECSBilTyp.ClientID %>").get_value();
                        var FirstName = $find("<%= rtbRecFirstName.ClientID %>").get_value();
                        var LastName = $find("<%= rtbRecLastName.ClientID %>").get_value();
                        var CobraFlag;
                        if (document.getElementById("<%= cbCobraOnly.ClientID %>").checked) {
                            CobraFlag = "+P_ECS_COBRA_FLAG=Y"
                        }
                        else {
                            CobraFlag = "";
                        }
                        var param = "+P_GRP_ID=" + GrpId + "+P_CARRIER_PTY_ID=" + CarPtyId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_BILL_START_DATE=" + StartDate + "+P_BILL_END_DATE=" + EndDate + "+P_BRH_STATUS=" + status + "+P_BIL_REC_CHG_ID=" + BilRecChgId + "+P_USER_ACTION_STATUS=" + UsrActStatus + CobraFlag + "+P_ECS_BILL_TYPE=" + ECSBilType + "+P_first_name=" + FirstName + "+P_last_name=" + LastName;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.BillReconciliationDetailsPdf(param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("carrier_payment_detail", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                   //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                           wsBackStage.GetReportFileName("carrier_payment_detail", "PDF", param, RunReportSuccess, RunReportFailure);
                        }
                        else {
                           PageMethods.BillReconciliationDetailsPdf(param, RunReportSuccess, RunReportFailure);
                        }
                    } 
                    }
                }


                function rbActDtls_OnClientClicking(sender, args) {
                    // Added by Anisha A  on 19-Feb-2020 for Rdf to Trdx conversion
                    if (!Page_ClientValidate("VgRecBillDtls")) {
                        args.set_cancel(true);
                    }
                    else if ($find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value() == "" && $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value() == "" && $find("<%= rdpRecStartDate.ClientID %>").get_selectedDate() == null && $find("<%= rdpRecEndDate.ClientID %>").get_selectedDate() == null && $find("<%= rcbReconPlnTyp.ClientID %>").get_value() == "" && $find("<%= rcbReconStatus.ClientID %>").get_value() == "" && $find("<%= rcbRecChgCode.ClientID %>").get_value() == "" && $find("<%= rcbUsrActStatus.ClientID %>").get_value() == "" && $find("<%= rcbReconECSBilTyp.ClientID %>").get_value() == "" && $find("<%= rtbRecFirstName.ClientID %>").get_value() == "" && $find("<%= rtbRecLastName.ClientID %>").get_value() == "") {
                        alert("Please select any one criteria");
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpBilReconDtls.ClientID %>').show('<%= tblBillReconciliationDetails.ClientID %>');
                        var GrpId = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                        var CarPtyId = $find("<%= ucReconciliationCarrier.ClientID %>" + "_rcbCarrier").get_value();
                        var PlnTypId = $find("<%= rcbReconPlnTyp.ClientID %>").get_value();
                        var StartDate;
                        if ($find("<%= rdpRecStartDate.ClientID %>").get_selectedDate() != null) {
                            StartDate = $find("<%= rdpRecStartDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            StartDate = "";
                        }
                        var EndDate;
                        if ($find("<%= rdpRecEndDate.ClientID %>").get_selectedDate() != null) {
                            EndDate = $find("<%= rdpRecEndDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        else {
                            EndDate = "";
                        }
                        var status = $find("<%= rcbReconStatus.ClientID %>").get_value();
                        var BilRecChgId = $find("<%= rcbRecChgCode.ClientID %>").get_value();
                        var UsrActStatus = $find("<%= rcbUsrActStatus.ClientID %>").get_value();
                        var ECSBilType = $find("<%= rcbReconECSBilTyp.ClientID %>").get_value();
                        var FirstName = $find("<%= rtbRecFirstName.ClientID %>").get_value();
                        var LastName = $find("<%= rtbRecLastName.ClientID %>").get_value();
                        var CobraFlag;
                        if (document.getElementById("<%= cbCobraOnly.ClientID %>").checked) {
                            CobraFlag = "+P_ECS_COBRA_FLAG=Y"
                        }
                        else {
                            CobraFlag = "";
                        }
                        var param = "+P_GRP_ID=" + GrpId + "+P_CARRIER_PTY_ID=" + CarPtyId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_BILL_START_DATE=" + StartDate + "+P_BILL_END_DATE=" + EndDate + "+P_BRH_STATUS=" + status + "+P_BIL_REC_CHG_ID=" + BilRecChgId + "+P_USER_ACTION_STATUS=" + UsrActStatus + CobraFlag + "+P_ECS_BILL_TYPE=" + ECSBilType + "+P_first_name=" + FirstName + "+P_last_name=" + LastName;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.BillReconciliationDetailsXls(param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("carrier_recon_action_detail", "DELIMITEDDATA", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("carrier_recon_action_detail", "DELIMITEDDATA", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.BillReconciliationDetailsXls(param, RunReportSuccess, RunReportFailure);
                            }
                        }
                     }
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
                    $find('<%= ralpBilReconDtls.ClientID %>').hide('<%= tblBillReconciliationDetails.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpBilReconDtls.ClientID %>').hide('<%= tblBillReconciliationDetails.ClientID %>');
                    alert(retval.get_message());
                }
            </script>
        </telerik:RadScriptBlock>
        <div id="divBilReconDtls" runat="server">
            <table id="tblBillReconciliationDetails" runat="server">
                <tr>
                    <td>
                        <table id="tblBilReconDtls" runat="server">
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblReconGrp" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucReconciliationGroup ID="ucReconciliationGroup" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbReconGroup" runat="server" ReadOnly="true" Width="300px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblReconCar" runat="server" Text="Carrier"></asp:Label>
                                </td>
                                <td valign="top">
                                    <UC:ucReconciliationCarrier ID="ucReconciliationCarrier" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbReconCarrier" runat="server" ReadOnly="true" Width="300px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblRecPlnTyp" runat="server" Text="Plan Type"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbReconPlnTyp" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                        Width="160px" DropDownWidth="160px" OnClientKeyPressing="OnClientKeyPressing"
                                        Filter="StartsWith" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientItemsRequesting="rcbReconPlnTyp_OnClientItemsRequesting" EmptyMessage="select"
                                        AllowCustomText="true" OnClientDropDownClosed="rcbReconPlnTyp_OnClientDropDownClosed"
                                        HighlightTemplatedItems="true" TabIndex="3">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblHdrPlnTypeCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblPlnTypeCode" runat="server" Text='<%# Eval("pln_typ_code") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                        <WebServiceSettings Method="GetReconPlnTyp" Path="../wsReconciliation.asmx">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblRecECSBilTyp" runat="server" Text="ECS Bill Type"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbReconECSBilTyp" runat="server" MarkFirstMatch="true"
                                        AppendDataBoundItems="true" Width="160px" DropDownWidth="160px" Filter="StartsWith"
                                        HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                        EmptyMessage="select" AllowCustomText="true" DataTextField="bil_typ_code" DataValueField="bil_typ_code"
                                        TabIndex="4" DataSourceID="sdsReconECSBilTyp">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblHdrECSBilTypeCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblECSBilTypeCode" runat="server" Text='<%# Eval("bil_typ_code") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsReconECSBilTyp" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand=" SELECT
                                                        bt.bil_typ_id
                                                       ,bt.bil_typ_code
                                                    FROM 
                                                        bill_types bt
                                                    ORDER BY
                                                        bt.bil_typ_code
                                                   "></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblRecStatus" runat="server" Text="Reconciliation Status"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbReconStatus" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                        Width="160px" DropDownWidth="160px" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true" EmptyMessage="select" AllowCustomText="true"
                                        DataValueField="status" HighlightTemplatedItems="true" DataTextField="status"
                                        TabIndex="5" DataSourceID="sdsReconStatus">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblHdrReconStatus" runat="server" Text="Status"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblReconStatus" runat="server" Text='<%# Eval("status") %>' SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsReconStatus" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand=" SELECT DISTINCT
                                                        brh.status
                                                    FROM 
                                                        bill_reconciliation_hdrs brh
                                                    ORDER BY
                                                        brh.status
                                                  "></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblUsrActStatus" runat="server" Text="User Action Status"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbUsrActStatus" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                        Width="160px" DropDownWidth="160px" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true" EmptyMessage="select" AllowCustomText="true"
                                        HighlightTemplatedItems="true" DataTextField="user_action_status" TabIndex="6"
                                        DataValueField="user_action_status" DataSourceID="sdsUsrActStatus">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblHdrUsrActStatus" runat="server" Text="User Action Status"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="150px" valign="top">
                                                        <asp:Label ID="lblUsrActStatus" runat="server" Text='<%# Eval("user_action_status") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsUsrActStatus" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand=" SELECT DISTINCT
                                                        brd.user_action_status
                                                    FROM 
                                                        bill_reconciliation_details brd
                                                    ORDER BY
                                                        brd.user_action_status
                                                  "></asp:SqlDataSource>
                                </td>
                                <td valign="top">
                                    <asp:CheckBox ID="cbCobraOnly" runat="server" TabIndex="7" Text="Cobra Only?" />
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblRecChgCode" runat="server" Text="Reconciliation Change Code"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbRecChgCode" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                        Width="160px" DropDownWidth="400px" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true" EmptyMessage="select" AllowCustomText="true"
                                        OnClientSelectedIndexChanged="rcbRecChgCode_OnClientSelectedIndexChanged" HighlightTemplatedItems="true"
                                        DataTextField="bil_rec_chg_code" TabIndex="8" DataValueField="bil_rec_chg_id"
                                        DataSourceID="sdsRecChgCode">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="100px" valign="top">
                                                        <asp:Label ID="lblHdrBilRecChgCodes" runat="server" Text="Bil Rec Chg Code"></asp:Label>
                                                    </td>
                                                    <td align="left" width="250px" valign="top">
                                                        <asp:Label ID="lblHdrBilRecChgDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" width="100px" valign="top">
                                                        <asp:Label ID="lblBilRecChgCodes" runat="server" Text='<%# Eval("bil_rec_chg_code") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="left" width="250px" valign="top">
                                                        <asp:Label ID="lblBilRecChgDesc" runat="server" Text='<%# Eval("description") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsRecChgCode" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand=" SELECT
                                                        brcc.bil_rec_chg_id
                                                       ,brcc.bil_rec_chg_code
                                                       ,brcc.description
                                                    FROM 
                                                        bill_recon_change_codes brcc
                                                    ORDER BY
                                                        brcc.bil_rec_chg_code
                                                   "></asp:SqlDataSource>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbRecChgDesc" runat="server" ReadOnly="true" Width="300px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblRecLastName" runat="server" Text="Last Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbRecLastName" runat="server" TabIndex="9" Style="text-transform: uppercase">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td style="text-align: left" valign="top">
                                    <asp:Label ID="lblRecFirstName" runat="server" Text="First Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbRecFirstName" runat="server" TabIndex="10" Style="text-transform: uppercase">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lbllgECSBillPeriod" runat="server" Text="ECS Bill Period"></asp:Label>
                                    <table>
                                        <tr>
                                            <td valign="top">
                                                <asp:Label ID="lblRecStartDate" runat="server" Text="Start Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpRecStartDate" runat="server" Width="100px" MinDate="1800-01-01"
                                                    MaxDate="3000-01-01">
                                                    <DateInput ID="diRecStartDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="11"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblRecEndDate" runat="server" Text="End Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpRecEndDate" runat="server" Width="100px" MinDate="1800-01-01"
                                                    MaxDate="3000-01-01">
                                                    <DateInput ID="diRecEndDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="12"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpRecStartDate"
                                                    ValidationGroup="VgRecBillDtls" ErrorMessage="Invalid Date Range" ForeColor="Red"
                                                    ControlToValidate="rdpRecEndDate" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                                <td></td>
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbRecDtls" runat="server" Text="Reconciliation Detail" ValidationGroup="VgRecBillDtls"
                                                        TabIndex="13" ToolTip="Enter value for Reconciliation Detail " OnClientClicking="rbRecDtls_OnClientClicking">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbActDtls" runat="server" Text="Action Details" ValidationGroup="VgRecBillDtls"
                                                        TabIndex="14" ToolTip="Enter value for Action Details" OnClientClicking="rbActDtls_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfPtyId" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
