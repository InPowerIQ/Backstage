<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollClientInfo.aspx.vb"
    Inherits="Payroll_PayrollClientInfo" %>

<%@ Register Src="~/Tools/Payroll/ucCbPayrollGroups.ascx" TagName="ucCbPayrollGroups"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/Payroll/ucPayrollGroups.ascx" TagName="ucPayrollGroups"
    TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayCliInfo" runat="server">
    <div id="divPayCliInfo" runat="server">
        <telerik:RadScriptManager ID="rsmClientInfo" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayClientInfo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPayClientInfo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayrollClientInfo">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollClientInfo" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnAttach">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollClientInfo" LoadingPanelID="ralpPayClientInfo" />
                        <telerik:AjaxUpdatedControl ControlID="divAttach" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnRebindData">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollClientInfo" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayrollSchedules">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollSchedules" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayrollGL">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollGL" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBank">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBank" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSites">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSites" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCostCenter">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCostCenter" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTax">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTax" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblShift">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblShift" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblHours">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblHours" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEarnings">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEarnings" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblDeduction">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblDeduction" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblERMatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblERMatch" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblLeave">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblLeave" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblTimesheet">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblTimesheet" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblWorkComp">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblWorkComp" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBilling">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBilling" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReports">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReports" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEarningSet">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEarningSet" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblOptionalReporting">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblOptionalReporting" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblERMatchs">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblERMatchs" LoadingPanelID="ralpPayClientInfo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpPayClientInfo" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayroll" runat="server">
            <script language="javascript" type="text/javascript">
                var IsUpdateFlag = "Y";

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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function imgbtnFind_OnClientClick(sender) {
                    ucPaySearchGroup("Y");
                    return false;
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if (document.getElementById("<%= hfView.ClientID %>").value == "View") {
                        $(document).keydown(function (e) {
                            var element = e.target.nodeName.toLowerCase();
                            if ((element != 'input' && element != 'textarea') || $(e.target).attr("readonly") || (e.target.getAttribute("type") === "checkbox")) {
                                if (e.keyCode === 8) {
                                    return false;
                                }
                                if (e.keyCode === 13) {
                                    return false;
                                }
                            }
                        });
                    }
                }
                        
                function ucPayGroupResult(GrpID, GrpNum) {
                    document.getElementById("<%= hfGroupid.ClientID %>").value = GrpID
                    document.getElementById("<%= hfGrpNum.ClientID %>").value = GrpNum
                    document.getElementById("<%= btnRebindData.ClientID %>").click();
                }

                function imgAdd_OnClientClick(sender) {
                    document.getElementById("<%= hfGroupid.ClientID %>").value = "0";
                }


                function imgAttachment_OnClientClicked(sender) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                    if (document.getElementById("<%= hfPayrollid.ClientID %>").value == "") {
                        alert("Please select a Client or save if this is a new Client");
                    }
                    else {
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfClntPayInfoId").value = document.getElementById("<%= hfPayrollid.ClientID %>").value;
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "CLIENT_PAY_INFO_ID";
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = "Attachments -  Group Name: " + $find("<%= rtbLegalName.ClientID %>").get_value();
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                    }
                    return false;
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfGroupid.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbPayrollGroups_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var grp_id = sender.get_selectedItem().get_attributes().getAttribute("grp_id");
                        document.getElementById("<%= hfGroupid.ClientID %>").value = grp_id;
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                    }
                }

                function rcbPayrollGroups_DropDownClosed(sender, args) {
                    if (sender.get_highlightedItem() == null) {
                        document.getElementById("<%= btnClr.ClientID %>").click();
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function rbReason_OnClientClicked(sender, args) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                    $find("<%= rwHoldReason.ClientID %>").show();
                }

                function rbExchangeData_OnClientClicked(sender, args) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                    $find("<%= rwExchangeData.ClientID %>").show();
                }

                function imgBtnDel_OnClientClick(sender) {
                    if (document.getElementById("<%= hfPayrollid.ClientID %>").value == "") {
                        return false;
                    }
                    else {
                        if (!confirm("Are you sure you want to delete the Payroll Client Info?"))
                            return false;
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function cbBlockDirectDeposit_OnChange(sender) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                    var cbBlock = document.getElementById("<%= cbBlockDirectDeposit.ClientID %>");
                    if (cbBlock.checked == true) {
                        if (!confirm("Are you sure want to Block Direct Deposit for this Client?")) {
                            cbBlock.checked = false;
                            return false;
                        }
                    }
                    else {
                        if (!confirm("Are you sure want to Allow Direct Deposit for this Client?")) {
                            cbBlock.checked = true;
                            return false;
                        }
                    }
                }

                function cbEEOC_OnChange(sender, args) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                }

                function cbHold_OnChange(sender) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                }

                function cbManual_OnChange(sender) {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                }

                function rbExchangeData_OnClientClicking(sender, args) {
                    var cbDataExchange = document.getElementById("<%= cbDataExchange.ClientID %>");
                    var rcbTimeSheet = $find("<%= rcbTimeSheetImportFormat.ClientID %>")._originalText;
                    if (cbDataExchange.checked == true && rcbTimeSheet == "NETTIME" || rcbTimeSheet == "STRATUS") {
                    }
                    else {
                        alert("The options can be entered only for NETTIME,STRATUS and Data Exchange is checked");
                        args.set_cancel(true);
                    }
                }

                function imgSave_OnClientClick(sender, args) {
                    if (!(Page_ClientValidate("valPayrollandLegal"))) {
                        return false;
                    }
                    if (IsUpdateFlag == "Y") {
                        PageMethods.Validate_no_of_rates(document.getElementById("<%=hfPayrollid.ClientID %>").value, $find("<%= rntbRates.ClientID %>").get_value(), Validate_no_of_rates_Success, Validate_no_of_rates_Failure);
                        return false;
                    }
                }

                function Validate_no_of_rates_Success(result) {
                    result = result.split("|");
                    if (result[0] == "SUCCESS" && result[1] != 0) {
                        IsUpdateFlag = "N";
                        alert("Please check client record. Can not change");
                        IsUpdateFlag = "Y";
                        $find("<%= rntbRates.ClientID %>").focus();
                    }
                    else {
                        IsUpdateFlag = "N";
                        document.getElementById("<%=imgSave.ClientID %>").click();
                        IsUpdateFlag = "Y";
                    }
                }

                function Validate_no_of_rates_Failure(result) {
                    alert(result.get_message());
                }

                function cvRates_ClientValidationFunction(sender, args) {
                    var rntbRates = $find(sender.id.replace("cvRates", "rntbRates"));
                    if (rntbRates.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                    if (rntbRates.get_value() <= 0) {
                        alert("There must be atleast 1 rate")
                    }
                    if (rntbRates.get_value() > 10) {
                        alert("Maximum 10 Rates are allowed in the system")
                    }
                }

                function OnFocus() {
                    var rtsPayrollClientInfo = $find("<%= rtsPayrollClientInfo.ClientID %>");
                    var Legaltab = rtsPayrollClientInfo.get_selectedTab().get_text()
                    if (Legaltab != "Legal") {
                        document.getElementById("<%= btnRebindData.ClientID %>").click();
                        return false;
                    }
                }

                function rtsPayrollClientInfo_OnClientTabSelecting(sender, args) {

                    if (document.getElementById("<%= hfPayrollid.ClientID %>").value == "") {
                        if (document.getElementById("<%= hfView.ClientID %>").value == "View") {
                            alert("Please select a Client ");
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            alert("Please select a Client or save if this is a new Client");
                            args.set_cancel(true);
                            return false;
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
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayrollClientInfo" runat="server">
            <tr>
                <td>
                    <table cellspacing="0" cellpadding="0">
                        <tr>
                            <td>
                                <uc:ucPayrollGroups ID="ucPayrollGroups" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table cellspacing="0">
                        <tr>
                            <td>
                                <table cellspacing="0" cellpadding="0">
                                    <tr>
                                        <td width="25px" valign="top">
                                            <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                Width="22px" Height="22px" ToolTip="Find" OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                        </td>
                                        <td width="30px" valign="top">
                                            <asp:ImageButton ID="imgbtnAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="Add" Width="20px" Height="20px" ToolTip="Add Group" OnClick="imgAdd_onClick"
                                                OnClientClick="return imgAdd_OnClientClick(this)" />
                                        </td>
                                        <td>
                                            <table id="tblPayroll" runat="server">
                                                <tr>
                                                    <td width="80px" valign="top" align="left">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                                    </td>
                                                    <td width="170px" valign="top" align="left">
                                                        <uc:ucCbPayrollGroups ID="ucCbPayrollGroups" runat="server" />
                                                        <asp:Label ID="lblFindGrpNum" runat="server"></asp:Label>
                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" AutoPostBack="false" EnableLoadOnDemand="true"
                                                            DropDownWidth="400px" Height="200px" Width="150px" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                            OnClientKeyPressing="OnClientKeyPressing" OnClientFocus="OnFocus" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                            OnClientItemsRequested="rcbGroup_OnClientItemsRequested" Filter="StartsWith"
                                                            ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                            EmptyMessage="">
                                                            <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetNewPayGroups">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="width: 100px;" align="left">
                                                                            <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                                        </td>
                                                                        <td style="width: 300px;" align="left">
                                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>                                                            
                                                                        <table>
                                                                        <tr>
                                                                        <td align="left" style="width: 150px;">
                                                                         #= Text #
                                                                        </td>
                                                                        <td align="left" style="width: 300px;">
                                                                            #= Attributes.name # 
                                                                        </td>                
                                                                        </tr>
                                                                        </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top" width="370px">
                                                        <telerik:RadTextBox ID="rtbLegalName" runat="server" Width="350px" Style="text-transform: uppercase"
                                                            MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ClientEvents-OnFocus="OnFocus">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfvLegalName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvLegalName" runat="server" ControlToValidate="rtbLegalName"
                                                            ErrorMessage="Please enter Legal Name" Display="Dynamic" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                    </td>
                                            </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgAttachment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                CommandName="PayrollAttachment" Width="20px" Height="20px" ToolTip="Attachment"
                                                ValidationGroup="valPayrollandLegal" OnClientClick="return imgAttachment_OnClientClicked(this)" />
                                        </td>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgBtnDel" runat="server" CommandName="Delete" ToolTip="Delete"
                                                Width="15px" Height="15px" ImageUrl="~/Picture/Delete.gif" OnClientClick="return imgBtnDel_OnClientClick(this);" />
                                        </td>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td width="80px" align="left" valign="top">
                                                        <asp:Label ID="lblService" runat="server" Text="Service"></asp:Label>
                                                    </td>
                                                    <td width="171px" valign="top" align="left">
                                                        <telerik:RadComboBox ID="rcbService" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                            OnClientFocus="OnFocus" HighlightTemplatedItems="true" SelectedValue='<%# Bind("SERVICE_TYPE") %>'
                                                            Width="150px">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="ASO" Value="ASO" />
                                                                <telerik:RadComboBoxItem runat="server" Text="PEO" Value="PEO" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="40px" align="left" valign="top">
                                                        <asp:Label ID="lblRates" runat="server" Text="Rates"></asp:Label>
                                                    </td>
                                                    <td width="120px" align="left" valign="top">
                                                        <telerik:RadNumericTextBox ID="rntbRates" MaxLength="3" NumberFormat-DecimalDigits="0"
                                                            ClientEvents-OnFocus="OnFocus" Text='<%# Eval("NO_OF_RATES")  %>' Value="1" runat="server"
                                                            Width="70px" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator=""
                                                            Style="text-align: right;">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvRates" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:CustomValidator ID="cvRates" runat="server" ControlToValidate="rntbRates" Display="Dynamic"
                                                            ValidateEmptyText="true" ErrorMessage="Please enter Rates" ValidationGroup="valPayrollandLegal"
                                                            Font-Size="Small" ForeColor="Red" ClientValidationFunction="cvRates_ClientValidationFunction"></asp:CustomValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="cbEEOC" runat="server" OnChange="return cbEEOC_OnChange(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblEEOC" runat="server" Text="EEOC Req?"></asp:Label>
                                                    </td>
                                                    <td width="40px">
                                                    </td>
                                                    <td align="left" valign="top">
                                                        <asp:Label ID="lblHoursYears" runat="server" Text="Hours/Year"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadNumericTextBox ID="rntbHoursYears" MaxLength="4" Text='<%# Eval("WORK_HOURS_PER_YEAR")  %>'
                                                            runat="server" Width="75px" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator=""
                                                            ClientEvents-OnFocus="OnFocus" Value="2080" Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfvHoursYears" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvHoursYears" runat="server" ControlToValidate="rntbHoursYears"
                                                            ErrorMessage="Please enter Hour/Year" Display="Dynamic" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td width="80px" align="left" valign="top">
                                                        <asp:Label ID="lblAch" runat="server" Text="ACH"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbAchMethod" runat="server" Width="620px" DataTextField="DESCRIPTION"
                                                            EmptyMessage="Select" DataValueField="ACH_METHOD_ID" DataSourceID="edsACHMethods"
                                                            OnClientFocus="OnFocus" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                            DropDownWidth="620px">
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfvAchMethod" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvAchMethod" runat="server" ControlToValidate="rcbAchMethod"
                                                            ErrorMessage="Please select ACH" Display="Dynamic" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table>
                                                <tr>
                                                    <td width="80px" align="left" valign="top">
                                                        <asp:Label ID="lblAchThrough" runat="server" Text="ACH Through"></asp:Label>
                                                    </td>
                                                    <td width="166px" valign="top">
                                                        <telerik:RadComboBox ID="rcbAchThrough" runat="server" SelectedValue='<%# Bind("ACH_THROUGH") %>'
                                                            OnClientFocus="OnFocus" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                            Width="150px">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="CITI" Value="CITI" />
                                                                <telerik:RadComboBoxItem runat="server" Text="INTERCEPTEFT" Value="INTERCEPTEFT" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="cbHold" runat="server" Checked="true" OnChange="return cbHold_OnChange(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblHold" runat="server" Text="Hold?"></asp:Label>
                                                    </td>
                                                    <td width="10px">
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadButton ID="rbReason" runat="server" Text="Reason" ToolTip="Enter value for Reason"
                                                            AutoPostBack="false" OnClientClicked="rbReason_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td width="15px">
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="cbManual" runat="server" Checked="true" OnChange="return cbManual_OnChange(this);" />
                                                    </td>
                                                    <td>
                                                        <asp:Label ID="lblManual" runat="server" Text="Manual Examine?"></asp:Label>
                                                    </td>
                                                    <td width="15px">
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="cbBlockDirectDeposit" runat="server" OnChange="return cbBlockDirectDeposit_OnChange(this);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblBlockDirectDeposit" runat="server" Text="Block Direct Deposit?"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td>
                                            <asp:EntityDataSource ID="edsACHMethods" runat="server" DefaultContainerName="PayLegalGLEntities"
                                                EnableFlattening="False" EntitySetName="ACH_METHODS" Select="it.[ACH_METHOD_ID], it.[DESCRIPTION]">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td style="display: none;">
                                            <asp:CheckBox ID="cbEEOCOld" runat="server" />
                                            <asp:CheckBox ID="cbHoldOld" runat="server" />
                                            <asp:CheckBox ID="cbManualOld" runat="server" />
                                            <asp:CheckBox ID="cbBlockDirectDepositOld" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwHoldReason" runat="server" AutoSize="True" Behaviors="Close, Move"
                                    KeepInScreenBounds="true" Modal="True" Title="Hold Reason" VisibleStatusbar="false">
                                    <ContentTemplate>
                                        <table>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblReason" runat="server" Text="Hold Reason"></asp:Label>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbHoldReason" Width="500px" Height="200px" runat="server"
                                                        TextMode="MultiLine">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                            </td>
                        </tr>
                    </table>
                    <table cellspacing="0" cellpadding="0">
                        <tr>
                            <td>
                                <telerik:RadTabStrip ID="rtsPayrollClientInfo" runat="server" MultiPageID="rmpPayroll"
                                    OnClientTabSelecting="rtsPayrollClientInfo_OnClientTabSelecting" AutoPostBack="false"
                                    SelectedIndex="0" Width="100%" resolvedrendermode="Classic">
                                    <Tabs>
                                        <telerik:RadTab Text="Legal" Value="Legal" runat="server" PageViewID="rpvLegal">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Payroll" Value="Payroll" runat="server" PageViewID="rpvPayroll">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="GL" Value="GL" runat="server" PageViewID="rpvGL">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Bank" Value="Bank" runat="server" PageViewID="rpvBank">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Sites" Value="Sites" runat="server" PageViewID="rpvSites">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Costing" Value="Costing" runat="server" PageViewID="rpvCosting">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Tax" Value="Tax" runat="server" PageViewID="rpvTax">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Shift" Value="Shift" runat="server" PageViewID="rpvShift">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Hours" Value="Hours" runat="server" PageViewID="rpvHours">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Earnings" Value="Earnings" runat="server" PageViewID="rpvEarnings">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Deductions" Value="Deductions" runat="server" PageViewID="rpvDeductions">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="ER Match" Value="ER Match" runat="server" PageViewID="rpvERMatch">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Leave" Value="Leave" runat="server" PageViewID="rpvLeave">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Timesheet" Value="Timesheet" runat="server" PageViewID="rpvTimesheet">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="WorkComp" Value="WorkComp" runat="server" PageViewID="rpvWorkComp">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Billing" Value="Billing" runat="server" PageViewID="rpvBilling">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Reports" Value="Reports" runat="server" PageViewID="rpvReports">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Earning Sets" Value="Earning Sets" runat="server" PageViewID="rpvEarningSets">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Alt Keys" Value="Alt Keys" runat="server" PageViewID="rpvAltKeys">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Optional Reporting" Value="Optional Reporting" runat="server"
                                            PageViewID="rpvOptionalReporting">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadMultiPage ID="rmpPayroll" runat="server" SelectedIndex="0" RenderSelectedPageOnly="true"
                                    Width="100%">
                                    <telerik:RadPageView ID="rpvLegal" runat="server">
                                        <table width="100%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                            <tr>
                                                <td>
                                                    <table width="100%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblLegalInfo" runat="server" Text="Legal Info"></asp:Label>
                                                                <table width="100%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                                                    <tr>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblAddress1" runat="server" Text="Address1" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbLegalAddress1" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblrfvAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbLegalAddress1"
                                                                                Display="Dynamic" ErrorMessage="Please enter Address1" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td width="20%" valign="top">
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td align="left" valign="top" width="35%">
                                                                                        <asp:Label ID="lblAddress2" runat="server" Text="Address2" SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left" valign="top" width="65%">
                                                                                        <telerik:RadTextBox ID="rtbLegalAddress2" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                                                            Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </td>
                                                                        <td valign="top" width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="3%">
                                                                            <asp:Label ID="lblCity" runat="server" Text="City" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbLegalCity" runat="server" MaxLength="30" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblrfvCity" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbLegalCity"
                                                                                Display="Dynamic" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblState" runat="server" Text="State" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadComboBox ID="rcbPayrollStateID" runat="server" DataSourceID="edsPayrollStates"
                                                                                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                                EnableLoadOnDemand="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                                                DataTextField="STATE_CODE" DataValueField="PAYROLL_STATE_ID" Width="90%" DropDownWidth="300px"
                                                                                EmptyMessage="Select">
                                                                                <HeaderTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td align="left" style="width: 100px;">
                                                                                                <asp:Label ID="lblHdrStateCode" runat="server" Text="State Code"></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" style="width: 200px;">
                                                                                                <asp:Label ID="lblHdrStateName" runat="server" Text="State Name"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ItemTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td style="width: 100px;">
                                                                                                <asp:Label ID="lblGrpStateCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_CODE") %>'></asp:Label>
                                                                                            </td>
                                                                                            <td style="width: 200px;">
                                                                                                <asp:Label ID="lblStateName" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_NAME") %>'></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </ItemTemplate>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblrfvState" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rcbPayrollStateID"
                                                                                Display="Dynamic" ErrorMessage="Please select State" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblZip" runat="server" Text="Zip" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbLegalZip" runat="server" MaxLength="8" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblrfvZip" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbLegalZip"
                                                                                Display="Dynamic" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td width="20%">
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td align="left" valign="top" width="35%">
                                                                                        <asp:Label ID="lblBusinessPhone" runat="server" Text="Business Phone" SkinID="NoBold"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left" valign="top" width="65%">
                                                                                        <telerik:RadTextBox ID="rtbBusinessPhone" runat="server" MaxLength="15" Style="text-transform: uppercase"
                                                                                            Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                        </telerik:RadTextBox>
                                                                                        <asp:Label ID="lblrfvBusinessPhone" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                                        <asp:RequiredFieldValidator ID="rfvBusinessPhone" runat="server" ControlToValidate="rtbBusinessPhone"
                                                                                            Display="Dynamic" ErrorMessage="Please enter Bussiness Phone" ForeColor="Red"
                                                                                            ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="3%">
                                                                            <asp:Label ID="lblExt" runat="server" Text="Ext" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbBusinessExt" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblBusinessFax" runat="server" Text="Business Fax" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbBusinessFax" runat="server" MaxLength="15" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="100%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblContact" runat="server" Text="Contact"></asp:Label>
                                                                <table width="100%" style="table-layout: fixed;">
                                                                    <tr>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" height="25px" valign="top" width="5%">
                                                                            <asp:Label ID="lblFirstName" runat="server" Text="First Name" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td width="15%">
                                                                            <telerik:RadTextBox ID="rtbContactFirstName" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblrfvFirstName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ControlToValidate="rtbContactFirstName"
                                                                                Display="Dynamic" ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="2%">
                                                                            <asp:Label ID="lblMI" runat="server" Text="MI" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="8%">
                                                                            <telerik:RadTextBox ID="rtbContactMI" runat="server" MaxLength="1" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" height="25px" valign="top" width="5%">
                                                                            <asp:Label ID="lblLastName" runat="server" Text="Last Name" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbContactLastName" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblrfvLastName" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvLastName" runat="server" ControlToValidate="rtbContactLastName"
                                                                                Display="Dynamic" ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="valPayrollandLegal"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="3%">
                                                                            <asp:Label ID="lblTitle" runat="server" Text="Title" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="25%">
                                                                            <telerik:RadTextBox ID="rtbContactTitle" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                                                Width="50%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblPhone" runat="server" Text="Phone" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbContactPhone" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="2%">
                                                                            <asp:Label ID="lblConExt" runat="server" Text="Ext" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="8%">
                                                                            <telerik:RadTextBox ID="rtbContactPhoneExt" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblFax" runat="server" Text="Fax" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbContactFax" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="3%">
                                                                            <asp:Label ID="lblEmail" runat="server" Text="Email" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="25%">
                                                                            <telerik:RadTextBox ID="rtbContactEmail" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                                                Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="20px">
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="100%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td width="150px">
                                                                            <asp:Label ID="lblChkPrintAccount" runat="server" Text="Check Printing Account"></asp:Label>
                                                                        </td>
                                                                        <td height="25px" width="5px">
                                                                            <asp:CheckBox ID="cbUseClientBankFlag" runat="server" />
                                                                        </td>
                                                                        <td width="150px">
                                                                            <asp:Label ID="lblUseClientBankFlag" runat="server" Text="Use Client Bank Account?"
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td width="5px">
                                                                            <asp:CheckBox ID="cbIncludeDataInMTFlag" runat="server" />
                                                                        </td>
                                                                        <td width="70px">
                                                                            <asp:Label ID="lblIncludeDataInMTFlag" runat="server" Text="Mastertax?" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td align="left" width="70px">
                                                                            <asp:Label ID="lblpsdcode" runat="server" Text="PSD Code" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td width="55px">
                                                                            <telerik:RadTextBox ID="rtbpsdcode" runat="server" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                MaxLength="6">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td align="left" width="75px">
                                                                            <asp:Label ID="lblnaiacscode" runat="server" Text="NAICS Code" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td width="55px">
                                                                            <telerik:RadTextBox ID="rtbNaicsCode" runat="server" Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                MaxLength="6">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td align="left" width="80px">
                                                                            <asp:Label ID="lblbusinessdesc" runat="server" Text="Business Desc" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="250px">
                                                                            <telerik:RadTextBox ID="rtbBusinessCode" runat="server" Width="79%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                MaxLength="40">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="100%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCheckHandlingShipping" runat="server" Text="Check Handling/Shipping Info"></asp:Label>
                                                                <table width="90%" style="table-layout: fixed;">
                                                                    <tr>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="12%">
                                                                            <asp:Label ID="lblCheckHandlingInstruction" runat="server" Text="Check Handling Instruction"
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="30%">
                                                                            <telerik:RadTextBox ID="rtbCheckHandlingInstruction" runat="server" MaxLength="512"
                                                                                Height="70px" Style="text-transform: uppercase" TextMode="MultiLine" Width="100%">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="3%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="8%">
                                                                            <asp:Label ID="lblShipToAddress" runat="server" Text="Ship To Address" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="30%">
                                                                            <telerik:RadTextBox ID="rtbShipToAddress" runat="server" MaxLength="500" Style="text-transform: uppercase"
                                                                                TextMode="MultiLine" Width="100%" Height="70px">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table width="100%" style="table-layout: fixed;">
                                                                    <tr>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="10%">
                                                                            <asp:Label ID="lnlContactName" runat="server" Text="Contact Name" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td width="15%">
                                                                            <telerik:RadTextBox ID="rtbShipToContactName" runat="server" MaxLength="40" Style="text-transform: uppercase"
                                                                                Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblChePhone" runat="server" Text="Phone" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="15%">
                                                                            <telerik:RadTextBox ID="rtbShipToContactPhone" runat="server" MaxLength="60" Style="text-transform: uppercase"
                                                                                Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td align="left" valign="top" width="5%">
                                                                            <asp:Label ID="lblCheckEmail" runat="server" Text="Email" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="25%">
                                                                            <telerik:RadTextBox ID="rtbShipToCheckEmail" runat="server" MaxLength="200" Style="text-transform: uppercase"
                                                                                Width="95%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="2%">
                                                                        </td>
                                                                        <td valign="top" width="2%">
                                                                            <asp:CheckBox ID="cbPrintACH" runat="server" />
                                                                        </td>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblPrintACH" runat="server" Text="Print ACH?" SkinID="NoBold"></asp:Label>
                                                                        </td>
                                                                        <td width="20px">
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="70%" style="table-layout: fixed;" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td width="150px">
                                                                <asp:Label ID="Label3" runat="server" Text="External Time Clock"></asp:Label>
                                                            </td>
                                                            <td align="left" height="25px" width="100px">
                                                                <asp:Label ID="lblTimeSheetImportFormat" runat="server" Text="Import Format" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td width="180px">
                                                                <telerik:RadComboBox ID="rcbTimeSheetImportFormat" Width="80%" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="EDAS" Value="EDAS" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="ETIME" Value="ETIME" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TIMEFORCE" Value="TIMEFORCE" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="BASIC" Value="BASIC" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="EZLABOR" Value="EZLABOR" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="TFALLOC" Value="TFALLOC" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="NETTIME" Value="NETTIME" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="ETIME-TR" Value="ETIME-TR" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="STRATUS" Value="STRATUS" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td width="25px">
                                                                <asp:CheckBox ID="cbDataExchange" runat="server" />
                                                            </td>
                                                            <td width="100px">
                                                                <asp:Label ID="lblDataExchange" runat="server" Text="Data Exchange?" SkinID="NoBold"
                                                                    Font-Size="Medium"></asp:Label>
                                                            </td>
                                                            <td align="center" width="2%">
                                                            </td>
                                                            <td>
                                                                <telerik:RadButton ID="rbExchangeData" runat="server" OnClientClicked="rbExchangeData_OnClientClicked"
                                                                    ToolTip="Enter value for Exchange Data" OnClientClicking="rbExchangeData_OnClientClicking"
                                                                    AutoPostBack="false" Style="text-align: center;" Text="Exchange Data" Width="120px">
                                                                </telerik:RadButton>
                                                            </td>
                                                            <td width="2%">
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table align="center" width="100%" cellspacing="0">
                                                        <tr>
                                                            <td>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="right">
                                                                <asp:ImageButton ID="imgSave" runat="server" CausesValidation="true" CommandName="Save"
                                                                    OnClientClick="return imgSave_OnClientClick(this)" Height="20px" ImageUrl="~/Picture/Update.gif"
                                                                    ToolTip="Save" ValidationGroup="valPayrollandLegal" Width="20px" />
                                                            </td>
                                                            <td>
                                                                <asp:ImageButton ID="imgCancel" runat="server" CausesValidation="true" CommandName="Cancel"
                                                                    Height="20px" ImageUrl="~/Picture/Cancel.gif" ToolTip="Cancel" Width="20px" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:EntityDataSource ID="edsPayrollStates" runat="server" DefaultContainerName="PayLegalGLEntities"
                                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                                    OrderBy="it.STATE_CODE" EntitySetName="PAYROLL_STATES">
                                                                </asp:EntityDataSource>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td style="display: none;">
                                                    <asp:CheckBox ID="cbUseClientBankFlagOld" runat="server" />
                                                    <asp:CheckBox ID="cbIncludeDataInMTFlagOld" runat="server" />
                                                    <asp:CheckBox ID="cbPrintACHOld" runat="server" />
                                                    <asp:CheckBox ID="cbDataExchangeOld" runat="server" />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadWindow ID="rwExchangeData" runat="server" AutoSize="True" Behaviors="Close, Move"
                                                        DestroyOnClose="true" KeepInScreenBounds="true" Modal="True" Title="Exchange Data"
                                                        VisibleStatusbar="false">
                                                        <ContentTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td>
                                                                        <fieldset>
                                                                            <legend>
                                                                                <asp:Label ID="lblNettimeParameters" runat="server" Text="Nettime Parameters"></asp:Label></legend>
                                                                            <table>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblWebKey" runat="server" Text="Web Key"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbWebKey" runat="server" MaxLength="60" Width="300px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblFTPSiteName" runat="server" Text="FTP Site Name"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbFTPSiteName" runat="server" MaxLength="128" Width="400px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblUsername" runat="server" Text="Username"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbFTPUsername" runat="server" MaxLength="60">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblPassword" runat="server" Text="Password"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbFTPPassword" runat="server" MaxLength="60">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </fieldset>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                            <table cellspacing="0" cellpadding="0">
                                                                <tr>
                                                                    <td>
                                                                        <fieldset>
                                                                            <legend>
                                                                                <asp:Label ID="lblStratusTimeParameters" runat="server" Text="Stratus Time Parameters"></asp:Label></legend>
                                                                            <table>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblClientID" runat="server" Text="Client ID"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbClientID" runat="server" MaxLength="20">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblSSOWebkey" runat="server" Text="SSO Webkey"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbSSOWebkey" runat="server" MaxLength="80" Width="400px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblWebserviceKey" runat="server" Text="Webservice Key"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbWebserviceKey" runat="server" MaxLength="80" Width="400px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblStratusUsername" runat="server" Text="Username"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbStratusUsername" runat="server" MaxLength="20">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblStratusPassword" runat="server" Text="Password"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbStratusPassword" runat="server" MaxLength="20">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </fieldset>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                            <table cellspacing="0" cellpadding="0">
                                                                <tr>
                                                                    <td width="150px">
                                                                    </td>
                                                                    <td>
                                                                        <fieldset>
                                                                            <legend>
                                                                                <asp:Label ID="lblLaborLevel" runat="server" Text="Labor Levels"></asp:Label></legend>
                                                                            <table>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblWorkLabourLevelNum" runat="server" Text="Work Labour Level Num"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbWorkLabourLevelNum" runat="server" MaxLength="60" Width="50px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblDepartmentLabourLevelNum" runat="server" Text="Department Labour Level Num"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbDepartmentLabourLevelNum" runat="server" MaxLength="60"
                                                                                            Width="50px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                                <tr>
                                                                                    <td>
                                                                                        <asp:Label ID="lblCostCenterLabourLevelNum" runat="server" Text="Cost Center Labour Level Num"></asp:Label>
                                                                                    </td>
                                                                                    <td>
                                                                                        <telerik:RadTextBox ID="rtbCostCenterLabourLevelNum" runat="server" MaxLength="60"
                                                                                            Width="50px">
                                                                                        </telerik:RadTextBox>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </fieldset>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ContentTemplate>
                                                    </telerik:RadWindow>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvPayroll" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollSchedule" runat="server">
                                                    </div>
                                                    <%-- <uc:PayrollSchedule ID="ucPayrollSchedules" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvGL" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollGL" runat="server">
                                                    </div>
                                                    <%--  <uc:PayrollGLSpecial ID="ucPayrollGL" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvBank" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollBank" runat="server">
                                                    </div>
                                                    <%-- <uc:PayrollBank ID="ucPayrollBank" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvSites" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollSites" runat="server">
                                                    </div>
                                                    <%-- <uc:PayrollSites ID="ucPayrollSites" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvCosting" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollCosting" runat="server">
                                                    </div>
                                                    <%--   <uc:PayrollCosting ID="ucPayrollCosting" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvTax" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollTax" runat="server">
                                                    </div>
                                                    <%-- <uc:PayrollTax ID="ucPayrollTax" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvShift" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollShift" runat="server">
                                                    </div>
                                                    <%--<uc:PayrollShift ID="ucPayrollShift" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvHours" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollHours" runat="server">
                                                    </div>
                                                    <%--  <uc:PayrollHours ID="ucPayrollHours" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvEarnings" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollEarnings" runat="server">
                                                    </div>
                                                    <%--  <uc:PayrollEarnings ID="ucPayrollEarnings" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvDeductions" runat="server" Width="100%">
                                        <table width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <div id="divPayrollDeduction" runat="server">
                                                    </div>
                                                    <%--   <uc:PayrollDeductions ID="ucPayrollDeduction" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvERMatch" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollERMatch" runat="server">
                                                    </div>
                                                    <%--   <uc:PayrollERMatch ID="ucPayrollERMatch" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvLeave" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollLeave" runat="server">
                                                    </div>
                                                    <%--  <uc:PayrollLeave ID="ucPayrollLeave" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvTimesheet" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollTimesheet" runat="server">
                                                    </div>
                                                    <%--<uc:PayrollTimesheet ID="ucPayrollTimesheet" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvWorkComp" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollWorkComp" runat="server">
                                                    </div>
                                                    <%--  <uc:PayrollWorkComp ID="ucPayrollWorkComp" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvBilling" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollBilling" runat="server">
                                                    </div>
                                                    <%--<uc:PayrollBilling ID="ucPayrollBilling" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvReports" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divPayrollReport" runat="server">
                                                    </div>
                                                    <%--<uc:PayrollReports ID="ucPayrollReport" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvEarningSets" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divEarningSets" runat="server">
                                                    </div>
                                                    <%--  <uc:PayrollEarningSet ID="ucEarningSets" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvAltKeys" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divAltKeys" runat="server">
                                                    </div>
                                                    <%-- <uc:ucAltKeys ID="ucAltKeys" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvOptionalReporting" runat="server">
                                        <table>
                                            <tr>
                                                <td>
                                                    <div id="divOptionalReporting" runat="server">
                                                    </div>
                                                    <%--<uc:PayrollOptionalReporting ID="ucOptionalReporting" runat="server" />--%>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
                            </td>
                        </tr>
                    </table>
                </td>
                <td>
                    <asp:Button ID="btnRebindData" runat="server" Style="display: none;" />
                    <asp:Button ID="btnClr" runat="server" Style="display: none;" />
                    <asp:Button ID="btnAddGrp" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfRateSeq" runat="server" />
                    <asp:HiddenField ID="hfGroupid" runat="server" />
                    <asp:HiddenField ID="hfPayrollid" runat="server" />
                    <asp:HiddenField ID="hfPayrollValue" runat="server" />
                    <asp:HiddenField ID="hfGrpNum" runat="server" />
                    <asp:HiddenField ID="hfView" runat="server" />
                </td>
            </tr>
        </table>
        <div id="divAttach" runat="server">
            <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>       
    </div>
    </form>
</body>
</html>
