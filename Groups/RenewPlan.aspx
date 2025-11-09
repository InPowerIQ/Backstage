<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RenewPlan.aspx.vb" Inherits="Groups_RenewPlan" %>

<%@ Register Src="~/Tools/ucGroupPlanSearch.ascx" TagName="ucGroupPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRnwPlan" runat="server">
    <telerik:RadScriptManager ID="rsmRnwPlan" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRnwPlan" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampRnwPlan" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tb1RenewPln">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tb1RenewPln" LoadingPanelID="ralpRnwPlan" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCpyPlan" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";

            function rbFind_OnClientClicked(sender) {
                ucGroupPlanSearch("RENEW");
                return false;
            }

            function ReturnSelectedPlan(GrpNum, Nme, PlnNum, PlnDesc, Efdte, TrmDte, TypCode, NwEff, NwTerm, grp_id, pln_id) {
                document.getElementById("<%= hfRnewGrpId.ClientID %>").value = grp_id;
                document.getElementById("<%= hfRenewPlnId.ClientID %>").value = pln_id;
                $find("<%= rcbRnwGroupNum.ClientID %>").set_text(GrpNum);
                $find("<%= rtbRnwGrpName.ClientID %>").set_value(Nme);
                $find("<%= rtbRnwPlan.ClientID %>").set_value(PlnNum);
                $find("<%= rtbRnwDescription.ClientID %>").set_value(PlnDesc);
                $find("<%= rdpRnwEffDate.ClientID %>").set_selectedDate(new Date(Efdte));
                $find("<%= rdpRnwTermDate.ClientID %>").set_selectedDate(new Date(TrmDte));
                $find("<%= rdpRnwNewEff.ClientID %>").set_selectedDate(new Date(NwEff));
                $find("<%= rdpRnwNewTerm.ClientID %>").set_selectedDate(new Date(NwTerm));
                $find("<%= rtbRnwNewDesc.ClientID %>").set_value(PlnDesc);
                $find("<%= rtbRnwNewPlanNum.ClientID %>").set_value("");
                document.getElementById("<%= chRnwNetwk.ClientID %>").checked = true;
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

            function Page_Load() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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



            function rcbRnwGroupNum_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["FilterStr"] = "RENEW";
            }

            function rcbRnwGroupNum_OnClientItemsRequested(sender, args) {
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

            function rcbRnwGroupNum_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbRnwGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Name"));
                    $find("<%= rtbRnwPlan.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Plan"));
                    $find("<%= rtbRnwDescription.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Desc"));
                    $find("<%= rdpRnwEffDate.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("EffDate")));
                    $find("<%= rdpRnwTermDate.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("TermDate")));
                    $find("<%= rdpRnwNewEff.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("NwEffDate")));
                    $find("<%= rdpRnwNewTerm.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("NwTermDate")));
                    $find("<%= rtbRnwNewDesc.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Desc"));
                    document.getElementById("<%= chRnwNetwk.ClientID %>").checked = true;
                    document.getElementById("<%= hfRnewGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpId");
                    document.getElementById("<%= hfRenewPlnId.ClientID %>").value = args.get_item().get_attributes().getAttribute("PlnId");
                    $find("<%= rtbRnwNewPlanNum.ClientID %>").set_value("");
                }
            }

            function rcbRnwGroupNum_DropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $find("<%= rtbRnwGrpName.ClientID %>").set_value("");
                    $find("<%= rtbRnwPlan.ClientID %>").set_value("");
                    $find("<%= rtbRnwDescription.ClientID %>").set_value("");
                    $find("<%= rdpRnwEffDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpRnwTermDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpRnwNewEff.ClientID %>").set_selectedDate("");
                    $find("<%= rdpRnwNewTerm.ClientID %>").set_selectedDate("");
                    $find("<%= rtbRnwNewDesc.ClientID %>").set_value("");
                    $find("<%= rtbRnwNewPlanNum.ClientID %>").set_value("");
                    document.getElementById("<%= chRnwNetwk.ClientID %>").checked = true;
                    document.getElementById("<%= hfRnewGrpId.ClientID %>").value = "";
                    document.getElementById("<%= hfRenewPlnId.ClientID %>").value = "";
                }
            }

            function rcbRnwGroupNum_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_attributes().getAttribute("PlnId"));
                    }
                }
            }    
                    
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tb1RenewPln" runat="server">
            <tr>
                <td valign="top">
                    <table id="tb1RwPlan" runat="server">
                        <tr>
                            <td valign="top">
                                <asp:HiddenField ID="hfRnewGrpId" runat="server" />
                                <asp:HiddenField ID="hfRenewPlnId" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblLegRnwPlan" runat="server" Text="Renew"></asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top" style="padding-left: 10px">
                                                <asp:ImageButton ID="ibFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Renew Plan" OnClientClick="return rbFind_OnClientClicked(this);" />
                                            </td>
                                            <td style="padding-left: 20px" valign="top">
                                                <asp:Label ID="lblRwGroups" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadComboBox ID="rcbRnwGroupNum" runat="server" AppendDataBoundItems="true"
                                                    EmptyMessage="" Filter="StartsWith" Width="125px" DropDownWidth="750px" HighlightTemplatedItems="true"
                                                    TabIndex="1" OnClientKeyPressing="rcbRnwGroupNum_OnClientKeyPressing" AutoPostBack="false"
                                                    EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientItemsRequesting="rcbRnwGroupNum_OnClientItemsRequesting"
                                                    OnClientItemsRequested="rcbRnwGroupNum_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbRnwGroupNum_OnClientSelectedIndexChanged"
                                                    OnClientDropDownClosed="rcbRnwGroupNum_DropDownClosed" ChangeTextOnKeyBoardNavigation="true">
                                                    <WebServiceSettings Path="~/wsGroups.asmx" Method="GetCopyRenewPlan">
                                                    </WebServiceSettings>
                                                    <HeaderTemplate>
                                                        <table width="750px;" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                            <tr>
                                                                <td style="width: 50px;" align="left" valign="top">
                                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num" Width="100%"></asp:Label>
                                                                </td>
                                                                <td style="width: 100px;" align="left" valign="top">
                                                                    <asp:Label ID="lblGroupName" runat="server" Text="Name" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                                <td style="width: 40px;" align="left" valign="top">
                                                                    <asp:Label ID="lblPlan" runat="server" Text="Plan Num" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                                <td style="width: 100px;" align="left" valign="top">
                                                                    <asp:Label ID="lblPlnDesc" runat="server" Text="Description" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                                <td style="width: 60px;" align="center" valign="top">
                                                                    <asp:Label ID="lblEffDte" runat="server" Text="Eff Date" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                                <td style="width: 60px;" align="center" valign="top">
                                                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                                <td style="width: 40px;" align="left" valign="top">
                                                                    <asp:Label ID="lblStatus" runat="server" Text="Status" Width="100%">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                            <table  width="750px;" cellpadding="0" cellspacing="0" style="table-layout: fixed;">
                                                        <tr>
                                                            <td style="width: 50px;"  align="left" valign="top">
                                                               #= Text #
                                                            </td>
                                                           <td style="width: 100px;" align="left" valign="top">
                                                                #= Attributes.Name #     
                                                            </td>
                                                                  <td style="width: 40px;" align="left" valign="top">
                                                                #= Attributes.Plan #     
                                                            </td>
                                                                  <td style="width: 100px;" align="left" valign="top">
                                                                #= Attributes.Desc #     
                                                            </td>
                                                             <td style="width: 60px;" align="center" valign="top">
                                                                #= Attributes.EffDte #     
                                                            </td>
                                                                <td style="width: 60px;" align="center" valign="top">
                                                                #= Attributes.TrmDte #     
                                                            </td>
                                                               <td style="width: 40px;" align="left" valign="top">
                                                                #= Attributes.Status #     
                                                            </td>
                                                          </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblRnwName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbRnwGrpName" runat="server" ReadOnly="true" Width="250px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblRnwEffDate" runat="server" Text="Eff Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpRnwEffDate" runat="server" Width="100px" DatePopupButton-Enabled="false">
                                                    <DateInput ID="dirdpEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Enabled="false">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-left: 52px" colspan="2" valign="top">
                                                <asp:Label ID="lblRnwPlan" runat="server" Text="Plan Num"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbRnwPlan" runat="server" Width="125px" ReadOnly="true"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblRnwPlnDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbRnwDescription" runat="server" ReadOnly="true" Width="250px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblRnwTermDate" runat="server" Text="Term Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpRnwTermDate" runat="server" Width="100px" DatePopupButton-Enabled="false">
                                                    <DateInput ID="dirdpTermDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Enabled="false">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblRnwNewPlan" runat="server" Text="Renewal Plan Details"></asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td style="padding-left: 50px" valign="top">
                                                <asp:Label ID="lblRnwPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                            </td>
                                            <td style="padding-left: 10px" valign="top">
                                                <telerik:RadTextBox ID="rtbRnwNewPlanNum" runat="server" Width="100px" TabIndex="2"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblRnwNwPln" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvRnwPlanNum" runat="server" Text="</br>Please enter Plan Number"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbRnwNewPlanNum" ValidationGroup="vgRnwPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 23px" valign="top">
                                                <asp:Label ID="lblRnwNewDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td style="padding-left: 2px" valign="top">
                                                <telerik:RadTextBox ID="rtbRnwNewDesc" runat="server" Width="250px" TabIndex="3"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblRnwDe" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvRnwPlanDesc" runat="server" Text="</br>Please enter Plan Description"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbRnwNewDesc" ValidationGroup="vgRnwPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 20px" valign="top">
                                                <asp:Label ID="lblRnwNewPlnEff" runat="server" Text="Eff Date"></asp:Label>
                                            </td>
                                            <td valign="top" style="padding-left: 4px">
                                                <telerik:RadDatePicker ID="rdpRnwNewEff" runat="server" Width="100px">
                                                    <DateInput ID="dirdpRnwNewEff" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lbReqRnw" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvPlanEffDate" runat="server" Text="</br>Please enter Eff Date"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpRnwNewEff" ValidationGroup="vgRnwPlan"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-left: 48px" colspan="2" valign="top">
                                                <asp:CheckBox ID="chRnwNetwk" runat="server" Text="Copy Network" TabIndex="5" />
                                            </td>
                                            <td style="padding-left: 22px" valign="top" colspan="2">
                                                <telerik:RadButton ID="rbRenewPlan" runat="server" Text="Renew Plan" AutoPostBack="true"
                                                    TabIndex="7" ValidationGroup="vgRnwPlan">
                                                </telerik:RadButton>
                                            </td>
                                            <td style="padding-left: 20px" valign="top">
                                                <asp:Label ID="lblRnwNewPlnTerm" runat="server" Text="Term Date"></asp:Label>
                                            </td>
                                            <td valign="top" style="padding-left: 2px">
                                                <telerik:RadDatePicker ID="rdpRnwNewTerm" runat="server" Width="100px">
                                                    <DateInput ID="dirdpRnwNewTerm" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="LblRnwNewTerm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvRnwNewTerm" runat="server" Text="</br>Please enter Term Date"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpRnwNewTerm" ValidationGroup="vgRnwPlan"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top" colspan="6" align="right" style="padding-left: 45px">
                                                <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpRnwNewTerm"
                                                    ErrorMessage="</br>Check the Effective/Termination Date Range" Display="Dynamic"
                                                    Operator="LessThan" ControlToValidate="rdpRnwNewEff" ForeColor="Red" ValidationGroup="vgRnwPlan"
                                                    Type="Date"></asp:CompareValidator>
                                                <asp:CompareValidator ID="cvValEffDate" runat="server" ControlToCompare="rdpRnwTermDate"
                                                    ErrorMessage="</br>Check the Renewal Plan Effective/Termination</br>Date Range with Source Plan Termination Date"
                                                    Display="Dynamic" Operator="GreaterThanEqual" ControlToValidate="rdpRnwNewEff"
                                                    ForeColor="Red" ValidationGroup="vgRnwPlan" Type="Date"></asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </fieldset>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <UC:ucGroupPlanSearch ID="ucGroupPlanSearch" runat="server" />
    </div>
    </form>
</body>
</html>
