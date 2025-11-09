<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyPlan.aspx.vb" Inherits="CopyPlan" %>

<%@ Register Src="~/Tools/ucGroupPlanSearch.ascx" TagName="ucGroupPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCopyPlan" runat="server">
    <telerik:RadScriptManager ID="rsmCpyPlan" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCopyPlan" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampCopyPlan" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tb1CpyPlan">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tb1CpyPlan" LoadingPanelID="ralpCopyPlan" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCpyPlan" runat="server">
        <script type="text/javascript">
            var alertFlag = "YES";
            function rbFind_OnClientClicked(sender) {
                ucGroupPlanSearch("COPY");
                return false;
            }

            function ReturnSelectedPlan(GrpNum, Nme, PlnNum, PlnDesc, Efdte, TrmDte, TypCode, NwEff, NwTerm, grp_id, pln_id) {
                document.getElementById("<%= hfCopyGrpId.ClientID %>").value = grp_id;
                document.getElementById("<%= hfCopyPlnId.ClientID %>").value = pln_id;
                $find("<%= rcbGroupNum.ClientID %>").set_text(GrpNum);
                $find("<%= rtbGrpName.ClientID %>").set_value(Nme);
                $find("<%= rtbPlan.ClientID %>").set_value(PlnNum);
                $find("<%= rtbDescription.ClientID %>").set_value(PlnDesc);
                $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(Efdte));
                $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(TrmDte));
                $find("<%= rtbType.ClientID %>").set_value(TypCode);
                $find("<%= rdpNewEff.ClientID %>").set_selectedDate(new Date(NwEff));
                $find("<%= rdpNewTerm.ClientID %>").set_selectedDate(new Date(NwTerm));
                $find("<%= rtbNewDesc.ClientID %>").set_value(PlnDesc);
                $find("<%= rtbNewPlanNum.ClientID %>").set_value("");
                var item = $find("rcbPlanType").findItemByText(TypCode);
                if (item != null) {
                    item.select();
                }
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

            function rcbGroupNum_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["FilterStr"] = "COPY";
            }

            function rcbGroupNum_OnClientItemsRequested(sender, args) {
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

            function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGrpName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Name"));
                    $find("<%= rtbPlan.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Plan"));
                    $find("<%= rtbDescription.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Desc"));
                    $find("<%= rtbType.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Code"));
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("EffDate")));
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("TermDate")));
                    $find("<%= rdpNewEff.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("NwEffDate")));
                    $find("<%= rdpNewTerm.ClientID %>").set_selectedDate(new Date(args.get_item().get_attributes().getAttribute("NwTermDate")));
                    $find("<%= rtbNewDesc.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("Desc"));
                    $find("<%= rtbNewPlanNum.ClientID %>").set_value("");
                    var item = $find("<%= rcbPlanType.ClientID %>").findItemByText(args.get_item().get_attributes().getAttribute("Code"));
                    if (item != null) {
                        item.select();
                    }
                    document.getElementById("<%= hfCopyGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpId");
                    document.getElementById("<%= hfCopyPlnId.ClientID %>").value = args.get_item().get_attributes().getAttribute("PlnId");
                }
            }

            function rcbGroupNum_DropDownClosed(sender, args) {
                if (sender.get_selectedItem() == null) {
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    $find("<%= rtbPlan.ClientID %>").set_value("");
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rtbType.ClientID %>").set_value("");
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpNewEff.ClientID %>").set_selectedDate("");
                    $find("<%= rdpNewTerm.ClientID %>").set_selectedDate("");
                    $find("<%= rtbNewDesc.ClientID %>").set_value("");
                    $find("<%= rcbPlanType.ClientID %>").set_value("");
                    $find("<%= rcbPlanType.ClientID %>").set_text("");
                    $find("<%= rtbNewPlanNum.ClientID %>").set_value("");
                    document.getElementById("<%= chCpyNetw.ClientId %>").checked = "";
                    document.getElementById("<%= chCpyAltKeys.ClientId %>").checked = "";
                    document.getElementById("<%= hfCopyGrpId.ClientID %>").value = "";
                    document.getElementById("<%= hfCopyPlnId.ClientID %>").value = "";
                }
            }

            function rcbGroupNum_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_attributes().getAttribute("PlnId"));
                    }
                }
            }

            function rcbPlanType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }    

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tb1CpyPlan" runat="server">
            <tr>
                <td valign="top">
                    <table id="tb1Plan" runat="server">
                        <tr>
                            <td valign="top">
                                <asp:HiddenField ID="hfCopyGrpId" runat="server" />
                                <asp:HiddenField ID="hfCopyPlnId" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblCpyFrmPlan" runat="server" Text="Copy From"></asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td valign="top" style="padding-left: 10px">
                                                <asp:ImageButton ID="imgCpyPlan" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Enter value for Copy From" OnClientClick="return rbFind_OnClientClicked(this);" />
                                            </td>
                                            <td style="padding-left: 20px" valign="top">
                                                <asp:Label ID="lblGroups" runat="server" Text="Group"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadComboBox ID="rcbGroupNum" runat="server" AppendDataBoundItems="true"
                                                    EmptyMessage="" Filter="StartsWith" Width="105px" DropDownWidth="750px" HighlightTemplatedItems="true"
                                                    TabIndex="1" AutoPostBack="false" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                    OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting" OnClientItemsRequested="rcbGroupNum_OnClientItemsRequested"
                                                    OnClientKeyPressing="rcbGroupNum_OnClientKeyPressing" OnClientDropDownClosed="rcbGroupNum_DropDownClosed"
                                                    OnClientSelectedIndexChanged="rcbGroupNum_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true">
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
                                                                    <asp:Label ID="lblPlan" runat="server" Text="Plan" Width="100%">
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
                                                                <td style="width: 60px;" align="left" valign="top">
                                                                    <asp:Label ID="lblCode" runat="server" Text="Code">
                                                                    </asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                            <table  width="750px;"  cellpadding="0" cellspacing="0" style="table-layout: fixed;" >
                                                        <tr>
                                                            <td style="width: 50px;"  align="left" valign="top">
                                                               #= Text #
                                                            </td>
                                                            <td  style="width: 100px;"  align="left" valign="top">
                                                                #= Attributes.Name #     
                                                            </td>
                                                               <td style="width: 40px;" align="left" valign="top">
                                                                #= Attributes.Plan #     
                                                            </td>
                                                               <td style="width: 100px;" align="left" valign="top" >
                                                                #= Attributes.Desc #     
                                                            </td>
                                                              <td style="width: 60px;" align="center" valign="top">
                                                                #= Attributes.EffDte #     
                                                            </td>
                                                              <td style="width: 60px;" align="center"  valign="top">
                                                                #= Attributes.TrmDte #     
                                                            </td>
                                                              <td style="width: 40px;" align="left"  valign="top">
                                                                #= Attributes.Status #     
                                                            </td>
                                                              <td style="width: 60px;" align="left"  valign="top">
                                                                #= Attributes.Code #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblGroupNum" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvGroupNum" runat="server" Text="</br>Please enter Group Number"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rcbGroupNum" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 20px; width: 50px" valign="top">
                                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px" DatePopupButton-Enabled="false">
                                                    <DateInput ID="dirdpEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Enabled="false">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbType" runat="server" Width="80px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-left: 52px" colspan="2" valign="top">
                                                <asp:Label ID="lblPlan" runat="server" Text="Plan"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbPlan" runat="server" Width="104px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 30px" valign="top">
                                                <asp:Label ID="lblPlnDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" Width="250px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="padding-left: 20px" valign="top" width="60px">
                                                <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" DatePopupButton-Enabled="false"
                                                    onkeydown="PreventBackSpaceTemp(this, event);">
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
                            <td valign="top">
                                <fieldset>
                                    <legend>
                                        <asp:Label ID="lblCpyNewPlan" runat="server" Text="Copy To/New Plan Details"></asp:Label>
                                    </legend>
                                    <table>
                                        <tr>
                                            <td style="padding-left: 50px" valign="top" width="60px">
                                                <asp:Label ID="lblNewPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                            </td>
                                            <td style="padding-left: 10px" valign="top">
                                                <telerik:RadTextBox ID="rtbNewPlanNum" runat="server" Width="104px" TabIndex="2"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblNwPln" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvPlanNum" runat="server" Text="</br>Please enter Plan Number"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbNewPlanNum" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 15px" valign="top">
                                                <asp:Label ID="lblNewDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td style="padding-left: 4px" valign="top">
                                                <telerik:RadTextBox ID="rtbNewDesc" runat="server" Width="250px" TabIndex="3">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblDe" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvPlanDesc" runat="server" Text="</br>Please enter Description"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rtbNewDesc" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 10px" valign="top">
                                                <asp:Label ID="lblNewPlnEff" runat="server" Text="Eff Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpNewEff" runat="server" Width="100px">
                                                    <DateInput ID="dirdpNewEff" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lbReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvPlanEffDate" runat="server" Text="  </br>Please enter Eff Date"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpNewEff" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-left: 50px" valign="top">
                                                <asp:Label ID="lblNewType" runat="server" Text="Plan Type"></asp:Label>
                                            </td>
                                            <td style="padding-left: 10px" valign="top">
                                                <telerik:RadComboBox ID="rcbPlanType" runat="server" DataSourceID="sdsPlanTypes"
                                                    Filter="StartsWith" OnClientKeyPressing="rcbPlanType_OnClientKeyPressing" TabIndex="5"
                                                    AppendDataBoundItems="true" DataTextField="PLN_TYP_CODE" Width="104px" DataValueField="PLN_TYP_ID"
                                                    DropDownWidth="102px" EmptyMessage="Select" MarkFirstMatch="true" HighlightTemplatedItems="true">
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblTypReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvPlanType" runat="server" Text=" </br>Please select Plan Type"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rcbPlanType" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 23px" colspan="2" valign="top">
                                                <asp:CheckBox ID="chCpyNetw" runat="server" Text="Copy Network?" TabIndex="6" />
                                                <asp:CheckBox ID="chCpyAltKeys" runat="server" Text="Copy Alt Keys?" TabIndex="7" />
                                            </td>
                                            <td style="padding-left: 10px" valign="top" width="60px">
                                                <asp:Label ID="lblNewPlnTerm" runat="server" Text="Term Date"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpNewTerm" runat="server" Width="100px">
                                                    <DateInput ID="dirdpNewTerm" runat="server" DateFormat="MM-dd-yyyy" TabIndex="8"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblterm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvterm" runat="server" Text="</br>Please enter Term Date"
                                                    ForeColor="Red" Display="Dynamic" ControlToValidate="rdpNewTerm" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="padding-left: 45px" valign="top">
                                                <telerik:RadButton ID="rbCopyPlan" runat="server" Text="Copy Plan" AutoPostBack="true"
                                                    ValidationGroup="vgCpyPlan" Width="78px" TabIndex="9" ToolTip="Enter value for Copy Plan">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr style="padding-left: 45px" valign="top">
                                            <td valign="top" colspan="6" align="right" style="padding-left: 45px">
                                                <asp:CompareValidator ID="cvCpyValTermDate" runat="server" ControlToCompare="rdpNewTerm"
                                                    ErrorMessage="Check the Effective/Termination Date Range" Display="Dynamic"
                                                    Operator="LessThan" ControlToValidate="rdpNewEff" ForeColor="Red" ValidationGroup="vgCpyPlan"
                                                    Type="Date"></asp:CompareValidator>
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
        <asp:SqlDataSource ID="sdsPlanTypes" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT 
                                pln_typ_code
                                ,pln_typ_id
                           FROM 
                                plan_types 
                        ORDER BY 
                                pln_typ_code"></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
