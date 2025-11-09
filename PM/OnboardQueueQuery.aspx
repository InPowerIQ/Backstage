<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OnboardQueueQuery.aspx.vb"
    Inherits="PM_OnboardQueueQuery" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html >
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .tdPadding {
            padding-left: 0px !important;
        }
    </style>
</head>
<body>
    <form id="frmOnboardQueueQuery" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmOnboardQueueQuery" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpOnboardQueueQuery" runat="server">
            </telerik:RadAjaxLoadingPanel>
             <telerik:RadAjaxManager ID="ramRules" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpOnboardQueueQuery" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbOnboardQueueQuery" runat="server">
                <script type="text/javascript" lang="javascript">
                    var browserWinHeight;
                    var alertFlag;

                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                    }

                    function pageLoad() {                        
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        $find("<%= ralpOnboardQueueQuery.ClientID  %>").show("<%= tblMainQueueQuery.ClientID %>");
                        if (document.getElementById("<%= hfSelectedTaskTxnId.ClientID %>").value != "") {
                            BindOnboardQueue();
                        }
                        else {
                            $find("<%= rgResponseDetails.ClientID %>").get_element().style.display = "none";
                            $find("<%= rcbUsers.ClientID %>").requestItems();
                            BindEmptyOnboardQueue();
                        }
                        PageMethods.AddAttachment('<%= Session("Username")%>', AddAttachmentSuccess, AddAttachmentFailure);
                    }
                   
                    function AddAttachmentSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[1] == 0) {
                                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment_ctl00_ctl02_ctl00_AddNewRecordButton").style.display = "none";
                                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment_ctl00_ctl02_ctl00_InitInsertButton").style.display = "none";
                                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                                $find("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment").get_masterTableView().hideColumn(3);
                                $find("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_rgAttachment").get_masterTableView().hideColumn(9);
                            }
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }

                    function AddAttachmentFailure(result) {
                        alert(result.get_message());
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
                            if (args.get_domEvent().keyCode == "9" && args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbHdrGroup_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            sender.trackChanges();
                            if (sender.get_items().get_count() == 1) {
                                sender.set_text(sender.get_items().getItem(0).get_attributes().getAttribute("name"));
                                sender.set_value(sender.get_items().getItem(0).get_value());
                            }
                            else {
                                sender.set_emptyMessage("All Schools");
                            }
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
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                        return false;
                                    }
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                }
                            }
                        }
                        else {
                            sender.set_text("");
                            sender.set_value("");
                            BindEmptyOnboardQueue();
                            BindEmptyResponseDetails();
                        }
                        $find("<%= ralpOnboardQueueQuery.ClientID  %>").hide("<%= tblMainQueueQuery.ClientID %>");
                    }

                    function rcbHdrGroup_OnClientItemsRequesting(sender, args) {
                        args.get_context()["UserID"] = $find("<%= rcbUsers.ClientID %>").get_value();
                        args.get_context()["matchStr"] = sender.get_text();
                    }
                    
                    function rcbHdrGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            BindEmptyOnboardQueue();
                            BindEmptyResponseDetails();
                        }
                    }

                    function rcbUsers_OnClientItemsRequested(sender, args) {
                        $find('<%= ralpOnboardQueueQuery.ClientID %>').hide('<%= tblMainQueueQuery.ClientID %>');
                        if (sender.get_items().get_count() != 0) {
                            sender.trackChanges();
                            var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                            comboItem.set_text("All Users");
                            comboItem.set_value("0");
                            sender.get_items().insert(0, comboItem);
                            sender.findItemByValue("0").select();
                            sender.commitChanges();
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
                                    if (alertFlag == "YES") {
                                        alertFlag = "NO";
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                        return false;
                                    }
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                }
                            }
                        }
                    }

                    function rcbUsers_OnClientSelectedIndexChanged(sender, args) {
                        $find("<%= rcbHdrGroup.ClientID %>").set_value("");
                        $find("<%= rcbHdrGroup.ClientID %>").set_text("");
                        $find("<%= rcbHdrGroup.ClientID %>").clearItems();
                        $find("<%= rcbHdrGroup.ClientID %>").requestItems();
                    }

                     function rbGetRecord_OnClientClicking(sender, args) {
                         $find("<%= ralpOnboardQueueQuery.ClientID  %>").show("<%= tblMainQueueQuery.ClientID %>");
                         document.getElementById("<%= hfSelectedTaskTxnDlId.ClientID %>").value = "";
                         document.getElementById("<%= hfSelectedTaskTxnId.ClientID %>").value = "";
                        if (($find("<%= rdpResolvedFrom.ClientID %>").get_selectedDate() != null) && ($find("<%= rdpResolvedTO.ClientID %>").get_selectedDate() != null)) {
                            if (($find("rdpResolvedTO").get_selectedDate()) < ($find("rdpResolvedFrom").get_selectedDate())) {
                                alert("Resolved To Date should be greater than the Resolved From")
                                args.set_cancel(true);
                            }
                        }
                        BindOnboardQueue();
                        $find("<%= ralpOnboardQueueQuery.ClientID  %>").hide("<%= tblMainQueueQuery.ClientID %>");
                    }

                    //rgOnboardQueue - Start
                    function rgOnboardQueue_OnGridCreated(sender, args) {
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
                        browserWinHeight = (browserWinHeight - 27);

                        var scrollArea = sender.GridDataDiv;
                        var provdecidedHt = browserWinHeight * 0.27;

                        if (provdecidedHt < 50)
                            provdecidedHt = 50;

                        if (scrollArea != null) {
                            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                            if (provdecidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 14 + "px";
                            }
                            else {
                                scrollArea.style.height = provdecidedHt + "px";
                            }
                        }
                    }

                    function rgOnboardQueue_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if ($find("<%= rgOnboardQueue.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter") {
                                BindOnboardQueue();
                            }
                        }
                        return false;
                    }

                    function lnkQueueQueryClearFilter_OnClientClick(sender, args) {
                        $find("<%= ralpOnboardQueueQuery.ClientID %>").show("<%= tblMainQueueQuery.ClientID %>");
                         ClearOnboardQueue();
                        return false;
                    }

                    function ClearOnboardQueue() {
                        var rgOnboardQueue = $find("<%= rgOnboardQueue.ClientID %>");
                        var filterRow = $telerik.$(rgOnboardQueue.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "name").value = "";
                        $telerik.findElement(filterRow[0], "TaskDesc").value = "";
                        $telerik.findElement(filterRow[0], "ResponseDesc").value = "";
                        $telerik.findElement(filterRow[0], "ProcessDesc").value = "";
                        $telerik.findElement(filterRow[0], "CompletionDate").value = "";
                        $telerik.findElement(filterRow[0], "ResolvedOwner").value = "";
                        $telerik.findElement(filterRow[0], "notes").value = "";
                        $telerik.findElement(filterRow[0], "TaskFollowupdate").value = "";
                        $telerik.findElement(filterRow[0], "OwnerName").value = "";
                        $telerik.findElement(filterRow[0], "HCName").value = "";
                        $telerik.findElement(filterRow[0], "ProvName").value = "";
                        $telerik.findElement(filterRow[0], "ath_trainer_name").value = "";
                        $telerik.findElement(filterRow[0], "CarrierName").value = "";
                        $telerik.findElement(filterRow[0], "EntityType").value = "";
                        $telerik.findControl(filterRow[0], "rcbManCreFlag").set_text("All");
                        $telerik.findElement(filterRow[0], "termed_reason").value = "";
                        $telerik.findElement(filterRow[0], "wf_task_txn_id").value = "";
                        rgOnboardQueue.get_masterTableView().get_filterExpressions().clear();
                        if ($find("<%= rgOnboardQueue.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            BindOnboardQueue();
                        }
                        else {
                            BindEmptyOnboardQueue();
                            BindEmptyResponseDetails();
                        }
                        $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                        return false;
                    }

                    function imgQueueQueryRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rgOnboardQueue.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            BindOnboardQueue();
                        }
                        else {
                            BindEmptyOnboardQueue();
                            BindEmptyResponseDetails();
                        }
                        return false;
                    }


                    function BindOnboardQueue() {
                        var ShowResolvedTasks = "N";
                        var ResolvedFrom = "";
                        var ResolvedTo = "";
                        if (document.getElementById("<%= cbShowResolvedTasks.ClientID %>").checked == true)
                            ShowResolvedTasks = "Y";  
                         
                        if ($find("<%= rdpResolvedFrom.ClientID %>").get_selectedDate() != null) {
                            ResolvedFrom = $find("<%= rdpResolvedFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        if ($find("<%= rdpResolvedTO.ClientID %>").get_selectedDate() != null) {
                            ResolvedTo = $find("<%= rdpResolvedTO.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        if (document.getElementById("<%= hfSelectedTaskTxnDlId.ClientID %>").value == "") {
                        
                        $find("<%= ralpOnboardQueueQuery.ClientID  %>").show("<%= tblMainQueueQuery.ClientID %>");
                        }
                        var rgOnboardQueue = $find("<%= rgOnboardQueue.ClientID%>").get_masterTableView();
                        PageMethods.GetOnboardQueue($find("<%= rcbHdrGroup.ClientID %>").get_value(),$find("<%= rcbUsers.ClientID %>").get_value(),
                                                    ResolvedFrom,ResolvedTo,ShowResolvedTasks, rgOnboardQueue.get_currentPageIndex(), rgOnboardQueue.get_pageSize(),
                                                    rgOnboardQueue.get_sortExpressions().toString(), rgOnboardQueue.get_filterExpressions().toList(),
                                                    GetOnboardQueueSuccess, GetOnboardQueueFailure);
                        return false;
                    }

                    function GetOnboardQueueSuccess(result) {
                        var rgOnboardQueue = $find("<%= rgOnboardQueue.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgOnboardQueue.set_virtualItemCount(result[0].RowCount);                                
                                rgOnboardQueue.clearSelectedItems();
                                rgOnboardQueue.set_dataSource(result);
                                rgOnboardQueue.dataBind();                                
                                if (rgOnboardQueue.get_selectedItems().length == 0) {
                                    rgOnboardQueue.selectItem(rgOnboardQueue.get_dataItems()[0].get_element());
                                }
                            }
                            else {
                                $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                                alert(result[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmptyOnboardQueue();
                            BindEmptyResponseDetails();
                            $find("<%= rgResponseDetails.ClientID %>").get_element().style.display = "none";
                            $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                        }
                        rgOnboardQueue_OnGridCreated($find("<%= rgOnboardQueue.ClientID%>"), '');
                        $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                    }

                    function GetOnboardQueueFailure(result) {
                        $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyOnboardQueue() {                       
                        var rgOnboardQueue = $find("<%= rgOnboardQueue.ClientID %>").get_masterTableView();
                        rgOnboardQueue.set_virtualItemCount(0);
                        rgOnboardQueue.clearSelectedItems();
                        rgOnboardQueue.set_dataSource(new Array());
                        rgOnboardQueue.dataBind();
                        rgOnboardQueue_OnGridCreated($find("<%= rgOnboardQueue.ClientID%>"), '');
                    }

                    function rgOnboardQueue_OnRowSelected(sender, args) {
                        BindResponseDetails();
                    }

                    function rwAttachmentOnClientClose(sender, args) {
                        BindResponseDetails();
                    }

                    //rgOnboardQueue - End

                    //rgResponseDetails - Start

                    function rgResponseDetails_OnGridCreated(sender, args) {
                        if ($find("<%= rgResponseDetails.ClientID %>") != null) {
                            var rgResponseDetails = $find("<%= rgResponseDetails.ClientID %>");
                            var scrollArea = rgResponseDetails.GridDataDiv;
                            var provdecidedHt = browserWinHeight * 0.27;
                            if (provdecidedHt < 50)
                                provdecidedHt = 50;
                            if (scrollArea != null) {
                                var dataHeight = rgResponseDetails.get_masterTableView().get_element().clientHeight;
                                if (provdecidedHt > dataHeight) {
                                    scrollArea.style.height = dataHeight + 14 + "px";
                                    rgResponseDetails.GridHeaderDiv.style.marginRight = "0px";
                                    rgResponseDetails.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                                else {
                                    scrollArea.style.height = provdecidedHt + "px";
                                    rgResponseDetails.GridHeaderDiv.style.marginRight = "14px";
                                    rgResponseDetails.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                }
                            }
                        }
                    }

                    function rgResponseDetails_OnRowDataBound(sender, args) {
                        if (args.get_item().findElement("ibAttachTaskHistory") != null) {
                            args.get_item().findElement("ibAttachTaskHistory").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        }
                        var ibAttachTaskHistory;
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                        ibAttachTaskHistory = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgRelatedTaskAttment");

                        if (args.get_dataItem().att_id != 0)
                            ibAttachTaskHistory.style.backgroundColor = "#FFB6C1";
                        else
                            ibAttachTaskHistory.style.backgroundColor = "";
                        if (document.getElementById("<%= hfSelectedTaskTxnDlId.ClientID %>").value != "") {
                            if (document.getElementById("<%= hfSelectedTaskTxnDlId.ClientID %>").value == args.get_item().get_dataItem().task_txn_dtl_id) {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                            }
                        }
                        var cbwttdManCrflg = args.get_item().findElement("cbwttdManCrflg");
                        if (args.get_item().get_dataItem().manually_created_flag == "Y")
                            cbwttdManCrflg.checked = true;
                        else
                            cbwttdManCrflg.checked = false;
                    }

                    function ibAttachTaskHistory_OnClientClick(sender) {
                        var rgResponseDetails = $find("<%= rgResponseDetails.ClientID %>");
                        var rowindex = sender.getAttribute("RowIndex");
                        $find("<% =rgResponseDetails.ClientID %>").clearSelectedItems();
                        rgResponseDetails.get_masterTableView().get_dataItems()[rowindex].set_selected(true);
                        var TaskTxnDtlId = rgResponseDetails.get_selectedItems()[0].getDataKeyValue("task_txn_dtl_id");
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "WF_TASK_TXN_DTL_ID"
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfWfTaskTxnDtlId").value = TaskTxnDtlId;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        document.getElementById("<%= hfSelectedTaskTxnId.ClientID %>").value = $find("<%= rgOnboardQueue.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        document.getElementById("<%= hfSelectedTaskTxnDlId.ClientID %>").value = $find("<%= rgResponseDetails.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("task_txn_dtl_id");
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachment for Task: " + rgResponseDetails.get_masterTableView().get_selectedItems()[0].getDataKeyValue("task_desc");
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }

                    function BindResponseDetails() {
                        $find("<%= ralpOnboardQueueQuery.ClientID  %>").show("<%= tblMainQueueQuery.ClientID %>");
                        $find("<%= rgResponseDetails.ClientID %>").get_element().style.display = "";
                        $telerik.findElement($find("<%= rgResponseDetails.ClientID %>").get_element(), "lblResponseHeading").innerHTML = "Task History - Process: " + $find("<%= rgOnboardQueue.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("ProcessDesc") + "/ Task: " + $find("<%= rgOnboardQueue.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("TaskDesc") ;
                        var TaskTxnId = $find("<%= rgOnboardQueue.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_txn_id");
                        PageMethods.GetResponseDetails(TaskTxnId, GetResponseDetailsSuccess, GetResponseDetailsFailure);
                        return false;
                    }

                    function GetResponseDetailsSuccess(result) {
                        var rgResponseDetails = $find("<%= rgResponseDetails.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgResponseDetails.set_virtualItemCount(result[0].RowCount);
                                rgResponseDetails.clearSelectedItems();
                                rgResponseDetails.set_dataSource(result);
                                rgResponseDetails.dataBind();
                                if (rgResponseDetails.get_selectedItems().length == 0)
                                    rgResponseDetails.selectItem(rgResponseDetails.get_dataItems()[0].get_element());
                            }
                            else {
                                $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            rgResponseDetails.set_dataSource(new Array());
                            rgResponseDetails.dataBind();
                            $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");
                        }
                        rgResponseDetails_OnGridCreated($find("<%= rgResponseDetails.ClientID %>"), '');
                        $find("<%= ralpOnboardQueueQuery.ClientID %>").hide("<%= tblMainQueueQuery.ClientID %>");                        
                    }

                    function GetResponseDetailsFailure(result) {
                        $find('<%= ralpOnboardQueueQuery.ClientID %>').hide('<%= tblMainQueueQuery.ClientID %>');
                        alert(result.get_message());
                    }

                     function BindEmptyResponseDetails() {                        
                        var rgResponseDetails = $find("<%= rgResponseDetails.ClientID %>").get_masterTableView();
                        rgResponseDetails.clearSelectedItems();
                        rgResponseDetails.set_virtualItemCount(0);
                        rgResponseDetails.set_dataSource(new Array());
                        rgResponseDetails.dataBind();
                        rgResponseDetails_OnGridCreated($find("<%= rgResponseDetails.ClientID%>"), '');
                    }

                    function rgOnboardQueue_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfSelectedTaskTxnId.ClientID %>").value != "") {
                            if (document.getElementById("<%= hfSelectedTaskTxnId.ClientID %>").value == args.get_item().get_dataItem().wf_task_txn_id) {
                                sender.get_masterTableView().selectItem(args.get_item().get_element());
                                }
                        }
                        var cbMnlCreFlag = args.get_item().findElement("cbMnlCreFlag");
                        if (args.get_item().get_dataItem().manually_created_flag == "Y")
                            cbMnlCreFlag.checked = true;
                        else
                            cbMnlCreFlag.checked = false;
                    }
                    
                </script>
            </telerik:RadScriptBlock>
            <table id="tblMainQueueQuery" runat="server" width="100%">
                <tr>
                    <td>
                        <table id="tblOnboardQueueQuery" runat="server" width="100%">
                            <tr>
                                <td style="width: 4%; vertical-align: top;">
                                    <asp:Label ID="lblSchool" runat="server" Text="School: ">
                                    </asp:Label>
                                </td>
                                <td style="vertical-align: top;">
                                    <telerik:RadComboBox ID="rcbHdrGroup" runat="server" DropDownWidth="340px"  EnableLoadOnDemand ="true"
                                        MarkFirstMatch="true" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true"
                                        EmptyMessage="All Schools" HighlightTemplatedItems="true" Width="310px" DataValueField="grp_id" 
                                        DataTextField="name" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbHdrGroup_OnClientItemsRequested"
                                        OnClientItemsRequesting="rcbHdrGroup_OnClientItemsRequesting"
                                        OnClientDropDownClosed="rcbHdrGroup_OnClientDropDownClosed" >
                                        <ClientItemTemplate>
                                            #= Text #
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="OnboardQueueQuery.aspx" Method="GetHdrGroup">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="width: 3%; vertical-align: top;">
                                    <asp:Label ID="lblOwner" runat="server" Text="User: ">
                                    </asp:Label>
                                </td>
                                <td style="vertical-align: top;" >
                                    <telerik:RadComboBox ID="rcbUsers" runat="server" DataValueField="org_usr_id" DataTextField="User_Name"
                                        EmptyMessage="Select" Width="250px" AutoPostBack="false" AppendDataBoundItems="true"
                                         OnClientKeyPressing="OnClientKeyPressing"  DropDownWidth="400px" EnableLoadOnDemand="true"
                                        MarkFirstMatch="true" OnClientItemsRequested="rcbUsers_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbUsers_OnClientSelectedIndexChanged">
                                         <HeaderTemplate>
                            <table style="width: 380px ";>
                                <tr>
                                    <td align="left" style="width: 110px;" >
                                        <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 110px;" >
                                        <asp:Label ID="lblLastName" runat="server" Text="Last Name">
                                        </asp:Label>
                                    </td>
                                     <td align="left" style="width: 110px;">
                                        <asp:Label ID="lblUserId" runat="server" Text="User ID">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                                        <ClientItemTemplate>                                            
                                           <table  style="width: 380px "; >
                                                     <tr>
                                                    <td align="left" style="width: 110px;" >
                                                        #= Attributes.Firstname #
                                                    </td>
                                                         <td align="left" style="width: 110px;">
                                                        #= Attributes.Lastname #
                                                    </td>
                                                          <td align="left" style="width: 110px;">
                                                        #= Text #
                                                    </td>
                                                </tr>
                                                    </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="OnboardQueueQuery.aspx" Method="GetUser">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="width: 6%; vertical-align: top;">
                                    <asp:Label ID="lblResloved" runat="server" Text="Resolved From: ">
                                    </asp:Label>
                                </td>
                                <td style="vertical-align: top;">
                                    <telerik:RadDatePicker ID="rdpResolvedFrom" runat="server" Width="120px" MinDate="01-01-1800" MaxDate="01-01-3000">
                                        <DateInput ID="diResloved" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress ="RestrictEnterKey" onkeydown="PreventBackSpaceTemp">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td style="width: 5%; vertical-align: top;">
                                    <asp:Label ID="lblResTo" runat="server" Text="Resolved To: ">
                                    </asp:Label>
                                </td>
                                <td style="vertical-align: top;">
                                    <telerik:RadDatePicker ID="rdpResolvedTO" runat="server" Width="120px" MinDate="01-01-1800" MaxDate="01-01-3000">
                                        <DateInput ID="diResTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress ="RestrictEnterKey" onkeydown="PreventBackSpaceTemp">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td  style="white-space: nowrap; vertical-align: top;">
                                    <asp:CheckBox ID="cbShowResolvedTasks" runat="server" Text="Show Resolved Task Only" />
                                </td>
                                <td colspan="2" style="width: 8%; vertical-align: top;">
                                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record" AutoPostBack="false"
                                        OnClientClicking="rbGetRecord_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table id="tblgrid" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgOnboardQueue" runat="server" Width="100%" GridLines="None"
                                        AllowFilteringByColumn="true" AllowSorting="true" PageSize="100">
                                        <ClientSettings Selecting-AllowRowSelect="true">
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" FrozenColumnsCount="4" />
                                            <ClientEvents OnGridCreated="rgOnboardQueue_OnGridCreated" OnCommand="rgOnboardQueue_OnCommand" OnRowSelected="rgOnboardQueue_OnRowSelected" OnRowDataBound="rgOnboardQueue_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" PageSize="100" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                            PagerStyle-PageSizes="10,20,50,100" AllowMultiColumnSorting="true" CommandItemDisplay="Top" ClientDataKeyNames="wf_task_txn_id,ProcessDesc,TaskDesc">
                                           <NoRecordsTemplate>
                                               <div style="text-align: left">
                                                   No records to display
                                               </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblCmdItmOnboardQueue" runat="server" width="100%">
                                                    <tr>                                                       
                                                         
                                                        <td align="right" style=" width:98%; white-space: nowrap; vertical-align: top;">
                                                             <asp:LinkButton ID="lnkQueueQueryClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                 OnClientClick="return lnkQueueQueryClearFilter_OnClientClick(this);" />
                                                          </td>
                                                       <td align="right" style=" white-space: nowrap; vertical-align: top;">
                                                            <asp:ImageButton ID="imgQueueQueryRefresh" runat="server" ToolTip="Refresh" Width="18px" Height="18px" ImageUrl="~/picture/Refresh.png"
                                                                OnClientClick="return imgQueueQueryRefresh_OnClientClick(this);" />
                                                        </td> 
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                 <telerik:GridBoundColumn DataField="for_desc" FilterControlAltText="Filter for_desc column"
                                                AllowSorting="false"  HeaderText="For" SortExpression="for_desc" UniqueName="for_desc"
                                                AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="false">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                    Width="200px" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                                 <telerik:GridBoundColumn DataField="name"  FilterControlAltText="Filter name column"
                                                    HeaderText="School" SortExpression="name" AutoPostBackOnFilter="true" FilterControlWidth="87%"
                                                    UniqueName="name" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>                                                
                                                <telerik:GridBoundColumn DataField="TaskDesc" FilterControlAltText="Filter TaskDesc column"
                                                    HeaderText="Task" SortExpression="TaskDesc" AutoPostBackOnFilter="true" FilterControlWidth="87%"
                                                    UniqueName="TaskDesc" AllowFiltering="true" CurrentFilterFunction="StartsWith"
                                                    AllowSorting="true">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ResponseDesc"  ItemStyle-Wrap="true"
                                                    FilterControlAltText="Filter ResponseDesc column" AllowSorting="true" HeaderText="Response"
                                                    SortExpression="ResponseDesc" UniqueName="ResponseDesc" AutoPostBackOnFilter="true"
                                                    FilterControlWidth="89%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="300px"  Wrap="true"/>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="300px" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ProcessDesc" FilterControlAltText="Filter ProcessDesc column"
                                                    AllowSorting="true" HeaderText="Process" SortExpression="ProcessDesc" UniqueName="ProcessDesc"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" VerticalAlign="Top" Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="CompletionDate" HeaderText="Resolved Date" FilterControlAltText="Filter CompletionDate column"
                                                    DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none" SortExpression="CompletionDate" FilterDateFormat="MM-dd-yyyy"
                                                    UniqueName="CompletionDate" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                                    AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="130px"
                                                        Wrap="true" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="130px"
                                                        Wrap="true" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn FilterControlAltText="Filter ResolvedOwner column" 
                                                    AllowSorting="true" HeaderText="Resolver" DataField="ResolvedOwner" SortExpression="ResolvedOwner"
                                                    UniqueName="ResolvedOwner" AutoPostBackOnFilter="true" FilterControlWidth="83%"
                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="150px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="150px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="notes" FilterControlAltText="Filter notes column"
                                                    AllowSorting="true" HeaderText="Notes" UniqueName="notes" AutoPostBackOnFilter="true" FilterControlWidth="93%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="400px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="400px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridDateTimeColumn DataField="TaskFollowupdate" HeaderText="Followup Date" FilterControlAltText="Filter TaskFollowupdate column"
                                                    DataType="System.DateTime" PickerType="none" DataFormatString="{0:MM-dd-yyyy}" 
                                                    SortExpression="TaskFollowupdate" FilterDateFormat="MM-dd-yyyy" UniqueName="TaskFollowupdate"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="130px" HorizontalAlign="Center"
                                                       Wrap="true" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="130px"
                                                        Wrap="true" />
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridBoundColumn DataField="OwnerName" ItemStyle-Width="85%" FilterControlAltText="Filter OwnerName column"
                                                    AllowSorting="true" HeaderText="Owner" SortExpression="OwnerName" UniqueName="OwnerName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="85%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="170px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="170px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="HCName" FilterControlAltText="Filter HCName column"
                                                    AllowSorting="true" HeaderText="Facility"  SortExpression="HCName"
                                                    UniqueName="HCName" AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true"
                                                    CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="240px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="240px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ProvName"  FilterControlAltText="Filter ProvName column"
                                                    AllowSorting="true" HeaderText="Provider" SortExpression="ProvName" UniqueName="ProvName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="200px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="ath_trainer_name" FilterControlAltText="Filter ath_trainer_name column"
                                                    AllowSorting="true" HeaderText="Trainer"  SortExpression="ath_trainer_name"
                                                    UniqueName="ath_trainer_name" AutoPostBackOnFilter="true" FilterControlWidth="87%"
                                                    AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="260px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="260px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="CarrierName"  FilterControlAltText="Filter CarrierName column"
                                                    AllowSorting="true" HeaderText="Carrier" SortExpression="CarrierName" UniqueName="CarrierName"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="EntityType" FilterControlAltText="Filter EntityType column"
                                                    AllowSorting="true" HeaderText="Entity" SortExpression="EntityType" UniqueName="EntityType"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="200px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                        Width="200px" />
                                            </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="termed_reason" FilterControlAltText=" Filter termed_reason column"
                                                    AllowSorting="true" HeaderText="Term Reason" SortExpression="termed_reason" UniqueName="termed_reason"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                        Width="250px" />
                                            </telerik:GridBoundColumn>
                                                 <telerik:GridTemplateColumn DataField="manually_created_flag" HeaderText="Manually Created?"
                                                   AutoPostBackOnFilter="true" SortExpression="manually_created_flag" FilterControlAltText="Filter manually_created_flag column"
                                                UniqueName="manually_created_flag" FilterControlWidth ="10%" >
                                                  <ItemTemplate>
                                                    <asp:CheckBox ID="cbMnlCreFlag" runat="server" Enabled="false" />                                                
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbManCreFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("manually_created_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbManCreFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbManCreFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("manually_created_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("manually_created_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                     <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="100px"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                                  <telerik:GridBoundColumn DataField="wf_task_txn_id" FilterControlAltText="Filter wf_task_txn_id column"
                                                    AllowSorting="true" HeaderText="Task</br>Ref #" SortExpression="wf_task_txn_id" UniqueName="wf_task_txn_id"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="87%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Wrap="true"
                                                        Width="70px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true"
                                                        Width="70px" />
                                            </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                        <table id="tblrwResponseDetails" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <table runat="server" width="100%" style="table-layout: fixed;" >
                                        <tr id="trResponse" runat="server">
                                            <td style="vertical-align: top;">
                                                <telerik:RadGrid ID="rgResponseDetails" runat="server" GridLines="None" AllowSorting="false"
                                                    PageSize="300" AutoGenerateColumns="false" Width="100%" AllowMultiColumnSorting="true"
                                                    PagerStyle-Mode="NextPrevAndNumeric">
                                                    <ClientSettings EnablePostBackOnRowClick="false">
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4"/>
                                                        <Selecting AllowRowSelect="true" />
                                                        <ClientEvents OnCommand="function(){}" OnGridCreated="rgResponseDetails_OnGridCreated"
                                                            OnRowDataBound="rgResponseDetails_OnRowDataBound" />
                                                    </ClientSettings>
                                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                        AutoGenerateColumns="false" ClientDataKeyNames="task_txn_dtl_id,task_desc">
                                                        <NoRecordsTemplate>
                                                            <div style="text-align: left">
                                                                No records to display
                                                            </div>
                                                        </NoRecordsTemplate>
                                                        <CommandItemTemplate>
                                                            <table id="TaskHistory" runat="server" width="100%">
                                                                <tr>
                                                                    <td>
                                                                        <asp:Label ID="lblResponseHeading" runat="server" ></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" Display="true" UniqueName="imgRelatedTaskAttment">
                                                                <ItemTemplate>
                                                                    <asp:ImageButton ID="ibAttachTaskHistory" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                                        Width="18px" Height="18px" OnClientClick="return ibAttachTaskHistory_OnClientClick(this);" />
                                                                </ItemTemplate>
                                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn HeaderText="Task" FilterControlWidth="75%" DataField="task_desc"
                                                                SortExpression="task_desc" UniqueName="task_desc">
                                                                <ItemStyle HorizontalAlign="left" Wrap="true" Width="240px" VerticalAlign="Top" />
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="240px" VerticalAlign="Top"
                                                                    Wrap="true" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn HeaderText="Response" UniqueName="response_desc" DataField="response_desc"
                                                                SortExpression="response_desc">
                                                                <ItemStyle HorizontalAlign="left" Wrap="true" Width="400px" VerticalAlign="Top" />
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="400px" VerticalAlign="Top"
                                                                    Wrap="true" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridDateTimeColumn DataField="resolvedon" HeaderText="Resolved Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                DataType="System.DateTime" PickerType="none" SortExpression="resolvedon" FilterDateFormat="MM-dd-yyyy"
                                                                UniqueName="resolvedon" AutoPostBackOnFilter="true" FilterControlWidth="75%"
                                                                AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="150px"
                                                                    Wrap="true" />
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top"
                                                                    Wrap="true" />
                                                            </telerik:GridDateTimeColumn>
                                                            <telerik:GridBoundColumn HeaderText="Resolver" UniqueName="resolverName" DataField="resolverName"
                                                                SortExpression="resolverName">
                                                                <ItemStyle HorizontalAlign="left" Wrap="true" Width="120px" VerticalAlign="Top" />
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top"
                                                                    Wrap="true" />
                                                            </telerik:GridBoundColumn>
                                                             <telerik:GridTemplateColumn DataField="manually_created_flag" HeaderText="Manually Created?"
                                                   AutoPostBackOnFilter="true" SortExpression="manually_created_flag" 
                                                UniqueName="manually_created_flag" FilterControlWidth ="10%" >
                                                  <ItemTemplate>
                                                    <asp:CheckBox ID="cbwttdManCrflg" runat="server" Enabled="false" />                                                
                                                </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="100px"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridBoundColumn HeaderText="Notes" UniqueName="notes" DataField="notes"
                                                                SortExpression="notes">
                                                                <ItemStyle HorizontalAlign="left" Wrap="true" Width="500px" VerticalAlign="Top" />
                                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="500px" VerticalAlign="Top"
                                                                    Wrap="true" />
                                                            </telerik:GridBoundColumn> 
                                                            <telerik:GridBoundColumn DataField="wf_term_reason_desc" FilterControlAltText="Filter wf_term_reason_desc column"
                                                    AllowSorting="true" HeaderText="Term Reason" UniqueName="wf_term_reason_desc" AutoPostBackOnFilter="true" FilterControlWidth="93%" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true"
                                                        Width="250px" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="250px"
                                                        Wrap="true" />
                                                </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:HiddenField ID="hfSelectedTaskTxnDlId" runat="server" />
                                                <asp:HiddenField ID="hfSelectedTaskTxnId" runat="server" />
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </div>
        <div id="divAttachment" runat="server">
            <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
        </div>
    </form>
</body>
</html>
