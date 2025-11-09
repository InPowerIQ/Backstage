<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CustomerServicePriorities.aspx.vb"
    Inherits="Claims_CustomerServicePriorities" %>

<%@ Register Src="~/Tools/ucHistory.ascx" TagName="ucHistory" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCusSerPriorities" runat="server">
    <telerik:RadScriptManager ID="RsmCusSerPriorities" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCusSerPriorities" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCusSerPriorities" runat="server">
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCusSerPriorities" runat="server">
        <script type="text/javascript">

            var alertFlag = "YES";

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function pageLoad() {
                if ($telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkCustServFilter").innerHTML == "Hide Filter")
                    $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkCustServFilter").click();
                BindrgCustomerService();
            }

            function ResizeWindow() {
                browserWinHeight = document.body.clientHeight;
                if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                }
            }

            function rgCustomerService_OnGridCreated(sender, args) {
                ResizeWindow();
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.69;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function imgHistory_OnClientClick(sender) {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgCustomerService = $find("<%= rgCustomerService.ClientID %>").get_masterTableView();
                if (rgCustomerService.get_dataItems().length > 0) {
                    rgCustomerService.selectItem(rowindex - 1);
                }
                $find("<%= rtbCsRepComment.ClientID %>").set_value(rgCustomerService.get_selectedItems()[0].getDataKeyValue("cs_rep_comment"));
                if (rgCustomerService.get_selectedItems()[0].getDataKeyValue("cst_call_id") == null) {
                    alert("Please Select a Transaction");
                }
                else {
                    ucHistory(rgCustomerService.get_selectedItems()[0].getDataKeyValue("cst_call_id"));
                }
                return false;
            }

            function CustServ_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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

            function RestrictEnterKey(sender, args) {
                if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                    args.set_cancel(true);
                }
            }

            function CheckboxChanged(chkID) {
                if ($find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes")
                    return false;
                }
                $find("<%= rgCustomerService.ClientID %>").clearSelectedItems();
                BindrgCustomerService();
            }

            function BindrgCustomerServiceEmptyGrid() {
                var rgCustomerService = $find("<%= rgCustomerService.ClientID%>").get_masterTableView();
                rgCustomerService.set_virtualItemCount(0);
                rgCustomerService.set_dataSource(new Array());
                rgCustomerService.dataBind();
                $find("<%= rgCustomerService.ClientID %>").clearSelectedItems();
                $find("<%= rtbCsRepComment.ClientID %>").set_value("");
                rgCustomerService_OnGridCreated($find("<%= rgCustomerService.ClientID %>"), '');
            }

            function ClearBatchEditingChanges(sender) {
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                sender.repaint();
                return false;
            }

            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }

            function BindrgCustomerService() {
                $find("<%= ralpCusSerPriorities.ClientID %>").show("<%= tblCusSerPriorities.ClientID %>");
                var pShowAllFlag = (document.getElementById("<%= cbAllUsers.ClientID %>").checked == true) ? "Y" : "N";
                var pShowResolvedFlag = (document.getElementById("<%= cbShowResolved.ClientID %>").checked == true) ? "Y" : "N";
                var GridHasChanges = $find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView());
                if (GridHasChanges == true)
                    ClearBatchEditingChanges($find("<%= rgCustomerService.ClientID %>"));
                DeleteNegativeIndexItem($find("<%= rgCustomerService.ClientID %>"));
                PageMethods.GetCustServPriority($find("<%= rgCustomerService.ClientID%>").get_masterTableView().get_currentPageIndex(), $find("<%= rgCustomerService.ClientID%>").get_masterTableView().get_pageSize(), $find("<%= rcbSortBy.ClientID %>").get_value(), $find("<%= rgCustomerService.ClientID %>").get_masterTableView().get_sortExpressions().toString(), pShowAllFlag, pShowResolvedFlag, $find("<%= rgCustomerService.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetCustServSuccess, GetCustServFailure);
            }

            function GetCustServSuccess(GetCustServ) {
                var rgCustomerService = $find("<%= rgCustomerService.ClientID %>").get_masterTableView();
                if (GetCustServ.length > 0) {
                    if (GetCustServ[0].ErrMsg == "SUCCESS") {
                        rgCustomerService.set_virtualItemCount(GetCustServ[0].RowCount);
                        rgCustomerService.set_dataSource(GetCustServ);
                        rgCustomerService.dataBind();
                        rgCustomerService_OnGridCreated($find("<%= rgCustomerService.ClientID %>"), '');
                        if (rgCustomerService.get_selectedItems().length == 0)
                            rgCustomerService.selectItem(rgCustomerService.get_dataItems()[0].get_element());
                            $find("<%= rtbCsRepComment.ClientID %>").set_value($find("rgCustomerService").get_masterTableView().get_selectedItems()[0].get_dataItem().cs_rep_comment);
                    }
                    else {
                        alert(GetCustServ[0].ErrMsg);
                    }
                }
                else {
                    $find("<%= ralpCusSerPriorities.ClientID %>").hide("<%= tblCusSerPriorities.ClientID %>");
                    BindrgCustomerServiceEmptyGrid();
                }
                $find("<%= ralpCusSerPriorities.ClientID %>").hide("<%= tblCusSerPriorities.ClientID %>");
            }

            function GetCustServFailure(result) {
                alert(result.get_message());
                $find("<%= ralpCusSerPriorities.ClientID %>").hide("<%= tblCusSerPriorities.ClientID %>");
            }

            function rgCustomerService_OnRowDataBound(sender, args) {
                var lnkComment = args.get_item().findElement("lnkComment");
                if (document.getElementById("<%= hfCstCallID.ClientID %>").value == args.get_item().get_dataItem().cst_call_id) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
                if (args.get_dataItem()["resolver_comment"] != null)
                    lnkComment.innerHTML = args.get_dataItem()["resolver_comment"];
                else
                    lnkComment.innerHTML = "";
            }


            function lnkComment_OnClientClick(sender) {
                document.getElementById("rwShowMessage_C_lblMessage").innerHTML = sender.innerHTML.toUpperCase();
                $find("<%= rwShowMessage.ClientID %>").show();
                $find("<%= rwShowMessage.ClientID %>").set_height(document.getElementById("<%= tblDispMessage.ClientID %>").clientHeight + 50);
                $find("<%= rwShowMessage.ClientID %>").set_width(document.getElementById("<%= tblDispMessage.ClientID %>").clientWidth + 20);
                return false;
            }

            function rcbSortBy_OnClientSelectedIndexChanged(sender, args) {
                if ($find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView()) == true) {
                    alert("Please save or cancel the changes");
                    return false;
                }
                $find("<%= rgCustomerService.ClientID %>").clearSelectedItems();
                BindrgCustomerService();
            }

            function rgCustomerService_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    $find("<%= rgCustomerService.ClientID %>").clearSelectedItems();
                    var HasChanges = $find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView());
                    if (HasChanges == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    BindrgCustomerService();
                }

            }

            function rcbOrgUsers_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
            }


            function rcbOrgUsers_OnClientItemsRequested(sender, args) {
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

            function rcbOrgUsers_OnClientSelectedIndexChanged(sender, args) {
                var rtborgusrid = $find(sender.get_id().replace("Resolver_rcbOrgUsers", "resolv_org_usr_id_rtborgusrid"));
                if (sender.get_value() != "") {
                    document.getElementById("<%= hfResolvOrgUsrId.ClientID %>").value = sender.get_value();
                    rtborgusrid.set_value(sender.get_value());
                }
                else {
                    sender.set_text("");
                    rtborgusrid.set_value("");
                }
            }

            function rcbOrgUsers_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfResolvOrgUsrId.ClientID %>").value = "";
                }
            }


            function CustServSaveSuccess(result) {
                if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                }
                else {
                    var rlbCustSerPri = $find("<%=rlbCustSerPri.ClientID %>").get_items();
                    rlbCustSerPri.clear();
                    BindrgCustomerService();
                }
                $find('<%= ralpCusSerPriorities.ClientID %>').hide('<%=tblCusSerPriorities .ClientID %>');
            }

            function CustServSaveFailure(result) {
                alert(result.get_message());
            }

            function rgCustomerService_OnRowSelected(sender, args) {
                $find("<%= rtbCsRepComment.ClientID %>").set_value(args.getDataKeyValue("cs_rep_comment"));

            }

            function imgRefresh_OnClientClick(sender) {
                var HasChanges = $find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView());
                if (HasChanges == true) {
                    alert("Please save or cancel the changes");
                    return false;
                }
                else {
                    BindrgCustomerService();
                }
                return false;
            }

            function lnkClearFilter_OnClientClick(sender) {
                ClearFilter();
                return false;
            }

            function ClearFilter() {
                var rgCustomerService = $find("<%= rgCustomerService.ClientID %>");
                var filterRow = $telerik.$(rgCustomerService.get_element()).find(".rgFilterRow");
                var cst_call_typ_code = $telerik.findElement(filterRow[0], "cst_call_typ_code");
                var call_time = $telerik.findElement(filterRow[0], "call_time");
                var pln_fnd_typ_code = $telerik.findElement(filterRow[0], "pln_fnd_typ_code");
                var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                var cst_status = $telerik.findElement(filterRow[0], "cst_status");
                var Resolver = $telerik.findElement(filterRow[0], "Resolver");
                var resolved_date = $telerik.findElement(filterRow[0], "resolved_date");
                var claim_ref = $telerik.findElement(filterRow[0], "claim_ref");
                var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                var name = $telerik.findElement(filterRow[0], "name");
                var first_name = $telerik.findElement(filterRow[0], "first_name");
                var username = $telerik.findElement(filterRow[0], "username");
                var resolvercomment = $telerik.findElement(filterRow[0], "resolver_comment");
                var member_id = $telerik.findElement(filterRow[0], "member_id");

                rgCustomerService.get_masterTableView().get_filterExpressions().clear();

                if (cst_call_typ_code.value != "" || call_time.value != "" || pln_fnd_typ_code.value != "" || grp_num.value != "" || cst_status.value != "" || resolved_date != "" || Resolver.value != "" || claim_ref.value != "" || fid_ssn.value != "" || name.value != "" || first_name.value != "" || username.value != "" || resolvercomment.value != "") {
                    BindrgCustomerService();
                }
                cst_call_typ_code.value = "";
                call_time.value = "";
                pln_fnd_typ_code.value = "";
                grp_num.value = "";
                cst_status.value = "";
                Resolver.value = "";
                resolved_date.value = "";
                claim_ref.value = "";
                fid_ssn.value = "";
                name.value = "";
                first_name.value = "";
                username.value = "";
                resolvercomment.value = "";
                member_id.value = "";
            }

            function lnkCustServFilter_OnClientClick(sender) {
                var HasChanges = $find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView());
                if (HasChanges == true) {
                    alert("Please save or cancel the changes");
                }
                else {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCustomerService.ClientID %>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                        rgCustomerService_OnGridCreated($find("<%= rgCustomerService.ClientID %>"), '');
                    }
                    else {
                        $find("<%= rgCustomerService.ClientID %>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                        ClearFilter();
                    }
                }
                return false;
            }

            function ibSaveChanges_OnClientClick(sender) {
                Cus_serv_pri_XML = "";
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };
                var rgCustomerService = $find("<%=rgCustomerService.ClientID %>");
                var dataItem = rgCustomerService.get_masterTableView().get_dataItems().length;

                if (dataItem > 0) {
                    var rgCustomerService = rgCustomerService.get_batchEditingManager().hasChanges(rgCustomerService.get_masterTableView());
                    if (rgCustomerService == true) {
                        var rlbCustSerPri = $find("<%=rlbCustSerPri.ClientID %>");
                        var ListBoxItemCount = rlbCustSerPri.get_items().get_count();
                        if (ListBoxItemCount > 0) {
                            for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                                var item = rlbCustSerPri.getItem(ListItemIndex);
                                var FormatResolveComment = item.get_text().split("|")[2].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                                XMLFormat(item.get_value(), item.get_text().split("|")[0], item.get_text().split("|")[1], FormatResolveComment, "UPDATE");
                            }
                        }
                        $find("<%= ralpCusSerPriorities.ClientID %>").show("<%= tblCusSerPriorities.ClientID %>");
                        PageMethods.ManageCustServ("<cust_serv_calls>" + Cus_serv_pri_XML + "</cust_serv_calls>", CustServSaveSuccess, CustServSaveFailure);
                    }
                    else {
                        alert("No changes to save");
                    }
                }

                return false;
            }


            function XMLFormat(cst_call_id, Status, Resolver, FormatResolveComment, Mode) {
                Cus_serv_pri_XML = Cus_serv_pri_XML + "<csc_rec><cst_call_id>" + cst_call_id + "</cst_call_id>";
                Cus_serv_pri_XML = Cus_serv_pri_XML + "<cst_status>" + Status + "</cst_status>";
                Cus_serv_pri_XML = Cus_serv_pri_XML + "<resolv_org_usr_id>" + Resolver + "</resolv_org_usr_id>";
                Cus_serv_pri_XML = Cus_serv_pri_XML + "<resolver_comment>" + FormatResolveComment + "</resolver_comment>";
                Cus_serv_pri_XML = Cus_serv_pri_XML + "<p_mode>" + Mode + "</p_mode></csc_rec>";

            }

            function ibCancelChanges_OnClientClick(sender) {
                var HasChanges = $find("<%= rgCustomerService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCustomerService.ClientID %>").get_masterTableView());
                if (HasChanges == true) {
                    var result = confirm("There are Unsaved Changes. Are you sure want to continue?");
                    if (result == false)
                        return false;
                }
                BindrgCustomerService();
                return false;
            }

            function rgCustomerService_OnBatchEditOpening(sender, args) {
                if (sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("cst_status") == "RESOLVED") {
                    args.set_cancel(true);
                }
            }

            function rgCustomerService_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "Resolver") {
                    var rcbOrgUsers = $telerik.findControl(args.get_cell(), "rcbOrgUsers");
                    if (rcbOrgUsers != null) {
                        rcbOrgUsers.clearItems();
                    }
                }
            }

            function rgCustomerService_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_columnUniqueName() == "cst_status" || args.get_columnUniqueName() == "resolv_org_usr_id" || args.get_columnUniqueName() == "resolver_comment") {
                    var dataItem = args.get_row().control;
                    var cst_call_id = dataItem.getDataKeyValue("cst_call_id");
                    var old_cst_status = dataItem.getDataKeyValue("cst_status");
                    var old_resolver = dataItem.getDataKeyValue("resolv_org_usr_id");
                    var old_resolvcomment = dataItem.getDataKeyValue("resolver_comment");

                    if (args.get_columnUniqueName() == "cst_status") {
                        var status = args.get_editorValue();
                        var resolver = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "resolv_org_usr_id"));
                        var resolvcomment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "resolver_comment"));
                    }
                    if (args.get_columnUniqueName() == "resolv_org_usr_id") {

                        var resolver = args.get_editorValue();
                        var status = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cst_status"));
                        var resolvcomment = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "resolver_comment"));
                    }

                    if (args.get_columnUniqueName() == "resolver_comment") {
                        var resolvcomment = args.get_editorValue();
                        var resolver = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "resolv_org_usr_id"));
                        var status = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "cst_status"));
                    }
                    var rlbCustSerPri = $find("<%= rlbCustSerPri.ClientID %>");
                    var matchItem = rlbCustSerPri.findItemByValue(cst_call_id);
                    if (matchItem == null) {
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text(status + "|" + resolver + "|" + resolvcomment);
                        item.set_value(cst_call_id)
                        rlbCustSerPri.trackChanges();
                        rlbCustSerPri.get_items().add(item);
                        rlbCustSerPri.commitChanges();
                    }
                    else {
                        if (status != old_cst_status || resolver != old_resolver || resolvcomment != old_resolvcomment) {
                            matchItem.set_text(status + "|" + resolver + "|" + resolvcomment);
                        }
                        else {
                            rlbCustSerPri.trackChanges();
                            rlbCustSerPri.get_items().remove(matchItem);
                            rlbCustSerPri.commitChanges();
                        }
                    }
                }
            }

            var batchCurrentEditRow;
            function rgCustomerService_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "resolver_comment") {
                    batchCurrentEditRow = $find("<%= rgCustomerService.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                    if ($telerik.findControl(args.get_row(), "rcbCustStatus").get_value() == "RESOLVED") {
                        if ($telerik.findControl(args.get_row(), "rtbResolvComment").get_value() == "") {
                            alert("Please Enter Resolver Comments and then Change the Status to RESOLVED");
                            setTimeout(function () {
                                $find("<%= rgCustomerService.ClientID%>").get_batchEditingManager().openRowForEdit(batchCurrentEditRow);
                            }, 110);
                            setTimeout(function () {
                                $telerik.findControl(args.get_row(), "rtbResolvComment").focus();
                            }, 500);
                        }
                    }
                }
            }


        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblCusSerPriorities" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblSortBy" runat="server" Text="Sort By">
                                </asp:Label>
                            </td>
                            <td width="180px">
                                <telerik:RadComboBox ID="rcbSortBy" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                    OnClientSelectedIndexChanged="rcbSortBy_OnClientSelectedIndexChanged" OnClientKeyPressing="CustServ_OnClientKeyPressing"
                                    Filter="StartsWith">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Value="CST_CALL_ID DESC" Text="Call Time (Desc)" />
                                        <telerik:RadComboBoxItem runat="server" Value="LAST_UPDATE_DATE DESC" Text="Assigned Date (Desc)" />
                                        <telerik:RadComboBoxItem runat="server" Value="RESOLVED_DATE DESC" Text="Resolved Date (Desc)" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td width="100px">
                                <asp:CheckBox ID="cbAllUsers" runat="server" AutoPostBack="false" Text="All Users"
                                    onclick="return CheckboxChanged(this);" />
                            </td>
                            <td width="150px">
                                <asp:CheckBox ID="cbShowResolved" runat="server" AutoPostBack="false" Text="Show Resolved"
                                    onclick="return CheckboxChanged(this);" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCustomerService" runat="server" GridLines="None" Width="100%"
                        PageSize="100" PagerStyle-AlwaysVisible="true" AllowPaging="true" AutoGenerateColumns="false"
                        PagerStyle-Mode="NextPrevAndNumeric" AllowFilteringByColumn="true" AllowSorting="true">
                        <PagerStyle AlwaysVisible ="true" PageSizes="10,20,50,100" />
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCustomerService_OnGridCreated" OnCommand="rgCustomerService_OnCommand"
                                OnRowDataBound="rgCustomerService_OnRowDataBound" OnRowSelected="rgCustomerService_OnRowSelected"
                                OnBatchEditOpened="rgCustomerService_OnBatchEditOpened" OnBatchEditOpening="rgCustomerService_OnBatchEditOpening"
                                OnBatchEditClosed="rgCustomerService_OnBatchEditClosed" OnBatchEditCellValueChanged="rgCustomerService_OnBatchEditCellValueChanged" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true"
                            EditMode="Batch" ClientDataKeyNames="grp_num, cst_call_typ_code, cst_call_id, resolv_org_usr_id, cs_rep_comment, Resolver,org_usr_id, resolver_comment, cst_status, resolved_date, call_time, username, claim_ref, fid_ssn, name, first_name, pln_fnd_typ_code"
                            AllowMultiColumnSorting="true">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <NoRecordsTemplate>
                                No records to display.
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblAccumQuery" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 220px">
                                            <asp:Label ID="lblHdrText" runat="server" SkinID="NoBold" Text="Customer Service Priority - Transactions"></asp:Label>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibSaveChanges" runat="server" Style="vertical-align: top" ImageUrl="~/Picture/Update.gif"
                                                OnClientClick="return ibSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                        </td>
                                        <td style="width: 75px">
                                            <asp:LinkButton ID="lbSaveChanges" Text="Save changes" Style="vertical-align: top"
                                                runat="server" OnClientClick="return ibSaveChanges_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibCancelChanges" runat="server" Style="vertical-align: top"
                                                OnClientClick="return ibCancelChanges_OnClientClick(this);" ImageUrl="~/Picture/Cancel.gif" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"
                                                Style="vertical-align: top"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 70px">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 65px">
                                            <asp:LinkButton ID="lnkCustServFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkCustServFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 30px">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="History" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgHistory" runat="server" ToolTip="History" ImageUrl="~/Picture/History.jpg"
                                            OnClientClick="return imgHistory_OnClientClick(this)" Width="18px" Height="18px" />
                                    </ItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cst_call_typ_code" FilterControlAltText="Filter cst_call_typ_code column"
                                    HeaderText="Type" SortExpression="cst_call_typ_code" UniqueName="cst_call_typ_code"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        #=cst_call_typ_code#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=cst_call_typ_code#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="call_time" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                    DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}" DataType="System.DateTime" EnableTimeIndependentFiltering="true"
                                    FilterControlWidth="75%" FilterDateFormat="MM-dd-yyyy" HeaderText="Call Time"
                                    PickerType="None" ReadOnly="true" SortExpression="call_time" UniqueName="call_time">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Wrap="false" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn DataField="resolver_comment" SortExpression="resolver_comment"
                                    UniqueName="resolver_comment" AllowFiltering="true" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter resolver_comment column" FilterControlWidth="260px"
                                    HeaderText="Resolver Comment" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbResolvComment" runat="server" TextMode="MultiLine" Style="text-transform: uppercase;"
                                            Width="290px" MaxLength="4000" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="1">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkComment" runat="server" ForeColor="Blue" OnClientClick="return lnkComment_OnClientClick(this);"></asp:LinkButton>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="320px" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="320px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Resolver" SortExpression="Resolver" UniqueName="Resolver"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlAltText="Filter Resolver column"
                                    FilterControlWidth="70%" HeaderText="Resolver" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbOrgUsers" runat="server" Height="200" Width="120" AppendDataBoundItems="true"
                                            DropDownWidth="550" TabIndex="2" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbOrgUsers_OnClientItemsRequesting"
                                            EnableLoadOnDemand="true" OnClientItemsRequested="rcbOrgUsers_OnClientItemsRequested"
                                            Filter="StartsWith" DataValueField="org_usr_id" DataTextField="username" OnClientSelectedIndexChanged="rcbOrgUsers_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="CustServ_OnClientKeyPressing" OnClientDropDownClosed="rcbOrgUsers_OnClientDropDownClosed">
                                            <WebServiceSettings Path="CustomerServicePriorities.aspx" Method="GetResolver">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table style="width: 505px" cellspacing="0" cellpadding="0">
                                                    <tr>
                                                        <td style="width: 155px;" align="left">
                                                            <asp:Label ID="lblHeaderUsername" runat="server" Width="100px" Text="Username"></asp:Label>
                                                        </td>
                                                        <td style="width: 175px;" align="left">
                                                            <asp:Label ID="lblHeaderLastName" runat="server" Width="100px" Text="Last Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 175px;" align="left">
                                                            <asp:Label ID="lblHeaderFirstName" runat="server" Width="100px" Text="Fist Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                    <table style="width: 505px" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td style="width: 155px;">
                                                                #=Text#
                                                            </td>
                                                            <td style="width: 175px;">
                                                                #=Attributes.last_name#
                                                            </td>
                                                            <td style="width: 175px;">
                                                                #=Attributes.first_name#
                                                            </td>
                                                        </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                 #=Resolver#
                                    </ClientItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblResolver" runat="server" Text='<%# Eval("Resolver") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cst_status" SortExpression="cst_status" UniqueName="cst_status"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlAltText="Filter cst_status column"
                                    FilterControlWidth="60px" HeaderText="Status" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbCustStatus" runat="server" OnClientKeyPressing="CustServ_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" Width="90px" TabIndex="3">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Value="INITIATED" Text="INITIATED" />
                                                <telerik:RadComboBoxItem runat="server" Value="RESOLVED" Text="RESOLVED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                #=cst_status#
                                    </ClientItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblcststatus" runat="server" SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pln_fnd_typ_code" UniqueName="pln_fnd_typ_code"
                                    SortExpression="pln_fnd_typ_code" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter pln_fnd_typ_code column"
                                    HeaderText="Fund Type" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowFiltering="true">
                                    <EditItemTemplate>
                                        #=pln_fnd_typ_code#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                #=pln_fnd_typ_code#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="120px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="grp_num" SortExpression="grp_num" UniqueName="grp_num"
                                    CurrentFilterFunction="StartsWith" AllowFiltering="true" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter grp_num column" FilterControlWidth="70%" HeaderText="Group">
                                    <EditItemTemplate>
                                        #=grp_num#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                      #=grp_num#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="120px" VerticalAlign="Top" HorizontalAlign="Center" Wrap="false"
                                        Font-Bold="true" />
                                    <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="resolv_org_usr_id" FilterControlAltText="Filter resolv_org_usr_id column"
                                    HeaderText="" UniqueName="resolv_org_usr_id">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtborgusrid" runat="server" Text='<%#Bind("resolv_org_usr_id") %>' />
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                                #=resolv_org_usr_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="0px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridDateTimeColumn DataField="resolved_date" HeaderText="Resolved On" DataFormatString="{0:MM-dd-yyyy}"
                                    FilterControlWidth="75px" HeaderStyle-Width="120px" DataType="System.DateTime"
                                    ReadOnly="true" PickerType="None" SortExpression="resolved_date" FilterDateFormat="MM-dd-yyyy"
                                    UniqueName="resolved_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                    ItemStyle-Width="150px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                    HeaderStyle-Font-Bold="true" CurrentFilterFunction="EqualTo" AndCurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true">
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn DataField="claim_ref" UniqueName="claim_ref" SortExpression="claim_ref"
                                    AllowFiltering="true" FilterControlAltText="Filter claim_ref column" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" HeaderText="Claim Ref" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        #=claim_ref#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                 #=claim_ref#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fid_ssn" UniqueName="fid_ssn" SortExpression="fid_ssn"
                                    AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="SSN" FilterControlAltText="Filter fid_ssn column"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        #=fid_ssn#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                         #=fid_ssn#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="member_id" UniqueName="member_id" SortExpression="member_id"
                                    AutoPostBackOnFilter="true" AllowFiltering="true" HeaderText="Member ID" FilterControlAltText="Filter member_id column"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        #=member_id#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                         #=member_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="name" UniqueName="name" SortExpression="name"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter name column" FilterControlWidth="110px" HeaderText="Last Name">
                                    <EditItemTemplate>
                                        #=name#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                        #=name#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="first_name" UniqueName="first_name" SortExpression="first_name"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" HeaderText="First Name" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter first_name column" FilterControlWidth="110px">
                                    <EditItemTemplate>
                                        #=first_name#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                   #=first_name#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="username" UniqueName="username" SortExpression="username"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    HeaderText="Cust Serv Name" FilterControlAltText="Filter username column" FilterControlWidth="110px">
                                    <EditItemTemplate>
                                        #=username#
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                   #=username#
                                    </ClientItemTemplate>
                                    <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbCustSerPri" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="50%">
                        <tr>
                            <td width="50%">
                                <asp:Label ID="lblCsRepComment" runat="server" Text="Cs Rep Comment"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td width="50%">
                                <telerik:RadTextBox ID="rtbCsRepComment" runat="server" TextMode="MultiLine" Width="100%"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Rows="5" ReadOnly="True" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwShowMessage" runat="server" VisibleStatusbar="false" Title="Message"
                        KeepInScreenBounds="true" Behaviors="Close,Move" Modal="true">
                        <ContentTemplate>
                            <table id="tblDispMessage" runat="server" width="800px">
                                <tr>
                                    <td runat="server" style="padding: 10px">
                                        <asp:Label ID="lblMessage" runat="server" SkinID="NoBold"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                    <asp:HiddenField ID="hfResolvOrgUsrId" runat="server" />
                    <asp:HiddenField ID="hfCstCallID" runat="server" />
                    <UC:ucHistory ID="ucHistory" runat="server"></UC:ucHistory>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
