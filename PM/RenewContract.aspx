<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RenewContract.aspx.vb" Inherits="PM_RenewContract" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmRenewContract" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRenewContract" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramRenewContract" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divRenewContract">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divRenewContract" LoadingPanelID="ralpRenewContract" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRenewContract" runat="server">
        <script type="text/javascript">
            // For all textbox controls
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function rcbContracts_OnClientSelectedIndexChanged(sender, args) {
                $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("GrpName"));
                $find("<%= rtbHCName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("HCName"));
                $find("<%= rtbTierType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TierType"));
                $find("<%= rtbInvType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("InvoicingType"));
                $find("<%= rtbEffDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("EffDate"));
                $find("<%= rtbTermDate.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TermDate"));
                document.getElementById("<%= hfDestHCID.ClientID %>").value = args.get_item().get_attributes().getAttribute("HCID");

                //New Contract
                $find("<%= rtbNewTierType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("TierType"));
                $find("<%= rtbNewInvType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("InvoicingType"));
                var termDate = new Date(args.get_item().get_attributes().getAttribute("TermDate"));
                $find("<%= rdpNewEffDate.ClientID %>").set_selectedDate(new Date(termDate.setDate(termDate.getDate() + 1)));
                $find("<%= rdpNewTermDate.ClientID %>").set_selectedDate(new Date(termDate.getFullYear() + 1, termDate.getMonth(), termDate.getDate() - 1));
            }

            function rbRenewContract_OnClientClicking(sender, args) {
                if ($find("<%= rcbContracts.ClientID %>").get_value() == "") {
                    alert("Please select a Contract to Renew");
                    args.set_cancel(true);
                }
            }

            function ViewTextBox_OnKeyPress(event) {
                if (event.keyCode == 8 || event.keyCode == 46 || event.keyCode == 10 || event.keyCode == 13) {
                    event.preventDefault();
                    event.stopPropagation();
                }
            }

            var alertFlag = "YES";
            function rcbContracts_OnClientItemsRequesting(sender, args) {
                args.get_context()["MatchStr"] = sender.get_text();
            }

            function rcbContracts_OnClientKeyPressing(sender, args) {

                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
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

        </script>
    </telerik:RadScriptBlock>
    <div id="divRenewContract" runat="server">
        <fieldset>
            <legend>
                <asp:Label ID="lblContractHdr" runat="server" Text="Contract"></asp:Label>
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
                            TabIndex="1" Filter="StartsWith" DataValueField="pm_contract_id" DropDownWidth="950px" ChangeTextOnKeyBoardNavigation ="true"
                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing ="rcbContracts_OnClientKeyPressing"
                            EmptyMessage="Select" OnClientSelectedIndexChanged="rcbContracts_OnClientSelectedIndexChanged" 
                            OnClientItemsRequesting="rcbContracts_OnClientItemsRequesting" OnClientItemsRequested="rcbContracts_OnClientItemsRequested">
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
                <asp:Label ID="lblContractRenew" runat="server" Text="Renewed Contract"></asp:Label>
            </legend>
            <table>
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
                            <DateInput ID="diNewEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblEffStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpNewEffDate"
                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Eff Date"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpNewTermDate" runat="server" Width="100px">
                            <DateInput ID="diNewTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblTermStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                        <asp:RequiredFieldValidator ID="rfvTermDate" runat="server" ControlToValidate="rdpNewTermDate"
                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Term Date"></asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpNewEffDate"
                            Type="Date" Display="Dynamic" ControlToCompare="rdpNewTermDate" Operator="LessThanEqual"
                            ErrorMessage="Term Date should be greater than Eff Date" ForeColor="Red"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:CheckBox ID="chkProcGrp" runat="server" Text="Copy Proc Group?" Checked="true"
                            TabIndex="4" />
                    </td>
                    <td>
                        <asp:CheckBox ID="chkCommission" runat="server" Text="Copy Commission?" Checked="true"
                            TabIndex="5" />
                    </td>
                    <td colspan="2">
                        <asp:CheckBox ID="chkMetValue" runat="server" Text="Copy Met Value?" Checked="false"
                            TabIndex="6" />
                    </td>
                </tr>
                <tr>
                    <td align="center" colspan="4">
                        <telerik:RadButton ID="rbRenewContract" runat="server" Text="Renew Contract" OnClientClicking="rbRenewContract_OnClientClicking"
                            TabIndex="7">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
        </fieldset>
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
    , hc.hc_id
FROM
	pm_contracts		pc
	JOIN health_centers	hc	ON	( hc.hc_id = pc.hc_id )
	JOIN groups		    g	ON	( g.grp_id = hc.grp_id )
ORDER BY
	pc.effective_date desc"></asp:SqlDataSource>
        <asp:HiddenField ID="hfDestHCID" runat="server" />
    </div>
    </form>
</body>
</html>
