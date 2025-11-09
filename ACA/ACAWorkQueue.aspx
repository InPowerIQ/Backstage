<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAWorkQueue.aspx.vb" Inherits="ACA_ACAWorkQueue" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
         [id$='lblStatus']
        {
            vertical-align:top !important;
        }
         [id$='lnkError']
        {
            vertical-align:top !important;
        }       
        
        .rbDecorated
        {
            width:60px;
        }
    </style>
</head>
<body>
    <form id="fmACAWorkQueue" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACAWorkQueue" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpACAWorkQueue" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramACAWorkQueue" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAWorkQueue">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAWorkQueue" LoadingPanelID="ralpACAWorkQueue" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbIRSPayees" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES", skipValidationFlag="N";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("imgIntFile") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkEmpData") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkPayData") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkBenData") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkDepData") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkManData") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("lnkExcelFile") >= 0)) {
                        args.set_enableAjax(false);
                    }
                    if ((args.get_eventTarget().indexOf("rbHiddenErrorExport") >= 0)) {
                        args.set_enableAjax(false);
                    }
                }

                function rgACAWorkQueue_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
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

                    var scrollArea = sender.GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (dataHeight < browserWinHeight - 200) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = browserWinHeight - 200 + "px";
                        }
                    }
                }

                function rgACAWorkQueue_OnCommand(sender, args) {
                    if (skipValidationFlag == "N") {
                        if (args.get_commandName() == "Update") {
                            var editItem = sender.get_editItems()[0];
                            if (editItem.getDataKeyValue("status") == "TRANSFERRED" && editItem.findControl("rcbStatus").get_value() == "CANCELLED") {
                                if (!confirm("The current request is 'TRANSFERRED' which will be changed to 'CANCELLED'. Are you sure you want to continue?")) {
                                    args.set_cancel(true);
                                    return false;
                                }
                                if (!confirm("This action will delete all the files and is not revertible. Are you sure you want to continue?")) {
                                    args.set_cancel(true);
                                    return false;
                                }
                            }
                            else if ((editItem.getDataKeyValue("status") == "SUBMITTED" || editItem.getDataKeyValue("status") == "LOCKED") && editItem.findControl("rcbStatus").get_value() == "TRANSFERRED") {
                                if (editItem.getDataKeyValue("admin_warning_flag") == "Y") {
                                    alert("Admin Warning(s) exist. Cannot transfer");
                                    args.set_cancel(true);
                                }
                                else if (editItem.getDataKeyValue("status_in_error") == "Y") {
                                    if (!confirm("There are warnings for this request. Are you sure you want to continue?"))
                                        args.set_cancel(true);
                                }
                                else {
                                    if (!confirm("The action is not revertible. Are you sure you want to continue?"))
                                        args.set_cancel(true);
                                }
                            }
                            else if (editItem.getDataKeyValue("status") == "VALID_WARN" && editItem.findControl("rcbStatus").get_value() == "SUBMITTED") {
                                if (!confirm("There are warnings for this request. Are you sure you want to continue?"))
                                    args.set_cancel(true);
                                else {
                                    BindErrorsGrid();
                                    $find("<%= rwErrors.ClientID %>").set_title("Warnings - Confirmation");
                                    document.getElementById("<%= tdConfirmWarning.ClientID %>").style.display = '';
                                    document.getElementById("<%= cbWarningOverride.ClientID %>").checked = false;
                                    args.set_cancel(true);
                                }
                            }
                        }
                        else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Update" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            if (sender.get_editItems().length != 0) {
                                alert("Please save or cancel the changes");
                                args.set_cancel(true);
                            }
                        }
                    }
                    skipValidationFlag = "N";
                }

                function rgStatusHistory_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 300) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = 320 + "px";
                        }
                    }                    
                }

//                function rgErrors_OnRowDataBound(sender, args) {
//                    var lnkAlertMess = args.get_item().findElement("lnkAlertMess");
//                    var lblAlertMess = args.get_item().findElement("lblAlertMess");

