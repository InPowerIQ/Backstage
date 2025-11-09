<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CardBatch.aspx.vb" Inherits="Card_CardBatch" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input {width:18px; height:10px;}
    </style>
</head>
<body>
    <form id="fmCardBatch" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCardBatch" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCardBatch" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCardBatch" runat="server">
            <script type="text/javascript" language="javascript">
                var BatchXML = "";
                var loadflag = "";
                var clearFilterflg = "NO";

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
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    if ($telerik.findElement($find("<%= rgCardsBatch.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgCardsBatch.ClientID%>").get_element(), "lnkShowHideFilter").click();
                        BindrgCardBatch();
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgCardsBatch_OnGridCreated(sender, args) {
                    var browserWinHeight, decidedHt;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    if ($telerik.findElement($find("<%= rgCardsBatch.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.72;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.69;
                    }

                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function BindrgCardsEmpGrid() {
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>").get_masterTableView();
                    rgCardsBatch.clearSelectedItems();
                    rgCardsBatch.set_virtualItemCount(0);
                    rgCardsBatch.set_dataSource(new Array());
                    rgCardsBatch.dataBind();
                    rgCardsBatch_OnGridCreated($find("<%= rgCardsBatch.ClientID%>"), '');
                }

                function rgCardsBatch_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rgCardsBatch.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgCardsBatch.ClientID%>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    else {
                        if (clearFilterflg == "NO") {
                            if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize") {
                                $find("<%= rgCardsBatch.ClientID%>").get_masterTableView().clearSelectedItems();
                                $telerik.findElement(document, "cbSelectAll").checked = false;
                                BindrgCardBatch();
                            }
                            if (args.get_commandName() == "Page") {
                                BindrgCardBatch();
                            }
                        }
                    }
                }

                function rgCardsBatch_OnRowDataBound(sender, args) {
                    var has_comment = args.get_dataItem()["has_comment"];
                    var cbHasComments = args.get_item().findElement("cbHasComments");
                    if (cbHasComments != null) {
                        if (has_comment == "Y")
                            cbHasComments.checked = true;
                        else
                            cbHasComments.checked = false;
                    }

                    if (args.get_item().findElement("DeleteCommandColumn") != null) {
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("crd_txn_id", args.get_dataItem()["crd_txn_id"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("Group_Name", args.get_dataItem()["Group_Name"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("Txn_From", args.get_dataItem()["Txn_From"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("onclick", "javascript:return DeleteCard(this);");
                    }
                }

                function DeleteCard(sender) {
                    var crd_txn_id = sender.getAttribute("crd_txn_id");
                    var Group_Name = sender.getAttribute("Group_Name");
                    var Txn_From = sender.getAttribute("Txn_From");
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>");
                    if (rgCardsBatch.get_batchEditingManager().hasChanges(rgCardsBatch.get_masterTableView()) == false) {
                        if (Txn_From == "Portal") {
                            alert("Portal Request Can Not Be Deleted.. To delete this request, create a batch with No.of Cards as ZERO");
                            return false;
                        }
                        else {
                            if (confirm("Are you sure you want to delete this Group -" + Group_Name + "?") == true) {
                                PageMethods.DeleteBatch(crd_txn_id, DeleteBatchSuccess, DeleteBatchFailure);
                            }
                        }
                    }
                    else {
                        alert("Please save or cancel changes");
                    }
                    return false;
                }

                function DeleteBatchSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        BindrgCardBatch();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    return false;
                }

                function DeleteBatchFailure(result) {
                    alert(result.get_message());
                }

                function BindrgCardBatch() {
                    if (loadflag != "Y") {
                        $find("<%=ralpCardBatch.ClientID %>").show("<%=tblCardsBatch.ClientID %>");
                    }
                    PageMethods.GetCardBatch($find("<%= rgCardsBatch.ClientID %>").get_masterTableView().get_currentPageIndex(),
                                         $find("<%= rgCardsBatch.ClientID %>").get_masterTableView().get_pageSize(),
                                         $find("<%= rgCardsBatch.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                         $find("<%= rgCardsBatch.ClientID %>").get_masterTableView().get_filterExpressions().toList(),
                                         GetCardBatchSuccess, GetCardBatchFailure);
                    return false;
                }

                function GetCardBatchSuccess(GetCards) {
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>").get_masterTableView();
                    if (GetCards.length > 0) {
                        if (GetCards[0].ErrMsg == "SUCCESS") {
                            rgCardsBatch.set_virtualItemCount(GetCards[0].RowCount);
                            rgCardsBatch.set_dataSource(GetCards);
                            rgCardsBatch.clearSelectedItems();
                            rgCardsBatch.dataBind();
                            rgCardsBatch_OnGridCreated($find("<%= rgCardsBatch.ClientID%>"), '');
                            if (rgCardsBatch.get_selectedItems().length == 0)
                                rgCardsBatch.selectItem(rgCardsBatch.get_dataItems()[0].get_element());
                            var rgCardsBatch = $find("<%= rgCardsBatch.ClientID %>").get_masterTableView();
                            count = rgCardsBatch.get_dataItems().length;
                            if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                                for (var Item = 0; Item < count; Item++) {
                                    document.getElementById(rgCardsBatch.get_dataItems()[Item].findElement("cbSelect").id).checked = true;
                                }
                            }
                            else {
                                for (var Item = 0; Item < count; Item++) {
                                    document.getElementById(rgCardsBatch.get_dataItems()[Item].findElement("cbSelect").id).checked = false;
                                }
                            }
                        }
                        else {
                            alert(GetCards[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgCardsEmpGrid();
                    }
                    $find("<%=ralpCardBatch.ClientID %>").hide("<%=tblCardsBatch.ClientID %>");
                }

                function GetCardBatchFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpCardBatch.ClientID %>").hide("<%=tblCardsBatch.ClientID %>");
                }

                function lnkShowHideFilter_OnClientClick(sender) {
                    if ($find("<%= rgCardsBatch.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgCardsBatch.ClientID%>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                    }
                    else {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgCardsBatch.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgCardsBatch.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                            rgCardsBatch_OnGridCreated($find("<%= rgCardsBatch.ClientID%>"), '');
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                            BindrgCardBatch();
                        }
                        else {
                            $find("<%= rgCardsBatch.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgCardsBatch.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                            rgCardsBatch_OnGridCreated($find("<%= rgCardsBatch.ClientID%>"), '');
                            ClearFilter();
                        }
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>");
                    var filterRow = $telerik.$(rgCardsBatch.get_element()).find(".rgFilterRow");
                    var rcbHasComment = $telerik.findControl(filterRow[0], "rcbHasComment");
                    var Group_Name = $telerik.findElement(filterRow[0], "Group_Name");
                    var Plan_Num = $telerik.findElement(filterRow[0], "Plan_Num");
                    var rcbPlanTypes = $telerik.findControl(filterRow[0], "rcbPlanTypes");
                    var SSN = $telerik.findElement(filterRow[0], "SSN");
                    var MemberID = $telerik.findElement(filterRow[0], "member_id");
                    var DEP = $telerik.findElement(filterRow[0], "DEP");
                    var last_name = $telerik.findElement(filterRow[0], "last_name");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");
                    var Network = $telerik.findElement(filterRow[0], "Network");
                    var Card_Eff_Dt = $telerik.findElement(filterRow[0], "Card_Eff_Dt");
                    var FTrcbGrpEmp = $telerik.findControl(filterRow[0], "FTrcbGrpEmp");
                    var Emp_Name = $telerik.findElement(filterRow[0], "Emp_Name");
                    var Emp_First_Name = $telerik.findElement(filterRow[0], "Emp_First_Name");
                    var rcbTxnFrom = $telerik.findControl(filterRow[0], "rcbTxnFrom");
                    var Comments = $telerik.findElement(filterRow[0], "Comments");

                    rgCardsBatch.get_masterTableView().get_filterExpressions().clear();

                    if (rcbHasComment.get_value() != "All" || Group_Name.value != "" || Plan_Num.value != "" || rcbPlanTypes.get_value() != "All" || SSN.value != ""
                        || MemberID.value != "" || DEP.value != "" || last_name.value != "" || first_name.value != "" || Network.value != "" || Card_Eff_Dt.value != ""
                        || FTrcbGrpEmp.get_value() != "All" || Emp_Name.value != "" || Emp_First_Name.value != "" || rcbTxnFrom.get_value() != "All" || Comments.value != "") {
                        if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                        }
                        BindrgCardBatch();
                    }
                    else {
                        if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                            BindrgCardBatch();
                        }
                    }
                    if (rcbHasComment.get_value() != "All") {
                        clearFilterflg = "YES";
                        rcbHasComment.findItemByText("All").select();
                        clearFilterflg = "NO";
                    }
                    Group_Name.value = "";
                    Plan_Num.value = "";
                    if (rcbPlanTypes.get_value() != "All") {
                        clearFilterflg = "YES";
                        rcbPlanTypes.findItemByText("All").select();
                        clearFilterflg = "NO";
                    }
                    SSN.value = "";
                    MemberID.value = "";
                    DEP.value = "";
                    last_name.value = "";
                    first_name.value = "";
                    Network.value = "";
                    Card_Eff_Dt.value = "";
                    if (FTrcbGrpEmp.get_value() != "All") {
                        clearFilterflg = "YES";
                        FTrcbGrpEmp.findItemByText("All").select();
                        clearFilterflg = "NO";
                    }
                    Emp_Name.value = "";
                    Emp_First_Name.value = "";
                    if (rcbTxnFrom.get_value() != "All") {
                        clearFilterflg = "YES";
                        rcbTxnFrom.findItemByText("All").select();
                        clearFilterflg = "NO";
                    }
                    Comments.value = "";
                }

                function rcbGrpEmp_OnClientKeyPress(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgCardsBatch_OnBatchEditCellValueChanged(sender, args) {
                    if ( args.get_columnUniqueName() == "grp_emp_address") {
                        var dataItem = args.get_row().control;
                        var crd_txn_id = dataItem.getDataKeyValue("crd_txn_id");
                        var old_grp_emp_address = dataItem.getDataKeyValue("grp_emp_address");
                      
                        if (args.get_columnUniqueName() == "grp_emp_address") {
                            var grp_emp_address = args.get_editorValue();
                        }
                        var rlbCardBatch = $find("<%= rlbCardBatch.ClientID%>");
                        var matchItem = rlbCardBatch.findItemByValue(crd_txn_id);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(grp_emp_address);
                            item.set_value(crd_txn_id);
                            rlbCardBatch.trackChanges();
                            rlbCardBatch.get_items().add(item);
                            rlbCardBatch.commitChanges();
                        }
                        else {
                            if (grp_emp_address != old_grp_emp_address) {
                                matchItem.set_text(grp_emp_address);
                            }
                            else {
                                rlbCardBatch.trackChanges();
                                rlbCardBatch.get_items().remove(matchItem);
                                rlbCardBatch.commitChanges();
                            }
                        }
                    }
                }

                function rgCardsBatch_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "grp_emp_address") {
                        rgCardsBatch_OnGridCreated($find("<%= rgCardsBatch.ClientID%>"), '');
                    }
                }

                function UserSaveChanges_OnClientClick(sender, args) {
                    BatchXML = "";
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgCardsBatch.ClientID%>").get_masterTableView());
                    if (rgCardsBatch == true) {
                        var rlbCardBatch = $find("<%= rlbCardBatch.ClientID%>");
                        var ListBoxItemCount = rlbCardBatch.get_items().get_count();
                        if (ListBoxItemCount > 0) {
                            for (var ListItemIndex = 0; ListItemIndex < ListBoxItemCount; ListItemIndex++) {
                                var item = rlbCardBatch.getItem(ListItemIndex);
                                var grp_emp_addr = item.get_text();
                                if (grp_emp_addr == "Group")
                                    grp_emp_addr = "G";
                                else
                                    grp_emp_addr = "E";
                                XMLFormat(item.get_value(), grp_emp_addr);
                            }
                        }
                        var rlbCardBatch = $find("<%= rlbCardBatch.ClientID%>").get_items();
                        PageMethods.ManageCardBatch("<crd_batch>" + BatchXML + "</crd_batch>", ManageCardBatchSuccess, ManageCardBatchFailure);
                    }
                    else {
                        alert("No changes to save");
                    }
                    return false;
                }

                function XMLFormat(crd_txn_id,grp_emp_address) {
                    BatchXML = BatchXML + "<crd_txn><crd_txn_id>" + crd_txn_id + "</crd_txn_id>";   
                    BatchXML = BatchXML + "<grp_emp_address>" + grp_emp_address + "</grp_emp_address></crd_txn>";
                }

                function ManageCardBatchSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        ClearBatchEditChanges($find("<%= rgCardsBatch.ClientID %>"));
                        BindrgCardBatch();
                    }
                }

                function ManageCardBatchFailure(result) {
                    alert(result.get_message());
                }

                function ClearBatchEditChanges(sender) {
                    $find("<%= rlbCardBatch.ClientId %>").get_items().clear();
                    BatchXML = "";
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                    sender.repaint();
                    return false;
                }

                function UserCancelChanges_OnClientClick(sender) {
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>");
                    var GridHasChanges = rgCardsBatch.get_batchEditingManager().hasChanges(rgCardsBatch.get_masterTableView());
                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            return false;
                        }
                    }
                    ClearBatchEditChanges($find("<%= rgCardsBatch.ClientID %>"));
                    BindrgCardBatch();
                    return false;
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if ($find("<%= rgCardsBatch.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgCardsBatch.ClientID%>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                    }
                    else {
                        if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                        }
                        BindrgCardBatch();
                    }
                    return false;
                }

                function rbCreateBatch_OnClientClicking(sender, args) {
                    var description = $find("<%= rtbDescription.ClientID%>").get_value();
                    var crdtxnid = "";
                    var selcrdtxnid = "";
                    if ($find("<%= rgCardsBatch.ClientID%>").get_batchEditingManager().hasChanges($find("<%= rgCardsBatch.ClientID%>").get_masterTableView()) == true) {
                        alert("Please save or cancel changes");
                        return false;
                    }
                    else {
                        if (description == "") {
                            alert("Please Enter the Batch Description");
                        }
                        else {
                            $find("<%=ralpCardBatch.ClientID %>").show("<%=tblCardsBatch.ClientID %>");
                            var rgCardsBatch = $find("<%= rgCardsBatch.ClientID%>").get_masterTableView();
                            if ($telerik.findElement(document, "cbSelectAll").checked == true) {
                                PageMethods.CreateBatch(null, $find("<%= rgCardsBatch.ClientID %>").get_masterTableView().get_filterExpressions().toList(), description,
                                                                                    "Y", CreateBatchSuccess, CreateBatchFailure);
                            }
                            else {
                                var checkcount = 0;
                                var count = $find("<%= rgCardsBatch.ClientID%>").get_masterTableView().get_dataItems().length;
                                for (var Item = 0; Item < count; Item++) {
                                    if (document.getElementById(rgCardsBatch.get_dataItems()[Item].findElement("cbSelect").id).checked == true) {
                                        selcrdtxnid = $find("rgCardsBatch").get_masterTableView().get_dataItems()[Item].getDataKeyValue("crd_txn_id");
                                        if (crdtxnid == "") {
                                            crdtxnid = selcrdtxnid;
                                        }
                                        else {
                                            crdtxnid = crdtxnid + "," + selcrdtxnid;
                                        }
                                        checkcount = checkcount + 1;
                                    }
                                }
                                if (checkcount == 0) {
                                    alert("Please select atleast one record");
                                    $find("<%=ralpCardBatch.ClientID %>").hide("<%=tblCardsBatch.ClientID %>");
                                    return false;
                                }
                                PageMethods.CreateBatch(crdtxnid, $find("<%= rgCardsBatch.ClientID %>").get_masterTableView().get_filterExpressions().toList(), description,
                                                                                    "N", CreateBatchSuccess, CreateBatchFailure);
                            }
                        }
                    }
                }

                function CreateBatchSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        alert("Card Batch is created successfully");
                        $find("<%= rtbDescription.ClientID%>").set_value("");
                        $telerik.findElement(document, "cbSelectAll").checked = false;
                        loadflag = "Y";
                        BindrgCardBatch();
                        loadflag = "";
                    }
                    else {
                        alert(result.split("|")[1]);
                        $find("<%=ralpCardBatch.ClientID %>").hide("<%=tblCardsBatch.ClientID %>");
                    }
                }

                function CreateBatchFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpCardBatch.ClientID %>").hide("<%=tblCardsBatch.ClientID %>");
                }

                function cbSelectAll_onclick(sender, args) {
                    var rgCardsBatch = $find("<%= rgCardsBatch.ClientID %>").get_masterTableView();                    
                    var toalItemsCount = rgCardsBatch.get_dataItems().length;
                    for (var index = 0; index < toalItemsCount; index++) {
                        var row = rgCardsBatch.get_dataItems()[index];
                        if (sender.checked == true) {
                            document.getElementById(row.findElement("cbSelect").id).checked = true;
                        }
                        else {
                            document.getElementById(row.findElement("cbSelect").id).checked = false;
                        }
                    }
                }

                function cbSelect_onclick(sender, Index) {
                    if (sender.checked == false) {
                        if ($telerik.findElement(document, "cbSelectAll").checked == true)
                            $telerik.findElement(document, "cbSelectAll").checked = false;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCardsBatch" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                    <telerik:RadTextBox ID="rtbDescription" runat="server" Width="320px" MaxLength="40" Style="text-transform:uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">                        
                    </telerik:RadTextBox>
                    <telerik:RadButton ID="rbCreateBatch" runat="server" Text="Create Batch" Width="100px"
                        AutoPostBack="false" OnClientClicking="rbCreateBatch_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCardsBatch" runat="server" AllowPaging="true" AllowSorting="true" AllowMultiRowSelection="true"
                        Width="100%" AllowFilteringByColumn="true" PageSize="100" PagerStyle-AlwaysVisible="true">
                        <ValidationSettings ValidationGroup="vgCardBatch" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgCardsBatch_OnGridCreated" OnCommand="rgCardsBatch_OnCommand" OnBatchEditClosed="rgCardsBatch_OnBatchEditClosed"
                                OnRowDataBound="rgCardsBatch_OnRowDataBound" OnBatchEditCellValueChanged="rgCardsBatch_OnBatchEditCellValueChanged" />                                
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="6" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" BatchEditingSettings-EditType="Row"
                            AllowPaging="true" BatchEditingSettings-OpenEditingEvent="Click" EditMode="Batch"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" ClientDataKeyNames="crd_txn_id,grp_emp_address,Group_Name, Txn_From">
                            <CommandItemTemplate>
                                <table id="tblCardsBatch" runat="server" width="100%">
                                    <tr>
                                        <td style="white-space: nowrap; width: 100px">
                                            <asp:Label ID="lblCardTxns" runat="server" Text="Card Transactions" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="UserSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                OnClientClick="return UserSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                        </td>
                                        <td style="width: 78px; white-space: nowrap">
                                            <asp:LinkButton ID="lbUserSaveChanges" runat="server" Text="Save Changes" OnClientClick="return UserSaveChanges_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="UserCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                ToolTip="Cancel changes" OnClientClick="return UserCancelChanges_OnClientClick(this);" />
                                        </td>
                                        <td align="left" style="white-space: nowrap">
                                            <asp:LinkButton ID="lbUserCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return UserCancelChanges_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="white-space: nowrap; width: 70px; text-align: right">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="white-space: nowrap; width: 63px; text-align: right">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkShowHideFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px;" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="Sel?" HeaderText="" UniqueName="Sel?" AllowFiltering="false">
                                    <HeaderTemplate>
                                        <asp:CheckBox ID="cbSelectAll" runat="server" Checked="false" onclick="return cbSelectAll_onclick(this);" CssClass="SmallCheckbox"/>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSelect" runat="server" Checked="false" onclick="return cbSelect_onclick(this);" CssClass="SmallCheckbox"/>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="40px" VerticalAlign="Top" Font-Bold="true" />                                        
                                    <ItemStyle HorizontalAlign="Center" Width="40px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="has_comment" HeaderText="Com?" UniqueName="has_comment" SortExpression="has_comment"
                                    FilterControlWidth="60%" FilterControlAltText="Filter has_comment" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbHasComments" runat="server" Enabled="false" CssClass="SmallCheckbox"/>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbHasComment" runat="server" Width="100%" OnClientSelectedIndexChanged="rcbHasComment_OnClientSelectedIndexChanged"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("has_comment").CurrentFilterValue %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbHasComment" runat="server">
                                            <script type="text/javascript">
                                                function rcbHasComment_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("has_comment", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("has_comment", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="Group_Name"
                                    FilterControlAltText="Filter Group_Name column" FilterControlWidth="80%" HeaderText="Group"
                                    SortExpression="Group_Name" UniqueName="Group_Name">
                                    <HeaderStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="150px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="Plan_Num" FilterControlAltText="Filter Plan_Num column"
                                    FilterControlWidth="60%" HeaderText="Plan Num" SortExpression="Plan_Num" UniqueName="Plan_Num">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="Plan_Type" FilterControlAltText="Filter Plan_Type column"
                                    HeaderText="Type" ReadOnly="True" SortExpression="Plan_Type" UniqueName="Plan_Type"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPlanTypes" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Plan_Type").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="FTrcbPlanTypes_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="90px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Medical" Value="M" />
                                                <telerik:RadComboBoxItem Text="Dental" Value="D" />
                                                <telerik:RadComboBoxItem Text="Both" Value="B" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCardBatch" runat="server">
                                            <script type="text/javascript">
                                                function FTrcbPlanTypes_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("Plan_Type", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("Plan_Type", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ClientItemTemplate>
                                        #= Plan_Type #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="SSN" FilterControlAltText="Filter SSN column"
                                    FilterControlWidth="60%" HeaderText="SSN" SortExpression="SSN" UniqueName="SSN">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="member_id" FilterControlAltText="Filter member_id column"
                                    FilterControlWidth="60%" HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    DataType="System.Int32" ReadOnly="true" AndCurrentFilterFunction="EqualTo" DataField="DEP"
                                    FilterControlAltText="Filter DEP column" FilterControlWidth="60%" HeaderText="Dep"
                                    SortExpression="DEP" UniqueName="DEP">
                                    <HeaderStyle HorizontalAlign="Center" Width="70px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="70px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="last_name" FilterControlAltText="Filter last_name column"
                                    FilterControlWidth="60%" HeaderText="Name" SortExpression="last_name" UniqueName="last_name">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="first_name"
                                    FilterControlAltText="Filter first_name column" FilterControlWidth="60%" HeaderText="First Name"
                                    SortExpression="first_name" UniqueName="first_name">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="Network" FilterControlAltText="Filter Network column"
                                    FilterControlWidth="60%" HeaderText="Network" SortExpression="Network" UniqueName="Network">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridDateTimeColumn DataField="Card_Eff_Dt" HeaderText="Card Eff Dt" ReadOnly="true"
                                    DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" DataType="System.DateTime"
                                    FilterControlAltText="Filter Card_Eff_Dt column" PickerType="None" SortExpression="Card_Eff_Dt"
                                    AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" UniqueName="Card_Eff_Dt"
                                    CurrentFilterFunction="EqualTo">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                </telerik:GridDateTimeColumn>
                                <telerik:GridTemplateColumn DataField="grp_emp_address" FilterControlAltText="Filter grp_emp_address column"
                                    HeaderText="Grp/Emp" SortExpression="grp_emp_address" UniqueName="grp_emp_address"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="FTrcbGrpEmp" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("grp_emp_address").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="FTrcbGrpEmp_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="90px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Group" Value="Group" />
                                                <telerik:RadComboBoxItem Text="Employee" Value="Employee" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCrdBat" runat="server">
                                            <script type="text/javascript">
                                                function FTrcbGrpEmp_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("grp_emp_address", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("grp_emp_address", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ClientItemTemplate>
                                        #= grp_emp_address #
                                    </ClientItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGrpEmp" runat="server" MarkFirstMatch="true" Width="90px"
                                            TabIndex="2" OnClientKeyPress="rcbGrpEmp_OnClientKeyPress">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="Group" Value="Group" />
                                                <telerik:RadComboBoxItem Text="Employee" Value="Employee" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="120px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="120px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="Emp_Name" FilterControlAltText="Filter Emp_Name column"
                                    FilterControlWidth="60%" HeaderText="Emp Name" SortExpression="Emp_Name" UniqueName="Emp_Name">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    ReadOnly="true" AndCurrentFilterFunction="StartsWith" DataField="Emp_First_Name"
                                    FilterControlAltText="Filter Emp_First_Name column" FilterControlWidth="60%"
                                    HeaderText="Emp First Name" SortExpression="Emp_First_Name" UniqueName="Emp_First_Name">
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="Txn_From" FilterControlAltText="Filter Txn_From column"
                                    HeaderText="Txn From" ReadOnly="True" SortExpression="Txn_From" UniqueName="Txn_From"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTxnFrom" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Txn_From").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="FTrcbTxnFrom_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="90px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Enroll" Value="E" />
                                                <telerik:RadComboBoxItem Text="Manual" Value="M" />
                                                <telerik:RadComboBoxItem Text="Portal" Value="P" />
                                                <telerik:RadComboBoxItem Text="Reprint" Value="R" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCrdBatch" runat="server">
                                            <script type="text/javascript">
                                                function FTrcbTxnFrom_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("Txn_From", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("Txn_From", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ClientItemTemplate>
                                        #= Txn_From #
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="100px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" ReadOnly="true" DataField="Comments" FilterControlAltText="Filter Comments column"
                                    FilterControlWidth="60%" HeaderText="Comments" SortExpression="Comments" UniqueName="Comments">
                                    <HeaderStyle HorizontalAlign="Center" Width="300px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="left" Width="300px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="DeleteCommandColumn"
                                    CommandName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Wrap="False" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbCardBatch" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
