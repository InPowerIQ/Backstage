<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionGroupsNew.aspx.vb"
    Inherits="Commission_CommissionGroupsNew" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchCommGroups.ascx" TagName="SearchCommGroups" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommissionGroupsNew" runat="server">
        <telerik:RadScriptManager ID="RsmCommissionGroupsNew" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommissionGroupsNew" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCommissionGroupsNew" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpCommissionGroupsNew" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCommissionGroupsNew" runat="server">
            <script type="text/javascript" language="javascript">
                var OnProgressFlag = "N", alertFlag = "YES", rowSelectFlag = "Y";

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });  
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_inputDomElement().focus();
                    EmptyPlan(); 
                 
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbSave.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbCancel.ClientID %>").style.display = "none";
                        document.getElementById("<%= ibAttach.ClientID %>").style.display = "";
                        document.getElementById("<%= ibAddNew.ClientID %>").style.display = "";
                        document.getElementById("tdImgEdit").style.display = "none";
                        document.getElementById("tdImgEditDummy").style.display = "none";
                        document.getElementById("tdlblGroupName").style.display = "none";
                        document.getElementById("tdlblGroupNameVal").style.display = "none";
                        document.getElementById("tdrtbType").style.display = "";
                        document.getElementById("tdrtbTypeDummy").style.display = "";
                        document.getElementById("tdrtbAddState").style.display = "none";
                        document.getElementById("tdrtbAddStateVal").style.display = "none";
                        document.getElementById("tdrcbAddType").style.display = "none";
                        document.getElementById("tdrcbAddTypeDummy").style.display = "none";
                        document.getElementById("<%= rtbType.ClientID %>").style.display = "";
                        document.getElementById("<%= rtbState.ClientID %>").style.display = "";
                    }
                    else {
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                            document.getElementById("tdImgEdit").style.display = "none";
                            document.getElementById("tdImgEditDummy").style.display = "none";
                            document.getElementById("tdlblGroupName").style.display = "none";
                            document.getElementById("tdlblGroupNameVal").style.display = "none";
                            document.getElementById("tdrtbAddState").style.display = "none";
                            document.getElementById("tdrtbAddStateVal").style.display = "none";
                            document.getElementById("tdrcbAddType").style.display = "none";
                            document.getElementById("tdrcbAddTypeDummy").style.display = "none";
                        }
                    }

                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    rgPlans.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgPlans.get_element(), "lnkClearFilter").style.display = "none";
                    var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    if (document.getElementById("<%=hfCommGrpID.ClientID%>").value != "") {
                        if (rgPlans.get_selectedItems().length != 0) {
                            document.getElementById("<%=hfCommPlnId.ClientID%>").value = rgPlans.get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                            BindCommPlans();
                        } else {
                            if (document.getElementById("<%=hfCommPlnId.ClientID%>").value != "" && document.getElementById("<%=hfCommPlnId.ClientID%>").value != undefined)
                                BindCommPlans();
                        }
                    }
                }

                //  Redirect To WelcomeScreen
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function ibAttach_OnClientClick(sender) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            return false;
                        }
                    }
                    if ((document.getElementById("<%= hfCommGrpID.ClientID %>").value != "") || ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0)) {
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "COMM_GRP_ID"
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCommgrpId").value = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        var hfCommgrpName = $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_text();
                        document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = " Attachments - Group Name: " + hfCommgrpName;
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }
                    else {
                        alert("Please select a group or save if this is a new group");
                    }
                    return false;
                }

                function ibAddNew_OnClientClick(sender) {
                    if (($find("<%= rbUpdate.ClientID %>").get_visible())) {
                        alert("Please save or cancel the Group changes");
                        return false;
                    }
                    EmptyPlan();
                    $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").clearSelection();
                    $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_items().clear();                    
                    document.getElementById("<%= rbSave.ClientID %>").style.display = "";
                    document.getElementById("<%= rbCancel.ClientID %>").style.display = "";
                    document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";                    
                    document.getElementById("tducCommGroupForGrid").style.display = "none";
                    document.getElementById("tducCommGroupForGridDummy").style.display = "none";                    
                    document.getElementById("tdlblGroupName").style.display = "";
                    document.getElementById("tdlblGroupNameVal").style.display = "none";
                    $find("<%= rtbAddGroupName.ClientID %>").focus();
                    $find("<%= rtbAddGroupName.ClientID %>").set_value("");
                    document.getElementById("tdrtbType").style.display = "none";
                    document.getElementById("tdrtbTypeDummy").style.display = "none";
                    document.getElementById("tdrtbState").style.display = "none";
                    document.getElementById("tdrtbStateDummy").style.display = "none";                    
                    document.getElementById("tdImgEdit").style.display = "none";
                    document.getElementById("tdImgEditDummy").style.display = "none";
                    document.getElementById("tdrtbAddState").style.display = "";
                    document.getElementById("tdrtbAddStateVal").style.display = "none";
                    document.getElementById("tdrcbAddType").style.display = "";
                    document.getElementById("tdrcbAddTypeDummy").style.display = "";                        
                    $find("<%= rtbAddState.ClientID %>").set_value("");
                    document.getElementById("<%= rtbState.ClientID %>").style.display = "none";
                    return false;
                }

                function ibEdit_OnClientClick(sender) {
                    document.getElementById("<%= rbCancel.ClientID %>").style.display = "";
                    document.getElementById("<%= rbUpdate.ClientID %>").style.display = "";
                    document.getElementById("<%= rbSave.ClientID %>").style.display = "none";
                    document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                    $find("<%= rtbAddGroupName.ClientID %>").set_value(document.getElementById("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").value);
                    $find("<%= rtbAddGroupName.ClientID %>").focus();
                    document.getElementById("<%= rtbAddGroupName.ClientID %>").style.display = "";
                    $find("<%= rtbAddState.ClientID %>").set_value(document.getElementById("<%= rtbState.ClientID %>").value);                   
                    document.getElementById("tdrtbAddState").style.display = "";
                    document.getElementById("tdrtbAddStateVal").style.display = "none";
                    document.getElementById("tdlblGroupName").style.display = "";
                    document.getElementById("tdlblGroupNameVal").style.display = "none";
                    document.getElementById("tdrtbType").style.display = "none";
                    document.getElementById("tdrtbTypeDummy").style.display = "none";
                    document.getElementById("tdrcbAddType").style.display = "";
                    document.getElementById("tdrcbAddTypeDummy").style.display = "";                        
                    document.getElementById("tdrtbState").style.display = "none";
                      document.getElementById("tdrtbStateDummy").style.display = "none";
                    document.getElementById("tducCommGroupForGrid").style.display = "none";
                    document.getElementById("tducCommGroupForGridDummy").style.display = "none";     
                    
                    return false;
                }

                function ibFind_OnClientClicked(sender, args) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value == "View") {
                        ucSearchCommGroup();
                        return false;
                    }
                    if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                        alert("Please save or cancel the Group changes");
                        return false;
                    }
                    else {
                        ucSearchCommGroup();
                        return false;
                    }
                }

                function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID, State) {
                    document.getElementById("<%= hfCommGrpID.ClientID %>").value = CommGrpID;
                    document.getElementById("<%= hfGrpId.ClientID %>").value = GrpID;
                    $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").clearSelection();
                    $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_items().clear();
                    PageMethods.Selectgroup(document.getElementById("<%= hfCommGrpID.ClientID %>").value, SelectgroupSuccess, SelectgroupFailure);
                    BindCommPlans();
                    return false;
                }

                function SelectgroupSuccess(result) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        if ($find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_text() == "") {
                            $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").set_text(result[0].Name)
                        }
                        $find("<%= rtbState.ClientID %>").set_value(result[0].State);
                        $find("<%= rtbType.ClientID %>").set_value(result[0].ReceivableType);
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    return false;
                }

                function SelectgroupFailure(result) {
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%= tblCommissionGroupsNew.ClientID %>");
                    alert(result.get_message());
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function rcbCommGroups_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfCommGrpID.ClientID %>").value = sender.get_value();
                    document.getElementById("<%=hfGrpId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("GrpID");
                    PageMethods.Selectgroup(document.getElementById("<%= hfCommGrpID.ClientID %>").value, SelectgroupSuccess, SelectgroupFailure);
                    OnProgressFlag = "Y";
                    BindCommPlans();
                    return false;
                }

                function rcbCommGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbType.ClientID %>").set_value("");
                        $find("<%= rtbState.ClientID %>").set_value("");
                        document.getElementById("<%=hfGrpId.ClientID %>").value = "";
                        document.getElementById("<%= hfCommGrpID.ClientID %>").value = "";
                        document.getElementById("tdImgEdit").style.display = "none";
                        document.getElementById("tdImgEditDummy").style.display = "none";
                        if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                        }
                        EmptyPlan();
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

                function rcbCommPlnTypes_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "10") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rbCancel_OnClientClicking(sender, args) {
                    document.getElementById("tducCommGroupForGrid").style.display = "";
                    document.getElementById("tducCommGroupForGridDummy").style.display = "";
                    document.getElementById("<%= rtbState.ClientID %>").style.display = "";
                    document.getElementById("tdlblGroupName").style.display = "none";
                    document.getElementById("tdlblGroupNameVal").style.display = "none";
                    document.getElementById("tdrtbType").style.display = "";
                    document.getElementById("tdrtbTypeDummy").style.display = "";
                    document.getElementById("tdrcbAddType").style.display = "none";
                    document.getElementById("tdrcbAddTypeDummy").style.display = "none";
                    document.getElementById("tdrtbState").style.display = "";
                    document.getElementById("tdrtbStateDummy").style.display = "";
                    document.getElementById("tdrtbAddState").style.display = "none";
                    document.getElementById("tdrtbAddStateVal").style.display = "none";
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").get_inputDomElement().focus();

                    if ((document.getElementById("<%= rtbAddGroupName.ClientID %>").value == "") || (document.getElementById("<%= rtbState.ClientID %>").value == "")) {
                        document.getElementById("rbCancel").style.display = "none";
                        document.getElementById("rbUpdate").style.display = "none";
                        document.getElementById("rbDelete").style.display = "none";
                        document.getElementById("rbSave").style.display = "none";
                        document.getElementById("rfvState").style.display = "none";
                        document.getElementById("tdImgEdit").style.display = "none";
                        document.getElementById("tdImgEditDummy").style.display = "none";
                        $find("<%= rtbType.ClientID %>").set_value("");
                        $find("<%= rtbState.ClientID %>").set_value("");
                        return false;
                    }
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        document.getElementById("rbCancel").style.display = "none";
                        document.getElementById("rbDelete").style.display = "none";
                        document.getElementById("rbSave").style.display = "none";
                        alert("Please select a Group");
                        return false;
                    }
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value != "") {
                        $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "imgRefresh").click();
                        document.getElementById("rbSave").style.display = "none";
                        document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbCancel.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                        document.getElementById("rfvState").style.display = "none";
                        return false;
                    }
                    else {
                        args.set_cancel(true);
                        $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%= tblCommissionGroupsNew.ClientID %>");
                        return false;
                    }
                }

                function rbSaveUpdateDel_OnClientClicking(sender, args) {
                    if (sender.get_text() == "Save" || sender.get_text() == "Update") {
                        document.getElementById("tdlblGroupNameVal").style.display = "";
                        document.getElementById("tdrtbAddStateVal").style.display = "";
                        if (!Page_ClientValidate("vgCommGroup")) {
                            args.set_cancel(true);
                            return false;
                        }
                        $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                        if (sender.get_text() == "Save") {
                            mode = "INSERT";
                        }
                        else {
                            mode = "UPDATE";
                        }
                        PageMethods.BatchOperation(mode, document.getElementById("<%= hfCommGrpID.ClientID %>").value, document.getElementById("<%= hfGrpId.ClientID %>").value, $find("<%= rtbAddGroupName.ClientID %>").get_value(), $find("<%= rcbAddType.ClientID %>").get_text(), $find("<%= rtbAddState.ClientID %>").get_value(), BatchSuccess, BatchFailure);
                    }
                    else {
                        var grpName = $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_text();
                        var batchID = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                        var delConfirm = confirm("Are you sure you want to delete this Commission Group - " + grpName + "?");
                        if (batchID != "" && delConfirm) {
                            $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                            PageMethods.BatchOperation("DELETE", batchID, "", "", "", "", BatchSuccess, BatchFailure);
                            return false;
                        }
                    }
                }

                function BatchSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[2] == "INSERT" || result.split("|")[2] == "UPDATE") {
                            document.getElementById("<%= hfCommGrpID.ClientID %>").value = result.split("|")[1];
                            document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbCancel.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbSave.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                            document.getElementById("tducCommGroupForGrid").style.display = "";
                            document.getElementById("tducCommGroupForGridDummy").style.display = "";                    
                            document.getElementById("tdrtbType").style.display = "";
                            document.getElementById("tdrtbTypeDummy").style.display = "";
                            document.getElementById("tdrtbState").style.display = "";
                              document.getElementById("tdrtbStateDummy").style.display = "";
                            document.getElementById("tdrtbAddState").style.display = "none";
                            document.getElementById("tdrtbAddStateVal").style.display = "none";
                            document.getElementById("tdImgEdit").style.display = "";
                            document.getElementById("tdImgEditDummy").style.display = "";
                            document.getElementById("<%= rtbAddGroupName.ClientID %>").style.display = "none";
                            document.getElementById("tdlblGroupName").style.display = "none";
                            document.getElementById("tdlblGroupNameVal").style.display = "none";
                            document.getElementById("tdrcbAddType").style.display = "none";
                            document.getElementById("tdrcbAddTypeDummy").style.display = "none";                        
                            $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").set_text(document.getElementById("<%= rtbAddGroupName.ClientID%>").value.toUpperCase());
                            $find("<%= rtbState.ClientID %>").set_value(document.getElementById("<%= rtbAddState.ClientID %>").value);
                            $find("<%= rtbType.ClientID %>").set_value(document.getElementById("<%= rcbAddType.ClientID %>").value);
                        }
                        else {
                            document.getElementById("<%= hfCommGrpID.ClientID %>").value = "";
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = "none";
                            document.getElementById("tdImgEdit").style.display = "none";
                            document.getElementById("tdImgEditDummy").style.display = "none";
                            $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").clearSelection();
                            $find("<%= ucCommGroupForGrid.ClientID%>_rcbCommGroups").get_items().clear();
                            $find("<%= rtbType.ClientID %>").set_value("");
                            $find("<%= rtbState.ClientID %>").set_value("");
                            document.getElementById("<%= rtbAddState.ClientID %>").style.display = "none";
                            EmptyPlan();
                        }
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= rcbCommPlnTypes.ClientID %>").get_items().clear();
                    $find("<%= rcbCommPlnTypes.ClientID %>").clearSelection();
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%= tblCommissionGroupsNew.ClientID %>");
                }

                function BatchFailure(result) {
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%= tblCommissionGroupsNew.ClientID %>");
                    alert(result.get_message());
                }

                //------------------------------------------------------rgPlans Begin----------------------------------------------------------------------------//

                function rgPlans_OnGridCreated(sender, args) {
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = $find("<%= rgPlans.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight - 370;
                    var dataHeight = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgPlans.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPlans.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgPlans.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgPlans.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function EmptyPlan() {
                    var rgPlans = $find("<%= rgPlans.ClientID%>").get_masterTableView();
                    rgPlans.set_virtualItemCount(0);
                    rgPlans.set_dataSource(new Array());
                    rgPlans.dataBind();
                    rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                    EmptyPlans();
                    return false;
                }

                function rgPlans_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    var selectedItemIndex = "";
                    var editedIndex = args.get_commandArgument();
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            return false;
                        }
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindCommPlans();
                        return false;
                    }
                    if (args.get_commandName() == "Edit") {
                        var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        rgPlans.clearSelectedItems();
                        rgPlans.get_dataItems()[editedIndex].set_selected(true);
                        var COMM_PLN_ID = document.getElementById("<%= hfCommPlnId.ClientID %>").value;
                        var batchID = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                        var rcbCommPlnTypes = $find("<%=rcbCommPlnTypes.ClientID %>");                            
                        rcbCommPlnTypes.set_text(rgPlans.get_dataItems()[editedIndex].get_dataItem()["plan_type"]);
                        rcbCommPlnTypes.set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["COMM_PLN_TYP_ID"]);
                        var item = rcbCommPlnTypes.findItemByValue(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("COMM_PLN_TYP_ID"));
                        rcbCommPlnTypes.commitChanges();
                        $find("<%= rntbPolicyNum.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["POLICY_NUMBER"]);
                        $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(rgPlans.get_dataItems()[editedIndex].get_dataItem()["eff_date"]));
                        $find("<%= rdpRenewDate.ClientID %>").set_selectedDate(new Date(rgPlans.get_dataItems()[editedIndex].get_dataItem()["renew_date"]));
                        if (rgPlans.get_dataItems()[editedIndex].get_dataItem()["term_date"] == " ") {
                            $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                        }
                        else {
                            $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(rgPlans.get_dataItems()[editedIndex].get_dataItem()["term_date"]));
                        }
                        $find("<%= rcbProdType.ClientID %>").set_text(rgPlans.get_dataItems()[editedIndex].get_dataItem()["PRODUCT_TYPE"]);
                        $find("<%= rcbProdType.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["PRODUCT_TYPE"]);
                        $find("<%= rcbGrpType.ClientID %>").set_text(rgPlans.get_dataItems()[editedIndex].get_dataItem()["GROUP_TYPE"]);
                        $find("<%= rcbGrpType.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["GROUP_TYPE"]);
                        $find("<%= rntbPremiumAmt.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["premium_amount"]);
                        $find("<%= rntbHeadCount.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["proj_count"]);
                        $find("<%= rntbProjComm.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["recd_comm_per"]);
                        $find("<%= rntbCommAmount.ClientID %>").set_value(rgPlans.get_dataItems()[editedIndex].get_dataItem()["comm_amount"]);
                        CommGroups = "UPDATE";
                        $find("<%= rwCommEdits.ClientID %>").set_title("Edit Commission Groups");
                        ValidatorEnable(document.getElementById("<%= rfvPlanType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvPolicyNo.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRenwDate.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvProjPreAmnt.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvProjHeadCount.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvProjCommPercent.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvProjCommAmnt.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= cvCarrier.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= cvAgency.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= cvAgent.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= cvRegAgent.ClientID %>"), false);
                        $find("<%= rwCommEdits.ClientID%>").show();
                        $find("<%= rcbCommPlnTypes.ClientID %>").get_inputDomElement().select();
                        Page_ClientValidate("VgCommPlans");
                        return false;
                    }

                    if (args.get_commandName() == "Delete") {
                        CommGroups = "DELETE";
                        if (confirm("Are you sure you want to delete the Plan Type - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("plan_type") + "?")) {
                            $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                            PageMethods.ManageRecordCommGroups(CommGroups, sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("COMM_PLN_ID"),
                                Number(""), Number(""), Number(""), "", "", "", "", "", Number(""), Number(""), Number(""), Number(""), Number(""), Number(""), Number(""),
                                Number(""), Number(""), ManageRecordCommEditsSuccess, ManageRecordCommEditsFailure);
                        }
                    }
                }

                function imgRfrsh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    else {
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            rowSelectFlag = "Y";
                            BindCommPlans();
                            document.getElementById("<%= hfCommPlnId.ClientID %>").value = "";
                        }
                    }
                    return false;
                }
                function rgPlans_OnRowSelecting(sender, args) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rgPlans_OnRowSelected(sender, args) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            return false;
                        }
                    }
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                    BindPlans();
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                        document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                        document.getElementById("<%= ibAddNew.ClientID %>").style.display = "";
                        document.getElementById("<%= ibAttach.ClientID %>").style.display = "";
                        document.getElementById("tdImgEdit").style.display = "";
                        document.getElementById("tdImgEditDummy").style.display = "";
                    }
                    return false;
                }

                function BindPlans() {
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                        document.getElementById("<%=hfCommPlnId.ClientID%>").value = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                    }
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length >= 0) {
                        PageMethods.GetPlans(document.getElementById("<%=hfCommPlnId.ClientID%>").value, GetPlansSuccess, GetPlansFailure);
                    }
                    return false;
                }

                function GetPlansSuccess(result) {
                    if (result["ErrMsg"] == "SUCCESS") {
                        document.getElementById("<%= hfCarId.ClientID %>").value = result["CarPtyid"];
                        $find("<%= ucParCarrier.ClientID%>_rcbParties").set_text(result["carPtyNum"]);
                        $find("<%= ucParCarrier.ClientID%>_rcbParties").set_value(result["CarPtyid"]);
                        $find("<%= rtbCarrier.ClientID %>").set_value(result["carPtyName"]);
                        $find("<%= rtbNumCarrier.ClientID %>").set_value(result["carPtyNum"]);
                        document.getElementById("<%= hfCarAgency.ClientID %>").value = result["AgencyPtyid"];
                        $find("<%= ucParAgency.ClientID%>_rcbParties").set_text(result["agencyPtyNum"]);
                        $find("<%= ucParAgency.ClientID%>_rcbParties").set_value(result["AgencyPtyid"]);
                        $find("<%= rtbAgency.ClientID %>").set_value(result["agencyPtyName"]);
                        $find("<%= rtbNumAgency.ClientID %>").set_value(result["agencyPtyNum"]);
                        document.getElementById("<%= hfCarAgent.ClientID %>").value = result["AgentPtyid"];
                        $find("<%= ucParAgent.ClientID%>_rcbParties").set_text(result["agentPtyNum"]);
                        $find("<%= ucParAgent.ClientID%>_rcbParties").set_value(result["AgentPtyid"]);
                        $find("<%= rtbAgent.ClientID %>").set_value(result["agentPtyName"]);
                        $find("<%= rtbNumAgent.ClientID %>").set_value(result["agentPtyNum"]);
                        document.getElementById("<%= hfRegAgent.ClientID %>").value = result["regAgentid"];
                        $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_text(result["RegAgNum"]);
                        $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_value(result["regAgentid"]);
                        $find("<%= rtbRegAgent.ClientID %>").set_value(result["RegAgName"]);
                        $find("<%= rtbNumRegAgent.ClientID %>").set_value(result["RegAgNum"]);
                        document.getElementById("<%= hfReffBy.ClientID %>").value = result["refPtyid"];
                        $find("<%= ucParRefBy.ClientID%>_rcbParties").set_text(result["RefAgNum"]);
                        $find("<%= ucParRefBy.ClientID%>_rcbParties").set_value(result["refPtyid"]);
                        $find("<%= rtbRefBy.ClientID %>").set_value(result["RefAgName"]);
                        $find("<%= rtbNumRefBy.ClientID %>").set_value(result["RefAgNum"]);
                        Page_ClientValidate("VgCommPlans");
                    }
                    else {
                        alert(result);
                    }
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        document.getElementById("<%= rbSave.ClientID %>").style.display = "none";
                    }
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%= tblCommissionGroupsNew.ClientID %>");
                }

                function GetPlansFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function EmptyPlans() {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (document.getElementById("<%= hfCommGrpID.ClientID %>").value != "") {
                            document.getElementById("tdImgEdit").style.display = "";
                            document.getElementById("tdImgEditDummy").style.display = "";
                            document.getElementById("<%= rbUpdate.ClientID %>").style.display = "none";
                            document.getElementById("<%= rbDelete.ClientID %>").style.display = "";
                            document.getElementById("<%= ibAddNew.ClientID %>").style.display = "";
                            document.getElementById("<%= ibAttach.ClientID %>").style.display = "";
                        }
                    }
                    $find("<%= rtbNumCarrier.ClientID %>").set_value("");
                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                    $find("<%= rtbNumAgency.ClientID %>").set_value("");
                    $find("<%= rtbAgency.ClientID %>").set_value("");
                    $find("<%= rtbNumAgent.ClientID %>").set_value("");
                    $find("<%= rtbAgent.ClientID %>").set_value("");
                    $find("<%= rtbNumRegAgent.ClientID %>").set_value("");
                    $find("<%= rtbRegAgent.ClientID %>").set_value("");
                    $find("<%= rtbNumRefBy.ClientID %>").set_value("");
                    $find("<%= rtbRefBy.ClientID %>").set_value("");
                    if (OnProgressFlag == "N")
                        $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%=tblCommissionGroupsNew.ClientID %>");
                    else
                        OnProgressFlag = "N";
                    return false;
                }
               
                function rcbCommPlnTypes_OnClientItemsRequesting(sender, args) {
                     args.get_context()["matchStr"] = sender.get_text();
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
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbCommPlnTypes_OnClientDropDownClosed(sender, args) {                
                    var rtbcommplntypid = $find(sender.get_id().replace("plan_type_rcbCommPlnTypes", "COMM_PLN_TYP_ID_rtbcommplntypid"));
                    if (sender.get_value() != "") {
                        rtbcommplntypid.set_value(sender.get_value());
                    }
                    else {
                        rtbcommplntypid.set_value("");
                    }                                 
                }

                function BindCommPlans() {
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                    var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    PageMethods.GetCommPlans(document.getElementById("<%= hfCommGrpID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetCommPlansSuccess, GetCommPlansFailure);
                    return false;
                }

                function GetCommPlansSuccess(CommPlansList) {
                    var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                    if (CommPlansList.length > 0) {
                        if (CommPlansList[0].ErrMsg == "SUCCESS") {
                            $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%=tblCommissionGroupsNew.ClientID %>");
                            masterTableView.set_virtualItemCount(CommPlansList[0].CommplanRowCount);
                            masterTableView.set_dataSource(CommPlansList);
                            masterTableView.dataBind();
                            rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                            if (rowSelectFlag == "Y") {
                                masterTableView.clearSelectedItems();
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%=tblCommissionGroupsNew.ClientID %>");
                            alert(CommPlansList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyPlan();
                        $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%=tblCommissionGroupsNew.ClientID %>");
                    }
                    rowSelectFlag = "Y";
                }

                function GetCommPlansFailure(result) {
                    $find("<%= ralpCommissionGroupsNew.ClientID %>").hide("<%= tblCommissionGroupsNew.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function AddNewRecord_OnClientClick(sender) {
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please add or select Commission Group");
                        return false;
                    }
                    if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                        alert("Please save or cancel the Group changes");
                        return false;
                    }
                    CommGroups = "INSERT";

                    $find("<%= rntbPolicyNum.ClientID %>").set_value("");
                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpRenewDate.ClientID %>").set_selectedDate("");
                    $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                    $find("<%= rcbCommPlnTypes.ClientID %>").get_items().clear();
                    $find("<%= rcbCommPlnTypes.ClientID %>").clearSelection();
                    $find("<%= rntbProjComm.ClientID %>").set_value("0.00");
                    $find("<%= rntbCommAmount.ClientID %>").set_value("0.00");
                    $find("<%= rntbHeadCount.ClientID %>").set_value("0");
                    $find("<%= rntbPremiumAmt.ClientID %>").set_value("0.00");
                    $find("<%= ucParCarrier.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParCarrier.ClientID%>_rcbParties").clearSelection();
                    $find("<%= ucParAgency.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParAgency.ClientID%>_rcbParties").clearSelection();
                    $find("<%= ucParAgent.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParAgent.ClientID%>_rcbParties").clearSelection();
                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").clearSelection();
                    $find("<%= ucParRefBy.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParRefBy.ClientID%>_rcbParties").clearSelection();
                    $find("<%= rcbProdType.ClientID%>").set_text("NEW_CLIENT");
                    $find("<%= rcbProdType.ClientID%>").set_value("NEW_CLIENT");
                    $find("<%= rcbGrpType.ClientID%>").set_text("SMALL");
                    $find("<%= rcbGrpType.ClientID%>").set_value("SMALL");
                    $find("<%= rwCommEdits.ClientID %>").set_title("Add Comm Groups")                    
                    ValidatorEnable(document.getElementById("<%= rfvPlanType.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvPolicyNo.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvRenwDate.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvProjPreAmnt.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvProjHeadCount.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvProjCommPercent.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvProjCommAmnt.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= cvCarrier.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= cvAgency.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= cvAgent.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= cvRegAgent.ClientID %>"), false);
                    $find("<%= rwCommEdits.ClientID %>").show();
                    $find("<%= rcbCommPlnTypes.ClientID %>").get_inputDomElement().focus();
                    return false;
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a Group");
                        return false;
                    }
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            return false;
                        }
                    }
                    if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        document.getElementById("<%= hfCommPlnId.ClientID %>").value = "";
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgPlans.ClientID %>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                            rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                        }
                        else {
                            $find("<%= rgPlans.ClientID %>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                            ClearFilter();
                        }
                    }
                    return false;
                }

                function ClearFilter() {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    var filterRow = $telerik.$(rgPlans.get_element()).find(".rgFilterRow");

                    rgPlans.get_masterTableView().get_filterExpressions().clear();
                    $telerik.findElement(filterRow[0], "plan_type").value = "";
                    $telerik.findElement(filterRow[0], "POLICY_NUMBER").value = "";
                    $telerik.findControl(filterRow[0], "eff_date").clear();
                    $telerik.findControl(filterRow[0], "renew_date").clear();
                    $telerik.findControl(filterRow[0], "term_date").clear();

                    var rcbFilProdType = $telerik.findControl(filterRow[0], "rcbFilProdType");
                    if (rcbFilProdType.get_value() != "All")
                        rcbFilProdType.findItemByText("All").select();
                    var rcbFilGrpType = $telerik.findControl(filterRow[0], "rcbFilGrpType");
                    if (rcbFilGrpType.get_value() != "All")
                        rcbFilGrpType.findItemByText("All").select();

                    $telerik.findElement(filterRow[0], "premium_amount").value = "";
                    $telerik.findElement(filterRow[0], "proj_count").value = "";
                    $telerik.findElement(filterRow[0], "recd_comm_per").value = "";
                    $telerik.findElement(filterRow[0], "comm_amount").value = "";
                    BindCommPlans();
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    ClearFilter();
                    return false;
                }

                function rbSaveCommGroups_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvPlanType.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvPolicyNo.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvRenwDate.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvProjPreAmnt.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvProjHeadCount.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvProjCommPercent.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvProjCommAmnt.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= cvCarrier.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= cvAgency.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= cvAgent.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= cvRegAgent.ClientID %>"), true);
                    if (!Page_ClientValidate("VgCommPlans")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        rowSelectFlag = "Y";
                        if (CommGroups == "INSERT") {
                            if (!Page_ClientValidate("VgCommPlans")) {
                                args.set_cancel(true);
                                return false;
                            }
                            var COMM_PLN_ID = "";

                            var batchID = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                            var COMM_PLN_TYP_ID = $find("<%= rcbCommPlnTypes.ClientID %>").get_value();
                            var POLICY_NUMBER = $find("<%= rntbPolicyNum.ClientID %>").get_value();

                            var eff_date = $find("<%= rdpEffDate.ClientID %>").get_selectedDate();
                            if (eff_date != null) {
                                eff_date = eff_date.format("dd-MMM-yyyy");
                            }

                            var renew_date = $find("<%= rdpRenewDate.ClientID %>").get_selectedDate();
                            if (renew_date != null) {
                                renew_date = renew_date.format("dd-MMM-yyyy");
                            }

                            var term_date = $find("<%= rdpTermDate.ClientID %>").get_selectedDate();
                            if (term_date != null) {
                                term_date = term_date.format("dd-MMM-yyyy");
                            }

                            var PRODUCT_TYPE = $find("<%= rcbProdType.ClientID %>").get_value();
                            var GROUP_TYPE = $find("<%= rcbGrpType.ClientID %>").get_value();
                            var premium_amount = $find("<%= rntbPremiumAmt.ClientID %>").get_value();
                            var proj_count = $find("<%= rntbHeadCount.ClientID %>").get_value();
                            var recd_comm_per = $find("<%= rntbProjComm.ClientID %>").get_value();
                            var comm_amount = $find("<%= rntbCommAmount.ClientID %>").get_value();
                            var carrier_pty_id = $find("<%= ucParCarrier.ClientID%>_rcbParties").get_value();
                            var agency_pty_id = $find("<%= ucParAgency.ClientID%>_rcbParties").get_value();
                            var agent_pty_id = $find("<%= ucParAgent.ClientID%>_rcbParties").get_value();
                            var registered_agent_pty_id = $find("<%= ucParRegAgent.ClientID%>_rcbParties").get_value();
                            var referred_by_pty_id = $find("<%= ucParRefBy.ClientID%>_rcbParties").get_value();
                            if (term_date == null) { term_date = ""; }
                            if (COMM_PLN_TYP_ID != null && POLICY_NUMBER != null && eff_date != null && renew_date != null) {
                                $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                                PageMethods.ManageRecordCommGroups(CommGroups, Number(COMM_PLN_ID), Number(COMM_PLN_TYP_ID), Number(batchID), POLICY_NUMBER, eff_date, renew_date, term_date,
                                    PRODUCT_TYPE, GROUP_TYPE, Number(premium_amount), Number(proj_count), Number(recd_comm_per), Number(comm_amount),
                                    Number(carrier_pty_id), Number(agency_pty_id), Number(agent_pty_id), Number(registered_agent_pty_id),
                                    Number(referred_by_pty_id), ManageRecordCommEditsSuccess, ManageRecordCommEditsFailure);
                            }
                        }
                        else if (CommGroups == "UPDATE") {
                            $find("<%= ralpCommissionGroupsNew.ClientID %>").show("<%= tblCommissionGroupsNew.ClientID %>");
                            var COMM_PLN_ID = document.getElementById("<%= hfCommPlnId.ClientID %>").value;
                            var batchID = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                            var COMM_PLN_TYP_ID = $find("<%= rcbCommPlnTypes.ClientID %>").get_value();
                            var POLICY_NUMBER = $find("<%= rntbPolicyNum.ClientID %>").get_value();

                            var eff_date = $find("<%= rdpEffDate.ClientID %>").get_selectedDate();
                            if (eff_date != null) {
                                eff_date = eff_date.format("dd-MMM-yyyy");
                            }

                            var renew_date = $find("<%= rdpRenewDate.ClientID %>").get_selectedDate();
                            if (renew_date != null) {
                                renew_date = renew_date.format("dd-MMM-yyyy");
                            }

                            var term_date = $find("<%= rdpTermDate.ClientID %>").get_selectedDate();
                            if (term_date != null) {
                                term_date = term_date.format("dd-MMM-yyyy");
                            }
                            var PRODUCT_TYPE = $find("<%= rcbProdType.ClientID %>").get_value();
                            var GROUP_TYPE = $find("<%= rcbGrpType.ClientID %>").get_value();
                            var premium_amount = $find("<%= rntbPremiumAmt.ClientID %>").get_value();
                            var proj_count = $find("<%= rntbHeadCount.ClientID %>").get_value();
                            var recd_comm_per = $find("<%= rntbProjComm.ClientID %>").get_value();
                            var comm_amount = $find("<%= rntbCommAmount.ClientID %>").get_value();
                            var carrier_pty_id = $find("<%= ucParCarrier.ClientID%>_rcbParties").get_value();
                            var agency_pty_id = $find("<%= ucParAgency.ClientID%>_rcbParties").get_value();
                            var agent_pty_id = $find("<%= ucParAgent.ClientID%>_rcbParties").get_value();
                            var registered_agent_pty_id = $find("<%= ucParRegAgent.ClientID%>_rcbParties").get_value();
                            var referred_by_pty_id = $find("<%= ucParRefBy.ClientID%>_rcbParties").get_value();
                            if (term_date == null) { term_date = ""; }
                            PageMethods.ManageRecordCommGroups(CommGroups, Number(COMM_PLN_ID), Number(COMM_PLN_TYP_ID), Number(batchID), POLICY_NUMBER, eff_date, renew_date,
                                term_date, PRODUCT_TYPE, GROUP_TYPE, Number(premium_amount), Number(proj_count), Number(recd_comm_per), Number(comm_amount),
                                Number(carrier_pty_id), Number(agency_pty_id), Number(agent_pty_id), Number(registered_agent_pty_id),
                                Number(referred_by_pty_id), ManageRecordCommEditsSuccess, ManageRecordCommEditsFailure);
                        }
                        return false;
                    }
                }

                function ManageRecordCommEditsSuccess(result) {
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        document.getElementById("<%= hfCommPlnId.ClientID %>").value = result.split("|")[1];
                        $find("<%= rwCommEdits.ClientID %>").close();
                        BindCommPlans();
                    }
                    $find("<%= ralpCommissionGroupsNew.ClientID%>").hide("<%= tblCommissionGroupsNew.ClientID%>");
                }

                function ManageRecordCommEditsFailure(result) {
                    $find("<%= ralpCommissionGroupsNew.ClientID%>").hide("<%= tblCommissionGroupsNew.ClientID%>");
                    alert(result.get_message());
                }

                //------------------------------------------------------rgPlans End------------------------------------------------------------------------------//

                //----------------------------------------------------HotKeys function---------------------------------------------------------------------------//

                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    if (grid == "rgPlans") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
                    }
                }


                //============For F3 Option Onkey Down Function=========================================//

                function rcbCommPlnTypes_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var rtbcommplntypid = "";
                        rtbcommplntypid = masterTableView.getCellByColumnUniqueName(selectedItem, "COMM_PLN_TYP_ID").innerText;
                        sender.control.get_items().clear();
                        sender.control.clearSelection();
                        sender.control.set_text(masterTableView.getCellByColumnUniqueName(selectedItem, "plan_type").innerText);
                        sender.control.set_value(rtbcommplntypid.trim());
                        $find(sender.control.get_id().replace("plan_type_rcbCommPlnTypes", "COMM_PLN_TYP_ID_rtbcommplntypid")).set_value(rtbcommplntypid.trim());
                    }
                }

                function rntbPolicyNum_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var POLICY_NUMBER = "";
                        POLICY_NUMBER = masterTableView.getCellByColumnUniqueName(selectedItem, "POLICY_NUMBER").innerText;
                        sender.control.set_value(POLICY_NUMBER.trim());
                    }
                }

                function rdpEffDate_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var eff_date = "";
                        eff_date = masterTableView.getCellByColumnUniqueName(selectedItem, "eff_date").innerText;
                        sender.control.set_selectedDate(new Date(eff_date.trim()));
                    }
                }

                function rdpRenewDate_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var renew_date = "";
                        renew_date = masterTableView.getCellByColumnUniqueName(selectedItem, "renew_date").innerText;
                        sender.control.set_selectedDate(new Date(renew_date.trim()));
                    }
                }

                function rdpTermDate_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var term_date = "";
                        term_date = masterTableView.getCellByColumnUniqueName(selectedItem, "term_date").innerText.trim();
                        sender.control.set_value(term_date);
                    }
                }

                function rcbProdType_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var PRODUCT_TYPE = "";
                        PRODUCT_TYPE = $find("<%= rgPlans.ClientID %>").get_masterTableView().getCellByColumnUniqueName(selectedItem, "PRODUCT_TYPE").innerText;
                        sender.control.findItemByValue(PRODUCT_TYPE.trim()).select();
                    }
                }

                function rcbGrpType_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var GROUP_TYPE = "";
                        GROUP_TYPE = $find("<%= rgPlans.ClientID %>").get_masterTableView().getCellByColumnUniqueName(selectedItem, "GROUP_TYPE").innerText;
                        sender.control.findItemByValue(GROUP_TYPE.trim()).select();
                    }
                }


                function rntbProjPreAmnt_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var premium_amount = "";
                        premium_amount = masterTableView.getCellByColumnUniqueName(selectedItem, "premium_amount").innerText;
                        sender.control.set_value(premium_amount.trim());
                    }
                }

                function rntbProjHeadCount_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var proj_count = "";
                        proj_count = masterTableView.getCellByColumnUniqueName(selectedItem, "proj_count").innerText;
                        sender.control.set_value(proj_count.trim());
                    }
                }

                function rntbProjCommPercent_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var recd_comm_per = "";
                        recd_comm_per = masterTableView.getCellByColumnUniqueName(selectedItem, "recd_comm_per").innerText;
                        sender.control.set_value(recd_comm_per.trim());
                    }
                }

                function rntbProjCommAmnt_OnKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var masterTableView = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                        selectedItem = masterTableView.get_selectedItems()[0];
                        var comm_amount = "";
                        comm_amount = masterTableView.getCellByColumnUniqueName(selectedItem, "comm_amount").innerText;
                        sender.control.set_value(comm_amount.trim());
                    }
                }

                function rcbCarrier_onKeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var rtbNumCarrier = $telerik.findControl(document, "rtbNumCarrier").get_value();
                        $find("<%= ucParCarrier.ClientID%>_rcbParties").set_text(rtbNumCarrier);
                        var rtbNumCarrierID = $find("<%= rgPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("CarPtyid");
                        $find("<%= ucParCarrier.ClientID%>_rcbParties").set_value(document.getElementById("<%= hfCarId.ClientID %>").value);
                    }
                }


                function rcbAgency_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var rtbNumAgency = $telerik.findControl(document, "rtbNumAgency").get_value();
                        $find("<%= ucParAgency.ClientID%>_rcbParties").set_text(rtbNumAgency);
                        var rtbNumAgencyID = $find("<%= rgPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AgencyPtyid");
                        $find("<%= ucParAgency.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfCarAgency.ClientID %>").value);
                    }
                }

                function rcbAgent_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var rtbNumAgent = $telerik.findControl(document, "rtbNumAgent").get_value();
                        $find("<%= ucParAgent.ClientID%>_rcbParties").set_text(rtbNumAgent);
                        var rtbNumAgentID = $find("<%= rgPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("AgentPtyid");
                        $find("<%= ucParAgent.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfCarAgent.ClientID %>").value);
                    }
                }

                function rcbRegAgent_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var rtbNumRegAgent = $telerik.findControl(document, "rtbNumRegAgent").get_value();
                        $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_text(rtbNumRegAgent);
                        var rtbNumRegAgentID = $find("<%= rgPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("regAgentid");
                        $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfRegAgent.ClientID %>").value);
                    }
                }

                function rcbReffBy_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                        eve.preventDefault();
                        var rtbNumRefBy = $telerik.findControl(document, "rtbNumRefBy").get_value();
                        $find("<%= ucParRefBy.ClientID%>_rcbParties").set_text(rtbNumRefBy);
                        var rtbNumRefByID = $find("<%= rgPlans.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("refPtyid");
                        $find("<%= ucParRefBy.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfReffBy.ClientID %>").value);
                    }
                }

                //-------------------------------------------------------OnKeyDown End------------------------------------------------------------------------//

                //-------------------------------------------------------rcbCarrier Begin------------------------------------------------------------------------//

                function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                    var rtbCarrier = $find("<%= rtbCarrier.ClientID %>");
                    var rtbNumCarrier = $find("<%= rtbNumCarrier.ClientID %>");
                    var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbCarrier.set_value(name);
                    rtbNumCarrier.set_value(sender.get_text());
                    document.getElementById("<%= hfCarId.ClientID %>").value = sender.get_value();
                    Page_ClientValidate('VgCommPlans');
                }

                function rcbCarrier_OnClientTextChange(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
                }

                function rcbCarrier_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'COMM_CARR'";
                }

                //-------------------------------------------------------rcbCarrier End------------------------------------------------------------------------//

                //-------------------------------------------------------rcbAgency Begin------------------------------------------------------------------------//

                function rcbAgency_OnClientSelectedIndexChanged(sender, args) {
                    var rtbAgency = $find("<%= rtbAgency.ClientID %>");
                    var rtbNumAgency = $find("<%= rtbNumAgency.ClientID %>");
                    var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbAgency.set_value(name);
                    rtbNumAgency.set_value(sender.get_text());
                    document.getElementById("<%= hfCarAgency.ClientID %>").value = sender.get_value();
                    Page_ClientValidate('VgCommPlans');
                }

                function rcbAgency_OnClientTextChange(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbAgency.ClientID %>").set_value("");
                    }
                }

                function rcbAgency_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'AGY'";
                }              
               

                //-------------------------------------------------------rcbAgency End------------------------------------------------------------------------//

                //-------------------------------------------------------rcbAgent Begin------------------------------------------------------------------------//

                function rcbAgent_OnClientSelectedIndexChanged(sender, args) {
                    var rtbAgent = $find("<%= rtbAgent.ClientID %>");
                    var rtbNumAgent = $find("<%= rtbNumAgent.ClientID %>");
                    var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbAgent.set_value(name);
                    rtbNumAgent.set_value(sender.get_text());
                    document.getElementById("<%= hfCarAgent.ClientID %>").value = sender.get_value();
                    Page_ClientValidate('VgCommPlans');
                }

                function rcbAgent_OnClientTextChange(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                    }
                }

                function rcbAgent_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'AGN'";
                }              
                
                //-------------------------------------------------------rcbAgent End------------------------------------------------------------------------//

                //-------------------------------------------------------rcbRegAgent Begin-------------------------------------------------------------------//

                function rcbRegAgent_OnClientSelectedIndexChanged(sender, args) {
                    var rtbRegAgent = $find("<%= rtbRegAgent.ClientID %>");
                    var rtbNumRegAgent = $find("<%= rtbNumRegAgent.ClientID %>");
                    var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbRegAgent.set_value(name);
                    rtbNumRegAgent.set_value(sender.get_text());
                    document.getElementById("<%= hfRegAgent.ClientID %>").value = sender.get_value();
                    Page_ClientValidate('VgCommPlans');
                }


                function rcbRegAgent_OnClientTextChange(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbRegAgent.ClientID %>").set_value("");
                    }
                }

                function rcbRegAgent_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'AGN'";
                }              
               

                //-------------------------------------------------------rcbRegAgent End------------------------------------------------------------------------//

                //-------------------------------------------------------rcbRefBy Begin-------------------------------------------------------------------------//

                function rcbReffBy_OnClientSelectedIndexChanged(sender, args) {
                    var rtbReffBy = $find("<%= rtbRefBy.ClientID %>");
                    var rtbNumReffBy = $find("<%= rtbNumRefBy.ClientID %>");
                    var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rtbReffBy.set_value(name);
                    rtbNumReffBy.set_value(sender.get_text());
                    document.getElementById("<%= hfReffBy.ClientID %>").value = sender.get_value();
                }

                function rcbReffBy_OnClientTextChange(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbRefBy.ClientID %>").set_value("");
                    }
                }

                function rcbReffBy_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["partyTypes"] = "'AGN'";
                }               
               
                //-------------------------------------------------------rcbRefBy End------------------------------------------------------------------------//

                //-------------------------------------------------------f4,f6,f8 Begin----------------------------------------------------------------------//

                function rgPlans_OnKeyDown(sender, evt) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    // F4 Shortcut                
                    var rgPlans = $find("<%= rgPlans.ClientID %>");
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (evt.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            if (rgPlans.get_masterTableView().get_selectedItems().length > 0) {
                                if (rgPlans.get_masterTableView().get_editItems().length == 0) {

                                    $find("<%= rwCommEdits.ClientID %>").set_title("Add Comm Groups")
                                    ValidatorEnable(document.getElementById("<%= rfvPlanType.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvPolicyNo.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvRenwDate.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvProjPreAmnt.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvProjHeadCount.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvProjCommPercent.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= rfvProjCommAmnt.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= cvCarrier.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= cvAgency.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= cvAgent.ClientID %>"), false);
                                    ValidatorEnable(document.getElementById("<%= cvRegAgent.ClientID %>"), false);
                                    $find("<%= rwCommEdits.ClientID %>").show();
                                    $find("<%= rcbCommPlnTypes.ClientID %>").get_items().clear();
                                    $find("<%= rcbCommPlnTypes.ClientID %>").clearSelection();
                                    $find("<%= rcbCommPlnTypes.ClientID %>").set_text(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "plan_type").innerText.trim());
                                    $find("<%= rcbCommPlnTypes.ClientID %>").set_value(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "COMM_PLN_TYP_ID").innerText.trim());
                                    $find("<%= rntbPolicyNum.ClientID %>").set_value(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "POLICY_NUMBER").innerText.trim());
                                    $find("<%= rdpEffDate.ClientID %>").set_selectedDate(new Date(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "eff_date").innerText.trim()));
                                    $find("<%= rdpRenewDate.ClientID %>").set_selectedDate(new Date(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "renew_date").innerText.trim()));

                                    var termdate = rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "term_date").innerText.trim();
                                    if (termdate != "") {
                                        $find("<%= rdpTermDate.ClientID %>").set_selectedDate(new Date(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "term_date").innerText.trim()));
                                    }
                                    else {
                                        $find("<%= rdpTermDate.ClientID%>").set_selectedDate("");
                                    }
                                    $find("<%= rcbProdType.ClientID %>").findItemByText(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "PRODUCT_TYPE").innerText.trim()).select();
                                    $find("<%= rcbGrpType.ClientID %>").findItemByText(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "GROUP_TYPE").innerText.trim()).select();
                                    $find("<%= rntbPremiumAmt.ClientID %>").set_value(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "premium_amount").innerText.trim());
                                    $find("<%= rntbHeadCount.ClientID %>").set_value(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "proj_count").innerText.trim());
                                    $find("<%= rntbProjComm.ClientID %>").set_value(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "recd_comm_per").innerText.trim());
                                    $find("<%= rntbCommAmount.ClientID %>").set_value(rgPlans.get_masterTableView().getCellByColumnUniqueName(rgPlans.get_masterTableView().get_selectedItems()[0], "comm_amount").innerText.trim());

                                    var rtbNumCarrier = $telerik.findControl(document, "rtbNumCarrier").get_value();
                                    $find("<%= ucParCarrier.ClientID%>_rcbParties").set_text(rtbNumCarrier);
                                    $find("<%= ucParCarrier.ClientID%>_rcbParties").set_value(document.getElementById("<%= hfCarId.ClientID %>").value);

                                    var rtbNumAgency = $telerik.findControl(document, "rtbNumAgency").get_value();
                                    $find("<%= ucParAgency.ClientID%>_rcbParties").set_text(rtbNumAgency);
                                    $find("<%= ucParAgency.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfCarAgency.ClientID %>").value);

                                    var rtbNumAgent = $telerik.findControl(document, "rtbNumAgent").get_value();
                                    $find("<%= ucParAgent.ClientID%>_rcbParties").set_text(rtbNumAgent);
                                    $find("<%= ucParAgent.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfCarAgent.ClientID %>").value);

                                    var rtbNumRegAgent = $telerik.findControl(document, "rtbNumRegAgent").get_value();
                                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_text(rtbNumRegAgent);
                                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfRegAgent.ClientID %>").value);

                                    var rtbNumRefBy = $telerik.findControl(document, "rtbNumRefBy").get_value();
                                    $find("<%= ucParRefBy.ClientID%>_rcbParties").set_text(rtbNumRefBy);
                                    $find("<%= ucParRefBy.ClientID%>_rcbParties").set_value(document.getElementById("<%=hfReffBy.ClientID %>").value);
                                    
                                    $find("<%= rcbCommPlnTypes.ClientID %>").get_inputDomElement().select();
                                    Page_ClientValidate("VgCommPlans");
                                    CommGroups = "INSERT";
                                }
                            }
                            else {
                                alert("Please select a record to copy");
                            }
                            evt.preventDefault();
                            return false;
                        }
                    }
                    // F6 Shortcut
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (evt.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                            evt.preventDefault();
                            if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                                alert("Please Select a Group");
                                return false;
                            }
                            else {
                                var rgPlans = $find("<%= rgPlans.ClientID %>");
                                $find("<%= rwCommEdits.ClientID %>").set_title("Add Comm Groups")
                                ValidatorEnable(document.getElementById("<%= rfvPlanType.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvPolicyNo.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvRenwDate.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvProjPreAmnt.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvProjHeadCount.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvProjCommPercent.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= rfvProjCommAmnt.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= cvCarrier.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= cvAgency.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= cvAgent.ClientID %>"), false);
                                ValidatorEnable(document.getElementById("<%= cvRegAgent.ClientID %>"), false);
                                $find("<%= rwCommEdits.ClientID %>").show();
                                $find("<%= rntbPolicyNum.ClientID %>").set_value("");
                                $find("<%= rdpEffDate.ClientID %>").set_selectedDate("");
                                $find("<%= rdpRenewDate.ClientID %>").set_selectedDate("");
                                $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                                $find("<%= rntbProjComm.ClientID %>").set_value("0.00");
                                $find("<%= rntbCommAmount.ClientID %>").set_value("0.00");
                                $find("<%= rntbHeadCount.ClientID %>").set_value("0");
                                $find("<%= rntbPremiumAmt.ClientID %>").set_value("0.00");
                                $find("<%= rcbProdType.ClientID%>").set_text("NEW_CLIENT");
                                $find("<%= rcbProdType.ClientID%>").set_value("NEW_CLIENT");
                                $find("<%= rcbGrpType.ClientID%>").set_text("SMALL");
                                $find("<%= rcbGrpType.ClientID%>").set_value("SMALL");
                                $find("<%= rcbCommPlnTypes.ClientID %>").get_inputDomElement().focus();
                                $find("<%= rcbCommPlnTypes.ClientID %>").clearSelection();
                                $find("<%= ucParCarrier.ClientID%>_rcbParties").clearSelection();
                                $find("<%= ucParAgency.ClientID%>_rcbParties").clearSelection();
                                $find("<%= ucParAgent.ClientID%>_rcbParties").clearSelection();
                                $find("<%= ucParRegAgent.ClientID%>_rcbParties").clearSelection();
                                $find("<%= ucParRefBy.ClientID%>_rcbParties").clearSelection();
                                CommGroups = "INSERT";
                                return false;
                            }
                        }
                    }
                    // F8 Shortcut
                    if (rgPlans.get_masterTableView().get_selectedItems().length > 0) {
                        if (evt.keyCode == 119) {
                            document.activeElement.blur();
                            setTimeout(function () { $telerik.findElement($find("<%= rgPlans.ClientID %>").get_element(), "lnkGetPlans").click(); }, 200);
                        }
                    }
                }


                function lnkGetPlans_OnClientClick(sender) {
                    if (document.getElementById("<%= hfReqContext.ClientID %>").value != "View") {
                        if (($find("<%= rbSave.ClientID %>").get_visible()) || ($find("<%= rbUpdate.ClientID %>").get_visible())) {
                            alert("Please save or cancel the Group changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                        alert("Please Select Group for Plans");
                    }
                    else {
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                            BindCommPlans();
                            document.getElementById("<%= hfCommPlnId.ClientID %>").value = "";
                        }
                    }
                    return false;
                }

                //-------------------------------------------------------f4, f6, f8 End-------------------------------------------------------------------------//


                function rgPlans_OnRowDataBound(sender, args) {
                    if (args.get_item().findElement("Delete") != null) {
                    }
                    else {
                        var rgPlans = $find("<%=rgPlans.ClientID %>").get_masterTableView();
                        var Delete = rgPlans.getColumnByUniqueName("Delete");
                        rgPlans.hideColumn(Delete.get_element().cellIndex);
                    }
                    if (document.getElementById("<%= hfCommPlnId.ClientID %>").value == args.get_item().get_dataItem().COMM_PLN_ID && rowSelectFlag == "Y") {
                        rowSelectFlag = "N";
                        sender.get_masterTableView().clearSelectedItems();
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                //========================RadWindow Comm Add,Edits Code Starts=================//

                function rbCancelCommEdit_OnClientClicked(sender, args) {                    
                    $find("<%= rwCommEdits.ClientID %>").close();
                }

                function rwCommEdits_OnClientClose(sender, args) {
                    $find("<%= rcbCommPlnTypes.ClientID %>").get_items().clear();
                    $find("<%= ucParAgency.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParAgent.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").get_items().clear();
                    $find("<%= ucParRefBy.ClientID%>_rcbParties").get_items().clear();
                }

                //============================Validation==========================//

                function cvCarrier_ClientValidationFunction(sender, args) {
                    var rcbCarrier = $find(sender.id.replace("cvCarrier", "ucParCarrier_rcbParties"));
                    if (rcbCarrier.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvRegAgent_ClientValidationFunction(sender, args) {
                    var rcbRegAgent = $find(sender.id.replace("cvRegAgent", "ucParRegAgent_rcbParties"));
                    if (rcbRegAgent.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvAgent_ClientValidationFunction(sender, args) {
                    var rcbAgent = $find(sender.id.replace("cvAgent", "ucParAgent_rcbParties"));
                    if (rcbAgent.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvAgency_ClientValidationFunction(sender, args) {
                    var rcbAgency = $find(sender.id.replace("cvAgency", "ucParAgency_rcbParties"));
                    if (rcbAgency.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }
                //============================Validation Ends==========================//                 

            </script>
        </telerik:RadScriptBlock>
        <uc:ucHotKeys ID="ucHotKeys" runat="server" />
        <table id="tblCommissionGroupsNew" runat="server">
            <tr>
                <td>
                    <div id="divCommissionGroupsNew" runat="server">
                        <table id="tblCommissionGroups" cellpadding="0" cellspacing="0" runat="server">
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfReqContext" runat="server" />
                                    <table style="white-space: nowrap;">
                                        <tr valign="top">                                            
                                            <td valign="middle">
                                                <asp:ImageButton ID="ibFind" Height="18px" Width="18px" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Commission Groups" OnClientClick="return ibFind_OnClientClicked(this);" />
                                                <uc:SearchCommGroups ID="SearchCommGroupsNew" runat="server" />
                                            </td>
                                            <td valign="middle">
                                                <asp:ImageButton ID="ibAddNew" Width="18px" Height="18px" runat="server" ToolTip="Add New Commission Group"
                                                    ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return ibAddNew_OnClientClick(this);" />
                                            </td>
                                            <td valign="middle" id="tdImgEdit">
                                                <asp:ImageButton ID="ibEdit" Width="15px" Height="14px" runat="server" ToolTip="Edit Commission Group"
                                                    ImageUrl="~/Picture/Edit.gif" CommandName="Update" OnClientClick="return ibEdit_OnClientClick(this);" />
                                            </td>
                                            <td valign="middle">
                                                <asp:Label ID="lblGroupName" Text="Group Name" runat="server" Font-Bold="true" Width="73px"></asp:Label>
                                            </td>
                                            <td valign="top" id="tducCommGroupForGrid" style="width: 330px;">
                                                <uc:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" Visible="true" />
                                            </td>
                                            <td valign="top" id="tdlblGroupName">
                                                <telerik:RadTextBox ID="rtbAddGroupName" MaxLength="60" TabIndex="1" runat="server" Width="320px"
                                                    Visible="true" Style="text-transform: uppercase" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </telerik:RadTextBox>
                                                <asp:Label ID="rtbGroupName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                            <td valign="middle" id="tdlblType" style="width: 28px;">
                                                <asp:Label ID="lblType" Text="Type" runat="server" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td id="tdrtbType" valign="top" style="width: 108px;">
                                                <telerik:RadTextBox ID="rtbType" runat="server" Width="100px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    Visible="true">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </telerik:RadTextBox>
                                            </td>
                                            <td id="tdrcbAddType" style="width: 116px;">
                                                <telerik:RadComboBox ID="rcbAddType" runat="server" TabIndex="2" MarkFirstMatch="true"
                                                    Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing"
                                                    HighlightTemplatedItems="true" Width="103px" Visible="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Value="COMMISSION" Text="COMMISSION" Selected="true" />
                                                        <telerik:RadComboBoxItem Value="BONUS" Text="BONUS" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td valign="middle" id="tdlblState" style="width: 29px;">
                                                <asp:Label ID="lblState" Text="State" runat="server" Font-Bold="true"></asp:Label>
                                            </td>
                                            <td id="tdrtbState" valign="top">
                                                <telerik:RadTextBox ID="rtbState" runat="server" Width="35px" MaxLength="2" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    Style="text-transform: uppercase" ReadOnly="true">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </telerik:RadTextBox>
                                            </td>
                                            <td id="tdrtbAddState">
                                                <telerik:RadTextBox ID="rtbAddState" TabIndex="3" MaxLength="2" runat="server" Width="35px" Style="text-transform: uppercase"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" Visible="true">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </telerik:RadTextBox>
                                                <asp:Label ID="AddState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadButton ID="rbSave" TabIndex="4" runat="server" Text="Save" Width="50px" AutoPostBack="false"
                                                    OnClientClicking="rbSaveUpdateDel_OnClientClicking">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbUpdate" TabIndex="5" runat="server" Text="Update" Width="50px" AutoPostBack="false"
                                                    OnClientClicking="rbSaveUpdateDel_OnClientClicking">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbCancel" TabIndex="6" runat="server" Text="Cancel" Width="50px" AutoPostBack="false"
                                                    OnClientClicking="rbCancel_OnClientClicking">
                                                </telerik:RadButton>
                                                <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" Width="50px" AutoPostBack="false"
                                                    OnClientClicking="rbSaveUpdateDel_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                            <td valign="middle">
                                                <asp:ImageButton ID="ibAttach" runat="server" Width="18px" Height="18px" ToolTip="Attachment"
                                                    ImageUrl="~/Picture/paper_clip.png" OnClientClick="return ibAttach_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                        <tr>
                                            <td valign="top" colspan="2"></td>
                                            <td valign="top" id="tdImgEditDummy"></td>
                                            <td></td>
                                            <td valign="top" id="tducCommGroupForGridDummy"></td>
                                            <td valign="top" id="tdlblGroupNameVal">
                                                <asp:RequiredFieldValidator ID="rfvGroupName" runat="server" Display="Dynamic" ControlToValidate="rtbAddGroupName"
                                                    ErrorMessage="Please enter Group Name" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                                            </td>
                                            <td valign="top"></td>
                                            <td valign="top" id="tdrtbTypeDummy"></td>
                                            <td valign="top" id="tdrcbAddTypeDummy"></td>
                                           <td valign="top"></td>
                                            <td valign="top" id="tdrtbStateDummy"></td>
                                            <td valign="top" id="tdrtbAddStateVal">
                                                <asp:RequiredFieldValidator ID="rfvState" runat="server" Display="Dynamic" ControlToValidate="rtbAddState"
                                                    ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                    <table id="tblPlans" runat="server" width="100%" style="table-layout: fixed;">
                                        <tr>
                                            <td valign="top">
                                                <telerik:RadGrid ID="rgPlans" runat="server" HeaderStyle-Font-Bold="true" AllowFilteringByColumn="true"
                                                    AllowSorting="true" Width="100%" GroupPanelPosition="Top"
                                                    PageSize="100" PagerStyle-AlwaysVisible="true" AllowPaging="true" OnkeyDown="return rgPlans_OnKeyDown(this,event);">
                                                    <ClientSettings>
                                                        <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnCommand="rgPlans_OnCommand"
                                                            OnRowSelected="rgPlans_OnRowSelected" OnRowSelecting="rgPlans_OnRowSelecting" OnRowDataBound="rgPlans_OnRowDataBound" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                        <Selecting AllowRowSelect="true" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                        EditMode="InPlace" ClientDataKeyNames="COMM_PLN_ID,COMM_PLN_TYP_ID,COMM_GRP_ID,CarPtyid, plan_type,POLICY_NUMBER,
                                                        eff_date,renew_date,term_date,PRODUCT_TYPE,GROUP_TYPE,comm_amount,recd_comm_per,proj_count,premium_amount">
                                                        <CommandItemTemplate>
                                                            <table id="tblCommGrpTmplte" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px;">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Plans" CommandName="InitInsert" OnClientClick="return AddNewRecord_OnClientClick(this);" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkAddNew" CommandName="InitInsert" runat="server" Text="Add Plans"
                                                                            SkinID="NoBold" OnClientClick="return AddNewRecord_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td style="width: 80px">
                                                                        <asp:LinkButton ID="lnkGetPlans" runat="server" Text="Get Plans (F8)" OnClientClick="return lnkGetPlans_OnClientClick(this);"
                                                                            AutoPostBack="false">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td id="lblIdF4" align="center">
                                                                        <asp:Label ID="lblF4" runat="server" Text="Please click on the record & press F4 to copy"
                                                                            SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 25px">
                                                                        <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                                            ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRfrsh_OnClientClick(this);" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridBoundColumn DataField="COMM_PLN_ID" FilterControlAltText="Filter COMM_PLN_ID column"
                                                                HeaderText="commpln" UniqueName="COMM_PLN_ID" Display="false">
                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="COMM_PLN_TYP_ID" FilterControlAltText="Filter COMM_PLN_TYP_ID column"
                                                                HeaderText="" UniqueName="COMM_PLN_TYP_ID" Display="false">
                                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="plan_type" FilterControlAltText="Filter plan_type column"
                                                                HeaderText="Plan Type" UniqueName="plan_type" AutoPostBackOnFilter="true" SortExpression="plan_type"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="200px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                                HeaderText="Policy Number" UniqueName="POLICY_NUMBER" AutoPostBackOnFilter="true" SortExpression="POLICY_NUMBER"
                                                                CurrentFilterFunction="StartsWith" FilterControlWidth="200px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="250px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridDateTimeColumn DataField="eff_date" FilterControlAltText="Filter eff_date column"
                                                                FilterDateFormat="MM-dd-yyyy" HeaderText="Eff Date " SortExpression="eff_date"
                                                                UniqueName="eff_date" AutoPostBackOnFilter="true" FilterControlWidth="75px" CurrentFilterFunction="EqualTo"
                                                                PickerType="None" DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime"
                                                                AndCurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridDateTimeColumn>
                                                            <telerik:GridDateTimeColumn DataField="renew_date" FilterControlAltText="Filter renew_date column"
                                                                FilterDateFormat="MM-dd-yyyy" HeaderText="Renew Date " SortExpression="renew_date"
                                                                UniqueName="renew_date" AutoPostBackOnFilter="true" FilterControlWidth="75px"
                                                                CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                                DataType="System.DateTime" AndCurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridDateTimeColumn>
                                                            <telerik:GridDateTimeColumn DataField="term_date" FilterControlAltText="Filter term_date column"
                                                                FilterDateFormat="MM-dd-yyyy" HeaderText="Term Date " SortExpression="term_date"
                                                                UniqueName="term_date" AutoPostBackOnFilter="true" FilterControlWidth="75px"
                                                                CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                                                DataType="System.DateTime" AndCurrentFilterFunction="EqualTo" AllowFiltering="true">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridDateTimeColumn>
                                                            <telerik:GridTemplateColumn DataField="PRODUCT_TYPE" FilterControlAltText="Filter PRODUCT_TYPE column"
                                                                HeaderText="Product Type" SortExpression="PRODUCT_TYPE" UniqueName="PRODUCT_TYPE"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbFilProdType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRODUCT_TYPE").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbFilProdTypeIndexChanged" Width="100px" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                                                            <telerik:RadComboBoxItem Text="NEW_CLIENT" Value="NEW_CLIENT" />
                                                                            <telerik:RadComboBoxItem Text="NEW_PRODUCT" Value="NEW_PRODUCT" />
                                                                            <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbFilProdType" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbFilProdTypeIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("PRODUCT_TYPE", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("PRODUCT_TYPE", args.get_item().get_value(), "EqualTo");
                                                                            }

                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <ClientItemTemplate>
                                                     #= PRODUCT_TYPE #
                                                                </ClientItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="GROUP_TYPE" FilterControlAltText="Filter GROUP_TYPE column"
                                                                HeaderText="Group Type" SortExpression="GROUP_TYPE" UniqueName="GROUP_TYPE" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbFilGrpType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GROUP_TYPE").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbFilGrpTypeIndexChanged" Width="100px" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                                                            <telerik:RadComboBoxItem Text="SMALL" Value="SMALL" />
                                                                            <telerik:RadComboBoxItem Text="LARGE" Value="LARGE" />
                                                                            <telerik:RadComboBoxItem Text="INDIVIDUAL" Value="INDIVIDUAL" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbFilGrpType" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbFilGrpTypeIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("GROUP_TYPE", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("GROUP_TYPE", args.get_item().get_value(), "EqualTo");
                                                                            }

                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <ClientItemTemplate>
                                                     #= GROUP_TYPE #
                                                                </ClientItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn DataField="premium_amount" DataType="System.Decimal" FilterControlAltText="Filter premium_amount column"
                                                                HeaderText="Proj Premium Amt" UniqueName="premium_amount" AutoPostBackOnFilter="true" SortExpression="premium_amount"
                                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="proj_count" DataType="System.Int16" FilterControlAltText="Filter proj_count column"
                                                                HeaderText="Proj HeadCount" UniqueName="proj_count" AutoPostBackOnFilter="true" SortExpression="proj_count"
                                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="recd_comm_per" DataType="System.Decimal" FilterControlAltText="Filter recd_comm_per column"
                                                                HeaderText="Proj Comm %" UniqueName="recd_comm_per" AutoPostBackOnFilter="true" SortExpression="recd_comm_per"
                                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="comm_amount" DataType="System.Decimal" FilterControlAltText="Filter comm_amount column"
                                                                HeaderText="Proj Comm Amount" UniqueName="comm_amount" AutoPostBackOnFilter="true" SortExpression="comm_amount"
                                                                CurrentFilterFunction="EqualTo" FilterControlWidth="80px">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" Text="Delete" FilterControlAltText="Filter CommDelCmdClmn column"
                                                                CommandName="Delete" UniqueName="Delete">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                    <table id="tblCommEditsWindow" runat="server" width="100%">
                                        <tr>
                                            <td>
                                                <telerik:RadWindow ID="rwCommEdits" runat="server" Modal="true" VisibleStatusbar="false"
                                                    Behaviors="Move, Close" Width="1300px" Height="300px" OnClientClose="rwCommEdits_OnClientClose">
                                                    <ContentTemplate>
                                                        <table runat="server" width="100%" id="tblEditsWindow">
                                                            <tr>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblPlanType" runat="server" Text="Plan Type: "></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 210px" valign="top" id="tdPlanTypeTextBox">
                                                                    <telerik:RadComboBox ID="rcbCommPlnTypes" runat="server" DataTextField="comm_pln_typ_code" Filter="StartsWith"
                                                                        OnClientItemsRequesting="rcbCommPlnTypes_OnClientItemsRequesting" AutoPostBack="false" 
                                                                        EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="comm_pln_typ_id"
                                                                        HighlightTemplatedItems="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                                       MarkFirstMatch="true" AppendDataBoundItems="true" Width="180px" 
                                                                        DropDownWidth="450px" EmptyMessage="Select" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing"
                                                                        TabIndex="1" OnKeyDown="return rcbCommPlnTypes_OnKeyDown(this,event);" OnClientDropDownClosed="rcbCommPlnTypes_OnClientDropDownClosed">
                                                                        <WebServiceSettings Path="CommissionGroupsNew.aspx" Method="GetCommPlnTypes" />
                                                                        <HeaderTemplate>
                                                                            <table>
                                                                                <tr>
                                                                                    <td align="left" width="150px">
                                                                                        <asp:Label ID="lblHdrCode" runat="server" Text="Plan Type"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left" width="300px">
                                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" width="150px">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" width="300px">
                                                            #= Attributes.comm_pln_typ_desc #
                                                        </td>
                                                    </tr>
                                                </table>
                                                                        </ClientItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblrfPlanType" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td align="left" style="width: 88px" valign="middle">
                                                                    <asp:Label ID="lblPolicyNumber" runat="server" Text="Policy Number: "></asp:Label>
                                                                </td>
                                                                <td style="vertical-align: top; width: 209px">
                                                                    <telerik:RadTextBox ID="rntbPolicyNum" runat="server" Width="115px" NumberFormat-GroupSeparator=""
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" TabIndex="2" OnKeyDown="return rntbPolicyNum_onkeyDown(this,event)">
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblPolicyNum" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblEffDate" runat="server" Text="Effective Date: "></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 209px" valign="top" id="tdEffDatePicker">
                                                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="115px" MinDate="1800-01-01"
                                                                        MaxDate="3000-01-01" AutoPostBack="false">
                                                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            AutoPostBack="false" OnKeyDown="return rdpEffDate_OnKeyDown(this,event);">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblrfEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblRenewDate" runat="server" Text="Renew Date: "></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 209px" valign="top" id="tdRenewDatePicker">
                                                                    <telerik:RadDatePicker ID="rdpRenewDate" runat="server" Width="115px" MinDate="1800-01-01"
                                                                        MaxDate="3000-01-01">
                                                                        <DateInput ID="diRenewDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            OnKeyDown="return rdpRenewDate_OnKeyDown(this,event);">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>
                                                                    <asp:Label ID="lblrffRenewDate" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" colspan="1"></td>
                                                                <td valign="top" id="tdlblrfPlanTypeVal">
                                                                    <asp:RequiredFieldValidator ID="rfvPlanType" runat="server" ControlToValidate="rcbCommPlnTypes"
                                                                        Display="Dynamic" ErrorMessage="Please select Plan Type" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblPolicyNumVal">
                                                                    <asp:RequiredFieldValidator ID="rfvPolicyNo" runat="server" ControlToValidate="rntbPolicyNum"
                                                                        Display="Dynamic" ErrorMessage="Please enter Policy Number" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblrfEffDateVal">
                                                                    <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                                        Display="Dynamic" ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red"
                                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblrffRenewDateVal">
                                                                    <asp:RequiredFieldValidator ID="rfvRenwDate" runat="server" ControlToValidate="rdpRenewDate"
                                                                        Display="Dynamic" ErrorMessage="Please enter Renew <br/> Date" ForeColor="Red"
                                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                            </tr>
                                                            <tr>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lbltermDate" runat="server" Text="Term Date: "></asp:Label>
                                                                </td>
                                                                <td align="left" valign="top" id="tdTermDatePicker">
                                                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="115px" MinDate="1800-01-01"
                                                                        MaxDate="3000-01-01">
                                                                        <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            OnKeyDown="return rdpTermDate_OnKeyDown(this,event);">
                                                                        </DateInput>
                                                                    </telerik:RadDatePicker>                                                                    
                                                                </td>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblProductType" runat="server" Text="Product Type: "></asp:Label>
                                                                </td>
                                                                <td align="left" valign="top" id="tdProductType">
                                                                    <telerik:RadComboBox ID="rcbProdType" runat="server" Width="115px" DataTextField="PRODUCT_TYPE"
                                                                        OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" OnKeyDown="return rcbProdType_OnKeyDown(this,event);" Filter="StartsWith"
                                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="6" DataValueField="PRODUCT_TYPE">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="NEW_CLIENT" Value="NEW_CLIENT" />
                                                                            <telerik:RadComboBoxItem Text="NEW_PRODUCT" Value="NEW_PRODUCT" />
                                                                            <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblrfProdType" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblGroupType" runat="server" Text="Group Type: "></asp:Label>
                                                                </td>
                                                                <td align="left" valign="top">
                                                                    <telerik:RadComboBox ID="rcbGrpType" runat="server" Width="115px" DataTextField="GROUP_TYPE"
                                                                        OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" OnKeyDown="return rcbGrpType_OnKeyDown(this,event);" TabIndex="7" Filter="StartsWith"
                                                                        ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" DataValueField="GROUP_TYPE">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem Text="SMALL" Value="SMALL" />
                                                                            <telerik:RadComboBoxItem Text="LARGE" Value="LARGE" />
                                                                            <telerik:RadComboBoxItem Text="INDIVIDUAL" Value="INDIVIDUAL" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblrfGrpType" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td style="width: 110px" align="left" valign="middle">
                                                                    <asp:Label ID="lblPremiumAmt" runat="server" Text="Proj Premium Amt: "></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadNumericTextBox ID="rntbPremiumAmt" runat="server" MaxLength="12" TabIndex="8"
                                                                        Width="115px" NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        Style="text-align: right" OnKeyDown="return rntbProjPreAmnt_OnKeyDown(this,event);">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblrfProjPreAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" colspan="1"></td>
                                                                <td valign="top" id="tdTermDatePickerVal">
                                                                    <asp:CompareValidator ID="cvTermDate" runat="server" Type="Date" ControlToValidate="rdpTermDate"
                                                                        ControlToCompare="rdpEffDate" ValidationGroup="VgCommPlans" Operator="GreaterThan"
                                                                        ErrorMessage="Term Date should be <br/> greater than Eff Date" Display="Dynamic"
                                                                        Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                                                    </asp:CompareValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdProductTypeVal">
                                                                    <asp:RequiredFieldValidator ID="rfvProdType" runat="server" ControlToValidate="rcbProdType"
                                                                        Display="Dynamic" ErrorMessage="Please select Product Type" ForeColor="Red" ValidationGroup="VgCommPlans">                                                                            
                                                                    </asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblrfGrpTypeVal">
                                                                     <asp:RequiredFieldValidator ID="rfvGrpType" runat="server" ControlToValidate="rcbGrpType"
                                                                        Display="Dynamic" ErrorMessage="Please select Group Type" ForeColor="Red" ValidationGroup="VgCommPlans">                                                                            
                                                                     </asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblrfProjPreAmntVal">
                                                                    <asp:RequiredFieldValidator ID="rfvProjPreAmnt" runat="server" ControlToValidate="rntbPremiumAmt"
                                                                        Display="Dynamic" ErrorMessage="Please enter Project <br/> Premium Amt" ForeColor="Red"
                                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblHeadCount" runat="server" Width="100px" Text="Proj HeadCount: "></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadNumericTextBox ID="rntbHeadCount" runat="server" MaxLength="5" TabIndex="9"
                                                                        Width="115px" NumberFormat-DecimalDigits="0" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        NumberFormat-GroupSeparator="" Style="text-align: right" OnKeyDown="return rntbProjHeadCount_OnKeyDown(this,event);">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblrfProjHeadCount" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                   
                                                                </td>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="lblProjComm" runat="server" Text="Proj Comm %: "></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadNumericTextBox ID="rntbProjComm" runat="server" NumberFormat-DecimalDigits="2"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="6" TabIndex="10" Width="115px"
                                                                        Style="text-align: right" OnKeyDown="return rntbProjCommPercent_OnKeyDown(this,event);">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblProjCommpercent" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td align="left" style="width: 120px" valign="middle">
                                                                    <asp:Label ID="lblCommAmount" runat="server" Text="Proj Comm Amount: "></asp:Label>
                                                                </td>
                                                                <td valign="top">
                                                                    <telerik:RadNumericTextBox ID="rntbCommAmount" runat="server" MaxLength="12" TabIndex="11"
                                                                        Width="115px" NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                        OnKeyDown="return rntbProjCommAmnt_OnKeyDown(this,event);" Style="text-align: right">
                                                                    </telerik:RadNumericTextBox>
                                                                    <asp:Label ID="lblrfProjCommAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label>                                                                    
                                                                </td>
                                                                <td align="left" valign="middle">
                                                                    <asp:Label ID="Carrier" runat="server" Text="Carrier: "></asp:Label>
                                                                </td>
                                                                <td valign="top" id="tdCarrier" runat="server">
                                                                    <uc:ucParties ID="ucParCarrier" runat="server" />
                                                                    <asp:Label ID="lblrfCarr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <asp:TextBox ID="rtbHiddenCarrier" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>                                                                    
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" colspan="1"></td>
                                                                <td valign="top" id="tdlblrfProjHeadCountVal">
                                                                    <asp:RequiredFieldValidator ID="rfvProjHeadCount" runat="server" ControlToValidate="rntbHeadCount"
                                                                        Display="Dynamic" ErrorMessage="Please enter Project <br/> HeadCount" ForeColor="Red"
                                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblProjCommpercentVal">
                                                                     <asp:RequiredFieldValidator ID="rfvProjCommPercent" runat="server" ControlToValidate="rntbProjComm"
                                                                        Display="Dynamic" ErrorMessage="Please enter Proj <br/> Comm %" ForeColor="Red"
                                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                     <asp:RangeValidator ID="rvProjCommPercent" runat="server" ControlToValidate="rntbProjComm"
                                                                        Type="Double" Display="Dynamic" MinimumValue="0.00" MaximumValue="100" ErrorMessage="Proj Comm % should be 0.00 to 100"
                                                                        ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RangeValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdlblrfProjCommAmntVal">
                                                                    <asp:RequiredFieldValidator ID="rfvProjCommAmnt" runat="server" ControlToValidate="rntbCommAmount"
                                                                        Display="Dynamic" ErrorMessage="Please enter Proj <br/> Comm Amount" ForeColor="Red"
                                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdCarrierVal">
                                                                    <asp:CustomValidator ID="cvCarrier" runat="server" ControlToValidate="rtbHiddenCarrier"
                                                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select carrier"
                                                                        ValidationGroup="VgCommPlans" ClientValidationFunction="cvCarrier_ClientValidationFunction"></asp:CustomValidator>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="middle">
                                                                    <asp:Label ID="lblAgncy" runat="server" Text="Agency:"></asp:Label>
                                                                </td>
                                                                <td valign="top" id="tdAgency" runat="server">
                                                                    <uc:ucParties ID="ucParAgency" runat="server" />
                                                                    <asp:Label ID="lblrfAgency" runat="server" Text="*" ForeColor="Red"></asp:Label>                                                                                                                                       
                                                                </td>
                                                                <td valign="middle">
                                                                    <asp:Label ID="tdNumAgnt" runat="server" Text="Agent:"></asp:Label>
                                                                </td>
                                                                <td valign="top" id="tdAgent" runat="server">
                                                                    <uc:ucParties ID="ucParAgent" runat="server" />
                                                                    <asp:Label ID="lblrfAgent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <asp:TextBox ID="rtbHiddenCarrAgent" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>                                                                    
                                                                </td>
                                                                <td valign="middle">
                                                                    <asp:Label ID="lblRegAgnt" runat="server" Text="Registered Agent:"></asp:Label>
                                                                </td>
                                                                <td valign="top" id="tdRegAgent" runat="server">
                                                                    <uc:ucParties ID="ucParRegAgent" runat="server" />
                                                                    <asp:Label ID="lblrfRegAgent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <asp:TextBox ID="rtbHiddenRegAgent" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>                                                                    
                                                                </td>
                                                                <td valign="middle">
                                                                    <asp:Label ID="lblRefeBy" runat="server" Text="Referred by:"></asp:Label>
                                                                </td>
                                                                <td id="td3" valign="top" runat="server">
                                                                    <uc:ucParties ID="ucParRefBy" runat="server" />
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td valign="top" colspan="1"></td>
                                                                <td valign="top" id="tdAgencyVal">                                                                  
                                                                    <asp:CustomValidator ID="cvAgency" runat="server" ControlToValidate="rtbHiddenCarrAgency"
                                                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select agency"
                                                                        ValidationGroup="VgCommPlans" ClientValidationFunction="cvAgency_ClientValidationFunction"></asp:CustomValidator>
                                                                      <asp:TextBox ID="rtbHiddenCarrAgency" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox> 
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdAgentVal">
                                                                    <asp:CustomValidator ID="cvAgent" runat="server" ControlToValidate="rtbHiddenCarrAgent"
                                                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select agent"
                                                                        ValidationGroup="VgCommPlans" ClientValidationFunction="cvAgent_ClientValidationFunction"></asp:CustomValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                                <td valign="top" id="tdRegAgentVal">
                                                                    <asp:CustomValidator ID="cvRegAgent" runat="server" ControlToValidate="rtbHiddenRegAgent"
                                                                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select registered agent"
                                                                        ValidationGroup="VgCommPlans" ClientValidationFunction="cvRegAgent_ClientValidationFunction"></asp:CustomValidator>
                                                                </td>
                                                                <td valign="top"></td>
                                                            </tr>
                                                            <tr style="width: 100px">
                                                                <td>
                                                                    <asp:Label runat="server" ID="lbl" Width="10px"></asp:Label>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td></td>
                                                                <td></td>
                                                                <td colspan="4" align="center" valign="top">
                                                                    <telerik:RadButton ID="rbSaveCommGroups" TabIndex="17" runat="server" Text="Save"
                                                                        Width="100px" ToolTip="Save" AutoPostBack="false" OnClientClicking="rbSaveCommGroups_OnClientClicking">
                                                                    </telerik:RadButton>
                                                                    <telerik:RadButton ID="rbCancelCommEdit" TabIndex="18" runat="server" Text="Cancel"
                                                                        ToolTip="Cancel" Width="100px" AutoPostBack="false" OnClientClicked="rbCancelCommEdit_OnClientClicked">
                                                                    </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </ContentTemplate>
                                                </telerik:RadWindow>
                                            </td>
                                        </tr>
                                    </table>
                                    <asp:HiddenField ID="hfCommGrpID" runat="server" />
                                    <asp:HiddenField ID="hfGrpId" runat="server" />
                                    <asp:HiddenField ID="hfCarId" runat="server" />
                                    <asp:HiddenField ID="hfCarAgency" runat="server" />
                                    <asp:HiddenField ID="hfCarAgent" runat="server" />
                                    <asp:HiddenField ID="hfRegAgent" runat="server" />
                                    <asp:HiddenField ID="hfReffBy" runat="server" />
                                    <asp:HiddenField ID="hfCommPlnId" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </div>
                    <br />
                    <table id="tblCommissionId" runat="server">
                        <tr align="left">
                            <td valign="middle" style="width: 120px">
                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                            </td>
                            <td valign="top" id="tdNumCarrier" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumCarrier" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 300px">
                                <telerik:RadTextBox ID="rtbCarrier" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr align="left">
                            <td valign="middle">
                                <asp:Label ID="lblAgency" runat="server" Text="Agency"></asp:Label>
                            </td>
                            <td valign="top" id="tdNumAgency" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumAgency" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 300px">
                                <telerik:RadTextBox ID="rtbAgency" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr align="left">
                            <td valign="middle">
                                <asp:Label ID="lblAgent" runat="server" Text="Agent"></asp:Label>
                            </td>
                            <td valign="top" id="tdNumAgent" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumAgent" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 300px">
                                <telerik:RadTextBox ID="rtbAgent" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr align="left">
                            <td valign="middle">
                                <asp:Label ID="lblRegAgent" runat="server" Text="Registered Agent"></asp:Label>
                            </td>
                            <td valign="top" id="tdNumRegAgent" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumRegAgent" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 300px">
                                <telerik:RadTextBox ID="rtbRegAgent" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr align="left">
                            <td valign="middle">
                                <asp:Label ID="lblRefBy" runat="server" Text="Referred by"></asp:Label>
                            </td>
                            <td valign="top" id="tdNumRefBy" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumRefBy" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 300px">
                                <telerik:RadTextBox ID="rtbRefBy" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <div id="divAttachment" runat="server">
            <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
    </form>
</body>
</html>
