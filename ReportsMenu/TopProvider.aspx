<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TopProvider.aspx.vb" Inherits="ReportsMenu_TopProvider" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCBNetworks.ascx" TagName="ucCBNetworks" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmTopProviderReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmTopProviderReport" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpTopProviderReport" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbTopProviderReport" runat="server">
            <script type="text/javascript" language="javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbGroupSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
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
                            var keyCode = evt.charcode || evt.keyCode;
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

                function OnValueChanged(sender, args) {
                    if (sender.get_value() != "") {
                        wsReportClaims.GetProvierSSN(sender.get_value(), ProviderSSNSuccess, ProviderSSNFailure)
                    }

                    function ProviderSSNSuccess(Result) {
                        if (Result.split("|")[0] == "SUCCESS") {
                            var ResultCount = Result.split("|")[1]
                            if (ResultCount == 0) {
                                alert("The Provider TIN is invalid.  Please try again")
                                return false;
                            }
                        }
                        else if (Result.split("|")[0] == "ERROR") {
                            alert(Result.split("|")[1])
                            return false;
                        }

                    }
                    function ProviderSSNFailure(Result) {
                        alert(Result.get_message());
                    }
                }
                function rcbNetworks_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfNetPtyId.ClientID %>").value = sender.get_value();
                    }
                }
                function rcbNetworks_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%= hfNetPtyId.ClientID %>").value = "";
                    }
                }

                function rcbPlnTypCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%=rcbPlnTypCode.ClientID%>").set_text("");
                    }
                }

                function rcbPlnTypCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbClaimType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function rcbClaimType_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbClaimType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbClaimType.ClientID %>").clearSelection();
                        $find("<%= rtbClaimFromType.ClientID %>").clear();
                    }
                }

                function rcbClaimType_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var lblBenClsDescription = sender.get_selectedItem().get_attributes().getAttribute("description")
                        $find("<%= rtbClaimFromType.ClientID %>").set_value(lblBenClsDescription);
                    }
                }

                function rcbClaimType_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.select();
                            }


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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbAccrualLevel_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());

                        }
                    }
                }


                function rcbAccrualLevel_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rcbAccrualLevel.ClientID %>").clearSelection();
                    }
                }

                function rcbAccrualLevel_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rbGenerate_OnClientClicking(sender, args) {
                    var IncurredDtFrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                    var IncurredDtTo = $find("<%= rdpInCurrDtTo.ClientID%>").get_selectedDate();

                    if ((IncurredDtFrom == null) && (IncurredDtTo != null)) {
                        alert("Please enter both Incurred Date From and To")
                        args.set_cancel(true);
                    }

                    else if ((IncurredDtFrom != null) && (IncurredDtTo == null)) {
                        alert("Please enter both Incurred Date From and To")
                        args.set_cancel(true);
                    }

                }

                function PrintValues() {
                    if (!Page_ClientValidate("vgTopProvider")) {
                        return false;
                    }
                    else {

                        var ProviderTIN = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                        if (ProviderTIN != "") {
                            wsReportClaims.GetProvierSSN(ProviderTIN, ProviderSSNSuccess, ProviderSSNFailure)
                        }

                        function ProviderSSNSuccess(Result) {
                            if (Result.split("|")[0] == "SUCCESS") {
                                var ResultCount = Result.split("|")[1]
                                if (ResultCount == 0) {
                                    alert("The Provider TIN is invalid.  Please try again")
                                    return false;
                                }
                                else {
                                    document.getElementById("<%= btnReport.ClientID %>").click();
                                }
                            }
                            else if (Result.split("|")[0] == "ERROR") {
                                alert(Result.split("|")[1])
                                return false;
                            }

                        }
                        function ProviderSSNFailure(Result) {
                            alert(Result.get_message());
                        }
                    }
                    return false
                }



                function rbGenerateEXCEL_OnClientClicked(sender, args) {
                    PrintValues()
                    if ($find("<%= rdpPaidDateFrom.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate()) {
                        $find("<%= ralpTopProviderReport.ClientID%>").show("<%= tbltopprovider.ClientID%>");
                        var cbShowPatient = document.getElementById("<%= cbShowPatient.ClientID %>").checked;
                        var rdpPaidDateFrom = $find("<%= rdpPaidDateFrom.ClientID %>").get_selectedDate();
                        var rdpToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                        var hfGrpID = document.getElementById("<%= hfGrpID.ClientID%>").value;
                        var rntbNoOfProvs = $find("<%= rntbNoOfProvs.ClientID %>").get_value();
                        var rtbLocation = $find("<%= rtbLocation.ClientID %>").get_value();
                        var rdpIncurredDateFrom = $find("<%= rdpIncurredDateFrom.ClientID %>").get_selectedDate();
                        var rdpInCurrDtTo = $find("<%= rdpInCurrDtTo.ClientID %>").get_selectedDate();
                        var hfNetPtyId = document.getElementById("<%= hfNetPtyId.ClientID%>").value;
                        var rtbProviderState = $find("<%= rtbProviderState.ClientID %>").get_value().toUpperCase();
                        var rtbProviderZip = $find("<%= rtbProviderZip.ClientID %>").get_value();
                        var rcbPlnTypCode = $find("<%= rcbPlnTypCode.ClientID %>").get_value();
                        var rcbClaimType = $find("<%= rcbClaimType.ClientID %>").get_value();
                        var rtbProviderTIN = $find("<%= rtbProviderTIN.ClientID %>").get_value();
                        var rcbAccrualLevel = $find("<%= rcbAccrualLevel.ClientID %>").get_value();
                        PageMethods.FileName(cbShowPatient, rdpPaidDateFrom, rdpToDate, hfGrpID, rntbNoOfProvs, rtbLocation, rdpIncurredDateFrom, rdpInCurrDtTo, hfNetPtyId, rtbProviderState, rtbProviderZip, rcbPlnTypCode, rcbClaimType, rtbProviderTIN, rcbAccrualLevel, GetAttSuccess, GetAlertFailure);
                        return false;
                    }
                }

                function GetAttSuccess(retval) {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval;
                    $find("<%= ralpTopProviderReport.ClientID%>").hide("<%= tbltopprovider.ClientID%>");
                    $find('<%=rbfile.ClientID %>').click();
                }

                function GetAlertFailure(result) {
                    $find("<%= ralpTopProviderReport.ClientID%>").hide("<%= tbltopprovider.ClientID%>");
                    alert(retval.get_message());
                }


                function rbGeneratePDF_OnClientClicked(sender, args) {
                    PrintValues()
                    if ($find("<%= rdpPaidDateFrom.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate()) {
                        $find("<%= ralpTopProviderReport.ClientID%>").show("<%= tbltopprovider.ClientID%>");
                        var Mandatory = "";
                        var ParamValue = "";
                        var paiddatefrom = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate();
                        var todate = $find("<%= rdpToDate.ClientID%>").get_selectedDate();
                        Mandatory = "+P_PAID_DATE_FROM=" + paiddatefrom.format("MM-dd-yyyy") + "+P_PAID_DATE_TO=" + todate.format("MM-dd-yyyy");
                        var grpid = document.getElementById("hfGrpID").value;
                        var noofprovs = $find("<%= rntbNoOfProvs.ClientID%>").get_value();
                        var location = $find("<%= rtbLocation.ClientID%>").get_value().toUpperCase();
                        var department = $find("<%= rtbDepartment.ClientID%>").get_value().toUpperCase();
                        var incurdatefrom = $find("<%= rdpIncurredDateFrom.ClientID%>").get_selectedDate();
                        var incurdateto = $find("<%= rdpInCurrDtTo.ClientID%>").get_selectedDate();
                        var netptyid = document.getElementById("hfNetPtyId").value;
                        var providerstate = $find("<%= rtbProviderState.ClientID%>").get_value().toUpperCase();
                        var providerzip = $find("<%= rtbProviderZip.ClientID%>").get_value();
                        var plantypecode = $find("<%= rcbPlnTypCode.ClientID%>").get_value();
                        var claimtype = $find("<%= rcbClaimType.ClientID%>").get_value();
                        var providertin = $find("<%= rtbProviderTIN.ClientID%>").get_value();
                        var accrualvalue = $find("<%= rcbAccrualLevel.ClientID%>").get_value();
                        if (grpid != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_GRP_ID=" + grpid;
                            }
                            else {
                                ParamValue = ParamValue + "+P_GRP_ID=" + grpid;
                            }
                        }
                        if (noofprovs != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_NO_OF_PROVDS=" + noofprovs;
                            }
                            else {
                                ParamValue = ParamValue + "+P_NO_OF_PROVDS=" + noofprovs;
                            }
                        }
                        if (location != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_REP_LOC=" + location;
                            }
                            else {
                                ParamValue = ParamValue + "+P_REP_LOC=" + location;
                            }
                        }
                        if (department != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_DEPT=" + department;
                            }
                            else {
                                ParamValue = ParamValue + "+P_DEPT=" + department;
                            }
                        }
                        if (incurdatefrom != null && incurdateto != null) {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                            }
                            else {
                                ParamValue = ParamValue + "+P_INCURRED_DATE_FROM=" + incurdatefrom.format("MM-dd-yyyy") + "+P_INCURRED_DATE_TO=" + incurdateto.format("MM-dd-yyyy");
                            }
                        }
                        if (netptyid != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_NET_PTY_ID=" + netptyid;
                            }
                            else {
                                ParamValue = ParamValue + "+P_NET_PTY_ID=" + netptyid;
                            }
                        }
                        if (providerstate != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_PROV_STATE=" + providerstate;
                            }
                            else {
                                ParamValue = ParamValue + "+P_PROV_STATE=" + providerstate;
                            }
                        }
                        if (providerzip != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_PROV_ZIP=" + providerzip;
                            }
                            else {
                                ParamValue = ParamValue + "+P_PROV_ZIP=" + providerzip;
                            }
                        }
                        if (plantypecode != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_PLN_TYP_ID=" + plantypecode;
                            }
                            else {
                                ParamValue = ParamValue + "+P_PLN_TYP_ID=" + plantypecode;
                            }
                        }
                        if (claimtype != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_FRM_TYP_ID=" + claimtype;
                            }
                            else {
                                ParamValue = ParamValue + "+P_FRM_TYP_ID=" + claimtype;
                            }
                        }
                        if (providertin != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_PROV_TIN=" + providertin;
                            }
                            else {
                                ParamValue = ParamValue + "+P_PROV_TIN=" + providertin;
                            }
                        }
                        if (accrualvalue != "") {
                            if (ParamValue == "") {
                                ParamValue = Mandatory + "+P_ACC_LVL_ID=" + accrualvalue;
                            }
                            else {
                                ParamValue = ParamValue + "+P_ACC_LVL_ID=" + accrualvalue;
                            }
                        }
                        if (ParamValue == "") {
                            ParamValue = ParamValue + "+P_EMP_PTY_ID=+P_BEN_ID=+P_INE_ID=+P_POS_ID=+P_DX_CODE=" + Mandatory;
                        }
                        else {
                            ParamValue = ParamValue + "+P_EMP_PTY_ID=+P_BEN_ID=+P_INE_ID=+P_POS_ID=+P_DX_CODE=";
                        }
                        
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunTopProviderReport(ParamValue, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call                                
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("topproviderreport", "PDF", ParamValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("topproviderreport", "PDF", ParamValue, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunTopProviderReport(ParamValue, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                        
                    }
                    $find("<%= ralpTopProviderReport.ClientID%>").hide("<%= tbltopprovider.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpTopProviderReport.ClientID%>").hide("<%= tbltopprovider.ClientID%>");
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
        <table id="tbltopprovider" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                                <asp:Label ID="lblTopProviderReport" runat="server" Text="Top Provider Report"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table runat="server">
                        <tr>
                            <td valign="top" width="100px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="220px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top" width="300px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table id="tblTopProviderReport" runat="server">
                        <tr>
                            <td width="100px" valign="top">
                                <asp:Label ID="lblPaidDateFrom" runat="server" Text=" Paid Dt from"></asp:Label>
                            </td>
                            <td valign="top" width="180px">
                                <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diPaidDateFrom" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPaidDateFrom" runat="server" ControlToValidate="rdpPaidDateFrom"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter Paid date FROM" ForeColor="Red"
                                    ValidationGroup="vgTopProvider">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="36px">
                                <asp:Label ID="lblToDate" runat="server" Text="To">
                                </asp:Label>
                            </td>
                            <td valign="top" width="190px">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter Paid date TO" ForeColor="Red"
                                    ValidationGroup="vgTopProvider">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpPaidDateFrom" Operator="GreaterThanEqual" ErrorMessage=" <br/> Paid Date To should be greater than Paid Date From"
                                    ForeColor="Red" ValidationGroup="vgTopProvider"></asp:CompareValidator>
                            </td>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblNoOfProvs" runat="server" Text="No of Providers">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadNumericTextBox ID="rntbNoOfProvs" runat="server" Width="74px" Wrap="false"
                                     ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Value="40" TabIndex="4" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0"
                                    MaxLength="7">
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbLocation" runat="server" Width="74px" Wrap="false" Style="text-transform: uppercase"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblDepartment" runat="server" Text="Department">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbDepartment" runat="server" Width="74px" Wrap="false" Style="text-transform: uppercase"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr> 
                            <td>
                            </td>
                            <td valign="top" width="30px" colspan="5">
                                <asp:CheckBox ID="cbShowPatient" runat="server"  Wrap="false" TabIndex="7">
                                </asp:CheckBox>
                                <asp:Label ID="lblShowPatient" runat="server" Text="Show Patient Details on the Report ?"></asp:Label>
                            </td>                            
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                                <asp:Label ID="lblOptionalParameters" runat="server" Text="Optional Parameters"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" align="left" width="105px">
                                <asp:Label ID="lblProvTin" runat="server" Text="Prov TIN">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" width="40px">
                                <telerik:RadTextBox ID="rtbProviderTIN" runat="server" TabIndex="9" Width="130px"
                                    Style="text-transform: uppercase" ClientEvents-OnValueChanged="OnValueChanged">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="105px" valign="top">
                                <asp:Label ID="lblInCurrDtFrom" runat="server" Text=" Incurred Dt from"></asp:Label>
                            </td>
                            <td valign="top" width="180px">
                                <telerik:RadDatePicker ID="rdpIncurredDateFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diIncurredDateFrom" runat="server" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" width="35px">
                                <asp:Label ID="lblInCurrDtTo" runat="server" Text="To">
                                </asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <telerik:RadDatePicker ID="rdpInCurrDtTo" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                    Width="100px">
                                    <DateInput ID="diInCurrDtTo" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="11">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvIncurredDate" runat="server" ControlToValidate="rdpInCurrDtTo"
                                    Display="Dynamic" ControlToCompare="rdpIncurredDateFrom" Operator="GreaterThanEqual"
                                    ErrorMessage="Incurred Date To should be greater than Incurred Date From" ForeColor="Red"
                                    ValidationGroup="vgTopProvider"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" align="left" width="105px">
                                <asp:Label ID="lblNetwork" runat="server" Text="Network">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <uc:ucCBNetworks ID="ucCBNetworks" runat="server" />
                            </td>
                            <td>
                                <asp:HiddenField ID="hfNetPtyId" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top" align="left" width="105px">
                                <asp:Label ID="lblProvState" runat="server" Text="Prov State">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" width="150px">
                                <telerik:RadTextBox ID="rtbProviderState" runat="server" Width="100px" TabIndex="13"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" align="left" width="65px">
                                <asp:Label ID="lblProvZip" runat="server" Text="Prov Zip">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbProviderZip" runat="server" Width="100px" TabIndex="14"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table width="50%">
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblPlanType" runat="server" Text="Plan" Width="105px">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbPlnTypCode" runat="server" DataSourceID="sdsPlanTypCode"
                                    EmptyMessage="" Height="350px" Filter="StartsWith" AppendDataBoundItems="true"
                                    DataTextField="PLN_TYP_CODE" OnClientKeyPressing="rcbPlnTypCode_OnClientKeyPressing"
                                    OnClientDropDownClosed="rcbPlnTypCode_OnClientDropDownClosed" TabIndex="15" Width="130px"
                                    DataValueField="PLN_TYP_ID" DropDownWidth="180px" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                    </Items>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblcode" runat="server" Text="Code"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsPlanTypCode" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT PLN_TYP_ID, PLN_TYP_CODE FROM PLAN_TYPES ORDER BY PLN_TYP_CODE">
                                </asp:SqlDataSource>
                            </td>
                            <td valign="top" align="center">
                                <asp:Label ID="lblClaim" runat="server" Text="Claim Type" Width="85px">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadComboBox ID="rcbClaimType" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    Filter="StartsWith" AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbClaimType_OnClientItemsRequesting"
                                    OnClientDropDownClosed="rcbClaimType_OnClientDropDownClosed" AppendDataBoundItems="true"
                                    OnClientItemsRequested="rcbClaimType_OnClientItemsRequested" TabIndex="16" OnClientSelectedIndexChanged="rcbClaimType_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcbClaimType_OnClientKeyPressing" Height="200px" EmptyMessage=" "
                                    Width="130px" DropDownWidth="330px">
                                    <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetClaimFormTypes">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table width="300px">
                                            <tr>
                                                <td valign="top" align="left" style="width: 120px">
                                                    <asp:Label ID="lblfrmTyp" runat="server" Text="Form Type"></asp:Label>
                                                </td>
                                                <td valign="top" align="left" style="width: 180px">
                                                    <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                        <table width="300px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 120px;">
                                                                    #= Text #
                                                                </td>
                                       
                                                                <td align="left" valign="top" style="width: 180px; white-space: normal;">
                                                                    #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" align="left">
                                <telerik:RadTextBox ID="rtbClaimFromType" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table width="468px">
                        <tr>
                            <td valign="top" align="right" style="width: 400px;">
                                <asp:Label ID="lblAccLevel" runat="server" Text="Accr Level">
                                </asp:Label>
                            </td>
                            <td width="15px">
                            </td>
                            <td valign="top" align="left" width="35px">
                                <telerik:RadComboBox ID="rcbAccrualLevel" runat="server" Width="130px" OnClientKeyPressing="rcbAccrualLevel_OnClientKeyPressing"
                                    HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="160px"
                                    OnClientDropDownClosed="rcbAccrualLevel_OnClientDropDownClosed" AutoPostBack="false"
                                    OnClientItemsRequested="rcbClaimType_OnClientItemsRequested" TabIndex="17" EnableLoadOnDemand="true"
                                    OnClientItemsRequesting="rcbAccrualLevel_OnClientItemsRequesting" EmptyMessage="">
                                    <WebServiceSettings Path="~/wsReportClaims.asmx" Method="GetAccurualLevel">
                                    </WebServiceSettings>
                                    <HeaderTemplate>
                                        <table width="130px">
                                            <tr>
                                                <td align="left" style="width: 130px;">
                                                    <asp:Label ID="lblAccLevel" runat="server" Text="Accrual Level">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                        <table width="130px">
                                                            <tr>
                                                                <td align="left" valign="top" style="width: 130px;">
                                                                    #= Text #
                                                                </td>
                                                            </tr>
                                                        </table>
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <table width="680px">
                                    <tr>
                                        <td align="right" valign="top">
                                            <telerik:RadButton ID="rbGeneratePDF" runat="server" Text="Generate PDF" ValidationGroup="vgTopProvider"
                                                TabIndex="18" AutoPostBack="false" OnClientClicked="rbGeneratePDF_OnClientClicked"
                                                OnClientClicking="rbGenerate_OnClientClicking" Font-Bold="true" Width="90px">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" ValidationGroup="vgTopProvider"
                                                TabIndex="19" AutoPostBack="false" OnClientClicked="rbGenerateEXCEL_OnClientClicked"
                                                OnClientClicking="rbGenerate_OnClientClicking" Font-Bold="true" Width="90px">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfFormat" runat="server" />
                                            <asp:Button ID="btnReport" runat="server" Style="display: none" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
