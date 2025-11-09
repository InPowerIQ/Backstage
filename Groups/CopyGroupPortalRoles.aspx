<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CopyGroupPortalRoles.aspx.vb" Inherits="CopyGroupPortalRoles" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCopyGrpAdmin" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCopyGrpAdmin" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCopyGrpAdmin" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <style>
                /*#rgTargetGrp tbody .rgRow td {
                    padding-top: 11.7px;
                }

                #rgTargetGrp_GridData {
                    height: unset !important;
                }*/
                #rwSrcGrpRoleObj_C {
                    height: auto !important;
                }

                #RadWindowWrapper_rwSrcGrpRoleObj table {
                    height: auto !important;
                }

                #RadWindowWrapper_rwTrGrpRoleObj table {
                    height: auto !important;
                }

                #rwTrGrpRoleObj_C {
                    height: auto !important;
                }

                #lblName {
                    padding-left: 13px;
                }

                #lblTrName {
                    padding-left: 13px;
                }
            </style>
            <telerik:RadScriptBlock ID="rsbCopyGrpAdmin" runat="server">
                <script type="text/javascript">
                    var removeSrcRolesItem = true;

                    function pageLoad() {
                        BindEmptySourceGroupsPortalRoles();
                        BindEmptyTargetGroupsPortalRoles();
                        if ($telerik.findElement($find("<%= rgSrcRoles.ClientID %>").get_element(), "lnkSourceGrpShwFiltr").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgSrcRoles.ClientID %>").get_element(), "lnkSourceGrpShwFiltr").click();
                        }
                        if ($telerik.findElement($find("<%= rgTargetGrp.ClientID %>").get_element(), "lnkTargetGrpShwFiltr").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgTargetGrp.ClientID %>").get_element(), "lnkTargetGrpShwFiltr").click();
                        }
                        if ($telerik.findElement($find("<%= rgSrcGrpRoleObject.ClientID %>").get_element(), "lnkSrcGrpRoleObjShwFiltr").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgSrcGrpRoleObject.ClientID %>").get_element(), "lnkSrcGrpRoleObjShwFiltr").click();
                        }
                        if ($telerik.findElement($find("<%= rgTrGrpRoleObject.ClientID %>").get_element(), "lnkTrGrpRoleObjShwFiltr").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgTrGrpRoleObject.ClientID %>").get_element(), "lnkTrGrpRoleObjShwFiltr").click();
                        }
                    }

                    function rcbGroup_OnClientKeyPressing(sender, args) {

                    }

                    function rcbTargetGrp_OnClientKeyPressing(sender, args) {

                    }

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grpUniversity"] = "N";
                        args.get_context()["Corporate"] = "Y";
                    }

                    function rcbTargetGrp_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value > 0) {
                            args.get_context()["grp_id"] = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                        } else {
                            args.get_context()["grp_id"] = "";
                            alert("Please select Source Group");
                            args.set_cancel(true);
                            return false;
                        }

                    }

                    function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
                        if (args.get_item() != null) {
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                        }
                    }

                    function rcbTargetGrp_OnClientSelectedIndexChanging(sender, args) {
                        if (args.get_item() != null) {
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grp_num"));
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").clearSelection();
                            $find("<%= rcbGroupNum.ClientID%>").clearItems();
                            document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                            BindEmptySourceGroupsPortalRoles();
                        }
                    }

                    function rcbTargetGrp_OnClientDropDownClosed(sender, args) {
                        if ($find("<%= rcbTargetGrp.ClientID%>").get_value() == "") {
                            $find("<%= rtbTrName.ClientID %>").set_value("");
                            $find("<%= rcbTargetGrp.ClientID%>").set_value("");
                            $find("<%= rcbTargetGrp.ClientID%>").clearSelection();
                            $find("<%= rcbTargetGrp.ClientID%>").clearItems();
                            document.getElementById("<%= hfTargetGrpId.ClientID %>").value = "";
                            BindEmptyTargetGroupsPortalRoles();
                        }
                    }

                    function rcbGroupNum_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            $find("<%= rcbGroupNum.ClientID%>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").clearSelection();
                            $find("<%= rcbGroupNum.ClientID%>").clearItems();
                        }
                    }

                    function rcbTargetGrp_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rcbTargetGrp.ClientID%>").get_value() == "") {
                            $find("<%= rcbTargetGrp.ClientID%>").set_value("");
                            $find("<%= rcbTargetGrp.ClientID%>").clearSelection();
                            $find("<%= rcbTargetGrp.ClientID%>").clearItems();
                        }
                    }

                    function OnClientItemsRequested(sender, args) {

                    }

                    function rgSrcRoles_OnCommand(sender, args) {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindSourceGroupsPortalRoles();
                            args.set_cancel(true);
                        }
                    }

                    function rgTargetGrp_OnCommand(sender, args) {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindTargetGroupsPortalRoles();
                            args.set_cancel(true);
                        }
                    }


                    function rgSrcRoles_OnRowDataBound(sender, args) {
                        var row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        var cntrlCommentString = sender.get_masterTableView().getCellByColumnUniqueName(row, "COMMENTSBUTTON");

                        cntrlCommentString.onclick = function () { imgContComments_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        return false;
                    }

                    function rgSrcRoles_OnRowSelected(sender, args) {
                        if (removeSrcRolesItem) {
                            var rlbSrcGroupRoles = $find("<%= rlbSrcGroupRoles.ClientID%>");
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            if (args.get_item().get_dataItem().role_code != null)
                                item.set_text(args.get_item().get_dataItem().role_code);
                            item.get_attributes().setAttribute("role_name", args.get_item().get_dataItem().role_name);
                            item.set_value(args.get_item().get_dataItem().grp_adm_role_id);
                            rlbSrcGroupRoles.trackChanges();
                            rlbSrcGroupRoles.get_items().add(item);
                            rlbSrcGroupRoles.commitChanges();
                            return false;
                        }
                    }

                    function rgSrcRoles_OnRowDeselected(sender, args) {
                        if (removeSrcRolesItem) {
                            var rlbSrcGroupRoles = $find("<%= rlbSrcGroupRoles.ClientID%>");
                            var removeItem = rlbSrcGroupRoles.findItemByValue(args.get_item().get_dataItem().grp_adm_role_id);
                            rlbSrcGroupRoles.trackChanges();
                            rlbSrcGroupRoles.get_items().remove(removeItem);
                            rlbSrcGroupRoles.commitChanges();
                            return false;
                        }
                    }

                    function imgContComments_OnClientClick(index) {
                        var rgSrcRoles = $find("<%= rgSrcRoles.ClientID %>").get_masterTableView();
                        rgSrcRoles.clearSelectedItems();
                        rgSrcRoles.get_dataItems()[index].set_selected(true);
                        var selectedRoleObj = $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("role_name");
                        $find("<%= rwSrcGrpRoleObj.ClientID %>").show();
                        $find("<%= rwSrcGrpRoleObj.ClientID %>").set_title("Role Object - " +selectedRoleObj);
                        //$('#RadWindowWrapper_rwSrcGrpRoleObj ').css({ top: '24%', left: '50%', margin: '-' + ($('#RadWindowWrapper_rwSrcGrpRoleObj ').height() / 2) + 'px 0 0 -' + ($('#RadWindowWrapper_rwSrcGrpRoleObj ').width() / 2) + 'px' });
                        if ($telerik.findElement($find("<%= rgSrcGrpRoleObject.ClientID %>").get_element(), "lnkSrcGrpRoleObjShwFiltr").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgSrcGrpRoleObject.ClientID %>").get_element(), "lnkSrcGrpRoleObjShwFiltr").click();
                        }
                        BindrgSrcGrpRoleObject();
                        return false;
                    }

                    function rwSrcGrpRoleObj_OnClientClose() {
                        clearFilterSrcGrpRoleObj();
                        return false;
                    }

                    function BindrgSrcGrpRoleObject() {
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").show("<%= rgSrcGrpRoleObject.ClientID %>");
                        var selectedId = $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_adm_role_id");
                        document.getElementById("<%=hfSrcGrpAdmRoleobj.ClientID %>").value = selectedId;
                        var masterTableView = $find("<%= rgSrcGrpRoleObject.ClientID%>").get_masterTableView();
                        PageMethods.GetSrcGrpRoleObj(selectedId, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetSrcGrpRoleObjSuccess, GetSrcGrpRoleObjFailure);
                        return false;
                    }

                    function GetSrcGrpRoleObjSuccess(result) {
                        var rgSrcGrpRoleObject = $find("<%= rgSrcGrpRoleObject.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgSrcGrpRoleObject.clearSelectedItems();
                                rgSrcGrpRoleObject.set_virtualItemCount(result[0].RowCount);
                                rgSrcGrpRoleObject.set_dataSource(result);
                                rgSrcGrpRoleObject.dataBind();
                                
                            }
                            else {
                                BindEmtSrcGrpRoleObj();
                                $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgSrcGrpRoleObject.ClientID%>");
                            }
                        }
                        else {
                            BindEmtSrcGrpRoleObj();
                            $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgSrcGrpRoleObject.ClientID%>");

                        }
                        //$('#RadWindowWrapper_rwSrcGrpRoleObj ').css({ top: '24%', left: '50%', margin: '-' + ($('#RadWindowWrapper_rwSrcGrpRoleObj ').height() / 2) + 'px 0 0 -' + ($('#RadWindowWrapper_rwSrcGrpRoleObj ').width() / 2) + 'px' });
                        rgGrpRoleObject_OnGridCreated($find("<%= rgSrcGrpRoleObject.ClientID %>"), '');
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgSrcGrpRoleObject.ClientID%>");
                        return false;
                    }


                    function GetSrcGrpRoleObjFailure(result) {
                        BindEmtSrcGrpRoleObj();
                        $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= rgSrcGrpRoleObject.ClientID%>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }

                    function rgGrpRoleObject_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (150 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                            }
                            else {
                                scrollArea.style.height = (420 * 0.6) + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function rgSrcGrpRoleObject_OnCommand(sender, args) {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindrgSrcGrpRoleObject();
                            args.set_cancel(true);
                        }
                    }

                    function rgSrcGrpRoleObject_OnRowDataBound(sender, args) {

                    }

                    function lnkSrcGrpRoleObjClrFiltr_OnClientClick() {
                        clearFilterSrcGrpRoleObj();
                        return false;
                    }

                    function lnkSrcGrpRoleObjShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgSrcGrpRoleObject.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgSrcGrpRoleObject.ClientID%>").get_element(), "lnkSrcGrpRoleObjClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgSrcGrpRoleObject.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgSrcGrpRoleObject.ClientID%>").get_element(), "lnkSrcGrpRoleObjClrFiltr").style.display = "none";
                            clearFilterSrcGrpRoleObj();
                        }
                        return false;
                    }

                    function clearFilterSrcGrpRoleObj() {
                        var rgSrcGrpRoleObject = $find("<%= rgSrcGrpRoleObject.ClientID %>");
                        var filterRow = $telerik.$(rgSrcGrpRoleObject.get_element()).find(".rgFilterRow");
                        var cont_code = $telerik.findElement(filterRow[0], "cont_code").value = "";
                        var wid_con_desc = $telerik.findElement(filterRow[0], "wid_con_desc").value = "";
                        var item_code = $telerik.findElement(filterRow[0], "item_code").value = "";
                        var wid_item_desc = $telerik.findElement(filterRow[0], "wid_item_desc").value = "";
                        rgSrcGrpRoleObject.get_masterTableView().get_filterExpressions().clear();
                        if (document.getElementById("<%= hfSrcGrpAdmRoleobj.ClientID %>").value != "") {
                            BindrgSrcGrpRoleObject();
                        }
                        cont_code.value = "";
                        wid_con_desc.value = "";
                        item_code.value = "";
                        wid_item_desc.value = "";
                        return false;
                    }

                    function imgSrcGrpRoleObjRefresh_OnClientClick() {
                        BindrgSrcGrpRoleObject();
                        return false;
                    }

                    function rgTargetGrp_OnRowDataBound(sender, args) {
                        var row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        var cntrlCommentString = sender.get_masterTableView().getCellByColumnUniqueName(row, "COMMENTSBUTTONRGTRGRP");

                        cntrlCommentString.onclick = function () { imgContCommentsRgTrGrp_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        return false;
                    }

                    function imgContCommentsRgTrGrp_OnClientClick(index) {
                        var rgTargetGrp = $find("<%= rgTargetGrp.ClientID %>").get_masterTableView();
                        rgTargetGrp.clearSelectedItems();
                        rgTargetGrp.get_dataItems()[index].set_selected(true);
                        var selectedRoleObj = $find("<%= rgTargetGrp.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("role_name");
                        $find("<%= rwTrGrpRoleObj.ClientID %>").show();
                        $find("<%= rwTrGrpRoleObj.ClientID %>").set_title("Role Object - " + selectedRoleObj);
                        //$('#RadWindowWrapper_rwTrGrpRoleObj ').css({ top: '24%', left: '50%', margin: '-' + ($('#RadWindowWrapper_rwTrGrpRoleObj ').height() / 2) + 'px 0 0 -' + ($('#RadWindowWrapper_rwTrGrpRoleObj ').width() / 2) + 'px' });
                        if ($telerik.findElement($find("<%= rgTrGrpRoleObject.ClientID %>").get_element(), "lnkTrGrpRoleObjShwFiltr").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgTrGrpRoleObject.ClientID %>").get_element(), "lnkTrGrpRoleObjShwFiltr").click();
                        }
                        BindTrGrpRoleObj();
                        return false;
                    }

                    function rwTrGrpRoleObj_OnClientClose() {
                        clearFilterTrGrpRoleObj();
                        return false;
                    }

                    function BindTrGrpRoleObj() {
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").show("<%= rgTrGrpRoleObject.ClientID %>");
                        var selectedId = $find("<%= rgTargetGrp.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_adm_role_id");
                        document.getElementById("<%=hfTrGrpAdmRoleobj.ClientID %>").value = selectedId;
                        var masterTableView = $find("<%= rgTrGrpRoleObject.ClientID%>").get_masterTableView();
                        PageMethods.GetTrGrpRoleObj(selectedId, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetTrGrpRoleObjSuccess, GetTrGrpRoleObjFailure);
                        return false;
                    }

                    function GetTrGrpRoleObjSuccess(result) {
                        var rgTrGrpRoleObject = $find("<%= rgTrGrpRoleObject.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgTrGrpRoleObject.clearSelectedItems();
                                rgTrGrpRoleObject.set_virtualItemCount(result[0].RowCount);
                                rgTrGrpRoleObject.set_dataSource(result);
                                rgTrGrpRoleObject.dataBind();
                                
                            }
                            else {
                                BindEmtTrGrpRoleObj();
                                $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgTrGrpRoleObject.ClientID%>");
                            }
                        }
                        else {
                            BindEmtTrGrpRoleObj();
                            $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgTrGrpRoleObject.ClientID%>");

                        }
                        //$('#RadWindowWrapper_rwTrGrpRoleObj ').css({ top: '24%', left: '50%', margin: '-' + ($('#RadWindowWrapper_rwTrGrpRoleObj ').height() / 2) + 'px 0 0 -' + ($('#RadWindowWrapper_rwTrGrpRoleObj ').width() / 2) + 'px' });
                        rgGrpRoleObject_OnGridCreated($find("<%= rgTrGrpRoleObject.ClientID %>"), '');
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgTrGrpRoleObject.ClientID%>");
                        return false;
                    }


                    function GetTrGrpRoleObjFailure(result) {
                        BindEmtTrGrpRoleObj();
                        $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= rgTrGrpRoleObject.ClientID%>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }

                    function rgTrGrpRoleObject_OnCommand(sender, args) {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindTrGrpRoleObj();
                            args.set_cancel(true);
                        }
                    }

                    function rgTrGrpRoleObject_OnRowDataBound(sender, args) {

                    }

                    function lnkTrGrpRoleObjClrFiltr_OnClientClick() {
                        clearFilterTrGrpRoleObj();
                        return false;
                    }

                    function lnkTrGrpRoleObjShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgTrGrpRoleObject.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgTrGrpRoleObject.ClientID%>").get_element(), "lnkTrGrpRoleObjClrFiltr").style.display = "";
                        }
                        else {
                            $find("<%= rgTrGrpRoleObject.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgTrGrpRoleObject.ClientID%>").get_element(), "lnkTrGrpRoleObjClrFiltr").style.display = "none";
                            clearFilterTrGrpRoleObj();
                        }
                        return false;
                    }

                    function clearFilterTrGrpRoleObj() {
                        var rgTrGrpRoleObject = $find("<%= rgTrGrpRoleObject.ClientID %>");
                        var filterRow = $telerik.$(rgTrGrpRoleObject.get_element()).find(".rgFilterRow");
                        var cont_code = $telerik.findElement(filterRow[0], "cont_code").value = "";
                        var wid_con_desc = $telerik.findElement(filterRow[0], "wid_con_desc").value = "";
                        var item_code = $telerik.findElement(filterRow[0], "item_code").value = "";
                        var wid_item_desc = $telerik.findElement(filterRow[0], "wid_item_desc").value = "";
                        rgTrGrpRoleObject.get_masterTableView().get_filterExpressions().clear();
                        if (document.getElementById("<%= hfTrGrpAdmRoleobj.ClientID %>").value != "") {
                            BindTrGrpRoleObj();
                        }
                        cont_code.value = "";
                        wid_con_desc.value = "";
                        item_code.value = "";
                        wid_item_desc.value = "";
                        return false;
                    }

                    function imgTrGrpRoleObjRefresh_OnClientClick() {
                        BindTrGrpRoleObj();
                        return false;
                    }

                    function lnkSourceGrpShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                                alert("Please select a Group");
                                return false;
                            }
                            else {
                                $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgSrcRoles.ClientID%>").get_element(), "lnkSourceGrpClrFiltr").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgSrcRoles.ClientID%>").get_element(), "lnkSourceGrpClrFiltr").style.display = "none";
                            clearFilterSourceGrpRoles();
                        }
                        return false;
                    }

                    function lnkSourceGrpClrFiltr_OnClientClick() {
                        clearFilterSourceGrpRoles();
                        return false;
                    }

                    function clearFilterSourceGrpRoles() {
                        var rgSrcRoles = $find("<%= rgSrcRoles.ClientID %>");
                        var filterRow = $telerik.$(rgSrcRoles.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "role_code").value = "";
                        $telerik.findElement(filterRow[0], "role_name").value = "";
                        rgSrcRoles.get_masterTableView().get_filterExpressions().clear();
                        BindSourceGroupsPortalRoles();
                        return false;
                    }

                    function imgSourceGrpRefresh_OnClientClick() {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            alert("Please select a Group");
                        }
                        else {
                            $find("<%= rlbSrcGroupRoles.ClientID%>").get_items().clear();
                            BindSourceGroupsPortalRoles();
                        }
                        return false;
                    }


                    function rgSrcRoles_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (150 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                            }
                            else {
                                scrollArea.style.height = (500 * 0.6) + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function lnkTargetGrpShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if (document.getElementById("<%= hfTargetGrpId.ClientID %>").value == "") {
                                alert("Please select a Group");
                                return false;
                            }
                            else {
                                $find("<%= rgTargetGrp.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgTargetGrp.ClientID%>").get_element(), "lnkTargetGrpClrFiltr").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgTargetGrp.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgTargetGrp.ClientID%>").get_element(), "lnkTargetGrpClrFiltr").style.display = "none";
                            clearFilterTargetGrpRoles();
                        }
                        return false;
                    }

                    function lnkTargetGrpClrFiltr_OnClientClick() {
                        clearFilterTargetGrpRoles();
                        return false;
                    }

                    function clearFilterTargetGrpRoles() {
                        var rgTargetGrp = $find("<%= rgTargetGrp.ClientID %>");
                        var filterRow = $telerik.$(rgTargetGrp.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "role_code").value = "";
                        $telerik.findElement(filterRow[0], "role_name").value = "";
                        rgTargetGrp.get_masterTableView().get_filterExpressions().clear();
                        BindTargetGroupsPortalRoles();
                        return false;
                    }

                    function imgTargetGrpRefresh_OnClientClick() {
                        if (document.getElementById("<%= hfTargetGrpId.ClientID %>").value == "") {
                            alert("Please select a Group");
                        }
                        else {
                            BindTargetGroupsPortalRoles();
                        }
                        return false;
                    }

                    function rgTargetGrp_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (150 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                sender.GridHeaderDiv.style.marginRight = "0px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";

                            }
                            else {
                                scrollArea.style.height = (500 * 0.6) + "px";
                                sender.GridHeaderDiv.style.marginRight = "17px";
                                sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }


                    function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rlbSrcGroupRoles.ClientID%>").get_items().clear();
                        $find("<%= rtbName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = sender.get_value();
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value > 0) {
                            BindSourceGroupsPortalRoles();
                        }
                    }

                    function rcbTargetGrp_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rtbTrName.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfTargetGrpId.ClientID %>").value = sender.get_value();
                        if (document.getElementById("<%= hfTargetGrpId.ClientID %>").value > 0) {
                            BindTargetGroupsPortalRoles();
                        }
                        else {
                            BindEmptyTargetGroupsPortalRoles();
                        }
                    }

                    function BindSourceGroupsPortalRoles() {
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").show("<%= rgSrcRoles.ClientID %>");
                        var masterTableView = $find("<%= rgSrcRoles.ClientID%>").get_masterTableView();
                        removeSrcRolesItem = false;
                        PageMethods.GetSrcGrpRoles(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetSrcGrpRolesSuccess, GetSrcGrpRolesFailure);
                        return false;
                    }

                    function GetSrcGrpRolesSuccess(result) {
                        var rgSrcRoles = $find("<%= rgSrcRoles.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgSrcRoles.clearSelectedItems();
                                rgSrcRoles.set_virtualItemCount(result[0].RowCount);
                                rgSrcRoles.set_dataSource(result);
                                rgSrcRoles.dataBind();

                                var rlbSrcGroupRoles = $find("<%= rlbSrcGroupRoles.ClientID %>");
                                if (rlbSrcGroupRoles.get_items().get_count() != 0) {
                                    removeSrcRolesItem = false;
                                    rgSrcRoles.clearSelectedItems();
                                    for (dataItem = 0; dataItem < rgSrcRoles.get_dataItems().length; dataItem++) {
                                        if (rlbSrcGroupRoles.findItemByValue(rgSrcRoles.get_dataItems()[dataItem].get_dataItem().grp_adm_role_id) != null) {
                                            rgSrcRoles.get_dataItems()[dataItem].set_selected(true);
                                        }
                                    }
                                }
                                removeSrcRolesItem = true;
                            }
                            else {
                                BindEmptySourceGroupsPortalRoles();
                                $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgSrcRoles.ClientID%>");
                            }
                        }
                        else {
                            BindEmptySourceGroupsPortalRoles();
                            $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgSrcRoles.ClientID%>");

                        }
                        rgSrcRoles_OnGridCreated($find("<%= rgSrcRoles.ClientID %>"), '');
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgSrcRoles.ClientID%>");
                        return false;
                    }

                    function GetSrcGrpRolesFailure(result) {
                        BindEmptySourceGroupsPortalRoles();
                        $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= rgSrcRoles.ClientID%>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }


                    function BindEmptySourceGroupsPortalRoles() {
                        var rgSrcRoles = $find("<%= rgSrcRoles.ClientID%>").get_masterTableView();
                        rgSrcRoles.clearSelectedItems();
                        rgSrcRoles.set_virtualItemCount(0);
                        rgSrcRoles.set_dataSource(new Array());
                        rgSrcRoles.dataBind();
                        rgSrcRoles_OnGridCreated($find("<%= rgSrcRoles.ClientID %>"), '');
                        return false;
                    }

                    function BindEmptyTargetGroupsPortalRoles() {
                        var rgTargetGrp = $find("<%= rgTargetGrp.ClientID%>").get_masterTableView();
                        rgTargetGrp.clearSelectedItems();
                        rgTargetGrp.set_virtualItemCount(0);
                        rgTargetGrp.set_dataSource(new Array());
                        rgTargetGrp.dataBind();
                        rgTargetGrp_OnGridCreated($find("<%= rgTargetGrp.ClientID %>"), '');
                        return false;
                    }

                    function BindEmtSrcGrpRoleObj() {
                        var rgSrcGrpRoleObject = $find("<%= rgSrcGrpRoleObject.ClientID%>").get_masterTableView();
                        rgSrcGrpRoleObject.clearSelectedItems();
                        rgSrcGrpRoleObject.set_virtualItemCount(0);
                        rgSrcGrpRoleObject.set_dataSource(new Array());
                        rgSrcGrpRoleObject.dataBind();
                        rgGrpRoleObject_OnGridCreated($find("<%= rgSrcGrpRoleObject.ClientID %>"), '');
                        return false;
                    }

                    function BindEmtTrGrpRoleObj() {
                        var rgTrGrpRoleObject = $find("<%= rgTrGrpRoleObject.ClientID%>").get_masterTableView();
                        rgTrGrpRoleObject.clearSelectedItems();
                        rgTrGrpRoleObject.set_virtualItemCount(0);
                        rgTrGrpRoleObject.set_dataSource(new Array());
                        rgTrGrpRoleObject.dataBind();
                        rgGrpRoleObject_OnGridCreated($find("<%= rgTrGrpRoleObject.ClientID %>"), '');
                        return false;
                    }

                    function BindTargetGroupsPortalRoles() {
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").show("<%= rgTargetGrp.ClientID %>");
                        var masterTableView = $find("<%= rgTargetGrp.ClientID%>").get_masterTableView();
                        PageMethods.GetTargetGrp(document.getElementById("<%= hfTargetGrpId.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetTargetGrpSuccess, GetTargetGrpFailure);
                        return false;
                    }


                    function GetTargetGrpSuccess(result) {
                        var rgReportingDepartment = $find("<%= rgTargetGrp.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgReportingDepartment.clearSelectedItems();
                                rgReportingDepartment.set_virtualItemCount(result[0].RowCount);
                                rgReportingDepartment.set_dataSource(result);
                                rgReportingDepartment.dataBind();
                            }
                            else {
                                BindEmptyTargetGroupsPortalRoles();
                                $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgTargetGrp.ClientID%>");
                            }
                        }
                        else {
                            BindEmptyTargetGroupsPortalRoles();
                            $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgTargetGrp.ClientID%>");

                        }
                        rgTargetGrp_OnGridCreated($find("<%= rgTargetGrp.ClientID %>"), '');
                        $find("<%= ralpCopyGrpAdmin.ClientID%>").hide("<%= rgTargetGrp.ClientID%>");
                        return false;
                    }


                    function GetTargetGrpFailure(result) {
                        BindEmptyTargetGroupsPortalRoles();
                        $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= rgTargetGrp.ClientID%>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }

                    function rbCpyRoles_OnClientClicked(sender, args) {
                        var SelectCount = $find("<%= rgSrcRoles.ClientID %>").get_masterTableView().get_selectedItems().length;
                        var masterTableView = $find("<%= rgSrcRoles.ClientID %>").get_masterTableView();
                        if ($find("<%= rcbGroupNum.ClientID %>").get_value() == "") {
                            alert("Please select Source Group");
                        }
                        else if (document.getElementById("<%= hfTargetGrpId.ClientID %>").value == "") {
                            alert("Please select Target Group");
                        }
                        else if (SelectCount != 0) {
                            var grpAdminRoleId = "";
                            if ($find("<%= rgSrcRoles.ClientID %>").get_masterTableView().get_selectedItems().length == 1) {
                                grpAdminRoleId = $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_adm_role_id");
                            }
                            else {
                                for (var item = 0; item < $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().get_selectedItems().length; item++) {
                                    if (grpAdminRoleId == "")
                                        grpAdminRoleId = $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("grp_adm_role_id");
                                    else
                                        grpAdminRoleId = grpAdminRoleId + "," + $find("<%= rgSrcRoles.ClientID%>").get_masterTableView().get_selectedItems()[item].getDataKeyValue("grp_adm_role_id");
                                }
                            }
                            var grpId = document.getElementById("<%= hfTargetGrpId.ClientID %>").value;
                            $find("<%= ralpCopyGrpAdmin.ClientID%>").show("<%= tblCopyGroupPortRoles.ClientID %>");
                            PageMethods.GetCopyGrpPortRoles(grpAdminRoleId, grpId, GetCopyGrpPortRolesSuccess, GetCopyGrpPortRolesFailure);
                            return false;
                        }
                        else {          // if(SelectCount == 0)
                            alert("Please select at least one Source Group Role");
                            return false;
                        }
                        /*alert("Are you sure you want to Copy Portal Roles?")*/
                    }

                    function GetCopyGrpPortRolesSuccess(result) {
                        if (result != "SUCCESS") {
                            $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= tblCopyGroupPortRoles.ClientID %>");
                            alert(result.split("|")[1]);
                        }
                        else {
                            $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= tblCopyGroupPortRoles.ClientID %>");
                            alert("The selected Portal Roles have been successfully copied from the Source group to the Target group.");
                            BindTargetGroupsPortalRoles();
                            BindSourceGroupsPortalRoles();
                        }
                    }

                    function GetCopyGrpPortRolesFailure(result) {
                        $find("<%= ralpCopyGrpAdmin.ClientID %>").hide("<%= tblCopyGroupPortRoles.ClientID %>");
                        alert(result.get_message());
                    }


                    function rbCancel_OnClientClicked(sender, args) {
                        $find("<%= rlbSrcGroupRoles.ClientID%>").get_items().clear();
                        BindSourceGroupsPortalRoles();
                        BindTargetGroupsPortalRoles();
                    }

                    function RestrictEnterKey(sender, args) {
                        if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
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
                </script>
            </telerik:RadScriptBlock>
            <table id="tblCopyGroupPortRoles" runat="server" width="100%">
                <tr>
                    <td>
                        <table id="tblCopyGrpAdmin" runat="server" width="100%">
                            <tr>
                                <td valign="top" style="width: 54%">
                                    <asp:Label ID="lblGroupNum" runat="server" Text="Select Source Group :" Width="137px"></asp:Label>
                                    <telerik:RadComboBox ID="rcbGroupNum" runat="server" Width="200px" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                        OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientDropDownOpening="rcbGroupNum_OnClientDropDownOpening"
                                        OnClientItemsRequested="OnClientItemsRequested" EnableTextSelection="true" TabIndex="1" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged"
                                        AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true" DropDownWidth="400px"
                                        Filter="StartsWith">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 100px;">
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
                                        <td align="left"  >
                                          #= Attributes.name #  
                                        </td>
                                    </tr>
                                </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="300px">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top" style="padding-left: 1.4%;">
                                    <asp:Label ID="lblTargetGroup" runat="server" Text="Target Group :" Width="90px"></asp:Label>
                                    <telerik:RadComboBox ID="rcbTargetGrp" runat="server" Width="200px" DataValueField="grp_id" OnClientKeyPressing="rcbTargetGrp_OnClientKeyPressing"
                                        OnClientSelectedIndexChanging="rcbTargetGrp_OnClientSelectedIndexChanging" OnClientItemsRequesting="rcbTargetGrp_OnClientItemsRequesting"
                                        OnClientDropDownClosed="rcbTargetGrp_OnClientDropDownClosed" OnClientDropDownOpening="rcbTargetGrp_OnClientDropDownOpening"
                                        OnClientItemsRequested="OnClientItemsRequested" EnableTextSelection="true" TabIndex="2" OnClientSelectedIndexChanged="rcbTargetGrp_OnClientSelectedIndexChanged"
                                        AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true" DropDownWidth="400px"
                                        Filter="StartsWith">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 100px;">
                                                        <asp:Label ID="lblTargetGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblTargetGroupName" runat="server" Text="Name">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                    <table >
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            #= Attributes.grp_num #
                                        </td>
                                        <td align="left"  >
                                            #= Text #     
                                        </td>
                                    </tr>
                                </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="CopyGroupPortalRoles.aspx" Method="GetTargetRoles"></WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblTrName" runat="server" Text="Name"></asp:Label>
                                    <telerik:RadTextBox ID="rtbTrName" runat="server" ReadOnly="true" Width="300px">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tblReportingLocation" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td valign="top">
                                    <telerik:RadGrid ID="rgSrcRoles" runat="server" AutoGenerateColumns="false" AllowPaging="true" AllowSorting="true"
                                        AllowFilteringByColumn="true" HeaderStyle-Font-Bold="true" Width="98%" ShowStatusBar="false" PageSize="10" GridLines="None" AllowMultiRowSelection="true">
                                        <PagerStyle AlwaysVisible="true" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Selecting UseClientSelectColumnOnly="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgSrcRoles_OnGridCreated" OnCommand="rgSrcRoles_OnCommand" OnRowSelected="rgSrcRoles_OnRowSelected" 
                                               OnRowDeselected="rgSrcRoles_OnRowDeselected" OnRowDataBound="rgSrcRoles_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                            ClientDataKeyNames="role_code,role_name,grp_id,grp_adm_role_id">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblSourceGrp" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 650px">
                                                            <asp:Label runat="server" ID="lblSourceGrpRoleName" Text="Source Group Roles"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px; vertical-align: top">
                                                            <asp:LinkButton ID="lnkSourceGrpClrFiltr" runat="server" Text="Clear Filter"
                                                                OnClientClick="return lnkSourceGrpClrFiltr_OnClientClick(this)"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                            <asp:LinkButton ID="lnkSourceGrpShwFiltr" runat="server" Text="Hide Filter"
                                                                OnClientClick="return lnkSourceGrpShwFiltr_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgSourceGrpRefresh_OnClientClick (this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridClientSelectColumn HeaderStyle-Width="35px" ItemStyle-Width="35px" ItemStyle-Wrap="false">
                                                </telerik:GridClientSelectColumn>
                                                <telerik:GridBoundColumn DataField="role_code" SortExpression="role_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="role_code" HeaderText="Roles">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="role_name" SortExpression="role_name"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="role_name" HeaderText="Description">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Role Object" AutoPostBackOnFilter="true" DataField="" UniqueName="COMMENTSBUTTON" AllowFiltering="false" Display="true">
                                                    <ClientItemTemplate>
                                                <img ID="imgContComments" runat="server" ToolTip="View Comments" src="../Picture/view.jpg" Width="18px" Height="18px" />
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                                <td style="width: 45%" valign="top">
                                    <telerik:RadGrid ID="rgTargetGrp" runat="server" AutoGenerateColumns="false" AllowPaging="true" AllowSorting="true"
                                        AllowFilteringByColumn="true" HeaderStyle-Font-Bold="true" Width="98%" ShowStatusBar="false" PageSize="10" GridLines="None">
                                        <PagerStyle AlwaysVisible="true" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgTargetGrp_OnGridCreated" OnCommand="rgTargetGrp_OnCommand" OnRowDataBound="rgTargetGrp_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                            ClientDataKeyNames="role_code,role_name,grp_id, grp_adm_role_id">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblTargetGrp" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 650px">
                                                            <asp:Label runat="server" ID="lblTargetGrpRoleName" Text="Target Group Roles"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px; vertical-align: top">
                                                            <asp:LinkButton ID="lnkTargetGrpClrFiltr" runat="server" Text="Clear Filter"
                                                                OnClientClick="return lnkTargetGrpClrFiltr_OnClientClick(this)"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                            <asp:LinkButton ID="lnkTargetGrpShwFiltr" runat="server" Text="Hide Filter"
                                                                OnClientClick="return lnkTargetGrpShwFiltr_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgTargetGrpRefresh_OnClientClick (this)" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>

                                            <Columns>
                                                <telerik:GridBoundColumn DataField="role_code" SortExpression="role_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="role_code" HeaderText="Roles">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="role_name" SortExpression="role_name"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                    UniqueName="role_name" HeaderText="Description">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn HeaderText="Role Object" AutoPostBackOnFilter="true" DataField="" UniqueName="COMMENTSBUTTONRGTRGRP" AllowFiltering="false" Display="true">
                                                    <ClientItemTemplate>
                                                <img ID="imgContCommentsRgTrGrp" runat="server" ToolTip="View Comments" src="../Picture/view.jpg" Width="18px" Height="18px" />
                                                    </ClientItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                        <table id="tblBtn" runat="server" width="100%">
                            <tr align="center">
                                <td valign="top" colspan="2" style="padding-left: 6px; padding-top: 20px;">
                                    <telerik:RadButton ID="rbCpyRoles" runat="server" Text="Copy Roles" Width="100px" OnClientClicked="rbCpyRoles_OnClientClicked" AutoPostBack="false">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="100px" OnClientClicked="rbCancel_OnClientClicked" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <telerik:RadWindow ID="rwSrcGrpRoleObj" runat="server"  Behaviors="Move, Close"
                            Modal="true" Width="920px" VisibleStatusbar="false" OnClientClose="rwSrcGrpRoleObj_OnClientClose" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblSrcGrpRoleObj" runat="server">
                                    <tr>
                                        <td id="tdSrcGrpRoleObj" valign="top" style="width: 100%" colspan="3" runat="server">
                                            <telerik:RadGrid ID="rgSrcGrpRoleObject" runat="server" AutoGenerateColumns="false" AllowPaging="true" AllowSorting="true"
                                                AllowFilteringByColumn="true" GroupingSettings-CaseSensitive="false" HeaderStyle-Font-Bold="true" Width="100%" ShowStatusBar="false" PageSize="10" GridLines="None">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgGrpRoleObject_OnGridCreated" OnCommand="rgSrcGrpRoleObject_OnCommand" OnRowDataBound="rgSrcGrpRoleObject_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                                    ClientDataKeyNames="cont_code, wid_con_desc, item_code, wid_item_desc, grp_adm_role_id, wid_item_id">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblSrcGrpRoleObj" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 650px">
                                                                    <asp:Label runat="server" ID="lblSrcGrpRoleObj" Text="Source Group Role Object"></asp:Label>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px; vertical-align: top">
                                                                    <asp:LinkButton ID="lnkSrcGrpRoleObjClrFiltr" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkSrcGrpRoleObjClrFiltr_OnClientClick(this)"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                                    <asp:LinkButton ID="lnkSrcGrpRoleObjShwFiltr" runat="server" Text="Hide Filter"
                                                                        OnClientClick="return lnkSrcGrpRoleObjShwFiltr_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgSrcGrpRoleObjRefresh_OnClientClick (this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="cont_code" SortExpression="cont_code"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="cont_code" HeaderText="Container Code">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="wid_con_desc" SortExpression="wid_con_desc"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="wid_con_desc" HeaderText="Container Description">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="item_code" SortExpression="item_code"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="item_code" HeaderText="Widget Code">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="wid_item_desc" SortExpression="wid_item_desc"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="wid_item_desc" HeaderText="Widget Description">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <telerik:RadWindow ID="rwTrGrpRoleObj" runat="server" Behaviors="Move, Close"
                            Modal="true" Width="920px" VisibleStatusbar="false" OnClientClose="rwTrGrpRoleObj_OnClientClose" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table id="tblComments" runat="server">
                                    <tr>
                                        <td id="tdCommentsText" valign="top" style="width: 100%" colspan="3" runat="server">
                                            <telerik:RadGrid ID="rgTrGrpRoleObject" runat="server" AutoGenerateColumns="false" AllowPaging="true" AllowSorting="true"
                                                AllowFilteringByColumn="true" GroupingSettings-CaseSensitive="false" HeaderStyle-Font-Bold="true" Width="100%" ShowStatusBar="false" PageSize="10" GridLines="None">
                                                <PagerStyle AlwaysVisible="true" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgGrpRoleObject_OnGridCreated" OnCommand="rgTrGrpRoleObject_OnCommand" OnRowDataBound="rgTrGrpRoleObject_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" AllowFilteringByColumn="true"
                                                    ClientDataKeyNames="cont_code, wid_con_desc, item_code, wid_item_desc, grp_adm_role_id, wid_item_id">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblTrGrpRoleObj" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 650px">
                                                                    <asp:Label runat="server" ID="lblTrGrpRoleObj" Text="Target Group Role Object"></asp:Label>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px; vertical-align: top">
                                                                    <asp:LinkButton ID="lnkTrGrpRoleObjClrFiltr" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkTrGrpRoleObjClrFiltr_OnClientClick(this)"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                                    <asp:LinkButton ID="lnkTrGrpRoleObjShwFiltr" runat="server" Text="Hide Filter"
                                                                        OnClientClick="return lnkTrGrpRoleObjShwFiltr_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgTrRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgTrGrpRoleObjRefresh_OnClientClick (this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="cont_code" SortExpression="cont_code"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="cont_code" HeaderText="Container Code">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="wid_con_desc" SortExpression="wid_con_desc"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="wid_con_desc" HeaderText="Container Description">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="item_code" SortExpression="item_code"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="item_code" HeaderText="Widget Code">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="wid_item_desc" SortExpression="wid_item_desc"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            UniqueName="wid_item_desc" HeaderText="Widget Description">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="300px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <asp:HiddenField ID="hfSelectedGrpId" runat="server" />
                        <asp:HiddenField ID="hfTargetGrpId" runat="server" />
                        <asp:HiddenField ID="hfSrcGrpAdmRoleobj" runat="server" />
                        <asp:HiddenField ID="hfTrGrpAdmRoleobj" runat="server" />
                        <telerik:RadListBox ID="rlbSrcGroupRoles" runat="server" Style="display: none;">
                                </telerik:RadListBox> 
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
