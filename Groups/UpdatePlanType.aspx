<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpdatePlanType.aspx.vb"
    Inherits="Groups_UpdatePlanType" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPlanSearch.ascx" TagName="ucPlanSearch" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUpdatePlanType" runat="server">
    <telerik:RadScriptManager ID="rsmUpdatePlanType" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpUpdatePlanType" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramUpdatePlanType" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbUpdatePlanType" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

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

            function pageLoad() {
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

            function rcbComboBox_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                        sender.commitChanges();
                    }
                }
            }

            function rcbScheduleType_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        $find("<%= rcbScheduleType.ClientID %>").findItemByValue(sender.get_highlightedItem().get_value()).select();
                    }
                }
            }

            function rcb_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }
            }

            function imgbtnFind_OnClientClick(sender) {
                ucSearchGroup("", "Y");
                return false;
            }

            function ucSearchGroupResult(grpNum, grpID, ACAReport, GroupName, context) {
                $find("<%= rcbGroup.ClientID%>").clearItems();
                $find("<%= rcbGroup.ClientID%>").clearSelection();
                $find("<%= rcbGroup.ClientID%>").set_text(grpNum);
                document.getElementById("<%= hfSelGrpId.ClientID %>").value = grpID;
                BindGroup();
            }

            function imgPlnFind_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                }
                else {
                    document.getElementById("<%= ucPlanSearch.ClientID %>" + "_hfPlanSeaGrpID").value = document.getElementById("<%= hfSelGrpID.ClientID%>").value;
                    ucPlanSearch("");
                }
                return false;
            }

            function ucPlanSearchReturn(GridCtrlID, PlnID, PlanNum, PlanEff, PlanTerm, Desc, PlanFunding, cbNotBillValue, EmpSalaryFlag) {
                $find("<%= rcbPlans.ClientID%>").clearItems();
                $find("<%= rcbPlans.ClientID%>").clearSelection();
                document.getElementById("<%= hfSelPlnID.ClientID%>").value = PlnID;
                $find("<%= rcbPlans.ClientID%>").set_text(PlanNum);
                BindPlan();
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "N";
                args.get_context()["Corporate"] = "N";
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfSelGrpId.ClientID %>").value = "";
                    $find("<%= rtbGrpName.ClientID%>").set_value("");
                    BindEmptyGroupControl();
                    BindEmptyPlanControl();
                }
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfSelGrpID.ClientID%>").value = sender.get_value();
                    BindEmptyPlanControl();
                    BindGroup();
                }
            }

            function BindGroup() {
                $find("<%= ralpUpdatePlanType.ClientID %>").show("<%= tblPlanDtl.ClientID%>");
                PageMethods.GetGroups(document.getElementById("<%= hfSelGrpID.ClientID%>").value, GetGroupSuccess, GetGroupFailure);
                return false;
            }

            function GetGroupSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rtbGrpName.ClientID%>").set_value(result.split("|")[3]);
                    if (result.split("|")[4] == "Y")
                        document.getElementById("<%= cbSchFlag.ClientID%>").checked = true;
                    else
                        document.getElementById("<%= cbSchFlag.ClientID%>").checked = false;
                    if (result.split("|")[5] == "Y")
                        document.getElementById("<%= cbK12.ClientID%>").checked = true;
                    else
                        document.getElementById("<%= cbK12.ClientID%>").checked = false;
                    if (result.split("|")[6] == "Y")
                        document.getElementById("<%= cbCorpFlag.ClientID%>").checked = true;
                    else
                        document.getElementById("<%= cbCorpFlag.ClientID%>").checked = false;
                }
                else {
                    alert(result[0].ErrMsg);
                    BindEmptyControl();
                }
                $find("<%= ralpUpdatePlanType.ClientID %>").hide("<%= tblPlanDtl.ClientID%>");
            }

            function GetGroupFailure(result) {
                $find("<%= ralpUpdatePlanType.ClientID %>").hide("<%= tblPlanDtl.ClientID %>");
                alert(result.get_message());
            }

            function rcbPlans_OnClientDropDownOpening(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
            }

            function rcbPlans_OnClientItemsRequesting(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
                else {
                    args.get_context()["GrpID"] = document.getElementById("<%= hfSelGrpID.ClientID%>").value;
                    args.get_context()["matchStr"] = sender.get_text();
                }
            }


            function rcbPlans_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    BindEmptyPlanControl();
                }
            }

            function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfSelPlnID.ClientID%>").value = sender.get_value();
                    BindPlan();
                }
            }

            function BindPlan() {
                $find("<%= ralpUpdatePlanType.ClientID %>").show("<%= tblPlanDtl.ClientID %>");
                PageMethods.GetPlans(document.getElementById("<%= hfSelPlnID.ClientID%>").value, GetPlanSuccess, GetPlanFailure);
                return false;
            }

            function GetPlanSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rtbPlnDesc.ClientID%>").set_value(result.split("|")[5]);
                    $find("<%= rcbPlnTypCode.ClientID%>").set_text(result.split("|")[3]);
                    document.getElementById("<%= hfPlnTypId.ClientID%>").value = result.split("|")[2];
                    $find("<%= rtbPlnFunTyp.ClientID%>").set_value(result.split("|")[6]);
                    $find("<%= rcbScheduleType.ClientID %>").findItemByText(result.split("|")[7]).select();
                    $find("<%= rtbEffDate.ClientID%>").set_value(result.split("|")[8]);
                    $find("<%= rtbTermdate.ClientID%>").set_value(result.split("|")[9]);
                    if (result.split("|")[10] == "Y")
                        document.getElementById("<%= chKeyIDCard.ClientID %>").checked = true;
                    else
                        document.getElementById("<%= chKeyIDCard.ClientID %>").checked = false;
                }
                else {
                    alert(result[0].ErrMsg);
                }
                $find("<%= ralpUpdatePlanType.ClientID %>").hide("<%= tblPlanDtl.ClientID %>");
            }

            function GetPlanFailure(result) {
                alert(result.get_message());
            }

            function rcbPlnTypCode_OnClientDropDownOpening(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                }
                else if (document.getElementById("<%= hfSelPlnID.ClientID%>").value == "") {
                    alert("Please select Plan");
                    args.set_cancel(true);
                }
            }

            function rcbPlnTypCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfPlnTypId.ClientID%>").value = sender.get_value();
                }
            }

            function rcbPlnTypCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfPlnTypId.ClientID%>").value = "";
                }
            }

            function BindEmptyGroupControl() {
                document.getElementById("<%= cbSchFlag.ClientID%>").checked = false;
                document.getElementById("<%= cbK12.ClientID%>").checked = false;
                document.getElementById("<%= cbCorpFlag.ClientID%>").checked = false;
            }

            function BindEmptyPlanControl() {
                // clear Plan num 
                document.getElementById("<%= hfSelPlnID.ClientID%>").value = "";
                document.getElementById("<%= hfPlnTypId.ClientID%>").value = "";
                var rcbPlans = $find("<%= rcbPlans.ClientID%>");
                var rcbPlnTypCode = $find("<%= rcbPlnTypCode.ClientID%>");
                $find("<%= rtbPlnDesc.ClientID %>").set_value("");
                rcbPlans.clearItems();
                rcbPlans.clearSelection();
                rcbPlans.set_text("");
                rcbPlnTypCode.clearItems();
                rcbPlnTypCode.clearSelection();
                rcbPlnTypCode.set_text("");
                $find("<%= rtbPlnFunTyp.ClientID%>").set_value("");
                $find("<%= rcbScheduleType.ClientID %>").findItemByText("STANDARD").select();
                $find("<%= rtbEffDate.ClientID%>").set_value("");
                $find("<%= rtbTermdate.ClientID%>").set_value("");
                document.getElementById("<%= chKeyIDCard.ClientID%>").checked = false;
            }

            //Validation while changing ID check box
            function chKeyIDCard_onclick(sender) {
                var plnTypID = document.getElementById("<%= hfPlnTypId.ClientID%>").value;
                if (plnTypID != "") {
                    PageMethods.IDCardValidation(plnTypID, function IDCardValidationSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (parseInt(result.split("|")[1]) == 0 && document.getElementById("<%= chKeyIDCard.ClientID %>").checked == true) {
                                alert("You can't set this flag for " + $find("<%= rcbPlnTypCode.ClientID %>").get_text() + " Plan Type ");
                                sender.checked = false;
                            }
                            else {
                                radconfirm("Warning!! Switch on or Switch off this flag will impact the Cards. Do you want to proceed ?",
                                function IDCardCallBackFn(arg) {
                                    if (arg != true) {
                                        if (sender.checked)
                                            sender.checked = false;
                                        else
                                            sender.checked = true;
                                    }
                                }, 500, 80, null, 'Warning!');
                            }
                        } else {
                            alert(result.split("|")[1]);
                        }
                    }, function IDCardValidationFailure(result) {
                        alert(result.get_message());
                    });
                }
                else {
                    alert("You can't set this flag for Plan type");
                    sender.checked = false;
                }
            }

            function rbSave_OnClientClicked(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value == "") {
                    alert("Please select Group");
                }
                else if (document.getElementById("<%= hfSelPlnID.ClientID%>").value == "") {
                    alert("Please select Plan");
                }
                else if (document.getElementById("<%= hfPlnTypId.ClientID%>").value == "") {
                    alert("Please select Plan Type");
                }
                else {
                    if (!confirm("Are you sure you want to update the Plan Num '" + $find("<%= rcbPlans.ClientID%>").get_text() + "'?")) {
                        return false;
                    }
                    else {
                        var planType = document.getElementById("<%= hfPlnTypId.ClientID%>").value;
                        var rateType = $find("<%= rcbScheduleType.ClientID %>").get_value();
                        var idCard = (document.getElementById("<%= chKeyIDCard.ClientID%>").checked == true) ? "Y" : "N";
                        $find("<%= ralpUpdatePlanType.ClientID %>").show("<%= tblPlanDtl.ClientID %>");
                        PageMethods.UpdatePlan(document.getElementById("<%= hfSelPlnID.ClientID%>").value, planType, rateType, idCard, UpdatePlanSucces, UpdatePlanFailure);
                    }
                }
            }

            function UpdatePlanSucces(result) {
                $find("<%= ralpUpdatePlanType.ClientID %>").hide("<%= tblPlanDtl.ClientID %>");
                if (result != "SUCCESS") {
                    alert(result);
                }
            }

            function UpdatePlanFailure(result) {
                $find("<%= ralpUpdatePlanType.ClientID %>").hide("<%= tblPlanDtl.ClientID %>");
                alert(result.get_message());
            }

            function rbCancel_OnClientClicked(sender, args) {
                if (document.getElementById("<%= hfSelGrpID.ClientID%>").value != "" && document.getElementById("<%= hfSelPlnID.ClientID%>").value != "") {
                    BindPlan();
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
    <UC:ucPlanSearch ID="ucPlanSearch" runat="server" />
    <div>
        <table id="tblPlanDtl" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed;
            width: 100%">
            <tr>
                <td>
                    <fieldset style="width: 850px">
                        <table id="tblGrp" runat="server" style="table-layout: fixed">
                            <tr>
                                <td valign="top">
                                    <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Find" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px"
                                        OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                        Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                        OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcb_OnClientItemsRequested" EnableTextSelection="true"
                                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" TabIndex="1" AutoPostBack="false"
                                        EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                        Filter="StartsWith">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                                           <table >
                                                                            <tr>
                                                                                <td align="left" style="width: 80px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" >
                                                                                    #= Attributes.name #     
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td valign="top" width="63px">
                                    <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="300px" ReadOnly="true"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top">
                                    <asp:CheckBox ID="cbSchFlag" runat="server" Text="School?" Enabled="false" />
                                    <asp:CheckBox ID="cbK12" runat="server" Text="K-12?" Enabled="false" />
                                    <asp:CheckBox ID="cbCorpFlag" runat="server" Text="Corporate?" Enabled="false" />
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:ImageButton ID="imgPlnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Find" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px"
                                        OnClientClick="return imgPlnFind_OnClientClick(this)" />
                                </td>
                                <td width="65px">
                                    <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbPlans" runat="server" Width="150px" MarkFirstMatch="true"
                                        TabIndex="2" AppendDataBoundItems="true" DropDownWidth="650px" Filter="StartsWith"
                                        HighlightTemplatedItems="true" EmptyMessage="Select" Height="220px" EnableLoadOnDemand="true"
                                        OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownOpening="rcbPlans_OnClientDropDownOpening"
                                        OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbPlans_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbPlans_OnClientDropDownClosed">
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetPlanDetails">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                        <asp:Label ID="lblHdrPlnNum" runat="server" Text="Pln Num"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                        <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                        <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 220px; min-width: 220px; max-width: 220px;">
                                                        <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Pln Desc"></asp:Label>
                                                    </td>
                                                    <td style="width: 70px; min-width: 70px; max-width: 70px;">
                                                        <asp:Label ID="lblHdrNotBill" runat="server" Text="Not Bill?"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                                        <table >
                                                                            <tr>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    #= Attributes.EffDate #     
                                                                                </td>
                                                                                <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                                    #= Attributes.TermDate #     
                                                                                </td>
                                                                                <td align="left" style="width:  220px; min-width: 220px; max-width: 220px;">
                                                                                    #= Attributes.Descrip #     
                                                                                </td>
                                                                                <td align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                                    #= Attributes.BillFlag #     
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <asp:Label ID="lblPlnDesc" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbPlnDesc" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                    <fieldset style="width: 850px">
                        <legend>
                            <asp:Label ID="lblPlan" runat="server" Text="Plan"></asp:Label>
                        </legend>
                        <table>
                            <tr>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblPlnTypCode" runat="server" Text="Type"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblPlnFunTypes" runat="server" Text="Funding Type"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblRateType" runat="server" Text="Rate Type"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td align="left" valign="top">
                                    <telerik:RadComboBox runat="server" ID="rcbPlnTypCode" Filter="StartsWith" AppendDataBoundItems="true"
                                        DataTextField="pln_typ_code" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                        OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Width="130px" DataValueField="pln_typ_id"
                                        TabIndex="3" DropDownWidth="130px" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                        OnClientDropDownOpening="rcbPlnTypCode_OnClientDropDownOpening" OnClientSelectedIndexChanged="rcbPlnTypCode_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbPlnTypCode_OnClientDropDownClosed" EnableLoadOnDemand="true"
                                        EmptyMessage="Select">
                                        <WebServiceSettings Path="UpdatePlanType.aspx" Method="GetPlanType">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblManPlanTypCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <telerik:RadTextBox ID="rtbPlnFunTyp" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td align="left" valign="top">
                                    <telerik:RadComboBox ID="rcbScheduleType" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Width="130px"
                                        OnClientKeyPressing="rcbScheduleType_OnClientKeyPressing" TabIndex="4">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="STANDARD" Value="STANDARD" Selected="true" />
                                            <telerik:RadComboBoxItem Text="VOLUNTARY" Value="VOLUNTARY" />
                                            <telerik:RadComboBoxItem Text="ANCILLARY" Value="ANCILLARY" />
                                            <telerik:RadComboBoxItem Text="INDIVIDUAL" Value="INDIVIDUAL" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblManRateType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <telerik:RadTextBox ID="rtbEffDate" runat="server" ReadOnly="true" Width="90px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td align="left" valign="top">
                                    <telerik:RadTextBox ID="rtbTermdate" runat="server" ReadOnly="true" Width="90px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td align="left" valign="top">
                                    <asp:CheckBox ID="chKeyIDCard" runat="server" onclick=" return chKeyIDCard_onclick(this)"
                                        TabIndex="5" Text="ID Card?" />
                                </td>
                            </tr>
                            <tr height="10px">
                            </tr>
                            <tr>
                                <td colspan="5" align="center">
                                    <telerik:RadButton ID="rbSave" runat="server" Text="Save" ToolTip="Save" AutoPostBack="false"
                                        TabIndex="6" OnClientClicked="rbSave_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" ToolTip="Cancel" AutoPostBack="false"
                                        OnClientClicked="rbCancel_OnClientClicked" TabIndex="7">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelGrpId" runat="server" />
                    <asp:HiddenField ID="hfPlnTypId" runat="server" />
                    <asp:HiddenField ID="hfSelPlnID" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindowManager ID="rwmPlans" runat="server" Localization-Cancel="No" Localization-OK="Yes"
            Skin="Web20">
        </telerik:RadWindowManager>
    </div>
    </form>
</body>
</html>
