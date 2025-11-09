<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ARQueueNew.aspx.vb" Inherits="PM_ARQueueNew" %>

<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucARQueueNew.ascx" TagName="ucARQueueNew" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rlbText
        {
            padding-left: 3px !important;
            color: Black !important;
            white-space: nowrap !important;
        }
        
        .rlbGroup
        {
            border: none !important;
        }
        .rlbItem, .rlbActive, .rlbSelected, .rlbHovered
        {
            background-color: transparent !important;
            border: none !important;
            padding-left: 0px !important;
            float: left !important;
        }
        .horizontalListbox .rlbGroup, .RadListBox
        {
            width: auto !important;
        }
        .horizontalListbox span.rlbText
        {
            font-family: segoe ui;
            font-size: 8pt;
            font-weight: bold;
            vertical-align: middle;
        }
        
        .clsBorderTd
        {
            border-right: #cbdff2 1px solid;
            border-top: #cbdff2 1px solid;
            border-left: #cbdff2 1px solid;
            border-bottom: #cbdff2 1px solid;
        }
        
        .radHeadTxt
        {
            font-weight: bold;
            font-size: 8pt;
            color: White;
            font-family: "segoe ui" , Verdana, Arial, Helvetica, sans-serif;
            background-color: #17375D;
        }
        
        .followUp
        {
            background: #FFFFE0 !important;
        }
        
        .expandedClm
        {
            background: #FFFFE0 !important;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmARQueue" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpARQueue" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramARQueue" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divInsurance">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralpARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divInsInfo">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divInsInfo" LoadingPanelID="ralpARQueue" />
                    <telerik:AjaxUpdatedControl ControlID="rgInsurance" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager> 
    <telerik:RadScriptBlock ID="rsbARQueue" runat="server">
        <script type="text/javascript">
            var restrictPageCommand = "N", PageIndex = "0" ;
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                // BindEmptyARQueueGrid()

                if (($find("<%= rcbGroup.ClientID %>").get_value() == "") && (($find("<%= rcbUsers.ClientID %>").get_value() == ""))) {
                    $find("<%= ralpARQueue.ClientID %>").show("<%= tbARQueue.ClientID %>");
                    $find("<%= rcbGroup.ClientID %>").requestItems();
                   // $find("<%= rcbUsers.ClientID %>").requestItems();
                }
                $find('<%= ralpARQueue.ClientID %>').hide('<%= divInsurance.ClientID %>');

                var rgARQue = $find("<%= rgARQue.ClientID %>").get_masterTableView();
                if (rgARQue.get_selectedItems().length != 0)
                    $find('<%= ucInsuranceInfo.ClientID %>' + "_rwImageDetails").set_title("Insurance -" + rgARQue.get_selectedItems()[0].getDataKeyValue("studentname") + "(" + rgARQue.get_selectedItems()[0].getDataKeyValue("schoolname") + ")");

                //GridCreated();
                ClearAttOutBound();
            }

            window.onresize = function () {
                //GridCreated();
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function cbShowFollowUp_onclick(sender) {
                BindARQueueGrid();
            }

            function rgARQue_OnCommand(sender, args) {
                args.set_cancel(true);
                if (restrictPageCommand == "N") {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindARQueueGrid();
                    }
                }
                return false;
            }

            function rgARQue_OnDataBound(sender) {
                var grid = $find("<%= rgARQue.ClientID %>");
                var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                var Followup_date = $telerik.findElement(filterRow[0], "Followup_date");
                Followup_date.setAttribute("onblur", "return FollowupDateFilter_onblur(this)");
            }

            function FollowupDateFilter_onblur(sender) {
                var grid = $find("<%= rgARQue.ClientID %>");
                if (sender.value == "")
                    grid.get_masterTableView().filter("Followup_date", "", Telerik.Web.UI.GridFilterFunction.EqualTo);
            }


            function rgARQue_OnRowDataBound(sender, args) {
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];               
                var cbCovidClaimFlag = args.get_item().findElement("cbCovidClaimFlag");
                if (cbCovidClaimFlag != null) {                   
                    if (args.get_dataItem()["covid_claim_flag"] == "Y")
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "covid_claim_flag").getElementsByTagName("input")[0].checked = true;
                    else
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "covid_claim_flag").getElementsByTagName("input")[0].checked = false;
                }
                var lblARBalCount = $telerik.findElement(document, "lblARBalCount");
                lblARBalCount.innerHTML = parseFloat(args.get_dataItem()["Tot_Ar_Bal"]).toFixed(2).toLocaleString('en-US');

                var lblARClaimCount = $telerik.findElement(document, "lblARClaimCount");
                lblARClaimCount.innerHTML = parseFloat(args.get_dataItem()["Clm_Cnt"]).toLocaleString('en-US');

                var imgAttment;
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                imgAttment = sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgAttmentColumn");

                if (args.get_dataItem().att_count != 0)
                    imgAttment.style.backgroundColor = "#FFB6C1";
                else
                    imgAttment.style.backgroundColor = "";

                if (new Date(args.get_dataItem()["Followup_date"]) > new Date()) {
                    $(args.get_item().get_cell("imgInsuranceColumn")).addClass("followUp");
                    $(args.get_item().get_cell("application_name")).addClass("followUp");
                    $(args.get_item().get_cell("Category")).addClass("followUp");
                    $(args.get_item().get_cell("AR_Age")).addClass("followUp");
                    $(args.get_item().get_cell("Category_Age")).addClass("followUp");
                    $(args.get_item().get_cell("AR_Balance")).addClass("followUp");
                    $(args.get_item().get_cell("ClaimCount")).addClass("followUp");
                    $(args.get_item().get_cell("studentname")).addClass("followUp");
                    $(args.get_item().get_cell("pricarriername")).addClass("followUp");
                    $(args.get_item().get_cell("schoolname")).addClass("followUp");
                    $(args.get_item().get_cell("Followup_date")).addClass("followUp");
                    $(args.get_item().get_cell("Owner")).addClass("followUp");
                    $(args.get_item().get_cell("covid_claim_flag")).addClass("followUp");
                    $(args.get_item().get_cell("usercompleteFlag")).addClass("followUp");
                    $(args.get_item().get_cell("pm_ar_queue_txn_id")).addClass("followUp");
                }
                else {
                    $(args.get_item().get_cell("imgInsuranceColumn")).removeClass("followUp");
                    $(args.get_item().get_cell("application_name")).removeClass("followUp");
                    $(args.get_item().get_cell("Category")).removeClass("followUp");
                    $(args.get_item().get_cell("AR_Age")).removeClass("followUp");
                    $(args.get_item().get_cell("Category_Age")).removeClass("followUp");
                    $(args.get_item().get_cell("AR_Balance")).removeClass("followUp");
                    $(args.get_item().get_cell("ClaimCount")).removeClass("followUp");
                    $(args.get_item().get_cell("studentname")).removeClass("followUp");
                    $(args.get_item().get_cell("pricarriername")).removeClass("followUp");
                    $(args.get_item().get_cell("schoolname")).removeClass("followUp");
                    $(args.get_item().get_cell("Followup_date")).removeClass("followUp");
                    $(args.get_item().get_cell("Owner")).removeClass("followUp");
                    $(args.get_item().get_cell("covid_claim_flag")).removeClass("followUp");
                    $(args.get_item().get_cell("usercompleteFlag")).removeClass("followUp");
                    $(args.get_item().get_cell("pm_ar_queue_txn_id")).removeClass("followUp");
                }
                
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgAttmentColumn").onclick = function () { imgAttment_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "imgInsuranceColumn").onclick = function () { imgbtnInsurance_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                sender.get_masterTableView().getCellByColumnUniqueName(Row, "Category").onclick = function () { lnkCategory_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();

                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text("ALL Schools");
                    comboItem.set_value("0");
                    sender.get_items().insert(0, comboItem);
                    sender.commitChanges();

                    if (sender.findItemByValue(0) != null) {
                        sender.clearSelection();
                        sender.findItemByValue(0).select();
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                    }
                }
                $find("<%= rcbUsers.ClientID %>").requestItems();
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "") {
                    BindARQueueGrid();
                }
            }


            function rcbUsers_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    if (sender.findItemByValue('<%= Session("org_usr_id")%>') != null) {
                        sender.clearSelection();
                        sender.findItemByValue('<%= Session("org_usr_id")%>').select();
                    }
                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text("ALL USERS");
                    comboItem.set_value("0");
                    sender.get_items().insert(0, comboItem);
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                    }
                }
            }

            function rcbUsers_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= ralpARQueue.ClientID %>").hide("<%= tbARQueue.ClientID %>");
                    BindARQueueGrid();
                }
            }

            function rgARQue_OnGridCreated() {
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }

                if ($find("<%=rgARQue.ClientID %>") != null) {
                    var GridControlHt = (browserWinHeight - 240);
                    var GridScrollArea = $find("<%=rgARQue.ClientID %>").GridDataDiv;
                    var GriddataHeight = $find("<%=rgARQue.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (GridControlHt > GriddataHeight) {
                        GridScrollArea.style.height = GriddataHeight + 17 + "px";
                    }
                    else {
                        GridScrollArea.style.height = GridControlHt + "px";
                    }
                }

                if ($find("<%= rwInsurance.ClientID%>") != null) {
                    $find("<%= rwInsurance.ClientID%>").set_width(browserWinWidth - 75);
                    $find("<%= rwInsurance.ClientID%>").set_height(browserWinHeight - 50);
                }
                if ($find("<%= ucARQueueNew.ClientID %>" + "_rwARQueueTxns") != null) {
                    $find("<%= ucARQueueNew.ClientID %>" + "_rwARQueueTxns").set_width(browserWinWidth - 5);
                    $find("<%= ucARQueueNew.ClientID %>" + "_rwARQueueTxns").set_height(browserWinHeight - 5);
                }
            }

            function ucARQueueReturn() {
                BindARQueueGrid();
            }


            function BindARQueueGrid() {
                $find("<%= ralpARQueue.ClientID %>").show("<%= tbARQueue.ClientID %>");
                var rgARQue = $find("<%= rgARQue.ClientID%>").get_masterTableView();

                var showFutreFollowup = "";
                if (document.getElementById("<%= cbShowFollowUp.ClientID %>").checked == true)
                    showFutreFollowup = "Y";
                else
                    showFutreFollowup = "N";
                PageIndex = rgARQue.get_currentPageIndex();
                PageMethods.GetARQueue($find("<%= rcbUsers.ClientID %>").get_value(), $find("<%= rcbGroup.ClientID %>").get_value(), showFutreFollowup, rgARQue.get_currentPageIndex(), rgARQue.get_pageSize(), rgARQue.get_sortExpressions().toString(), rgARQue.get_filterExpressions().toList(), GetARQueueSuccess, GetARQueueFailure);
                return false;
            }

            function GetARQueueSuccess(result) {
                var rgARQue = $find("<%= rgARQue.ClientID%>").get_masterTableView();

                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        restrictPageCommand = "Y";
                        rgARQue.set_virtualItemCount(result[0].RowCount);
                        rgARQue.set_dataSource(result);
                        rgARQue.dataBind();
                        rgARQue.set_currentPageIndex(PageIndex);
                        restrictPageCommand = "N";
                        rgARQue_OnGridCreated($find("<%= rgARQue.ClientID%>"), '');
                        if (rgARQue.get_selectedItems().length == 0)
                            rgARQue.selectItem(rgARQue.get_dataItems()[0].get_element());
                    }
                    else {
                        $find('<%= ralpARQueue.ClientID %>').hide('<%= tbARQueue.ClientID %>');
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyARQueueGrid();
                }
                $find('<%= ralpARQueue.ClientID %>').hide('<%= tbARQueue.ClientID %>');
            }

            function GetARQueueFailure(result) {
                $find('<%= ralpARQueue.ClientID %>').hide('<%= tbARQueue.ClientID %>');
                alert(result.get_message());
            }

            function BindEmptyARQueueGrid() {
                var rgARQue = $find("<%= rgARQue.ClientID%>").get_masterTableView();
                rgARQue.clearSelectedItems();
                rgARQue.set_virtualItemCount(0);
                rgARQue.set_dataSource(new Array());
                var lblARBalCount = $telerik.findElement(document, "lblARBalCount");
                lblARBalCount.innerHTML = "";
                var lblARClaimCount = $telerik.findElement(document, "lblARClaimCount");
                lblARClaimCount.innerHTML = "";
                rgARQue.dataBind();
                rgARQue_OnGridCreated($find("<%= rgARQue.ClientID %>"), '');
            }

            // Resize the grid while resizing the window.                                  

            function rwInsurance_OnClientShow(sender, args) {
                $find('<%= ralpARQueue.ClientID %>').show('<%= divInsurance.ClientID %>');
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function rwInsurance_OnClientClose(sender, args) {
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
            }

            function lnkCategory_OnClientClick(item_index) {
                var rgARQue = $find("<%= rgARQue.ClientID %>").get_masterTableView();
                rgARQue.clearSelectedItems();
                rgARQue.get_dataItems()[item_index].set_selected(true);
                document.getElementById("<%=hfSelARTxnID.ClientID %>").value = item_index;
                if (rgARQue.get_selectedItems().length > 0) {
                    var covidflag = rgARQue.get_selectedItems()[0].getDataKeyValue("covid_claim_flag");                   
                    document.getElementById("<%= ucARQueueNew.ClientID %>" + "_hfCovidFlag").value = covidflag;                   
                    var pm_ar_queue_txn_id = rgARQue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                    var stu_ins_info_id = rgARQue.get_selectedItems()[0].getDataKeyValue("stu_ins_info_id");                    
                    var stu_id = rgARQue.get_selectedItems()[0].getDataKeyValue("stu_id");
                    var Owner = rgARQue.get_selectedItems()[0].getDataKeyValue("Owner");
                    var application = rgARQue.get_selectedItems()[0].getDataKeyValue("application_name");
                    var Category = rgARQue.get_selectedItems()[0].getDataKeyValue("Category");
                    var ar_age = rgARQue.get_selectedItems()[0].getDataKeyValue("AR_Age");
                    var Followup_date = rgARQue.get_selectedItems()[0].getDataKeyValue("Followup_date");
                    var ClaimSource = rgARQue.get_selectedItems()[0].getDataKeyValue("claimsource");
                    var grp_id = rgARQue.get_selectedItems()[0].getDataKeyValue("grp_id");
                    var att_count = rgARQue.get_selectedItems()[0].getDataKeyValue("att_count");
                    var Category_code = rgARQue.get_selectedItems()[0].getDataKeyValue("Category_code");
                }

                ucARQueue(pm_ar_queue_txn_id, stu_ins_info_id, stu_id, Owner, application, Category, ar_age, Followup_date, ClaimSource, grp_id, att_count, rgARQue.get_selectedItems()[0].getDataKeyValue("studentname"), rgARQue.get_selectedItems()[0].getDataKeyValue("schoolname"), rgARQue.get_selectedItems()[0].getDataKeyValue("pricarriername"), Category_code);

                $find("<%= ucARQueueNew.ClientID %>" + "_rwARQueueTxns").set_width(browserWinWidth - 5);
                $find("<%= ucARQueueNew.ClientID %>" + "_rwARQueueTxns").set_height(browserWinHeight - 5);
                return false;
            }

            var mailAddres;


            function imgAttment_OnClientClick(item_index) {
                var rgARQue = $find("<%= rgARQue.ClientID %>").get_masterTableView();
                rgARQue.clearSelectedItems();
                rgARQue.get_dataItems()[item_index].set_selected(true);
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = rgARQue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id");
                document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for Application: " + rgARQue.get_selectedItems()[0].getDataKeyValue("claimsource") + " / Student: " + rgARQue.get_selectedItems()[0].getDataKeyValue("studentname") + " / School: " + rgARQue.get_selectedItems()[0].getDataKeyValue("schoolname") + " / Category: " + rgARQue.get_selectedItems()[0].getDataKeyValue("Category") + " / AR Ref# " + rgARQue.get_selectedItems()[0].getDataKeyValue("pm_ar_queue_txn_id")
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }

            function imgAttachment(ARTxnID, title, SesUsrname, Owner) {
                var grid_window = $find("<%= ucClientAttachments.ClientID %>_rwAttachment_C_rgAttachment");
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_AR_QUEUE_TXN_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPmARQueueTxnId").value = ARTxnID;
                document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Attachments for " + title;
                if (SesUsrname == Owner) {
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "";
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "";
                    grid_window.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = true;
                    grid_window.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = true;
                }
                else {
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfShowAccumulator").value = "SHOW_ACCUM";
                    $telerik.findElement(grid_window.get_element(), "AddNewRecordButton").style.display = "none";
                    $telerik.findElement(grid_window.get_element(), "InitInsertButton").style.display = "none";
                    grid_window.get_masterTableView().getColumnByUniqueName("EditAttachCommandColumn").Display = false;
                    grid_window.get_masterTableView().getColumnByUniqueName("AttachmtDeleteColumn").Display = false;
                }
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }


            function onRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("btnHCFA") >= 0) {
                    args.set_enableAjax(false);
                }

                if (args.get_eventTarget().indexOf("btnViewAtt") >= 0) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkViewImage") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkAttachDoc") >= 0)
                        || (args.get_eventTarget().indexOf("lnkAttachDoc_2") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("btnViewDoc") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkPreviewDoc") >= 0)) {
                    args.set_enableAjax(false);
                }

                if ((args.get_eventTarget().indexOf("lnkPosted") >= 0)) {
                    args.set_enableAjax(false);
                }
                if ((args.get_eventTarget().indexOf("btnVwAttach") >= 0)) {
                    args.set_enableAjax(false);
                }
            }

            function imgbtnInsurance_OnClientClick(item_index) {
                var rgARQue = $find("<%= rgARQue.ClientID %>").get_masterTableView();
                rgARQue.clearSelectedItems();
                rgARQue.get_dataItems()[item_index].set_selected(true);
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = rgARQue.get_selectedItems()[0].getDataKeyValue("stu_id");
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfSelectedGrpID").value = rgARQue.get_selectedItems()[0].getDataKeyValue("grp_id");
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfClaimSource").value = "";
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfAddInsurance").value = "Yes";
                $find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance").get_masterTableView().rebind();

                //  document.getElementById("<%=hfSelARTxnID.ClientID %>").value = item_index;
                $find('<%= rwInsurance.ClientID %>').set_title("Insurance -" + rgARQue.get_selectedItems()[0].getDataKeyValue("studentname") + "(" + $find("<%= rgARQue.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("schoolname") + ")");
                $find('<%= ucInsuranceInfo.ClientID %>' + "_rwImageDetails").set_title("Insurance -" + rgARQue.get_selectedItems()[0].getDataKeyValue("studentname") + "(" + $find("<%= rgARQue.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("schoolname") + ")");
                $find("<%= rwInsurance.ClientID %>").show();
                return false;
            }

            function ucShowInsuranceInfo(stu_id, grp_id, claimSource, studentName, schoolName) {
                //                $telerik.findElement($find("<%= rgARQue.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "imgbtnInsurance").click();
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = stu_id;
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfSelectedGrpID").value = grp_id;
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfClaimSource").value = "";
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfAddInsurance").value = "Yes";
                $find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance").get_masterTableView().rebind();

                //  document.getElementById("<%=hfSelARTxnID.ClientID %>").value = item_index;
                $find('<%= rwInsurance.ClientID %>').set_title("Insurance -" + studentName + "(" + schoolName + ")");
                $find('<%= ucInsuranceInfo.ClientID %>' + "_rwImageDetails").set_title("Insurance -" + studentName + "(" + schoolName + ")");
                $find("<%= rwInsurance.ClientID %>").show();
                return false;
            }

            function RefreshRgQueue() {
                $find("<%= rgARQue.ClientID %>").get_masterTableView().rebind();
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }
            //=====================f8 option=============//

            function lnkQueueF8Option_OnClientClick(sender, args) {
                var rgARQueue = $find("<%= rgARQue.ClientID %>");
                var filterRow = $telerik.$(rgARQueue.get_element()).find(".rgFilterRow");
                var application_name = $telerik.findElement(filterRow[0], "application_name");
                var Category = $telerik.findElement(filterRow[0], "Category");
                var AR_Age = $telerik.findElement(filterRow[0], "AR_Age");
                var Category_Age = $telerik.findElement(filterRow[0], "Category_Age");
                var AR_Balance = $telerik.findElement(filterRow[0], "AR_Balance");
                var ClaimCount = $telerik.findElement(filterRow[0], "ClaimCount");
                var studentname = $telerik.findElement(filterRow[0], "studentname");
                var pricarriername = $telerik.findElement(filterRow[0], "pricarriername");
                var schoolname = $telerik.findElement(filterRow[0], "schoolname");
                var Followup_date = $telerik.findElement(filterRow[0], "Followup_date");
                var Owner = $telerik.findElement(filterRow[0], "Owner");
                var usercompleteFlag = $telerik.findElement(filterRow[0], "usercompleteFlag");
                var pm_ar_queue_txn_id = $telerik.findElement(filterRow[0], "pm_ar_queue_txn_id");

                BindARQueueGrid();
                return false;
            }

            function rgARQueue_OnKeyDown(sender, evt) {

                if (event.keyCode == 119) {
                    event.preventDefault();

                    if (document.activeElement.className == "riTextBox riFocused riHover")
                        document.activeElement.control.get_element().blur();
                    if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.blur();

                    setTimeout(function () { $telerik.findElement($find("<%= rgARQue.ClientID %>").get_element(), "lnkQueueF8Option").click(); }, 50);

                }
                return false;
            }

            //======clear filter=========//

            function lnkClearFilter_OnClientClick(sender) {
                clearFilterArQueue();
                return false;
            }

            function clearFilterArQueue() {
                var rgARQue = $find("<%= rgARQue.ClientID %>");
                var filterRow = $telerik.$(rgARQue.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "application_name").value = ""
                $telerik.findElement(filterRow[0], "Category").value = ""
                $telerik.findElement(filterRow[0], "AR_Age").value = ""
                $telerik.findElement(filterRow[0], "Category_Age").value = ""
                $telerik.findElement(filterRow[0], "AR_Balance").value = ""
                $telerik.findElement(filterRow[0], "ClaimCount").value = ""
                $telerik.findElement(filterRow[0], "studentname").value = ""
                $telerik.findElement(filterRow[0], "pricarriername").value = ""
                $telerik.findElement(filterRow[0], "schoolname").value = ""
                $telerik.findElement(filterRow[0], "Followup_date").value = ""
                $telerik.findElement(filterRow[0], "Owner").value = ""
                $telerik.findElement(filterRow[0], "usercompleteFlag").value = ""
                $telerik.findElement(filterRow[0], "pm_ar_queue_txn_id").value = ""
                rgARQue.get_masterTableView().get_filterExpressions().clear();
                BindARQueueGrid();
                return false;
            }


            function imgRefresh_OnClientClick(sender) {
                if ($find("<%= rgARQue.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                    BindARQueueGrid();
                }
                else {
                    BindEmptyARQueueGrid();
                }
                return false;
            }
        </script>
    </telerik:RadScriptBlock>
    <div id="divARQueue" runat="server">
        <table id="tbARQueue" runat="server">
            <tr id="trShowItem" runat="server">
                <td align="left">
                    <table>
                        <tr>
                            <td align="left" style="width: 200px; white-space: nowrap;">
                                <asp:CheckBox ID="cbShowFollowUp" runat="server" Text="Show Future Follow Up" AutoPostBack="false"
                                    onclick="return cbShowFollowUp_onclick(this);" />
                            </td>
                            <td style="width: 50px; display: none;">
                                <asp:ImageButton ID="imgExpWReminderIcon" runat="server" ImageUrl="~/Picture/ExpExcelrem.png"
                                    ToolTip="Export to Excel with Reminder" Width="42px" Height="25px" />
                            </td>
                            <td style="display: none;">
                                <asp:ImageButton ID="imgExpExcel" runat="server" ImageUrl="~/Picture/ExpExcel.png"
                                    ToolTip="Export to Excel" Width="32px" Height="25px" />
                            </td>
                            <td>
                                <asp:Label ID="lblSchool" runat="server" Text="School:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbGroup" runat="server" Width="300px" AutoPostBack="false"
                                    AppendDataBoundItems="true" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                    MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed">
                                    <WebServiceSettings Path="ARQueueNew.aspx" Method="GetGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:Label ID="lblUser" runat="server" Text="User:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbUsers" runat="server" Width="300px" AutoPostBack="false"
                                    AppendDataBoundItems="true" OnClientItemsRequested="rcbUsers_OnClientItemsRequested"
                                    MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbUsers_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="ARQueueNew.aspx" Method="GetUsers">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td style="padding-left: 15px">
                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                    ToolTip="Refresh" Width="20px" Height="22px" OnClientClick="return imgRefresh_OnClientClick(this);" />
                            </td>
                            <td style="padding-right: 15px" align="right">
                                <telerik:RadButton ID="rbClearFilter" Visible="false" runat="server" Text="Clear Filter">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgARQue" runat="server" AllowMultiColumnSorting="true" GridLines="None"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                    Width="100%" AllowSorting="true" PageSize="300" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                    onkeydown=" rgARQueue_OnKeyDown(this,event);" PagerStyle-PageSizes="10,20,50,100,200,300">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgARQue_OnGridCreated" OnCommand="rgARQue_OnCommand"
                                            OnRowDataBound="rgARQue_OnRowDataBound" OnDataBound="rgARQue_OnDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed"
                                        ShowFooter="true" AllowMultiColumnSorting="true" DataKeyNames="covid_claim_flag,stu_id, pm_ar_queue_txn_id, stu_ins_info_id, schoolname, studentname, Owner, claimsource, grp_id, application_name, Followup_date, att_count"
                                        ClientDataKeyNames="covid_claim_flag,stu_id,pricarriername, att_count, application_name, Followup_date, schoolname, studentname, Owner, AR_Age, claimsource, Category, pm_ar_queue_txn_id, stu_ins_info_id,Category_code,grp_id">
                                        <CommandItemSettings RefreshText="" ShowRefreshButton="false" ShowAddNewRecordButton="false"
                                            ShowSaveChangesButton="false" ShowCancelChangesButton="false" />
                                        <CommandItemTemplate>
                                            <table runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 100px;">
                                                        <asp:LinkButton ID="lnkQueueF8Option" runat="server" Text="Get Record - F8" CommandName="Rebind"
                                                            OnClientClick="return lnkQueueF8Option_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <center>
                                                No Records to display.
                                            </center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" Display="true" UniqueName="imgAttmentColumn">
                                                <ClientItemTemplate>
                                                 <img id="imgAttment" src="../Picture/paper_clip.png" title="Correspondence"  width="20px" style="cursor: pointer" height="20px" ToolTip="Correspondence" />
                                                </ClientItemTemplate>
                                                <%--<asp:ImageButton ID="imgAttment" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                        ToolTip="Correspondence" Width="18px" Height="18px" />         --%>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false" UniqueName="imgInsuranceColumn">
                                                <ClientItemTemplate>
                                                  <img id="imgbtnInsurance" src="../Picture/InsuranceIcon.png" title="Insurance" width="20px" style="cursor: pointer" height="20px" />
                                                </ClientItemTemplate>
                                                <HeaderStyle Width="30px"></HeaderStyle>
                                                <ItemStyle Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="application_name" FilterControlAltText="Filter application_name column"
                                                AllowSorting="true" HeaderText="Application" SortExpression="application_name"
                                                UniqueName="application_name" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="Category" FilterControlAltText="Filter Category column"
                                                HeaderText="Category" SortExpression="Category" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="Category" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ClientItemTemplate>
                                                <div style="text-align:center;">
                                                      <a href="javascript:void(0);"  title="Category"  style="color: Blue;">#= Category #</a>
                                                </div>
                                                </ClientItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="center" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="13%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AR_Age" FilterControlAltText="Filter AR_Age column"
                                                HeaderText="AR Age" SortExpression="AR_Age" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="AR_Age" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ClientItemTemplate>
                                                     <div style="text-align:right;">
                                                            #= AR_Age #
                                                            </div>
                                                </ClientItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="center" Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="6%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="Category_Age" FilterControlAltText="Filter Category_Age column"
                                                HeaderText="Category Age" SortExpression="Category_Age" AutoPostBackOnFilter="true"
                                                FilterControlWidth="60%" FooterStyle-BackColor="Yellow" FooterStyle-VerticalAlign="Top"
                                                UniqueName="Category_Age" AllowFiltering="true" FooterStyle-Font-Bold="true"
                                                FooterStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo">
                                                <ClientItemTemplate>
                                                     <div style="text-align:right;">
                                                            #= Category_Age #
                                                            </div>
                                                </ClientItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblTotal" runat="server" Text="Total:"></asp:Label>
                                                </FooterTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="7%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="7%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AR_Balance" FilterControlAltText="Filter AR_Balance column"
                                                HeaderText="AR Balance" SortExpression="AR_Balance" AutoPostBackOnFilter="true"
                                                DataType="System.Decimal" FooterStyle-HorizontalAlign="Right" FooterStyle-BackColor="Yellow"
                                                FooterStyle-VerticalAlign="Top" FilterControlWidth="60%" UniqueName="AR_Balance"
                                                AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ClientItemTemplate>
                                                     <div style="text-align:right;">
                                                            #= AR_Balance #
                                                            </div>
                                                </ClientItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblARBalCount" runat="server" SkinID="NoBold"></asp:Label>
                                                </FooterTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Claim Count" DataField="ClaimCount" AutoPostBackOnFilter="true"
                                                SortExpression="ClaimCount" FilterControlAltText="Filter ClaimCount column" FooterStyle-VerticalAlign="Top"
                                                CurrentFilterFunction="EqualTo" FilterControlWidth="60%" FooterStyle-HorizontalAlign="Right"
                                                UniqueName="ClaimCount" FooterStyle-BackColor="Yellow" AllowFiltering="true">
                                                <ClientItemTemplate>
                                                     <div style="text-align:right;">
                                                            #= ClaimCount #
                                                            </div>
                                                </ClientItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblARClaimCount" runat="server" SkinID="NoBold"></asp:Label>
                                                </FooterTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="studentname" FilterControlAltText="Filter studentname column"
                                                HeaderText="Student Name" SortExpression="studentname" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" UniqueName="studentname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="14%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="14%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pricarriername" FilterControlAltText="Filter pricarriername column"
                                                HeaderText="Carrier Name" SortExpression="pricarriername" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" UniqueName="pricarriername" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="14%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="14%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="schoolname" FilterControlAltText="Filter schoolname column"
                                                HeaderText="School Name" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                SortExpression="schoolname" UniqueName="schoolname" AllowFiltering="true" CurrentFilterFunction="StartsWith">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="14%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="14%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="Followup_date" HeaderText="Followup Date"
                                                DataFormatString="{0:MM-dd-yyyy}" DataType="System.DateTime" PickerType="none"
                                                SortExpression="Followup_date" FilterDateFormat="MM-dd-yyyy" UniqueName="Followup_date"
                                                AutoPostBackOnFilter="true" FilterControlWidth="75%" AllowFiltering="true" CurrentFilterFunction="EqualTo">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="8%"
                                                    Wrap="false" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="8%" VerticalAlign="Top"
                                                    Wrap="true" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridBoundColumn HeaderText="Owner" DataField="Owner" AutoPostBackOnFilter="true"
                                                SortExpression="Owner" DataType="System.String" FilterControlAltText="Filter Owner column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="Owner"
                                                AllowFiltering="true">
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="left" Width="9%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="9%" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Covid Claim Flag?" DataField="covid_claim_flag"
                                                AutoPostBackOnFilter="true" SortExpression="covid_claim_flag" FilterControlAltText="Filter covid_claim_flag column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="covid_claim_flag"
                                                AllowFiltering="true">
                                                <ClientItemTemplate>
                                                <div style="text-align:center;">                                                    
                                                 <input type="checkbox" id="cbCovidClaimFlag" runat="server" onclick="return false;"></input>
                                                  </div>
                                                </ClientItemTemplate>
                                                <ItemStyle Width="8" HorizontalAlign="Left" />
                                                <HeaderStyle Width="8%" HorizontalAlign="Center" Font-Bold="true" />                                           
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="User Completed?" DataField="usercompleteFlag"
                                                AutoPostBackOnFilter="true" SortExpression="usercompleteFlag" FilterControlAltText="Filter usercompleteFlag column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="usercompleteFlag"
                                                AllowFiltering="true">
                                                <ClientItemTemplate>
                                                <div style="text-align:center;">
                                                  <input type="checkbox" id="cbUserComplte" runat="server" onclick="return false;"></input>
                                                  </div>
                                                </ClientItemTemplate>
                                                <ItemStyle Width="8" HorizontalAlign="Left" />
                                                <HeaderStyle Width="8%" HorizontalAlign="Center" Font-Bold="true" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pm_ar_queue_txn_id" FilterControlAltText="Filter pm_ar_queue_txn_id column"
                                                HeaderText="AR Ref#" SortExpression="pm_ar_queue_txn_id" AutoPostBackOnFilter="true"
                                                FilterControlWidth="60%" UniqueName="pm_ar_queue_txn_id" AllowFiltering="true"
                                                FooterStyle-Font-Bold="true" FooterStyle-HorizontalAlign="Right" CurrentFilterFunction="EqualTo">
                                                <ClientItemTemplate>
                                                     <div style="text-align:right;">
                                                            #= pm_ar_queue_txn_id #
                                                            </div>
                                                </ClientItemTemplate>
                                                <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="right" Width="6%"
                                                    Wrap="true" />
                                                <HeaderStyle HorizontalAlign="Center" Wrap="true" Font-Bold="true" Width="6%" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <asp:SqlDataSource ID="sdsARQueue" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="  
SELECT
        ROUND(TRUNC(SYSDATE) - paqt.first_edi_sent_out_date)                                      ar_age 
      , paqt.ar_balance
      , paqt.covid_claim_flag                                                           
      , paqt.open_claims                                                                ClaimCount
      , pty.name || ' ' || pty.suffix || ', ' || pty.first_name || ' ' || pty.middle_initial                                           studentname
      , sii.stu_id      
      , g.name                                                                          schoolname
      , NVL(pic.vivature_payer_desc, ic.carrier_name) 					                pricarriername
      , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                       Followup_date  
      , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', 'ATHLETIC', paqt.application_name )           application_name
      , pac.description                                                                 Category
      , pac.Category_code                                                               Category_code
      , paqt.stu_ins_info_id 
      , ou.username                                                                     Owner
      , stu.grp_id
      , paqt.org_usr_id
      , paqt.pm_ar_cat_id
      , paqt.application_name                                                           claimsource
      , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count
      , paqt.UTAB_completed_flag                                                        usercompleteFlag
      , paqt.pm_ar_queue_txn_id 
      , ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                      Category_Age     
FROM
      pm_ar_queue_txns                      paqt
      JOIN student_insurance_info           sii         ON      ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  
      JOIN students                         stu         ON      ( stu.stu_id = sii.stu_id)
      JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id)
      JOIN groups                           g           ON      ( stu.grp_id = g.grp_id )
      JOIN organization_users               ou          ON      ( paqt.org_usr_id = ou.org_usr_id )
      JOIN parties                          pty         ON      ( stu.pty_id = pty.pty_id )
      LEFT JOIN insurance_carriers	        ic 		    ON	    ( sii.ins_car_id = ic.ins_car_id )
      LEFT JOIN pm_insurance_carriers	    pic 	    ON	    ( sii.pm_ins_car_id = pic.pm_ins_car_id )
WHERE
      --paqt.resolved_org_usr_id IS NULL  -- kksri commented on 02-27-2016
      paqt.ar_resp_id IS NULL                                          -- kksri added on 02-27-2016
      AND paqt.system_closed_flag = 'N'                   -- kksri added on 02-27-2016
      AND (paqt.org_usr_id = :P_USER_ID or 0 = :P_USER_ID)
      AND (stu.grp_id = :P_GRP_ID or 0 = :P_GRP_ID)
      AND 
      (
            (:P_SHOW_FUTURE_FOLLOWUPS = 'N' AND paqt.followup_date &lt;= TRUNC(SYSDATE))
            OR
            :P_SHOW_FUTURE_FOLLOWUPS = 'Y' 
      )
ORDER BY 
        1 DESC, 2 DESC, 3 DESC, 4
        ">
                        <SelectParameters>
                            <asp:ControlParameter Name="P_USER_ID" ControlID="rcbUsers" DbType="Int32" />
                            <asp:ControlParameter Name="P_GRP_ID" ControlID="rcbGroup" DefaultValue="0" DbType="Int32" />
                            <asp:Parameter Name="P_SHOW_FUTURE_FOLLOWUPS" DbType="String" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsUserFilter" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	ou.username User_Name
	, ou.org_usr_id
FROM   
      organization_users ou
WHERE
	ou.org_usr_id IN (
		SELECT
			t.org_usr_id
		FROM
			pm_ar_queue_txns	t
		WHERE
			t.ar_resp_id IS NULL
			AND t.system_closed_flag = 'N'
		)
	OR ou.username IN user
ORDER BY
      ou.username "></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblError" runat="server" Font-Bold="true" ForeColor="Red"></asp:Label>
                    <asp:HiddenField ID="hfReminderClose" runat="server" />
                    <asp:Button ID="rbExport" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfSelARTxnID" runat="server" />
                </td>
            </tr>
            <tr>
                <td style="width: 100%;">
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" KeepInScreenBounds="true"
            Behaviors="Close, Move" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
            OnClientClose="rwInsurance_OnClientClose">
            <ContentTemplate>
                <div id="divInsurance" runat="server">
                    <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                </div>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    <div id="divAttach" runat="server">
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    <div id="divucARQueue" runat="server">
        <UC:ucARQueueNew ID="ucARQueueNew" runat="server" />
    </div>
    </form>
</body>
</html>
