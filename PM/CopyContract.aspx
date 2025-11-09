<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyContract.aspx.vb" Inherits="PM_CopyContract" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmCopyContract" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCopyContract" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCopyContract" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divCopyContract">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divCopyContract" LoadingPanelID="ralpCopyContract" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCopyContract" runat="server">
        <script type="text/javascript">
            // For all textbox controls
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

            function rcbContracts_OnClientSelectedIndexChanged(sender, args) {
                $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("GrpName"));
                $find("<%= rtbHCName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("HCName"));
                $find("<%= rtbTierType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TierType"));
                $find("<%= rtbInvType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("InvoicingType"));
                $find("<%= rtbEffDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("EffDate"));
                $find("<%= rtbTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TermDate"));

                //New Contract
                $find("<%= rtbNewTierType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TierType"));
                $find("<%= rtbNewInvType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("InvoicingType"));
                var termDate = new Date(args.get_item().get_attributes().getAttribute("TermDate"));
                $find("<%= rdpNewEffDate.ClientID %>").set_selectedDate(new Date(termDate.setDate(termDate.getDate() + 1)));
                $find("<%= rdpNewTermDate.ClientID %>").set_selectedDate(new Date(termDate.getFullYear() + 1, termDate.getMonth(), termDate.getDate() - 1));
            }

            function rbCopyContract_OnClientClicking(sender, args) {
                if ($find("<%= rcbContracts.ClientID %>").get_value() == "") {
                    alert("Please select a Contract to Copy");
                    args.set_cancel(true);
                }
                else if ($find("<%= rcbGroupWithHC.ClientID %>").get_value() == "") {
                    alert("Please select a Group and HealthCenter to Copy");
                    args.set_cancel(true);
                }
            }

            function ViewTextBox_OnKeyPress(event) {
                if (event.keyCode == 8 || event.keyCode == 46 || event.keyCode == 10 || event.keyCode == 13) {
                    event.preventDefault();
                    event.stopPropagation();
                }
            }

            function rcbHealthCenter_OnClientDropDownOpening(sender, args) {
                sender.trackChanges();
                sender.get_items().clear();
                sender.commitChanges();
                sender.requestItems();
            }

            function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                args.get_context()["GroupID"] = document.getElementById("<%= hfGroupId.ClientID %>").value;
            }

            function rcbContracts_OnClientItemsRequesting(sender, args) {
                args.get_context()["MatchStr"] = sender.get_text();
            }

            function rcbContracts_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {
                            // item.select();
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
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }


            function rcbGroupWithHC_OnClientItemsRequesting(sender, args) {
                args.get_context()["MatchStr"] = sender.get_text();
            }

            var alertFlag = "YES";

            function rcbGroupWithHC_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {
                            // item.select();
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
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbGroupWithHC_OnClientSelectedIndexChanged(sender, args) {
                document.getElementById("<%= hfGroupId.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpID");
                $find("<%= rtbCopyGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("GrpName"));
                $find("<%= rtbCopyHealthCenter.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("HCName"));
            }
            function rcbContracts_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                        sender.set_value(sender.get_highlightedItem().get_value());


                    }
                }
            }
            function rcbGroupWithHC_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                        sender.set_value(sender.get_highlightedItem().get_value());


                    }
                }

            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divCopyContract" runat="server">
        <fieldset>
            <legend>
                <asp:Label ID="lblContractHdr" runat="server" Text="Contract Copy From"></asp:Label>
            </legend>
            <table>
                <tr>
                    <td>
                        <asp:Label ID="lblSelGrpNum" runat="server" Text="Group # "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblSelGrpName" runat="server" Text="Group Name "></asp:Label>
                    </td>
                    <td colspan="2">
                        <asp:Label ID="lblSelHcName" runat="server" Text="Health Center "></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadComboBox ID="rcbContracts" runat="server" Width="200px" DataTextField="grp_num"
                            TabIndex="1" Filter="Contains" DataValueField="pm_contract_id" DropDownWidth="950px"
                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                            ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbContracts_OnClientSelectedIndexChanged"
                            OnClientKeyPressing="rcbContracts_OnClientKeyPressing" OnClientItemsRequesting="rcbContracts_OnClientItemsRequesting"
                            OnClientItemsRequested="rcbContracts_OnClientItemsRequested">
                            <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetContracts">
                            </WebServiceSettings>
                            <HeaderTemplate>
                                <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                    <tr>
                                        <td align="left" style="width: 8%">
                                            <asp:Label ID="lblGrpNumHdr" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 14%">
                                            <asp:Label ID="lblGrpNameHdr" runat="server" Text="Name"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 14%">
                                            <asp:Label ID="lblHCNameHdr" runat="server" Text="Health Center"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 10%">
                                            <asp:Label ID="lblTierTypeHdr" runat="server" Text="Tier Type"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 7%">
                                            <asp:Label ID="lblInvTypeHdr" runat="server" Text="Invoicing Type"></asp:Label>
                                        </td>
                                        <td align="center" style="width: 6%">
                                            <asp:Label ID="lblEffDateHdr" runat="server" Text="Eff Date"></asp:Label>
                                        </td>
                                        <td align="center" style="width: 6%">
                                            <asp:Label ID="lblTermDateHdr" runat="server" Text="Term Date"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                <table width="100%" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                    <tr>
                                        <td valign="top" align="left" style="width: 8%">
                                            #= Text #
                                        </td>
                                        <td valign="top" align="left" style="width: 14%">
                                            #= Attributes.GrpName #
                                        </td>
                                        <td valign="top" align="left" style="width: 14%">
                                            #= Attributes.HCName #
                                        </td>
                                        <td valign="top" align="left" style="width: 10%">
                                            #= Attributes.TierType #
                                        </td>
                                        <td valign="top" align="left" style="width: 7%">
                                            #= Attributes.InvoicingType #
                                        </td>
                                        <td valign="top" align="center" style="width: 6%">
                                            #= Attributes.EffDate #
                                        </td>
                                        <td valign="top" align="center" style="width: 6%">
                                            #= Attributes.TermDate #
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                        </telerik:RadComboBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="250px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td colspan="2">
                        <telerik:RadTextBox ID="rtbHCName" runat="server" Width="250px" ReadOnly="true" onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblSelTierType" runat="server" Text="Tier Type "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblSelInvType" runat="server" Text="Invoicing Type"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblSelEffDate" runat="server" Text="Eff Date"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblSelTermDate" runat="server" Text="Term Date"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadTextBox ID="rtbTierType" runat="server" Width="200px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbInvType" runat="server" Width="250px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbEffDate" runat="server" Width="125px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbTermDate" runat="server" Width="125px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                </tr>
            </table>
        </fieldset>
        <fieldset>
            <legend>
                <asp:Label ID="lblContractRenew" runat="server" Text="Contract Copy To"></asp:Label>
            </legend>
            <table>
                <tr>
                    <td>
                        <asp:Label ID="lblCopyGrpHdr" runat="server" Text="Group #"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblCopyGrpName" runat="server" Text="Group Name"></asp:Label>
                    </td>
                    <td colspan="2">
                        <asp:Label ID="lblCopyHCHdr" runat="server" Text="Health Center"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <telerik:RadComboBox ID="rcbGroupWithHC" runat="server" Width="200px" Filter="Contains"
                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbGroupWithHC_OnClientKeyPressing"
                            TabIndex="2" EmptyMessage="Select" HighlightTemplatedItems="true" MarkFirstMatch="true"
                            DropDownWidth="600px" EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbGroupWithHC_OnClientSelectedIndexChanged"
                            OnClientItemsRequesting="rcbGroupWithHC_OnClientItemsRequesting" OnClientItemsRequested="rcbGroupWithHC_OnClientItemsRequested">
                            <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroupsWithHC">
                            </WebServiceSettings>
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group #">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 250px">
                                            <asp:Label ID="lblName" runat="server" Text="Group Name">
                                            </asp:Label>
                                        </td>
                                        <td align="left" style="width: 250px;">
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
                                        <td align="left" valign="top" style="width: 250px; white-space: normal;">
                                            #= Attributes.HCName #
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                        </telerik:RadComboBox>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbCopyGrpName" runat="server" Width="250px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td colspan="2">
                        <telerik:RadTextBox ID="rtbCopyHealthCenter" runat="server" Width="250px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                        <%--<telerik:RadComboBox ID="rcbHealthCenter" runat="server" EnableLoadOnDemand="true"
                            Width="250px" EmptyMessage="Select" AutoPostBack="false" DropDownWidth="300px"
                            DataTextField="hc_name" DataValueField="hc_id" OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting"
                            OnClientDropDownOpening="rcbHealthCenter_OnClientDropDownOpening">
                        </telerik:RadComboBox>--%>
                        <asp:Label ID="lblHCStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                        <%--<asp:RequiredFieldValidator ID="rfvHealthCenter" runat="server" ControlToValidate="rcbHealthCenter"
                            ValidationGroup="ValidateCopyContract" Display="Dynamic" ForeColor="Red" ErrorMessage="Please select Health Center"></asp:RequiredFieldValidator>--%>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblNewTierType" runat="server" Text="Tier Type "></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblNewInvType" runat="server" Text="Invoicing Type"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblNewEffDate" runat="server" Text="Eff Date"></asp:Label>
                    </td>
                    <td>
                        <asp:Label ID="lblNewTermDate" runat="server" Text="Term Date"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbNewTierType" runat="server" Width="200px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td valign="top">
                        <telerik:RadTextBox ID="rtbNewInvType" runat="server" Width="250px" ReadOnly="true"
                            onkeydown="ViewTextBox_OnKeyPress(event)">
                        </telerik:RadTextBox>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpNewEffDate" runat="server" Width="100px">
                            <DateInput ID="diNewEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblEffStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpNewEffDate"
                            ValidationGroup="ValidateCopyContract" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Eff Date"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpNewTermDate" runat="server" Width="100px">
                            <DateInput ID="diNewTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblTermStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                        <asp:RequiredFieldValidator ID="rfvTermDate" runat="server" ControlToValidate="rdpNewTermDate"
                            ValidationGroup="ValidateCopyContract" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Term Date"></asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpNewEffDate"
                            Type="Date" Display="Dynamic" ControlToCompare="rdpNewTermDate" Operator="LessThanEqual"
                            ErrorMessage="Term Date should be greater than Eff Date" ForeColor="Red"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:CheckBox ID="chkProcGrp" runat="server" Text="Copy Proc Group?" Checked="true"
                            TabIndex="5" />
                    </td>
                    <td colspan="3">
                        <asp:CheckBox ID="chkCommission" runat="server" Text="Copy Commission?" Checked="true"
                            TabIndex="6" />
                    </td>
                </tr>
                <tr>
                    <td align="center" colspan="4">
                        <telerik:RadButton ID="rbCopyContract" runat="server" Text="Copy Contract" ValidationGroup="ValidateCopyContract"
                            OnClientClicking="rbCopyContract_OnClientClicking" ToolTip="Copy Contract" TabIndex="7">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </fieldset>
        <asp:HiddenField ID="hfGroupId" runat="server" />
        <asp:SqlDataSource ID="sdsContracts" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
	g.grp_num
	, g.name
	, hc.hc_name
	, pc.tier_type
	, pc.invoicing_type
	, TO_CHAR(pc.effective_date, 'MM-DD-RRRR') EffDate
	, TO_CHAR(pc.termination_date, 'MM-DD-RRRR') TermDate
    , pc.termination_date
    , pc.pm_contract_id
FROM
	pm_contracts		pc
	JOIN health_centers	hc	ON	( hc.hc_id = pc.hc_id )
	JOIN groups		    g	ON	( g.grp_id = hc.grp_id )
ORDER BY
	pc.effective_date desc"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsGroups" runat="server" ProviderName="System.Data.OracleClient">
        </asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsHealthCenter" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                hc.hc_name
                , g.name
                , hc.hc_id
FROM
                health_centers hc
                JOIN groups g  ON (g.grp_id=hc.grp_id)
WHERE
                hc.display_flag = 'Y'
                AND g.grp_id=:P_GRP_ID
ORDER BY
                g.name, hc.hc_name">
            <SelectParameters>
                <asp:Parameter Name="P_GRP_ID" />
            </SelectParameters>
        </asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
