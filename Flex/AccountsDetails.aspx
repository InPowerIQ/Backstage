<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AccountsDetails.aspx.vb"
    Inherits="Flex_AccountsDetails" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucCbPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAccntDetails" runat="server">
        <telerik:RadScriptManager ID="rsmAccountsDetails" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAccountsDetails" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAccountsDetails" runat="server">
        </telerik:RadAjaxManager>
        <div>
            <telerik:RadScriptBlock ID="rsbAccountsDetails" runat="server">
                <script language="javascript" type="text/javascript">
                    var valcount = "Y";
                    var alertFlag = "YES";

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

                    function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                        var rtbName = $find("<%= rtbName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        else {
                            rtbName.set_value("");
                        }
                        document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                        $find("<%= rtbPlans.ClientID %>").set_value("");

                        $find("<%= rcbBenefit.ClientID %>").clearSelection();
                        $find("<%= rtbBenefit.ClientID %>").set_value("");

                        $find("<%= rcbSSN.ClientID %>").clearSelection();
                        $find("<%= rcbSSN.ClientID %>").get_items().clear();
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            document.getElementById("<%= ucCbPlanSearch.ClientID  %>" + "_hfGrpID").value = "";
                            $find("<%= rtbName.ClientID %>").set_value("");

                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbPlans.ClientID %>").set_value("");

                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");

                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                            $find("<%= rcbSSN.ClientID %>").get_items().clear();
                        }
                    }

                    function rcbBenefit_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var lblDesc = args.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                            $find(sender.get_id().replace("rcbBenefit", "rtbBenefit")).set_value(lblDesc.replace("<em>", "").replace("</em>", ""));
                        }
                    }

                    function rcbBenefit_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rcbBenefit.ClientID %>").set_value("");
                            $find("<%= rtbBenefit.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_DropDownClosed(sender, args) {
                        if (sender.get_selectedItem() == null) {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                            $find("<%= rcbBenefit.ClientID %>").clearSelection();
                            $find("<%= rtbBenefit.ClientID %>").set_value("");
                            $find("<%= rcbSSN.ClientID %>").clearSelection();
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbPlans.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                        }
                        else {
                            $find("<%= rtbPlans.ClientID %>").set_value("");
                        }
                        $find("<%= rcbBenefit.ClientID %>").clearSelection();
                        $find("<%= rtbBenefit.ClientID %>").set_value("");

                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.get_items().clear();
                        rcbSSN.clearSelection();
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
                        if (args.get_keyCode() == 10 || args.get_keyCode() == 13) {
                            args.set_cancel(true);
                        }
                    }

                    function cvGroup_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function cvPlanNum_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvPlanNum", "ucCbPlanSearch_rcbPlans")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function rcbSSN_OnClientItemsRequesting(sender, args) {
                        args.get_context()["PLN_ID"] = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbSSN_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rbPrint_OnClientClicking(sender, args) {                           
                        if (!Page_ClientValidate("vgAccountDetails")) {
                            args.set_cancel(true);
                        }
                        else {
                            var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                            var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                            if (valcount == "Y") {
                                if (flx_ben_id != "") {
                                    PageMethods.GetFlexBenCount(pln_id, flx_ben_id, GetFlexBenCountSuccess, GetFlexBenCountFailure);
                                }
                                else {
                                    CallReport()
                                }
                            }
                        }
                    }

                    function GetFlexBenCountSuccess(result) {
                        if (result == 0) {
                            valcount = "N";
                            alert("This Flex Benefit not associated with this plan. Please select the correct Flex benefit type.");
                            valcount = "Y";
                        }
                        else {
                            valcount = "N";
                            CallReport()
                        }
                        valcount = "Y";
                    }

                    function GetFlexBenCountFailure(result) {
                        alert(result.get_message());
                    }

                    //Added by Freeda.S.N (28-Oct-16) for Ajax Loading Panel
                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(returnMsg.split("|")[0]);
                        }
                        $find("<%= ralpAccountsDetails.ClientID %>").hide("<%= tblAccountsDetails.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpAccountsDetails.ClientID %>").hide("<%= tblAccountsDetails.ClientID %>");
                        alert(returnMsg.get_message());
                    }

                    function CallReport() {                           
                        var pln_id = $find("<%= ucCbPlanSearch.ClientID %>" + "_rcbPlans").get_value();
                        var flx_ben_id = $find("<%= rcbBenefit.ClientID %>").get_value();
                        var rdpFromDate = $find("<%= rdpFromDate.ClientID %>").get_selectedDate();
                        var rdpToDate = $find("<%= rdpToDate.ClientID %>").get_selectedDate();
                        if (rdpFromDate != null && rdpToDate != null) {
                            $find("<%= ralpAccountsDetails.ClientID %>").show("<%= tblAccountsDetails.ClientID %>");
                            var MaskSSN = document.getElementById("<%= cbMaskSSN.ClientId %>").checked == true ? "Y" : "N";
                            var Param = "+P_GRP_ID=" + $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_PLN_ID=" + pln_id + "+P_FLX_BEN_ID=" + flx_ben_id + "+P_PTY_ID=" + $find("<%= rcbSSN.ClientID %>").get_value() + "+P_START_DATE=" + rdpFromDate.format("dd-MMM-yyyy") + "+P_END_DATE=" + rdpToDate.format("dd-MMM-yyyy") + "+P_MASK_SSN=" + MaskSSN;                            
                            //Added by Yogeshkumar KG on  18-Jun-2020 Calling TelerikReport(FlxAccDetRpt) from ReportWS
                            // If NewTechnolgy and rdf radio buttons are created.
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunFlxAccDetRptReport(Param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("flx_acc_det_rpt", "PDF", Param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("flx_acc_det_rpt", "PDF", Param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunFlxAccDetRptReport(Param, RunReportSuccess, RunReportFailure);
                                }
                            }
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
                //
                </script>
            </telerik:RadScriptBlock>
            <table id="tblAccountsDetails" runat="server">
                <tr>
                    <td valign="top">
                        <table style="table-layout: fixed">
                            <tr valign="top">
                                <td style="width: 100px">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 200px">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                    <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbName" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                        ValidationGroup="vgAccountDetails" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbName" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td>
                                    <asp:Label ID="lblPln" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td>
                                    <UC:ucCbPlanSearch ID="ucCbPlanSearch" runat="server" />
                                    <br />
                                    <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbPlans" Font-Size="12px"
                                        Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                        ValidationGroup="vgAccountDetails" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbPlans" runat="server" Width="320px" ReadOnly="True" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td>
                                    <asp:Label ID="lblBen" runat="server" Text="Benefit"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbBenefit" runat="server" TabIndex="4" MarkFirstMatch="true"
                                        OnClientDropDownClosed="rcbBenefit_DropDownClosed" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        Width="150px" AllowCustomText="true" AppendDataBoundItems="true" DropDownWidth="500px"
                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" DataSourceID="sdsFlexBenType"
                                        DataTextField="flx_ben_type" DataValueField="flx_ben_id" OnClientSelectedIndexChanged="rcbBenefit_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="white-space: nowrap; width: 80px" valign="top">
                                                        <asp:Label ID="lblHdrType" runat="server" Text="Flx Ben Type"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 80px" valign="top">
                                                        <asp:Label ID="lblHdrId" runat="server" Text="Flx Ben Id"></asp:Label>
                                                    </td>
                                                    <td style="width: 80px"></td>
                                                    <td align="left" style="white-space: nowrap; width: 100px" valign="top">
                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="white-space: nowrap; width: 80px" valign="top">
                                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("flx_ben_type") %>'></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 80px" valign="top">
                                                        <asp:Label ID="lblId" runat="server" SkinID="NoBold" Text='<%# Eval("flx_ben_id") %>'></asp:Label>
                                                    </td>
                                                    <td style="width: 80px"></td>
                                                    <td align="left" style="white-space: nowrap; width: 100px" valign="top">
                                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbBenefit" runat="server" Width="320px" ReadOnly="True"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr valign="top">
                                <td valign="top">
                                    <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbSSN" runat="server" Width="150px" DropDownWidth="700px"
                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" MarkFirstMatch="true"
                                        TabIndex="4" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientItemsRequested="rcbSSN_OnClientItemsRequested" HighlightTemplatedItems="true"
                                        EnableLoadOnDemand="true" AutoPostBack="false" AppendDataBoundItems="true">
                                        <WebServiceSettings Path="../wsFlex.asmx" Method="GetFlexParties">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table style="table-layout: fixed">
                                                <tr>
                                                    <td align="left" style="width: 100px;" valign="top">
                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;" valign="top">
                                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 150px;" valign="top">
                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table style="table-layout: fixed">
                                <tr>
                                    <td align="left" style="width: 100px; valign="top">
                                        #= Text #
                                    </td>
                                    <td align="left" style="width: 150px; valign="top">
                                        #= Attributes.first_name #
                                    </td>
                                    <td align="left" style="width: 150px; valign="top">
                                        #= Attributes.name #
                                    </td>
                                </tr>
                            </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr>
                                <td>
                                    <asp:Label ID="lblRange" runat="server" Text="Schedule"></asp:Label>
                                    <table>
                                        <tr valign="top">
                                            <td style="width: 140px">
                                                <asp:Label ID="lblFromDate" runat="server" Text="Transaction From Date"></asp:Label>
                                            </td>
                                            <td style="width: 140px">
                                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    Width="100px" ValidationGroup="vgAccountDetails">
                                                    <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                                    ValidationGroup="vgAccountDetails" Display="Dynamic" ErrorMessage="Please enter From date"
                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 65px">
                                                <asp:Label ID="lblToDate" runat="server" Text="To date"></asp:Label>
                                            </td>
                                            <td style="width: 250px">
                                                <telerik:RadDatePicker ID="rdpToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                    Width="100px" ValidationGroup="vgAccountDetails">
                                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                        TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                                    ValidationGroup="vgAccountDetails" Display="Dynamic" ErrorMessage="Please enter To date"
                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                <asp:CompareValidator ID="cvToDate" runat="server" Text="From Date should not be less than To Date"
                                                    Type="Date" Operator="GreaterThanEqual" Display="Dynamic" ControlToCompare="rdpFromDate"
                                                    ControlToValidate="rdpToDate" ForeColor="Red" ValidationGroup="vgAccountDetails"></asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table style="table-layout: fixed">
                            <tr valign="middle">
                                <td style="width: 250px" height="45px">
                                    <asp:CheckBox ID="cbMaskSSN" runat="server" Text="Mask SSN?" TabIndex="8" />
                                </td>
                                <td height="45px">
                                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="9" ValidationGroup="vgAccountDetails"
                                        ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    </td>
                </tr>
            </table>
            <asp:SqlDataSource ID="sdsFlexBenType" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                  flx_ben_id
                                , description
                                , flx_ben_type
                             FROM
                                   flex_benefit_types
                             ORDER BY
                                   flx_ben_type"></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