//                    if (args.get_item().get_dataItem().alert_message != null) {
//                        if (args.get_item().get_dataItem().alert_message.length > 28) {
//                            if (lnkAlertMess != null) {
//                                lnkAlertMess.innerHTML = args.get_dataItem()["alert_message"];
//                                lblAlertMess.style.display = "none"
//                                lnkAlertMess.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
//                                lnkAlertMess.style.display = ""
//                            }
//                        }
//                        else {
//                            if (lblAlertMess != null) {
//                                lblAlertMess.innerHTML = args.get_dataItem()["alert_message"];
//                                lnkAlertMess.style.display = "none"
//                                lblAlertMess.style.display = ""
//                            }
//                        }
//                    }
//                    else {
//                        lnkAlertMess.innerHTML = "";
//                        lblAlertMess.innerHTML = "";
//                    }
//                }

                function imgHistory_OnClientClick(sender, item_index) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    $find("<%= rgACAWorkQueue.ClientID %>").get_masterTableView().selectItem(item_index);
                    var aca_val_req_id = $find("<%= rgACAWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("ACA_VAL_REQ_ID");
                    PageMethods.GetStatusHistory(aca_val_req_id, GetStatusHistorySuccess, GetStatusHistoryFailure);
                    return false;
                }

                function GetStatusHistorySuccess(StatusHistList) {
                    var rgStatusHistory = $find("<%= rgStatusHistory.ClientID %>").get_masterTableView();
                    if (StatusHistList.length > 0) {
                        if (StatusHistList[0].ErrMsg == "SUCCESS") {
                            rgStatusHistory.set_dataSource(StatusHistList);
                            rgStatusHistory.dataBind();
                        }
                        else {
                            alert(StatusHistList[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGrid($find("<%= rgStatusHistory.ClientID %>"));
                    }
                    $find("<%= rwStatusHistory.ClientID %>").show();
                    rgStatusHistory_OnGridCreated($find("<%= rgStatusHistory.ClientID %>"), '');
                    $find("<%= rwStatusHistory.ClientID %>").set_title("Status History - " + $find("<%= rgACAWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("grp_num"));
                    $find("<%= rwStatusHistory.ClientID %>").set_height(document.getElementById("<%= tblStatHist.ClientID %>").clientHeight + 40);
                }

                function GetStatusHistoryFailure(result) {
                    alert(result.get_message());
                }

                function BindEmptyGrid(sender) {
                    sender.get_masterTableView().set_dataSource(new Array());
                    sender.get_masterTableView().dataBind();
                }

                function lnkError_OnClientClick(sender, item_index) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    $find("<%= rgACAWorkQueue.ClientID %>").get_masterTableView().selectItem(item_index);
                    if ($find("<%= rgErrors.ClientID %>").get_masterTableView().get_filterExpressions().get_count() != 0)
                        clearErrFilter();
                    else
                        BindErrorsGrid();
                    document.getElementById("<%= tdConfirmWarning.ClientID %>").style.display = 'none';
                    var status = sender.innerHTML;
                    if (status == "SUBMITTED" || status == "LOCKED" || status == "TRANSFERRED" || status == "CANCELLED")
                        document.getElementById("<%= tdUsername.ClientID %>").style.display = '';
                    else
                        document.getElementById("<%= tdUsername.ClientID %>").style.display = 'none';
                    $find("<%= rwErrors.ClientID %>").set_title("Error(s)/ Warning(s) - " + $find("<%= rgACAWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("grp_num"));
                    return false;
                }

                function BindErrorsGrid() {
                    var aca_val_req_id = $find("<%= rgACAWorkQueue.ClientID %>").get_selectedItems()[0].getDataKeyValue("ACA_VAL_REQ_ID");
                    masterTableView = $find("<%= rgErrors.ClientID %>").get_masterTableView();
                    $find("<%= ralpACAWorkQueue.ClientID %>").show("<%= tblErrors.ClientID %>");
                    PageMethods.GetErrors(aca_val_req_id, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetErrorsSuccess, GetErrorsFailure);
                }

                function GetErrorsSuccess(ErrorsList) {
                    var rgErrors = $find("<%= rgErrors.ClientID %>").get_masterTableView();
                    if (ErrorsList.length > 0) {
                        if (ErrorsList[0].ErrMsg == "SUCCESS") {
                            if (ErrorsList[0].warn_override_sign == null)
                                document.getElementById("<%= tdUsername.ClientID %>").style.display = 'none';
                            else
                                document.getElementById("<%= lblOverriddenUser.ClientID %>").innerHTML = ErrorsList[0].warn_override_sign;
                            masterTableView.set_virtualItemCount(ErrorsList[0].RowCount);
                            rgErrors.set_dataSource(ErrorsList);
                            rgErrors.dataBind();
                        }
                        else {
                            alert(ErrorsList[0].ErrMsg);
                        }
                    }
                    else {
                        masterTableView.set_virtualItemCount(0);
                        BindEmptyGrid($find("<%= rgErrors.ClientID %>"));
                    }
                    $find("<%= rwErrors.ClientID %>").show();
                    rgStatusHistory_OnGridCreated($find("<%= rgErrors.ClientID %>"), '');
                    $find("<%= rwErrors.ClientID %>").set_height(document.getElementById("<%= tblErrors.ClientID %>").clientHeight + 40);
                    $find("<%= ralpACAWorkQueue.ClientID %>").hide("<%= tblErrors.ClientID %>");
                }

                function GetErrorsFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpACAWorkQueue.ClientID %>").hide("<%= tblErrors.ClientID %>");
                }

                function ibAddNewRecord_Click(sender) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    if (document.getElementById("<%= hfCurrentYearID.ClientID %>").value != 0)
                        $find("<%= rcbRepYearManUpload.ClientID %>").findItemByValue(document.getElementById("<%= hfCurrentYearID.ClientID %>").value).select();
                    $find("<%= rcbGroup.ClientID %>").clearSelection();
                    $find("<%= rcbGroup.ClientID %>").clearItems();
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    $find("<%= rtbEmailId.ClientID %>").set_value("");
                    $find("<%= rauManualFile.ClientID %>").deleteFileInputAt(0);
                    $find("<%= rwManFileUpload.ClientID %>").set_title("Add Manual Request");
                    $find("<%= rwManFileUpload.ClientID %>").show();
                    $find("<%= rcbRepYearManUpload.ClientID %>").get_inputDomElement().focus();
                    return false;
                }

                function rauManualFile_OnClientFileUploadFailed(sender, args) {
                    alert(args.get_message());
                    args.set_handled(true);
                }

                function rbUploadManFile_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("valManualFile")) {
                        args.set_cancel(true);
                        return false;
                    }
                    args.set_cancel(true);
                    PageMethods.ValidateRequests(document.getElementById("<%= hfGrpID.ClientID %>").value, $find("<%= rcbRepYearManUpload.ClientID %>").get_value(), ValidateRequestsSuccess, ValidateRequestsFailure);
                }

                function ValidateRequestsSuccess(retMsg) {
                    var retMsg = retMsg.split("|");
                    if (retMsg[0] == "SUCCESS") {
                        if (retMsg[1] != "NO_REQ") {
                            if (retMsg[1] == "IRS") {
                                alert(retMsg[2]);
                            }
                            else if (retMsg[1] == "TRANSFERRED") {
                                if (confirm(retMsg[2])) {
                                    if (confirm(retMsg[3])) {
                                        $find("<%= rbUploadManFile.ClientID %>").click();
                                    }
                                }
                            }
                            else {
                                if (confirm(retMsg[1])) {
                                    $find("<%= rbUploadManFile.ClientID %>").click();
                                }
                            }
                        }
                        else {
                            $find("<%= rbUploadManFile.ClientID %>").click();
                        }
                    } else {
                        alert(retMsg[1]);
                    }
                }

                function ValidateRequestsFailure(retVal) {
                    alert(retVal.get_message());
                }

                function rbUploadCancel_OnClientClicking(sender, args) {
                    $find("<%= rwManFileUpload.ClientID %>").close();
                }

                function cvManualFile_ClientValidationFunction(sender, args) {
                    args.IsValid = false;
                    var rauManualFile = $find(sender.id.split("cvManualFile")[0] + "rauManualFile");
                    args.IsValid = rauManualFile.getUploadedFiles().length != 0;
                }

                function cvGroup_ClientValidationFunction(sender, args) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rauManualFile_OnClientFilesUploaded(sender, args) {
                    Page_ClientValidate("valManualFile");
                }

//                function lnkAlertMess_OnClientClick(sender) {
//                    var rgErrors = $find("<%= rgErrors.ClientID %>");
//                    rgErrors.get_masterTableView().clearSelectedItems();
//                    rgErrors.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
//                    var alertMess = rgErrors.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["alert_message"];
//                    $find("<%= rtbAlertMess.ClientID %>").set_value(alertMess);
//                    $find("<%= rwAlertMess.ClientID %>").show();
//                    return false;
//                }

                function lnkClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }

                function lnk_OnClientClick(sender, item_index) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    $find("<%= rgACAWorkQueue.ClientID %>").get_masterTableView().selectItem(item_index);
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var rtbGrpName = $find("<%= rtbGrpName.ClientID %>");
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        rtbGrpName.set_value(grpname);
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        $find("<%= rtbEmailId.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("email_id"));
                    }
                    Page_ClientValidate("valManualFile");
                }

                function rcbGroup_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        $find("<%= rtbEmailId.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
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

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() != null)
                        sender.set_text(sender.get_selectedItem().get_attributes().getAttribute("grpnum"));
                }

                function rgErrors_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        BindErrorsGrid();
                    }
                    args.set_cancel(true);
                }

                function ibExcelExport_OnClientClick(sender, args) {
                    $find("<%= rbHiddenErrorExport.ClientID %>").click();
                    return false;
                }

                function ibErrRefreshButton_OnClientClick(sender) {
                    BindErrorsGrid();
                    return false;
                }

                function lnkErrClearFilter_OnClientClick(sender) {
                    clearErrFilter();
                    return false;
                }

                function clearErrFilter() {
                    var grid = $find("<%= rgErrors.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var Source = $telerik.findControl(filterRow[0], "rcbSource");
                    var alert_type = $telerik.findControl(filterRow[0], "rcbAlertType");
                    var record_identifier = $telerik.findElement(filterRow[0], "record_identifier");
                    var column_name = $telerik.findElement(filterRow[0], "column_name");
                    var column_data = $telerik.findElement(filterRow[0], "column_data");
                    var alert_message = $telerik.findElement(filterRow[0], "alert_message");

                    grid.get_masterTableView().get_filterExpressions().clear();

                    if (record_identifier.value != "" || column_name.value != "" || column_data.value != "" || alert_message.value != "") {
                        BindErrorsGrid();
                    }

                    if (Source.get_value() != "All")
                        Source.findItemByText("All").select();
                    if (alert_type.get_value() != "All")
                        alert_type.findItemByText("All").select();
                    record_identifier.value = "";
                    column_name.value = "";
                    column_data.value = "";
                    alert_message.value = "";
                }

                function rcbRepYear_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        args.set_cancel(true);
                    }
                }

                function cbShowAll_Click(sender) {
                    if ($find("<%= rgACAWorkQueue.ClientID %>").get_editItems().length != 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    __doPostBack('<%= cbShowAll.ClientID %>', '');
                }

                function rbWarningConfirm_OnClientClicked(sender, args) {
                    if (document.getElementById("<%= cbWarningOverride.ClientID %>").checked == false)
                        alert("Please Override the warnings");
                    else {
                        skipValidationFlag = "Y";
                        $find("<%= rwErrors.ClientID %>").close();
                        var rgACAWorkQueue = $find("<%= rgACAWorkQueue.ClientID %>");
                        rgACAWorkQueue.get_masterTableView().fireCommand("Update", rgACAWorkQueue.get_editItems()[0].get_itemIndexHierarchical());
                    }
                }

                function rgACAWorkQueue_onkeydown(event) {
                    if (event.keyCode == 119) {
                        $find("<%= rbGetRecord.ClientID %>").click();
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAWorkQueue" runat="server" style="table-layout: fixed; width: 100%;">
            <tr>
                <td style="width: 200px;">
                    <asp:Label ID="lblRepYear" runat="server" Text="Reporting Year: "></asp:Label>
                    <telerik:RadComboBox ID="rcbRepYear" runat="server" DataSourceID="sdsReportingYear"
                        DataTextField="REPORT_YEAR" DataValueField="ACA_REP_YEAR_ID" Width="100px" AutoPostBack="true"
                        OnClientDropDownOpening="rcbRepYear_OnClientDropDownOpening">
                    </telerik:RadComboBox>
                    <asp:SqlDataSource ID="sdsReportingYear" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                            ary.aca_rep_year_id
                                            , ary.report_year                                            
                                       FROM 
                                            aca_reporting_year ary                                            
                                       ORDER BY
                                            ary.report_year desc"></asp:SqlDataSource>
                </td>
                <td style="width:100px;">
                    <asp:CheckBox ID="cbShowAll" runat="server" Text="Show all" AutoPostBack="true" OnClick="return cbShowAll_Click(this);" />
                </td>
                <td>
                    <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record/ F8" Width="100px">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="3">
                    <telerik:RadGrid ID="rgACAWorkQueue" runat="server" AllowFilteringByColumn="True"
                        AllowPaging="true" PageSize="15" AllowSorting="True" AutoGenerateColumns="False"
                        DataSourceID="sdsACAWorkQueue" GroupPanelPosition="Top" IsExporting="False" EnableLinqExpressions="false"
                        onkeydown="rgACAWorkQueue_onkeydown(event);">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4" />
                            <ClientEvents OnGridCreated="rgACAWorkQueue_OnGridCreated" OnCommand="rgACAWorkQueue_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" DataKeyNames="ACA_VAL_REQ_ID, allow_edit_flag, grp_id, grp_num, plan_b_count, status_in_error, status, source_type"
                            DataSourceID="sdsACAWorkQueue" EditMode="InPlace" ClientDataKeyNames="ACA_VAL_REQ_ID, grp_num, status, status_in_error, admin_warning_flag"
                            CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table id="tblCmdItemTemp" width="100%" runat="server">
                                    <tr>
                                        <td id="tdAddNewRecord" runat="server" style="width: 20px">
                                            <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                OnClientClick="return ibAddNewRecord_Click(this);" />
                                        </td>
                                        <td>
                                            <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Manual Request" OnClientClick="return ibAddNewRecord_Click(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    FilterControlWidth="110px" HeaderText="Group Num" SortExpression="GRP_NUM" UniqueName="GRP_NUM"
                                    AutoPostBackOnFilter="false" ReadOnly="True">
                                    <HeaderStyle Width="150px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="SOURCE_TYPE" FilterControlAltText="Filter SOURCE_TYPE column"
                                    AutoPostBackOnFilter="false" HeaderText="Source" SortExpression="SOURCE_TYPE"
                                    UniqueName="SOURCE_TYPE" ReadOnly="True" FilterControlWidth="80px">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSourceType" runat="server" Width="90px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SOURCE_TYPE").CurrentFilterValue %>'>                                           
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="RAW_DATA" Value="RAW_DATA" />
                                                <telerik:RadComboBoxItem runat="server" Text="MANUAL" Value="MANUAL" />
                                            </Items>
                                        </telerik:RadComboBox>                                        
                                    </FilterTemplate>
                                    <HeaderStyle Width="120px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="UPLOAD_DATE" DataType="System.DateTime" FilterControlAltText="Filter UPLOAD_DATE column"
                                    HeaderText="Upload Date" SortExpression="UPLOAD_DATE" UniqueName="UPLOAD_DATE"
                                    AutoPostBackOnFilter="false" DataFormatString="{0:MM-dd-yyyy}" ReadOnly="True"
                                    FilterControlWidth="70px">
                                    <ItemStyle HorizontalAlign="Center" />
                                    <HeaderStyle Width="110px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="FILE_TYPE" FilterControlAltText="Filter FILE_TYPE column"
                                    HeaderText="File Type" SortExpression="FILE_TYPE" UniqueName="FILE_TYPE" ReadOnly="True"
                                    AutoPostBackOnFilter="false" FilterControlWidth="60px">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbFileType" runat="server" Width="70px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FILE_TYPE").CurrentFilterValue %>'>                                            
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="EXCEL" Value="EXCEL" />
                                                <telerik:RadComboBoxItem runat="server" Text="TEXT" Value="TEXT" />
                                            </Items>
                                        </telerik:RadComboBox>                                        
                                    </FilterTemplate>
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    HeaderText="Current Status" SortExpression="STATUS" UniqueName="STATUS" FilterControlWidth="90px"
                                    AutoPostBackOnFilter="false">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbStatusFilter" runat="server" Width="110px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("STATUS").CurrentFilterValue %>'>                                            
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                <telerik:RadComboBoxItem runat="server" Text="ERROR" Value="ERROR" />
                                                <telerik:RadComboBoxItem runat="server" Text="VALID_WARN" Value="VALID_WARN" />
                                                <telerik:RadComboBoxItem runat="server" Text="VALID" Value="VALID" />
                                                <telerik:RadComboBoxItem runat="server" Text="SUBMITTED" Value="SUBMITTED" />
                                                <telerik:RadComboBoxItem runat="server" Text="LOCKED" Value="LOCKED" />
                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFERRED" Value="TRANSFERRED" />
                                                <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                            </Items>
                                        </telerik:RadComboBox>                                        
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbStatus" runat="server" SelectedValue='<%# Eval("STATUS") %>'
                                            Width="120px" TabIndex="1">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                <telerik:RadComboBoxItem runat="server" Text="ERROR" Value="ERROR" />
                                                <telerik:RadComboBoxItem runat="server" Text="VALID_WARN" Value="VALID_WARN" />
                                                <telerik:RadComboBoxItem runat="server" Text="VALID" Value="VALID" />
                                                <telerik:RadComboBoxItem runat="server" Text="SUBMITTED" Value="SUBMITTED" />
                                                <telerik:RadComboBoxItem runat="server" Text="LOCKED" Value="LOCKED" />
                                                <telerik:RadComboBoxItem runat="server" Text="TRANSFERRED" Value="TRANSFERRED" />
                                                <telerik:RadComboBoxItem runat="server" Text="CANCELLED" Value="CANCELLED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <%--<table>
                                            <tr>
                                                <td style="padding-top: 0px;">
                                                    <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("STATUS") %>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td style="padding-top: 0px;">
                                                    <asp:ImageButton ID="imgHistory" runat="server" ImageUrl="~/Picture/History.jpg"
                                                        Style="cursor: default" Height="15px" Width="15px" ToolTip="History" />
                                                </td>
                                            </tr>
                                        </table>--%>
                                        <asp:LinkButton ID="lnkError" runat="server" Text='<%# Eval("STATUS") %>' OnClick="lnk_OnClick"
                                            ForeColor="Red"></asp:LinkButton>
                                        <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("STATUS") %>' SkinID="NoBold"
                                            Style="vertical-align: top;"></asp:Label>
                                        <asp:ImageButton ID="imgHistory" runat="server" ImageUrl="~/Picture/History.jpg"
                                            Style="cursor: default" Height="17px" Width="17px" ToolTip="Status History" />
                                        <%--<asp:ImageButton ID="imgError" runat="server" ImageUrl="~/Picture/Error2.png"
                                            Style="cursor: default" Height="17px" Width="17px" ToolTip="Error" />--%>
                                    </ItemTemplate>
                                    <HeaderStyle Width="130px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" UniqueName="EditCommandColumn"
                                    AutoPostBackOnFilter="false">
                                    <HeaderStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridBoundColumn DataField="STATUS_DATE" DataType="System.DateTime" FilterControlAltText="Filter STATUS_DATE column"
                                    HeaderText="Status Date" SortExpression="STATUS_DATE" UniqueName="STATUS_DATE"
                                    AutoPostBackOnFilter="false" DataFormatString="{0:MM-dd-yyyy}" ReadOnly="True"
                                    FilterControlWidth="70px">
                                    <ItemStyle HorizontalAlign="Center" />
                                    <HeaderStyle Width="110px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="USER_NAME" FilterControlAltText="Filter USER_NAME column"
                                    HeaderText="User Name" SortExpression="USER_NAME" UniqueName="USER_NAME" AutoPostBackOnFilter="false">
                                    <ItemTemplate>
                                        <asp:Label ID="lblUserName" runat="server" Text='<%# Eval("USER_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="130px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    FilterControlWidth="160px" HeaderText="Group Name" SortExpression="NAME" UniqueName="NAME"
                                    AutoPostBackOnFilter="false" ReadOnly="True">
                                    <HeaderStyle Width="200px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn FilterControlAltText="Filter INTERFACE_FILE column" HeaderText="Interface File"
                                    AllowFiltering="false" SortExpression="INTERFACE_FILE" UniqueName="INTERFACE_FILE"
                                    FilterControlWidth="110px" AllowSorting="false">
                                    <ItemTemplate>                                        
                                        <asp:ImageButton ID="imgIntFile" runat="server" OnClick="imgIntFile_OnClick" ImageUrl="~/Picture/aca_download.png"
                                            Style="cursor: default" Height="17px" Width="17px" ToolTip="Download" />
                                    </ItemTemplate>
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MANUAL_FILE_NAME" FilterControlAltText="Filter MANUAL_FILE_NAME column"
                                    HeaderText="Manual File" SortExpression="MANUAL_FILE_NAME" UniqueName="MANUAL_FILE_NAME"
                                    AutoPostBackOnFilter="false" FilterControlWidth="210px">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkManData" runat="server" Text='<%# Eval("MANUAL_FILE_NAME") %>'
                                            OnClick="lnk_OnClick" ForeColor="Blue"></asp:LinkButton>                                        
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMPLOYMENT_FILE_NAME" FilterControlAltText="Filter EMPLOYMENT_FILE_NAME column"
                                    HeaderText="Employment File" SortExpression="EMPLOYMENT_FILE_NAME" UniqueName="EMPLOYMENT_FILE_NAME"
                                    AutoPostBackOnFilter="false" FilterControlWidth="210px">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkEmpData" runat="server" Text='<%# Eval("EMPLOYMENT_FILE_NAME") %>'
                                            OnClick="lnk_OnClick" ForeColor="Blue"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAYROLL_FILE_NAME" FilterControlAltText="Filter PAYROLL_FILE_NAME column"
                                    HeaderText="Payroll File" SortExpression="PAYROLL_FILE_NAME" UniqueName="PAYROLL_FILE_NAME"
                                    AutoPostBackOnFilter="false" FilterControlWidth="210px">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkPayData" runat="server" Text='<%# Eval("PAYROLL_FILE_NAME") %>'
                                            OnClick="lnk_OnClick" ForeColor="Blue"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BENEFITS_FILE_NAME" FilterControlAltText="Filter BENEFITS_FILE_NAME column"
                                    HeaderText="Benefits File" SortExpression="BENEFITS_FILE_NAME" UniqueName="BENEFITS_FILE_NAME"
                                    AutoPostBackOnFilter="false" FilterControlWidth="210px">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkBenData" runat="server" Text='<%# Eval("BENEFITS_FILE_NAME") %>'
                                            OnClick="lnk_OnClick" ForeColor="Blue"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEPENDENTS_FILE_NAME" FilterControlAltText="Filter DEPENDENTS_FILE_NAME column"
                                    HeaderText="Dependents File" SortExpression="DEPENDENTS_FILE_NAME" UniqueName="DEPENDENTS_FILE_NAME"
                                    AutoPostBackOnFilter="false" FilterControlWidth="210px">
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkDepData" runat="server" Text='<%# Eval("DEPENDENTS_FILE_NAME") %>'
                                            OnClick="lnk_OnClick" ForeColor="Blue"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EXCEL_FILE_NAME" FilterControlAltText="Filter EXCEL_FILE_NAME column"
                                    HeaderText="Excel File" SortExpression="EXCEL_FILE_NAME" UniqueName="EXCEL_FILE_NAME"
                                    AutoPostBackOnFilter="false" FilterControlWidth="210px"> 
                                    <ItemTemplate>
                                        <asp:LinkButton ID="lnkExcelFile" runat="server" Text='<%# Eval("EXCEL_FILE_NAME") %>'
                                            OnClick="lnk_OnClick" ForeColor="Blue"></asp:LinkButton>
                                    </ItemTemplate>
                                    <HeaderStyle Width="250px" />
                                    <ItemStyle VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="ACA_VAL_REQ_ID" FilterControlAltText="Filter ACA_VAL_REQ_ID column"
                                    FilterControlWidth="70px" HeaderText="Req ID" SortExpression="ACA_VAL_REQ_ID" UniqueName="ACA_VAL_REQ_ID"
                                    AutoPostBackOnFilter="false" ReadOnly="True">
                                    <HeaderStyle Width="100px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right"/>
                                </telerik:GridBoundColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                        </MasterTableView>
                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                        <ItemStyle VerticalAlign="Top" />
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsACAWorkQueue" runat="server" ProviderName="System.Data.OracleClient">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="rcbRepYear" PropertyName="SelectedValue" Name="P_ACA_REP_YEAR_ID" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <telerik:RadButton ID="rbHiddenErrorExport" runat="server" style="display:none;">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwManFileUpload" runat="server" Modal="true" Behaviors="Close,Move"
                        KeepInScreenBounds="true" Width="520px" Height="260px" VisibleStatusbar="false">
                        <ContentTemplate>
                            <telerik:RadAjaxPanel ID="rapManUpload" runat="server" LoadingPanelID="ralpACAWorkQueue">
                                <table width="100%" style="table-layout: fixed;">
                                    <tr style="vertical-align: top;">
                                        <td style="width: 90px;">
                                            <asp:Label ID="lblRepYearManUpload" runat="server" Text="Reporting Year:"></asp:Label>
                                        </td>
                                        <td style="width: 152px;">
                                            <telerik:RadComboBox ID="rcbRepYearManUpload" runat="server" DataSourceID="sdsReportingYear"
                                                TabIndex="1" DataTextField="REPORT_YEAR" DataValueField="ACA_REP_YEAR_ID" Width="100px"
                                                AutoPostBack="false">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRepYearMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td>
                                            <asp:Label ID="lblGroup" runat="server" Text="Group:"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                Width="150px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                TabIndex="2" DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                OnClientKeyPressing="rcbGroup_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" OnClientBlur="rcbGroup_OnClientBlur"
                                                OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                    <table>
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
                                                <WebServiceSettings Path="~/ACA/ACAWorkQueue.aspx" Method="GetGroups">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:HiddenField ID="hfGrpID" runat="server" Value="" />
                                            <asp:HiddenField ID="hfCurrentYearID" runat="server" Value="" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblGroupMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <telerik:RadTextBox ID="rtbGrpName" runat="server" Width="230px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td>
                                        </td>
                                        <td colspan="2">
                                            <asp:CustomValidator ID="cvGroup" runat="server" ClientValidationFunction="cvGroup_ClientValidationFunction"
                                                Display="Dynamic" ErrorMessage="Please select Group" ValidateEmptyText="true"
                                                ForeColor="Red" ValidationGroup="valManualFile">
                                            </asp:CustomValidator>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td style="width: 60px;">
                                            <asp:Label ID="lblFileName" runat="server" Text="File Name:"></asp:Label>
                                        </td>
                                        <td colspan="2">
                                            <telerik:RadAsyncUpload ID="rauManualFile" runat="server" MaxFileInputsCount="1"
                                                TabIndex="3" Width="400px" Height="20px" OnClientFileUploadFailed="rauManualFile_OnClientFileUploadFailed"
                                                OnClientFilesUploaded="rauManualFile_OnClientFilesUploaded" AllowedFileExtensions="txt">
                                            </telerik:RadAsyncUpload>                                           
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td>
                                        </td>
                                        <td colspan="2">
                                            <asp:CustomValidator ID="cvManualFile" runat="server" ClientValidationFunction="cvManualFile_ClientValidationFunction"
                                                Display="Dynamic" ErrorMessage="Please select File to Upload" ValidateEmptyText="true"
                                                ForeColor="Red" ValidationGroup="valManualFile">
                                            </asp:CustomValidator>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td style="width: 60px;">
                                            <asp:Label ID="lblEmailId" runat="server" Text="Email Id:"></asp:Label>
                                        </td>
                                        <td colspan="2" style="width: 230px;">
                                            <telerik:RadTextBox ID="rtbEmailId" runat="server" Width="395px" TabIndex="4" TextMode="MultiLine"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Height="50px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblEmailMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: top;">
                                        <td>
                                        </td>
                                        <td colspan="2">
                                            <asp:RequiredFieldValidator ID="rfvEmailId" runat="server" ControlToValidate="rtbEmailId"
                                                Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Email Id" ValidationGroup="valManualFile"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr style="vertical-align: middle; height: 30px;" align="center">
                                        <td colspan="3">
                                            <telerik:RadButton ID="rbUploadManFile" runat="server" Text="Save" OnClientClicking="rbUploadManFile_OnClientClicking"
                                                TabIndex="5" OnClick="rbUploadManFile_Click" ValidationGroup="valManualFile">
                                            </telerik:RadButton>                                            
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadAjaxPanel>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwStatusHistory" runat="server" Modal="true" Behaviors="Move,Close"
            KeepInScreenBounds="true" Width="490px" VisibleStatusbar="false">
            <ContentTemplate>
                <table id="tblStatHist" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgStatusHistory" runat="server" AutoGenerateColumns="false"
                                AllowSorting="false" Width="100%">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="function(){}" OnGridCreated="rgStatusHistory_OnGridCreated" />
                                </ClientSettings>
                                <MasterTableView>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" />
                                    <ItemStyle VerticalAlign="Top" />
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn HeaderText="Status" UniqueName="status" DataField="status"
                                            HeaderStyle-Width="130px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Status Date" UniqueName="status_date" DataField="status_date"
                                            HeaderStyle-Width="170px">
                                            <ItemStyle HorizontalAlign="Center" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="User Name" UniqueName="user_name" DataField="user_name"
                                            HeaderStyle-Width="150px">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwErrors" runat="server" Modal="true" Behaviors="Move,Close"
            KeepInScreenBounds="true" Width="940px" VisibleStatusbar="false">
            <ContentTemplate>
                <table id="tblErrors" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgErrors" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                                Width="100%" AllowFilteringByColumn="true" AllowPaging="true" PageSize="5">                                
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <Selecting AllowRowSelect="true" />
                                    <ClientEvents OnCommand="rgErrors_OnCommand" OnGridCreated="rgStatusHistory_OnGridCreated" />                                        
                                </ClientSettings>
                                <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top" TableLayout="Fixed">
                                    <CommandItemTemplate>
                                        <table id="tblErrCmdItemTemp" width="100%" runat="server" >
                                            <tr>
                                                <td>
                                                </td>
                                                <td style="width: 70px" align="right">
                                                    <asp:LinkButton ID="lnkErrClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                        OnClientClick="return lnkErrClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                </td>
                                                <td style="width: 20px" align="right">
                                                    <asp:ImageButton ID="ibExcelExport" runat="server" ToolTip="Export To Excel" ImageUrl="~\Picture\ExportToExcel.gif"
                                                        OnClientClick="return ibExcelExport_OnClientClick(this)" />
                                                </td>
                                                <td style="width: 20px" align="right">
                                                    <asp:ImageButton ID="ibErrRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                        OnClientClick="return ibErrRefreshButton_OnClientClick(this)" />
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
                                        <telerik:GridBoundColumn HeaderText="Alert Type" UniqueName="alert_type" DataField="alert_type"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="45px" AutoPostBackOnFilter="true">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbAlertType" runat="server" Width="75px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("alert_type").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbAlertType_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="ERROR" Value="ERROR" />
                                                        <telerik:RadComboBoxItem runat="server" Text="WARNING" Value="WARNING" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbAlertTyp" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbAlertType_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("alert_type", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("alert_type", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="85px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Source" UniqueName="Source" DataField="Source"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="90px" AutoPostBackOnFilter="true">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbSource" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Source").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbSource_OnClientSelectedIndexChanged">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SYSTEM" Value="SYSTEM" />
                                                        <telerik:RadComboBoxItem runat="server" Text="ADMIN" Value="ADMIN" />
                                                        <telerik:RadComboBoxItem runat="server" Text="CALCULATION" Value="CALCULATION" />
                                                        <telerik:RadComboBoxItem runat="server" Text="SUMMARY" Value="SUMMARY" />
                                                        <telerik:RadComboBoxItem runat="server" Text="MANUAL" Value="MANUAL" />
                                                        <telerik:RadComboBoxItem runat="server" Text="EMPLOYMENT" Value="EMPLOYMENT" />
                                                        <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                        <telerik:RadComboBoxItem runat="server" Text="BENEFITS" Value="BENEFITS" />
                                                        <telerik:RadComboBoxItem runat="server" Text="DEPENDENTS" Value="DEPENDENTS" />                                                                                                                
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbSource" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbSource_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("Source", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("Source", args.get_item().get_value(), "EqualTo");
                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="115px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridBoundColumn>                                        
                                        <telerik:GridBoundColumn HeaderText="Identifier" UniqueName="record_identifier" DataField="record_identifier"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="90px" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Column Name" UniqueName="column_name" DataField="column_name"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="90px" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="130px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Column Data" UniqueName="column_data" DataField="column_data"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="120px" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="160px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridBoundColumn> 
                                        <telerik:GridBoundColumn HeaderText="Alert Message" UniqueName="alert_message" DataField="alert_message"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="200px" AutoPostBackOnFilter="true">
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="240px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="true" />
                                        </telerik:GridBoundColumn>                                       
                                        <%--<telerik:GridTemplateColumn DataField="alert_message" FilterControlAltText="Filter AlertMess column"
                                            CurrentFilterFunction="StartsWith" FilterControlWidth="200px" HeaderText="Alert Message"
                                            UniqueName="alert_message" AutoPostBackOnFilter="true" SortExpression="alert_message">
                                            <ItemTemplate>
                                                <asp:LinkButton ID="lnkAlertMess" runat="server" ForeColor="Blue" OnClientClick="return lnkAlertMess_OnClientClick(this);">
                                                </asp:LinkButton>
                                                <asp:Label ID="lblAlertMess" runat="server" SkinID="NoBold"></asp:Label>
                                            </ItemTemplate>                                           
                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Wrap="true" Width="240px" />
                                            <ItemStyle VerticalAlign="Top" Wrap="false" />
                                        </telerik:GridTemplateColumn>--%>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                    <tr>
                        <td id="tdConfirmWarning" align="center">
                            <asp:CheckBox ID="cbWarningOverride" runat="server" Text="Override all the warnings" />                       
                            <telerik:RadButton ID="rbWarningConfirm" runat="server" Text="Proceed" OnClientClicked="rbWarningConfirm_OnClientClicked" AutoPostBack="false"></telerik:RadButton>
                        </td>
                    </tr>
                    <tr id="tdUsername" align="center">
                        <td>
                            <asp:Label ID="lblOverridden" runat="server" Text="Warning(s) overridden by: "></asp:Label>
                            <asp:Label ID="lblOverriddenUser" runat="server" Text="" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>        
        <telerik:RadWindow ID="rwAlertMess" runat="server" Title="Alert Message" Width="600px"
            Modal="true" Height="200px" VisibleStatusbar="false" Behaviors="Close,Resize,Move">
            <ContentTemplate>
                <telerik:RadTextBox ID="rtbAlertMess" ReadOnly="true" runat="server" TextMode="MultiLine"
                    Width="575px" Height="150px" onkeydown="PreventBackSpaceTemp(this, event);">
                </telerik:RadTextBox>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
