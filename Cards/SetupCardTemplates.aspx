<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupCardTemplates.aspx.vb"
    Inherits="Cards_SetupCardTemplates" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="formSetupCardTemplates" runat="server">
    <telerik:RadScriptManager ID="rsmSetupCardTemplates" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupCardTemplates" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSetupCardTemplates" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSetupCardTemplates">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSetupCardTemplates" LoadingPanelID="ralpSetupCardTemplates" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="ibAddNewRecord">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSetupCardTemplates" LoadingPanelID="ralpSetupCardTemplates" />
                        <telerik:AjaxUpdatedControl ControlID="tblRWUnassignedPlans" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRWUnassignedPlans">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRWUnassignedPlans" LoadingPanelID="ralpSetupCardTemplates" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUnassignedPlans">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUnassignedPlans" LoadingPanelID="ralpSetupCardTemplates" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSetupCardTemplates" runat="server">
            <script type="text/javascript" language="javascript">

                var plnID = ""
                var grpNum = ""
                var plnNum = ""
                var plnTypCode = ""
                var effDate = ""
                var termDate = ""
                var plnFndTypCode = ""
                var name = ""
                var description = ""

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rwCardDescription_OnClientShow(sender, args) {
                    rgDescription_OnGridCreated($find("<%= rgDescription.ClientID %>"), '');
                }

                function rwUnassignedPlans_OnClientShow(sender, args) {
                    rgUnassignedPlans_OnGridCreated($find("<%= rgUnassignedPlans.ClientID %>"), '');
                }

                function rgDescription_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (200 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (250 * 0.67) + "px";
                    }
                }

                function SetupEmptyGrid() {
                    var rgDescription = $find("<%= rgDescription.ClientID %>").get_masterTableView();
                    rgDescription.clearSelectedItems();
                    rgDescription.set_virtualItemCount(0);
                    rgDescription.set_dataSource(new Array());
                    rgDescription.dataBind();
                    $find("<%= rgDescription.ClientID %>").get_masterTableView().get_filterExpressions().clear();
                    $find("<%= rwCardDescription.ClientID %>").show();
                }

                function rgDescription_OnRowSelected(sender, args) {
                    var CRD_TEMP_ID = args.get_item()._dataItem.CRD_TEMP_ID;
                    document.getElementById("<%= hfCardId.ClientID %>").value = CRD_TEMP_ID;
                    document.getElementById("<%= btnFindDesc.ClientID %>").click();
                    $find("<%= rwCardDescription.ClientID%>").close();
                    $find("<%= ralpSetupCardTemplates.ClientID %>").show();
                }

                function rgDescription_OnRowDataBound(sender, args) {
                    var active_flag = args.get_dataItem()["active_flag"];
                    var cbActive = args.get_item().findElement("cbActive");
                    if (cbActive != null) {
                        if (active_flag == "Y") {
                            cbActive.checked = true;
                        }
                        else {
                            cbActive.checked = false;
                        }
                    }
                }

                function rgDescription_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (clearFilter == "Y") {
                        $telerik.findElement(document, "cbInActive").checked = false;
                    }
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Page") {
                        $find("<%= rgDescription.ClientID%>").get_masterTableView().clearSelectedItems();
                        BindGrid();
                    }
                }

                function BindGrid() {
                    var filterExpressions = "";
                    var sortExpressions = $find("<%= rgDescription.ClientID %>").get_masterTableView().get_sortExpressions();

                    if ($telerik.findControl(document, "rcbCardDescription").get_value() != "") {
                        filterExpressions = filterExpressions + " AND DESCRIPTION = '" + $telerik.findControl(document, "rcbCardDescription").get_value() + "'";
                    }

                    if (document.getElementById("<%= cbInActive.ClientID%>").checked == false) {
                        filterExpressions = filterExpressions + " AND active_flag = 'Y' " ;
                    }
                        

                    $find("<%= ralpSetupCardTemplates.ClientID %>").show("<%= rgDescription.ClientID %>");

                    var masterTableView = $find("<%= rgDescription.ClientID %>").get_masterTableView();
                    wsCards.GetFindDescription($find("<%= rgDescription.ClientID %>").get_masterTableView().get_currentPageIndex(), sortExpressions.toString(), filterExpressions, GetDescriptionSuccess, GetDescriptionFailure);
                    return false;
                }

                function GetDescriptionSuccess(FindDescription) {
                    var rgDescription = $find("<%= rgDescription.ClientID%>").get_masterTableView();
                    if (FindDescription.length > 0) {
                        if (FindDescription[0].ErrMsg == "SUCCESS") {
                            rgDescription.set_virtualItemCount(FindDescription[0].RowCount);
                            rgDescription.set_dataSource(FindDescription);
                            rgDescription.dataBind();

                            var grid = $find("<%= rgDescription.ClientID %>");
                            var altRow = $telerik.$(grid.get_element()).find(".rgAltRow");
                            for (var i = 0; i < altRow.length; i++) {
                                altRow[i].style.background = "#E0E0E0";
                            }
                        }
                        else {
                            alert(FindDescription[0].ErrMsg);
                        }
                    }
                    else {
                        SetupEmptyGrid();
                    }
                    rgDescription_OnGridCreated($find("<%= rgDescription.ClientID %>"), '');
                    $find("<%= rwCardDescription.ClientID %>").set_height(document.getElementById("<%= tblCardDesc.ClientID %>").clientHeight + 50 + "px");
                    $find("<%= ralpSetupCardTemplates.ClientID %>").hide("<%= rgDescription.ClientID %>");
                    $find("<%= ralpSetupCardTemplates.ClientID%>").hide("<%= tblCardDesc.ClientID%>");                    
                }

                function GetDescriptionFailure() {
                    alert("Problem in getting Description. Please contact Administrator.");
                }

                function cbInActive_OnCheckedChanged(sender, args) {
                    var filterRow = $telerik.$($find("<%= rgDescription.ClientID %>").get_element()).find(".rgFilterRow");
                    var description = $telerik.findElement(filterRow[0], "rcbCardDescription");
                    description.value = "";
                    var rcbCardDescription = $telerik.findControl(document, "rcbCardDescription");
                    rcbCardDescription.clearSelection();
                    BindGrid();
                }

                function rcbCardDescription_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbCardDescription_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                }

                function rcbCardDescription_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    if (document.getElementById("<%= cbInActive.ClientID%>").checked == true) {
                        args.get_context()["whereCondition"] = "Y";
                    }
                    else {
                        args.get_context()["whereCondition"] = "";
                    }
                }

                function rcbCardDescription_OnClientItemsRequested(sender, args) {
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

                function rcbCardDescription_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                            BindGrid();
                    }
                }

                var clearFilter = "N";
                function ibSearchDesc_OnClientClick(sender) {
                    var grid = $find("<%= rgDescription.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var description = $telerik.findElement(filterRow[0], "rcbCardDescription");
                    description.value = "";
                    var rcbCardDescription = $telerik.findControl(document, "rcbCardDescription");
                    rcbCardDescription.clearSelection();
                    document.getElementById("<%= cbInActive.ClientID%>").checked = false;
                    BindGrid();
                    $find("<%= rwCardDescription.ClientID %>").show();
                    $find("<%= ralpSetupCardTemplates.ClientID%>").show("<%= tblCardDesc.ClientID%>");
                    return false;
                }

                function ibAddDesc_OnClientClicked(sender) {
                    document.getElementById("<%= hfCardId.ClientID %>").value = "";
                    document.getElementById("<%= cbShowActive.ClientID%>").checked = true;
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
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgVariableName_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (240 > dataHeight) {
                        scrollArea.style.height = dataHeight + 5 + "px";
                    }
                    else {
                        scrollArea.style.height = "240px";
                    }

                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function AddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCardId.ClientID %>").value == "") {
                        alert("Please select Card Template Description");
                        return false;
                    }
                }

                function rgAttributesInfo_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (240 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = "270px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rbDelete_OnClientClicking(sender, args) {
                    if (confirm("Are you sure you want to delete this Card Template?") == true) {

                    }
                    else {
                        args.set_cancel(true);
                    }
                }

                function rgPlans_OnGridCreated(sender, args) {
                    var scrollarea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (320 > dataHeight) {
                        scrollarea.style.height = dataHeight + 15 + "px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollarea.style.height = (320 * 0.67) + "px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function rgUnassignedPlans_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (350 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (350 * 0.67) + "px";
                    }
                }

                function rgUnassignedPlans_OnRowSelected(sender, args) {
                    var PLN_ID = args.get_item().getDataKeyValue("PLN_ID");
                    document.getElementById("<%= hfPlanId.ClientID %>").value = PLN_ID;
                }

                function ClearAll() {
                    $('input[type=text], textarea').val('');
                    var combos = Telerik.Web.UI.RadComboBox.ComboBoxes;
                    if (combos != null) {
                        for (var i = 0; i < combos.length; i++) {
                            var combo = combos[i];
                            combo.clearSelection();
                        }
                    }
                }

                function rbRWCancel_OnClientClicked(sender, args) {
                    $find("<%= rwUnassignedPlans.ClientID%>").close();
                }

                function PlanInsert_Click() {
                    if (document.getElementById("<%= hfCardId.ClientID %>").value == "") {
                        alert("Please select Card Template Description.");
                        return false;
                    }
                }

                function rbOK_OnClientClicked(sender, args) {
                    for (var i = 0; i < $find("<%=rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems().length; i++) {
                        plnID = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("PLN_ID");
                        grpNum = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("GROUPS.grp_num");
                        plnNum = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("pln_num");
                        plnTypCode = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("PLAN_TYPES.pln_typ_code");
                        effDate = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("EFFECTIVE_DATE");
                        termDate = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("termination_date");
                        plnFndTypCode = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("PLAN_FUNDING_TYPES.pln_fnd_typ_code");
                        name = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("GROUPS.name");
                        description = $find("<%= rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].getDataKeyValue("description");
                        $find("<%=rgUnassignedPlans.ClientID %>").get_masterTableView().get_selectedItems()[i].get_itemIndexHierarchical();
                        $find("<%= rgPlans.ClientID %>").get_batchEditingManager().addNewRecord($find("<%= rgPlans.ClientID %>").get_masterTableView());
                    }
                    $find("<%= rwUnassignedPlans.ClientID%>").close();
                }

                function rgPlans_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() == "PLANS.GROUPS.grp_num") {
                        var rtbGrpNum = $telerik.findControl(args.get_cell(), "rtbGrpNum");
                        rtbGrpNum.set_value(grpNum);
                        grpNum = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.pln_num") {
                        var rtbPlnNum = $telerik.findControl(args.get_cell(), "rtbPlnNum");
                        rtbPlnNum.set_value(plnNum);
                        plnNum = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.PLAN_TYPES.pln_typ_code") {
                        var rtbPlnTypCode = $telerik.findControl(args.get_cell(), "rtbPlnTypCode");
                        rtbPlnTypCode.set_value(plnTypCode);
                        plnTypCode = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.EFFECTIVE_DATE") {
                        var rtbEffDt = $telerik.findControl(args.get_cell(), "rtbEffDt");
                        rtbEffDt.set_value(new Date(effDate).format("MM-dd-yyyy"));
                        effDate = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.termination_date") {
                        var rtbTermDt = $telerik.findControl(args.get_cell(), "rtbTermDt");
                        rtbTermDt.set_value(new Date(termDate).format("MM-dd-yyyy"));
                        termDate = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code") {
                        var rtbPlnFndTypCode = $telerik.findControl(args.get_cell(), "rtbPlnFndTypCode");
                        rtbPlnFndTypCode.set_value(plnFndTypCode);
                        plnFndTypCode = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.GROUPS.name") {
                        var rtbGrpName = $telerik.findControl(args.get_cell(), "rtbGrpName");
                        rtbGrpName.set_value(name);
                        name = "";
                    }

                    if (args.get_columnUniqueName() == "PLANS.description") {
                        var rtbPlnDescription = $telerik.findControl(args.get_cell(), "rtbPlnDescription");
                        rtbPlnDescription.set_value(description);
                        description = "";
                    }

                    if (args.get_columnUniqueName() == "PLN_ID") {
                        var rtbPlnID = $telerik.findControl(args.get_cell(), "rtbPlnID");
                        rtbPlnID.set_value(plnID);
                        plnID = "";
                    }
                }

                function ibSaveChanges_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCardId.ClientID %>").value == "") {
                        alert("Please select Card Template Description.");
                        return false;
                    }
                    else {
                        $find("<%= rgPlans.ClientID %>").get_batchEditingManager().saveChanges($find("<%= rgPlans.ClientID %>").get_masterTableView());
                        return false;
                    }
                }

                function ibCancelChanges_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCardId.ClientID %>").value == "") {
                        alert("Please select Card Template Description.");
                        return false;
                    }
                    else {
                        $find("<%= rgPlans.ClientID %>").get_batchEditingManager().cancelChanges($find("<%= rgPlans.ClientID %>").get_masterTableView());
                        return false;
                    }
                }

                function rtsSetupCardTemplates_OnClientTabSelecting(sender, args) {
                    var tabStrip = $find("<%= rtsSetupCardTemplates.ClientID %>");
                    var tab = args.get_tab();
                    var tabName = tab.get_text();
                    if (document.getElementById("<%= hfCardId.ClientID %>").value == "") {
                        if (tabName == "Attributes Info" || tabName == "Plans" || tabName == "Variable Name") {
                            alert("Please select a Card Template or save if this is a new Card Template.");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblSetupCardTemplates" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <fieldset style="border-style: none">
                                    <table id="tblCardDescription" runat="server">
                                        <tr>
                                            <td colspan="3" style="padding-left: 70px">
                                                <asp:Label ID="lblDesc" runat="server" Text="Desc">
                                                </asp:Label>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblType" runat="server" Text="Type"></asp:Label>
                                            </td>
                                            <td colspan="4">
                                                <asp:label ID="lblActive" runat="server" Text="Active?"></asp:label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top" width="30px">
                                                <asp:ImageButton ID="ibSearchDesc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Description" Width="18px" Height="18px" OnClientClick="return ibSearchDesc_OnClientClick(this);" />
                                            </td>
                                            <td valign="top" width="30px">
                                                <asp:ImageButton ID="ibAddDesc" runat="server" Width="18px" Height="18px" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" ToolTip="Add Description" OnClientClick="return ibAddDesc_OnClientClicked(this);" />
                                            </td>
                                            <td valign="top" width="400px">
                                                <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="380px" MaxLength="60">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblCardDesc" runat="server" Text="*" ForeColor="Red">
                                                </asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                    ErrorMessage="<br/> Please enter Card Description" Display="Dynamic" ForeColor="Red"
                                                    ValidationGroup="valDesc">
                                                </asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top" width="150px">
                                                <telerik:RadComboBox ID="rcbType" runat="server" Width="130px" HighlightTemplatedItems="true"
                                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                                    EnableLoadOnDemand="true" AppendDataBoundItems="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="Regular" Value="R" />
                                                        <telerik:RadComboBoxItem Text="Cobra" Value="C" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblTyp" runat="server" Text="*" ForeColor="Red">
                                                </asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType"
                                                    ErrorMessage="<br/> Please select Type" Display="Dynamic" ForeColor="Red" ValidationGroup="valDesc">
                                                </asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top">
                                                <asp:CheckBox ID="cbShowActive" runat="server" Checked="true"/>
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
                                <telerik:RadTabStrip ID="rtsSetupCardTemplates" runat="server" MultiPageID="rmpSetupCardTemplates"
                                    OnClientTabSelecting="rtsSetupCardTemplates_OnClientTabSelecting" AutoPostBack="false"
                                    SelectedIndex="0">
                                    <Tabs>
                                        <telerik:RadTab Text="Front Header" runat="server" PageViewID="rpvFrontHeader">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Front Body" runat="server" PageViewID="rpvFrontBody">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Back Header" runat="server" PageViewID="rpvBackHeader">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Back Body" runat="server" PageViewID="rpvBackBody">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Attributes Info" runat="server" PageViewID="rpvAttributesInfo">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Plans" runat="server" PageViewID="rpvPlans">
                                        </telerik:RadTab>
                                        <telerik:RadTab Text="Variable Name" runat="server" PageViewID="rpvVariableName">
                                        </telerik:RadTab>
                                    </Tabs>
                                </telerik:RadTabStrip>
                                <telerik:RadMultiPage ID="rmpSetupCardTemplates" runat="server" SelectedIndex="0"
                                    RenderSelectedPageOnly="true" Width="100%">
                                    <telerik:RadPageView ID="rpvFrontHeader" runat="server" Width="100%">
                                        <table id="tblFrontHeader" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblHeaderLogo" runat="server" Text="Header Logo"></asp:Label>
                                                                        </td>
                                                                        <td>
                                                                            <telerik:RadComboBox ID="rcbHdrLogo" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                                                DataSourceID="sdsImages" MaxLength="60" ChangeTextOnKeyBoardNavigation="true"
                                                                                DataTextField="DESCRIPTION" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                                                                                DataValueField="IMG_ID" Width="300px" DropDownWidth="300px" EnableLoadOnDemand="true"
                                                                                AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                                                                            </telerik:RadComboBox>
                                                                        </td>
                                                                        <td>
                                                                            <asp:CheckBox ID="cbPrintLine" runat="server" Checked="false" />
                                                                        </td>
                                                                        <td>
                                                                            <asp:Label ID="lblPrintLine" runat="server" Text="Print Line?"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntHdrInfo1" runat="server" Text="Info 1">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntHdrInfo1" runat="server" TextMode="MultiLine" Width="600px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntHdrInfo2" runat="server" Text="Info 2">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntHdrInfo2" runat="server" TextMode="MultiLine" Width="600px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntHdrInfo3" runat="server" Text="Info 3">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntHdrInfo3" runat="server" TextMode="MultiLine" Width="600px">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFooterImage" runat="server" Text="Footer Image"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbFooterImg" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                                    DataSourceID="sdsImages" MaxLength="60" ChangeTextOnKeyBoardNavigation="true"
                                                                    DataTextField="DESCRIPTION" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                                                                    DataValueField="IMG_ID" Width="300px" DropDownWidth="300px" EnableLoadOnDemand="true"
                                                                    AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                                                                </telerik:RadComboBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                        <asp:SqlDataSource ID="sdsImages" runat="server" ProviderName="System.Data.OracleClient"
                                            SelectCommand="SELECT
                                                                description
                                                                , img_id
                                                                FROM
                                                                    images
                                                                ORDER BY
                                                                    description "></asp:SqlDataSource>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvFrontBody" runat="server" Width="100%">
                                        <table id="tblFrontBody" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntBodyInfo1" runat="server" Text="Info 1"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntBodyInfo1" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntBodyInfo2" runat="server" Text="Info 2"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntBodyInfo2" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntBodyInfo3" runat="server" Text="Info 3"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntBodyInfo3" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="3">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFrntBodyInfo4" runat="server" Text="Info 4"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbFrntBodyInfo4" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvBackHeader" runat="server" Width="100%">
                                        <table id="tblBackHeader" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <table>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:CheckBox ID="cbBHPrintLine" runat="server" Checked="true" />
                                                                        </td>
                                                                        <td valign="top" width="100px">
                                                                            <asp:Label ID="lblBHPrintLine" runat="server" Text="Print Line?">
                                                                            </asp:Label>
                                                                        </td>
                                                                        <td valign="top" width="90px">
                                                                            <asp:Label ID="lblBHFooterImg" runat="server" Text="Footer Image"></asp:Label>
                                                                        </td>
                                                                        <td valign="top">
                                                                            <telerik:RadComboBox ID="rcbBackFooterImg" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                                                DataSourceID="sdsImages" MaxLength="60" ChangeTextOnKeyBoardNavigation="true"
                                                                                DataTextField="DESCRIPTION" HighlightTemplatedItems="true" AppendDataBoundItems="true"
                                                                                DataValueField="IMG_ID" Width="300px" DropDownWidth="300px" EnableLoadOnDemand="true"
                                                                                AutoPostBack="false" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select">
                                                                            </telerik:RadComboBox>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBHInfo1" runat="server" Text="Info 1"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBHInfo1" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="3">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBHInfo2" runat="server" Text="Info 2"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBHInfo2" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvBackBody" runat="server" Width="100%">
                                        <table id="tblBackBody" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBBInfo1" runat="server" Text="Info 1"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBBInfo1" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBBInfo2" runat="server" Text="Info 2"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBBInfo2" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBBInfo3" runat="server" Text="Info 3"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBBInfo3" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="3">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBBInfo4" runat="server" Text="Info 4"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBBInfo4" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblBBInfo5" runat="server" Text="Info 5"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbBBInfo5" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvAttributesInfo" runat="server" Width="100%">
                                        <table runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgAttributesInfo" runat="server" DataSourceID="edsAttributes"
                                                        AllowSorting="true" GridLines="None" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                                                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                                                        Width="100%">
                                                        <ValidationSettings ValidationGroup="valColName" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <ClientEvents OnGridCreated="rgAttributesInfo_OnGridCreated" />
                                                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CRD_TEMP_ATT_ID" DataSourceID="edsAttributes"
                                                            EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                            <CommandItemSettings AddNewRecordText="Add Attributes Info" />
                                                            <CommandItemTemplate>
                                                                <table id="tblCommandtemplate" runat="server" width="100%">
                                                                    <tr>
                                                                        <td width="1%">
                                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                CommandName="InitInsert" ToolTip="Add Attributes Info" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="white-space: nowrap; width: 5%;">
                                                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Attributes Info" ForeColor="White"
                                                                                CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="88%">
                                                                            <asp:LinkButton ID="lnkAttrClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                                                                CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td style="white-space: nowrap;" align="right" width="80%">
                                                                            <asp:LinkButton ID="lnkAttrShowFilter" runat="server" Text="Show Filter" ForeColor="White"
                                                                                CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="CARD_COLUMN_NAMES.COLUMN_NAME" FilterControlAltText="Filter CARD_COLUMN_NAMES.COLUMN_NAME column"
                                                                    HeaderText="Column Name" SortExpression="CARD_COLUMN_NAMES.COLUMN_NAME" UniqueName="CARD_COLUMN_NAMES.COLUMN_NAME"
                                                                    FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbColumnName" runat="server" Width="170px" EmptyMessage="Select"
                                                                            TabIndex="1" DataTextField="COLUMN_NAME" SelectedValue='<%# Bind("CRD_COL_ID") %>'
                                                                            OnClientKeyPressing="OnClientKeyPressing" DataValueField="CRD_COL_ID" Filter="StartsWith"
                                                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" DataSourceID="edsColums">
                                                                        </telerik:RadComboBox>
                                                                        <asp:Label ID="lblColName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvColName" runat="server" ControlToValidate="rcbColumnName"
                                                                            ErrorMessage="<br/> Please select Column Name" Display="Dynamic" ForeColor="Red"
                                                                            ValidationGroup="valColName">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblColumnName" runat="server" Text='<%# Eval("CARD_COLUMN_NAMES.COLUMN_NAME") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="JUSTIFICATION" FilterControlAltText="Filter JUSTIFICATION column"
                                                                    HeaderText="Justification" SortExpression="JUSTIFICATION" UniqueName="JUSTIFICATION"
                                                                    FilterControlWidth="90%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbJustification" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("JUSTIFICATION").CurrentFilterValue %>'
                                                                            Width="90px" OnClientSelectedIndexChanged="rcbJustification_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Left" Value="L" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Right" Value="R" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Center" Value="C" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Flush" Value="F" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbJustification" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbJustification_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() != "All")
                                                                                        tableView.filter("JUSTIFICATION", args.get_item().get_value(), "EqualTo");
                                                                                    else
                                                                                        tableView.filter("JUSTIFICATION", args.get_item().get_value(), "NoFilter");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbJustification" runat="server" Width="90px" SelectedValue='<%# Bind("JUSTIFICATION") %>'
                                                                            TabIndex="2" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                            ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="Left" Value="L" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Right" Value="R" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Center" Value="C" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Flush" Value="F" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblJustification" runat="server" Text='<%# IIf(Eval("JUSTIFICATION")="L","Left",IIf(Eval("JUSTIFICATION")="R","Right",IIf(Eval("JUSTIFICATION")="C","Center","Flush"))) %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="FONT_WEIGHT" FilterControlAltText="Filter FONT_WEIGHT column"
                                                                    HeaderText="Font Weight" SortExpression="FONT_WEIGHT" UniqueName="FONT_WEIGHT"
                                                                    FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbFontWeight" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FONT_WEIGHT").CurrentFilterValue %>'
                                                                            Width="90px" OnClientSelectedIndexChanged="rcbFontWeight_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Medium" Value="M" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Bold" Value="B" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbFontWeight" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbFontWeight_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() != "All")
                                                                                        tableView.filter("FONT_WEIGHT", args.get_item().get_value(), "EqualTo");
                                                                                    else
                                                                                        tableView.filter("FONT_WEIGHT", args.get_item().get_value(), "NoFilter");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbFontWeight" runat="server" Width="90px" SelectedValue='<%# Bind("FONT_WEIGHT") %>'
                                                                            TabIndex="3" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                            ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="Medium" Value="M" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Bold" Value="B" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFontWeight" runat="server" Text='<%# IIf(Eval("FONT_WEIGHT")="M","Medium","Bold") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="FONT_STYLE" FilterControlAltText="Filter FONT_STYLE column"
                                                                    HeaderText="Font Style" SortExpression="FONT_STYLE" UniqueName="FONT_STYLE" FilterControlWidth="80%"
                                                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbFontStyle" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FONT_STYLE").CurrentFilterValue %>'
                                                                            Width="90px" OnClientSelectedIndexChanged="rcbFontStyle_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Plain" Value="P" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="UnderLine" Value="U" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Italic" Value="I" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbFontStyle" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbFontStyle_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() != "All")
                                                                                        tableView.filter("FONT_STYLE", args.get_item().get_value(), "EqualTo");
                                                                                    else
                                                                                        tableView.filter("FONT_STYLE", args.get_item().get_value(), "NoFilter");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbFontStyle" runat="server" Width="90px" SelectedValue='<%# Bind("FONT_STYLE") %>'
                                                                            TabIndex="4" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                                            ChangeTextOnKeyBoardNavigation="true">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="Plain" Value="P" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="UnderLine" Value="U" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Italic" Value="I" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFontStyle" runat="server" Text='<%# IIf(Eval("FONT_STYLE")="P","Plain",IIf(Eval("FONT_STYLE")="U","UnderLine","Italic")) %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="FONT_SIZE" FilterControlAltText="Filter FONT_SIZE column"
                                                                    HeaderText="Font Size" SortExpression="FONT_SIZE" UniqueName="FONT_SIZE" FilterControlWidth="50%"
                                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadNumericTextBox ID="rntbFontSize" runat="server" Text='<%# Bind("FONT_SIZE") %>'
                                                                            TabIndex="5" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0" Width="50px"
                                                                            Style="text-align: right;" MaxLength="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                        </telerik:RadNumericTextBox>
                                                                        <asp:Label ID="lblFntSize" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvFntSize" runat="server" ControlToValidate="rntbFontSize"
                                                                            ErrorMessage="<br/> Please enter Font Size" Display="Dynamic" ForeColor="Red"
                                                                            ValidationGroup="valColName">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFontSize" runat="server" Text='<%# Eval("FONT_SIZE") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                                        Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="FONT_NAME" FilterControlAltText="Filter FONT_NAME column"
                                                                    HeaderText="Font Name" SortExpression="FONT_NAME" UniqueName="FONT_NAME" FilterControlWidth="65%"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbFontName" runat="server" Text='<%# Bind("FONT_NAME") %>'
                                                                            TabIndex="6" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="40">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblFntName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvFntName" runat="server" ControlToValidate="rtbFontName"
                                                                            ErrorMessage="<br/> Please enter Font Name" Display="Dynamic" ForeColor="Red"
                                                                            ValidationGroup="valColName">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFontName" runat="server" Text='<%# Eval("FONT_NAME") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="FONT_COLOR" FilterControlAltText="Filter FONT_COLOR column"
                                                                    HeaderText="Font Color" SortExpression="FONT_COLOR" UniqueName="FONT_COLOR" FilterControlWidth="65%"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbFontColor" runat="server" Text='<%# Bind("FONT_COLOR") %>'
                                                                            TabIndex="7" Width="110px" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20">
                                                                        </telerik:RadTextBox>
                                                                        <asp:Label ID="lblFntColor" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                        <asp:RequiredFieldValidator ID="rfvFntColor" runat="server" ControlToValidate="rtbFontColor"
                                                                            ErrorMessage="<br/> Please enter Font Color" Display="Dynamic" ForeColor="Red"
                                                                            ValidationGroup="valColName">
                                                                        </asp:RequiredFieldValidator>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblFontColor" runat="server" Text='<%# Eval("FONT_COLOR") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="BORDER" AllowFiltering="true" FilterControlAltText="Filter BORDER column"
                                                                    HeaderText="Border" SortExpression="BORDER" UniqueName="BORDER" CurrentFilterFunction="StartsWith"
                                                                    AutoPostBackOnFilter="true">
                                                                    <FilterTemplate>
                                                                        <telerik:RadComboBox ID="rcbBorder" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("BORDER").CurrentFilterValue %>'
                                                                            Width="60px" OnClientSelectedIndexChanged="rcbBorder_OnClientSelectedIndexChanged">
                                                                            <Items>
                                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                            </Items>
                                                                        </telerik:RadComboBox>
                                                                        <telerik:RadScriptBlock ID="rsbBorder" runat="server">
                                                                            <script type="text/javascript">
                                                                                function rcbBorder_OnClientSelectedIndexChanged(sender, args) {
                                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                    if (args.get_item().get_value() != "All")
                                                                                        tableView.filter("BORDER", args.get_item().get_value(), "EqualTo");
                                                                                    else
                                                                                        tableView.filter("BORDER", args.get_item().get_value(), "NoFilter");
                                                                                }
                                                                            </script>
                                                                        </telerik:RadScriptBlock>
                                                                    </FilterTemplate>
                                                                    <EditItemTemplate>
                                                                        <asp:CheckBox ID="chkBorder" runat="server" TabIndex="8" Checked='<%# IIF(Eval("BORDER")="Y","True","False") %>' />
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:CheckBox ID="chkBorder" runat="server" Checked='<%# IIF(Eval("BORDER")="Y","True","False") %>'
                                                                            Enabled="false" />
                                                                    </ItemTemplate>
                                                                    <InsertItemTemplate>
                                                                        <asp:CheckBox ID="chkBorder" runat="server" TabIndex="8" />
                                                                    </InsertItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="DeleteColumn" CommandName="Delete"
                                                                    ConfirmTextFormatString="Are you sure you want to delete this Attributes Info - {0}?"
                                                                    ConfirmTextFields="CARD_COLUMN_NAMES.COLUMN_NAME">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsAttributes" runat="server" DefaultContainerName="CardEntities"
                                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                        EntitySetName="CARD_TEMPLATE_ATTRIBUTES" Include="CARD_COLUMN_NAMES" Where="it.CRD_TEMP_ID=@P_CRD_TEMP_ID"
                                                        OrderBy="it.CARD_COLUMN_NAMES.COLUMN_NAME">
                                                        <WhereParameters>
                                                            <asp:ControlParameter ControlID="hfCardId" Name="P_CRD_TEMP_ID" DbType="Int32" PropertyName="Value" />
                                                        </WhereParameters>
                                                        <InsertParameters>
                                                            <asp:Parameter Name="BORDER" DbType="String" />
                                                            <asp:ControlParameter ControlID="hfCardId" Name="CRD_TEMP_ID" DbType="Int32" PropertyName="Value" />
                                                        </InsertParameters>
                                                        <UpdateParameters>
                                                            <asp:Parameter Name="BORDER" DbType="String" />
                                                            <asp:ControlParameter ControlID="hfCardId" Name="CRD_TEMP_ID" DbType="Int32" PropertyName="Value" />
                                                        </UpdateParameters>
                                                    </asp:EntityDataSource>
                                                    <asp:EntityDataSource ID="edsColums" runat="server" DefaultContainerName="CardEntities"
                                                        EnableFlattening="False" EntitySetName="CARD_COLUMN_NAMES">
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvPlans" runat="server" Width="100%">
                                        <table runat="server" width="100%" style="table-layout: fixed">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgPlans" runat="server" DataSourceID="edsPlans" Width="100%"
                                                        AllowFilteringByColumn="false" AllowMultiRowSelection="true" AllowAutomaticInserts="true"
                                                        AllowAutomaticDeletes="true" AllowSorting="true" AllowPaging="true" PageSize="10"
                                                        PagerStyle-AlwaysVisible="true">
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                            <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnBatchEditOpened="rgPlans_OnBatchEditOpened" />
                                                        </ClientSettings>
                                                        <MasterTableView DataSourceID="edsPlans" AutoGenerateColumns="False" CommandItemDisplay="Top"
                                                            DataKeyNames="PLN_CRD_TEMP_ID" EditMode="Batch" AllowMultiColumnSorting="true"
                                                            CurrentResetPageIndexAction="SetPageIndexToFirst">
                                                            <BatchEditingSettings EditType="Row" OpenEditingEvent="None" />
                                                            <CommandItemSettings AddNewRecordText="" />
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                OnClick="ibAddNewRecord_OnClick" ToolTip="Add Plans" OnClientClick="return PlanInsert_Click(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Plans" OnClick="ibAddNewRecord_OnClick"
                                                                                OnClientClick="return PlanInsert_Click(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="padding-left: 10px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                                OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td style="padding-left: 10px; white-space: nowrap;">
                                                                            <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                        </td>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkPlansClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td width="10px">
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkPlansShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td width="10px">
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    There are no records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridTemplateColumn DataField="PLANS.GROUPS.grp_num" FilterControlAltText="Filter PLANS.GROUPS.grp_num column"
                                                                    HeaderText="Group" SortExpression="PLANS.GROUPS.grp_num" UniqueName="PLANS.GROUPS.grp_num"
                                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbGrpNum" runat="server" Text='<%# Eval("PLANS.GROUPS.grp_num") %>'
                                                                            ReadOnly="true" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("PLANS.GROUPS.grp_num") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                                    <ItemStyle VerticalAlign="Top" Width="130px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.pln_num" FilterControlAltText="Filter PLANS.pln_num column"
                                                                    HeaderText="Plan" SortExpression="PLANS.pln_num" UniqueName="PLANS.pln_num" FilterControlWidth="75%"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbPlnNum" runat="server" Text='<%# Eval("PLANS.pln_num") %>'
                                                                            ReadOnly="true" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnNum" runat="server" Text='<%# Eval("PLANS.pln_num") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                                    <ItemStyle VerticalAlign="Top" Width="130px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.PLAN_TYPES.pln_typ_code" FilterControlAltText="Filter PLANS.PLAN_TYPES.pln_typ_code column"
                                                                    HeaderText="Plan Type" SortExpression="PLANS.PLAN_TYPES.pln_typ_code" UniqueName="PLANS.PLAN_TYPES.pln_typ_code"
                                                                    FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbPlnTypCode" runat="server" Text='<%# Eval("PLANS.PLAN_TYPES.pln_typ_code") %>'
                                                                            ReadOnly="true" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnTypCode" runat="server" Text='<%# Eval("PLANS.PLAN_TYPES.pln_typ_code") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                                    <ItemStyle VerticalAlign="Top" Width="130px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.EFFECTIVE_DATE" FilterControlAltText="Filter PLANS.EFFECTIVE_DATE column"
                                                                    HeaderText="Eff Dt" SortExpression="PLANS.EFFECTIVE_DATE" UniqueName="PLANS.EFFECTIVE_DATE"
                                                                    DataType="System.DateTime" FilterControlWidth="75%" CurrentFilterFunction="EqualTo"
                                                                    AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbEffDt" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                                            ReadOnly="true" Width="110px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEffDt" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Center" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.termination_date" FilterControlAltText="Filter PLANS.termination_date column"
                                                                    HeaderText="Term Dt" SortExpression="PLANS.termination_date" UniqueName="PLANS.termination_date"
                                                                    DataType="System.DateTime" FilterControlWidth="75%" CurrentFilterFunction="EqualTo"
                                                                    AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbTermDt" runat="server" Text='<%# Eval("PLANS.termination_date","{0:MM-dd-yyyy}") %>'
                                                                            ReadOnly="true" Width="110px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblTermDt" runat="server" Text='<%# Eval("PLANS.termination_date","{0:MM-dd-yyyy}") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Center" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code"
                                                                    FilterControlAltText="Filter PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code column"
                                                                    HeaderText="Fund Type" SortExpression="PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code"
                                                                    UniqueName="PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code" FilterControlWidth="75%"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbPlnFndTypCode" runat="server" Text='<%# Eval("PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code") %>'
                                                                            ReadOnly="true" Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnFndTypCode" runat="server" Text='<%# Eval("PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" Width="130px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.GROUPS.name" FilterControlAltText="Filter PLANS.GROUPS.name column"
                                                                    HeaderText="Group Name" SortExpression="PLANS.GROUPS.name" UniqueName="PLANS.GROUPS.name"
                                                                    FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbGrpName" runat="server" Text='<%# Eval("PLANS.GROUPS.name") %>'
                                                                            ReadOnly="true" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblGrpName" runat="server" Text='<%# Eval("PLANS.GROUPS.name") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="310px" />
                                                                    <ItemStyle VerticalAlign="Top" Width="310px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLANS.description" FilterControlAltText="Filter PLANS.description column"
                                                                    HeaderText="Plan Name" SortExpression="PLANS.description" UniqueName="PLANS.description"
                                                                    FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbPlnDescription" runat="server" Text='<%# Eval("PLANS.description") %>'
                                                                            ReadOnly="true" Width="280px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnDescription" runat="server" Text='<%# Eval("PLANS.description") %>'
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="300px" />
                                                                    <ItemStyle VerticalAlign="Top" Width="300px" HorizontalAlign="Left" Wrap="false" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PLN_ID" FilterControlAltText="Filter PLN_ID column"
                                                                    HeaderText="" SortExpression="PLN_ID" UniqueName="PLN_ID" FilterControlWidth="0px"
                                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                    <EditItemTemplate>
                                                                        <telerik:RadTextBox ID="rtbPlnID" runat="server" Text='<%# Bind("PLN_ID") %>' Width="0px"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </EditItemTemplate>
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPlnID" runat="server" Text='<%# Eval("PLN_ID") %>' SkinID="NoBold"></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                                    <ItemStyle VerticalAlign="Top" Width="0px" HorizontalAlign="Left" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete"
                                                                    ConfirmTextFormatString="Are you sure you want to delete this Plan - {0}?" ConfirmTextFields="PLANS.GROUPS.grp_num">
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsPlans" runat="server" DefaultContainerName="CardEntities"
                                                        EntitySetName="PLAN_CARD_TEMPLATES" EnableFlattening="false" EnableDelete="true"
                                                        Include="PLANS,CARD_TEMPLATES,PLANS.GROUPS,PLANS.PLAN_TYPES,PLANS.PLAN_FUNDING_TYPES"
                                                        EnableInsert="true">
                                                        <InsertParameters>
                                                            <asp:Parameter Name="CRD_TEMP_ID" Type="Int32" />
                                                        </InsertParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                    <telerik:RadPageView ID="rpvVariableName" runat="server" Width="100%">
                                        <table>
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgVariableName" runat="server" Width="50%" AllowFilteringByColumn="false"
                                                        DataSourceID="sdsVariable" AllowSorting="true">
                                                        <GroupingSettings CaseSensitive="false" />
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="true" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                            <ClientEvents OnGridCreated="rgVariableName_OnGridCreated" />
                                                        </ClientSettings>
                                                        <MasterTableView DataSourceID="sdsVariable" AutoGenerateColumns="false" DataKeyNames="CRD_PLC_HOLD_ID"
                                                            CommandItemDisplay="Top">
                                                            <CommandItemSettings AddNewRecordText="" />
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td align="right" width="95%" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td width="10px">
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap">
                                                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                            </asp:LinkButton>
                                                                        </td>
                                                                        <td width="10px">
                                                                        </td>
                                                                        <td align="right" width="95%" style="white-space: nowrap;">
                                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </CommandItemTemplate>
                                                            <NoRecordsTemplate>
                                                                <div style="text-align: center">
                                                                    There are no records to display
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridBoundColumn HeaderText="Variable Name" HeaderStyle-HorizontalAlign="Center"
                                                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" DataField="placeholder_name"
                                                                    HeaderStyle-Width="30%" FilterControlWidth="70%" ItemStyle-Width="30%" AutoPostBackOnFilter="true"
                                                                    CurrentFilterFunction="StartsWith">
                                                                </telerik:GridBoundColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:SqlDataSource ID="sdsVariable" runat="server" ProviderName="System.Data.OracleClient"
                                                        SelectCommand=" SELECT
	                                                                        crd_plc_hold_id
	                                                                        , placeholder_name
                                                                        FROM
	                                                                        card_placeholders
                                                                        ORDER BY
                                                                            placeholder_name "></asp:SqlDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </telerik:RadPageView>
                                </telerik:RadMultiPage>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table id="tblDescription" runat="server" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwCardDescription" runat="server" AutoSize="true" Behaviors="Move,Close,Resize"
                                                Modal="True" Title="Card Templates" KeepInScreenBounds="true" VisibleStatusbar="false"
                                                OnClientShow="rwCardDescription_OnClientShow">
                                                <ContentTemplate>
                                                    <table id="tblCardDesc" runat="server" style="table-layout:fixed">
                                                        <tr>
                                                            <td>
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblInActive" runat="server" Text="Include Inactive:"></asp:Label>
                                                                        </td>
                                                                        <td>
                                                                            <asp:CheckBox ID="cbInActive" runat="server" onclick="return cbInActive_OnCheckedChanged(this)"/>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td align="center">
                                                                            <telerik:RadGrid ID="rgDescription" runat="server" AllowFilteringByColumn="True" PagerStyle-AlwaysVisible="true"
                                                                                AllowPaging="true" Width="520px" AutoGenerateColumns="False" AllowMultiRowSelection="false"
                                                                                AllowSorting="true" PagerStyle-PageButtonCount="10" PagerStyle-Mode="NumericPages">
                                                                                <GroupingSettings CaseSensitive="false" />
                                                                                <ClientSettings>
                                                                                    <Selecting AllowRowSelect="True" />
                                                                                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                                                    <ClientEvents OnGridCreated="rgDescription_OnGridCreated" OnRowSelected="rgDescription_OnRowSelected"
                                                                                        OnCommand="rgDescription_OnCommand" OnRowDataBound="rgDescription_OnRowDataBound"/>
                                                                                </ClientSettings>
                                                                                <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="None"
                                                                                    DataKeyNames="CRD_TEMP_ID">
                                                                                    <NoRecordsTemplate>
                                                                                        <center>
                                                                                            No records to display.
                                                                                        </center>
                                                                                    </NoRecordsTemplate>
                                                                                    <Columns>
                                                                                        <telerik:GridClientSelectColumn>
                                                                                            <HeaderStyle Width="20px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                            <ItemStyle Width="20px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        </telerik:GridClientSelectColumn>
                                                                                        <telerik:GridBoundColumn DataField="CRD_TEMP_ID" FilterControlAltText="Filter CRD_TEMP_ID column"
                                                                                            SortExpression="CRD_TEMP_ID" UniqueName="CRD_TEMP_ID" AutoPostBackOnFilter="true"
                                                                                            CurrentFilterFunction="StartsWith" Visible="false">
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                                            <ItemStyle Width="0px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <%--<telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                                                                            SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="70%">
                                                                                            <FilterTemplate>
                                                                                                <telerik:RadComboBox ID="rcbCardDescription" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true"
                                                                                                    DataSourceID="sdsCardDescription" DataValueField="DESCRIPTION" DataTextField="DESCRIPTION"
                                                                                                    SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DESCRIPTION").CurrentFilterValue %>'
                                                                                                    Width="350px" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbCardDescription_OnClientSelectedIndexChanged">
                                                                                                    <Items>
                                                                                                        <telerik:RadComboBoxItem Text="All" runat="server" Value="All" Selected="true" />
                                                                                                    </Items>
                                                                                                </telerik:RadComboBox>
                                                                                                <telerik:RadScriptBlock ID="rsbCardDesc" runat="server">
                                                                                                    <script type="text/javascript">
                                                                                                        function rcbCardDescription_OnClientSelectedIndexChanged(sender, args) {
                                                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                                            if (args.get_item().get_value() == "All")
                                                                                                                tableView.filter("DESCRIPTION", args.get_item().get_value(), "NoFilter");
                                                                                                            else
                                                                                                                tableView.filter("DESCRIPTION", args.get_item().get_value(), "EqualTo");
                                                                                                        }
                                                                                                    </script>
                                                                                                </telerik:RadScriptBlock>
                                                                                            </FilterTemplate>
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                                            <ItemStyle Width="150px" VerticalAlign="Top" />
                                                                                        </telerik:GridBoundColumn>--%>
                                                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" DataType="System.String" FilterControlAltText="Filter DESCRIPTION column" AutoPostBackOnFilter="true"
                                                                                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo">                                                                                            
                                                                                            <FilterTemplate>
                                                                                                <telerik:RadComboBox ID="rcbCardDescription" runat="server" Width="350px" DropDownWidth="350px" AutoPostBack="false"
                                                                                                    DataTextField="DESCRIPTION" DataValueField="DESCRIPTION" HighlightTemplatedItems="true" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                                                                                    OnClientKeyPressing="rcbCardDescription_OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" 
                                                                                                    OnClientSelectedIndexChanged="rcbCardDescription_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbCardDescription_OnClientDropDownClosed"
                                                                                                    OnClientItemsRequesting="rcbCardDescription_OnClientItemsRequesting" OnClientItemsRequested="rcbCardDescription_OnClientItemsRequested"
                                                                                                    OnClientDropDownOpening="rcbCardDescription_OnClientDropDownOpening">
                                                                                                    <WebServiceSettings Path="SetupCardTemplates.aspx" Method="GetTemplate"></WebServiceSettings>
                                                                                                    <ClientItemTemplate>
                                                                                                        <table>
                                                                                                            <tr>
                                                                                                                <td>
                                                                                                                    #= Text #
                                                                                                                </td>
                                                                                                            </tr>
                                                                                                        </table>
                                                                                                    </ClientItemTemplate>                                                                                                    
                                                                                                </telerik:RadComboBox>
                                                                                                <telerik:RadScriptBlock ID="rsbCardDesc" runat="server">
                                                                                                    <script type="text/javascript">
                                                                                                        function rcbCardDescription_OnClientSelectedIndexChanged(sender, args) {
                                                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                                            if (args.get_item().get_value() == "All")
                                                                                                                tableView.filter("DESCRIPTION", args.get_item().get_value(), "NoFilter");
                                                                                                            else
                                                                                                                tableView.filter("DESCRIPTION", args.get_item().get_value(), "EqualTo");
                                                                                                        }
                                                                                                    </script>
                                                                                                </telerik:RadScriptBlock>
                                                                                            </FilterTemplate>
                                                                                            <ClientItemTemplate>
                                                                                                #= DESCRIPTION #
                                                                                            </ClientItemTemplate>
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                                            <ItemStyle Width="150px" VerticalAlign="Top" />
                                                                                        </telerik:GridTemplateColumn>
                                                                                        <telerik:GridTemplateColumn DataField="active_flag" FilterControlAltText="Filter active_flag column" AndCurrentFilterFunction="EqualTo"
                                                                                            HeaderText="Active?" SortExpression="active_flag" UniqueName="active_flag" AutoPostBackOnFilter="true" AllowFiltering="false"
                                                                                            FilterControlWidth="20px">
                                                                                            <ItemTemplate>
                                                                                                <asp:CheckBox ID="cbActive" runat="server" Enabled="false" />
                                                                                            </ItemTemplate>
                                                                                            <FilterTemplate>
                                                                                                <telerik:RadComboBox ID="rcbActive" runat="server" Width="100%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                                                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged">
                                                                                                    <Items>
                                                                                                        <telerik:RadComboBoxItem runat="server" Text="" Value="Empty" Selected="true" />
                                                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" />
                                                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                                                    </Items>
                                                                                                </telerik:RadComboBox>
                                                                                                <telerik:RadScriptBlock ID="rsbActFlag" runat="server">
                                                                                                    <script type="text/javascript">
                                                                                                        function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                                            if (args.get_item().get_value() == "Empty")
                                                                                                                tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                                                            else
                                                                                                                tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                                                                        }
                                                                                                    </script>
                                                                                                </telerik:RadScriptBlock>
                                                                                            </FilterTemplate>
                                                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Middle" Width="30px" />
                                                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                                                        </telerik:GridTemplateColumn>
                                                                                    </Columns>
                                                                                </MasterTableView>
                                                                            </telerik:RadGrid>                                                                            
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table id="tblRWUnassignedPlans" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwUnassignedPlans" runat="server" Behaviors="Move,Close" Modal="True"
                                                Title="Unassigned Plans" KeepInScreenBounds="true" VisibleStatusbar="false" OnClientShow="rwUnassignedPlans_OnClientShow"
                                                Width="900px" Height="530px">
                                                <ContentTemplate>
                                                    <table id="tblUnassignedPlans" runat="server" width="100%" style="table-layout: fixed">
                                                        <tr>
                                                            <td>
                                                                <table runat="server" width="100%" style="table-layout: fixed">
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadGrid ID="rgUnassignedPlans" runat="server" Width="100%" AllowFilteringByColumn="false"
                                                                                AllowMultiRowSelection="true" AllowPaging="true" AllowSorting="true" DataSourceID="edsUnassignedPlans"
                                                                                PagerStyle-AlwaysVisible="true">
                                                                                <ClientSettings>
                                                                                    <Selecting AllowRowSelect="true" />
                                                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                                                    <ClientEvents OnGridCreated="rgUnassignedPlans_OnGridCreated" OnRowSelected="rgUnassignedPlans_OnRowSelected" />
                                                                                </ClientSettings>
                                                                                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataSourceID="edsUnassignedPlans"
                                                                                    DataKeyNames="PLN_ID" ClientDataKeyNames="PLN_ID,GROUPS.grp_num,pln_num,PLAN_TYPES.pln_typ_code,EFFECTIVE_DATE,termination_date,PLAN_FUNDING_TYPES.pln_fnd_typ_code,GROUPS.name,description">
                                                                                    <CommandItemTemplate>
                                                                                        <table id="tblCmdItmTemplate" runat="server" width="100%">
                                                                                            <tr>
                                                                                                <td style="white-space: nowrap; width: 85%;">
                                                                                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddState_OnClientClick(this);"
                                                                                                        CommandName="InitInsert" Text="Unassigned Plans" SkinID="NoBold"></asp:LinkButton>
                                                                                                </td>
                                                                                                <td align="right" style="white-space: nowrap; width: 6%;">
                                                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                                    </asp:LinkButton>
                                                                                                </td>
                                                                                                <td align="right" style="white-space: nowrap; width: 6%;">
                                                                                                    <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                                                </td>
                                                                                                <td align="right" width="2%" style="white-space: nowrap;">
                                                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                                </td>
                                                                                            </tr>
                                                                                        </table>
                                                                                    </CommandItemTemplate>
                                                                                    <Columns>
                                                                                        <telerik:GridClientSelectColumn>
                                                                                            <HeaderStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                            <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        </telerik:GridClientSelectColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Group" DataField="GROUPS.grp_num" FilterControlAltText="Filter GROUPS.grp_num column"
                                                                                            FilterControlWidth="70%" SortExpression="GROUPS.grp_num" UniqueName="GROUPS.grp_num"
                                                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="120px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Plan" DataField="pln_num" FilterControlWidth="70%"
                                                                                            FilterControlAltText="Filter pln_num column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="110px" />
                                                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="110px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Plan Type" DataField="PLAN_TYPES.pln_typ_code"
                                                                                            FilterControlAltText="Filter PLAN_TYPES.pln_typ_code column" FilterControlWidth="70%"
                                                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="120px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Eff Dt" DataField="EFFECTIVE_DATE" FilterControlWidth="70%"
                                                                                            FilterControlAltText="Filter EFFECTIVE_DATE column" AutoPostBackOnFilter="true"
                                                                                            CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="120px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Term Dt" DataField="termination_date" FilterControlWidth="70%"
                                                                                            FilterControlAltText="Filter termination_date column" AutoPostBackOnFilter="true"
                                                                                            CurrentFilterFunction="EqualTo" DataFormatString="{0:MM-dd-yyyy}">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Center" Wrap="false" Width="120px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Fund Type" DataField="PLAN_FUNDING_TYPES.pln_fnd_typ_code"
                                                                                            FilterControlAltText="Filter PLAN_FUNDING_TYPES.pln_fnd_typ_code column" FilterControlWidth="70%"
                                                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="120px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Group Name" DataField="GROUPS.name" FilterControlWidth="70%"
                                                                                            FilterControlAltText="Filter GROUPS.name column" AutoPostBackOnFilter="true"
                                                                                            CurrentFilterFunction="StartsWith">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" />
                                                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="300px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="Plan Name" DataField="description" FilterControlWidth="70%"
                                                                                            FilterControlAltText="Filter description column" AutoPostBackOnFilter="true"
                                                                                            CurrentFilterFunction="StartsWith">
                                                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" />
                                                                                            <ItemStyle HorizontalAlign="Left" Wrap="false" Width="300px" />
                                                                                        </telerik:GridBoundColumn>
                                                                                        <telerik:GridBoundColumn HeaderText="" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                                                            HeaderStyle-Font-Bold="true" DataField="PLN_ID" HeaderStyle-Width="0px" FilterControlWidth="0px"
                                                                                            ItemStyle-Width="0px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                                        </telerik:GridBoundColumn>
                                                                                    </Columns>
                                                                                </MasterTableView>
                                                                            </telerik:RadGrid>
                                                                            <asp:EntityDataSource ID="edsUnassignedPlans" runat="server" DefaultContainerName="CardEntities"
                                                                                EntitySetName="PLANS" EnableFlattening="false" Include="GROUPS,PLAN_TYPES,PLAN_FUNDING_TYPES">
                                                                            </asp:EntityDataSource>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td colspan="3" style="padding-left: 400px">
                                                                            <telerik:RadButton ID="rbOK" runat="server" Text="OK" OnClientClicked="rbOK_OnClientClicked"
                                                                                AutoPostBack="false">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                        <td>
                                                                            <telerik:RadButton ID="rbRWCancel" runat="server" Text="Cancel" OnClientClicked="rbRWCancel_OnClientClicked"
                                                                                AutoPostBack="false">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3" style="padding-left: 170px">
                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" Visible="false" ValidationGroup="valDesc">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Visible="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" Visible="false" OnClientClicking="rbDelete_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Button ID="btnFindDesc" runat="server" Style="display: none" />
                                <asp:HiddenField ID="hfCardId" runat="server" />
                                <asp:HiddenField ID="hfPlanId" runat="server" />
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
