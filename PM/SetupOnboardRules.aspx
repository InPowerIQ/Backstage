<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupOnboardRules.aspx.vb"
    Inherits="PM_SetupOnboardRules" %>

    <%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmOnboardRules" runat="server">
    <telerik:RadScriptManager ID="rsmOnboardRules" runat="server" EnablePageMethods="true">
            <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpRules" runat="server">
    </telerik:RadAjaxLoadingPanel>
     <telerik:RadAjaxManager ID="ramRules" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpRules" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbRules" runat="server">
        <script type="text/javascript" language="javascript">
            var mode, ajaxFlag = "N";
            var alertFlag = "YES";
            var DependencyPanel = false;
            var Entity = "";
            var inserFlag = 'Y';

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
                $find("<%= rgProcess.ClientID %>").get_masterTableView().hideFilterItem();
                $find("<%= rgTask.ClientID %>").get_masterTableView().hideFilterItem();
                $find("<%= rgResponse.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgProcess.ClientID %>").get_element(), "lnkProcessClearFilter").style.display = "none";
                $telerik.findElement($find("<%= rgTask.ClientID %>").get_element(), "lnkTaskClearFilter").style.display = "none";
                $telerik.findElement($find("<%= rgResponse.ClientID %>").get_element(), "lnkResponseClearFilter").style.display = "none";
                $find("<%= rgProcDependencies.ClientID %>").get_masterTableView().hideFilterItem();
                $find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().hideFilterItem();
                $telerik.findElement($find("<%= rgProcDependencies.ClientID %>").get_element(), "lnkProcDependencyClearFilter").style.display = "none";
                $telerik.findElement($find("<%= rgTaskDependencies.ClientID %>").get_element(), "lnkTaskDependencyClearFilter").style.display = "none";
                $telerik.findElement($find("<%= rgProcess.ClientID %>").get_element(), "rbViewDependencies").style.display = "";
                BindProcess();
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
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function OnClientDropDownOpening(sender, args) {
                sender.get_items().clear();
                sender.requestItems();
            }

            function rgProcess_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;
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
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if ($telerik.findElement($find("<%= rgProcess.ClientID%>").get_element(), "lnkProcessShowFilter").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight - 30;
                    decidedHt = browserWinHeight * 0.205;
                }
                else {
                    decidedHt = browserWinHeight - 35;
                    decidedHt = decidedHt * 0.169;
                }

                if (decidedHt < 50)
                    decidedHt = 50;

                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgProcess.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgProcess.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgProcess.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgProcess.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }


            function rgTask_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;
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
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if ($telerik.findElement($find("<%= rgTask.ClientID%>").get_element(), "lnkTaskShowFilter").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight - 30;
                    decidedHt = browserWinHeight * 0.205;
                }
                else {
                    decidedHt = browserWinHeight - 35;
                    decidedHt = decidedHt * 0.169;
                }

                if (decidedHt < 50)
                    decidedHt = 50;

                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgTask.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgTask.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgTask.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgTask.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function rgResponse_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;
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
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if ($telerik.findElement($find("<%= rgResponse.ClientID%>").get_element(), "lnkResponseShowFilter").innerHTML == "Show Filter") {
                    decidedHt = browserWinHeight - 25;
                    decidedHt = browserWinHeight * 0.215;
                }
                else {
                    decidedHt = browserWinHeight - 30;
                    decidedHt = decidedHt * 0.17;
                }

                if (decidedHt < 50)
                    decidedHt = 50;

                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgResponse.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgResponse.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgResponse.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgResponse.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }

            function BindEmptyProcess(sender, args) {
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                rgProcess.clearSelectedItems();
                rgProcess.set_dataSource(new Array());
                rgProcess.dataBind();
                rgProcess_OnGridCreated($find("<%= rgProcess.ClientID%>"), '');
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
            }

            function BindEmptyTask(sender, args) {
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                rgTask.clearSelectedItems();
                rgTask.set_dataSource(new Array());
                rgTask.dataBind();
                rgTask_OnGridCreated($find("<%= rgTask.ClientID%>"), '');
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
            }

            function BindEmptyResponse(sender, args) {
                var rgResponse = $find("<%= rgResponse.ClientID %>").get_masterTableView();
                rgResponse.clearSelectedItems();
                rgResponse.set_dataSource(new Array());
                rgResponse.dataBind();
                rgResponse_OnGridCreated($find("<%= rgResponse.ClientID%>"), '');
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
            }

            function BindEmptyDependencies(sender, args) {
                var rgDependency = $find("<%= rgDependency.ClientID %>").get_masterTableView();
                rgDependency.set_dataSource(new Array());
                rgDependency.dataBind();
                rgDependency_OnGridCreated($find("<%= rgDependency.ClientID%>"), '');
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
            }

            function BindEmptyProcessDependencies() {
                var rgProcessDependency = $find("<%= rgProcessDependency.ClientID %>").get_masterTableView();
                rgProcessDependency.set_dataSource(new Array());
                rgProcessDependency.dataBind();
                rgProcessDependency_OnGridCreated($find("<%= rgProcessDependency.ClientID%>"), '');
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
            }

            function lnkProcessShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgProcess.ClientID%>").get_masterTableView().showFilterItem();
                    $telerik.findElement($find("rgProcess").get_element(), "rbViewDependencies").style.display = "";
                    sender.innerHTML = "Hide Filter";
                    rgProcess_OnGridCreated($find("<%= rgProcess.ClientID%>"), '');
                    $telerik.findElement($find("<%= rgProcess.ClientID%>").get_element(), "lnkProcessClearFilter").style.display = "";

                }
                else {
                    $find("<%= rgProcess.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgProcess.ClientID%>").get_element(), "lnkProcessClearFilter").style.display = "none";
                    $telerik.findElement($find("rgProcess").get_element(), "rbViewDependencies").style.display = "";
                    clearProcees();
                }
                return false;
            }

            function lnkTaskShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgTask.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    rgTask_OnGridCreated($find("<%= rgTask.ClientID%>"), '');
                    $telerik.findElement($find("<%= rgTask.ClientID%>").get_element(), "lnkTaskClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgTask.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgTask.ClientID%>").get_element(), "lnkTaskClearFilter").style.display = "none";
                    clearTask();
                }
                return false;
            }

            function lnkResponseShowFilter_OnClientClick(sender) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgResponse.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    rgResponse_OnGridCreated($find("<%= rgResponse.ClientID%>"), '');
                    $telerik.findElement($find("<%= rgResponse.ClientID%>").get_element(), "lnkResponseClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgResponse.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgResponse.ClientID%>").get_element(), "lnkResponseClearFilter").style.display = "none";
                    clearResponse();
                }
                return false;
            }

            function lnkProcessClearFilter_OnClientClick(sender) {
                clearProcees();
                return false;
            }

            function lnkTaskClearFilter_OnClientClick(sender) {
                clearTask();
                return false;
            }

            function lnkResponseClearFilter_OnClientClick(sender) {
                clearResponse();
                return false;
            }

            function clearProcees() {
                var rgProcess = $find("<%= rgProcess.ClientID %>");
                var filterRow = $telerik.$(rgProcess.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "process_code").value = "";
                $telerik.findElement(filterRow[0], "process_desc").value = "";
                $telerik.findElement(filterRow[0], "entity_type").value = "";
                $telerik.findControl(filterRow[0], "rcbActiveFlag").set_text("All");
                rgProcess.get_masterTableView().get_filterExpressions().clear();
                rgProcess.get_masterTableView().clearSelectedItems();
                BindProcess();
            }

            function clearTask() {
                var rgTask = $find("<%= rgTask.ClientID %>");
                var filterRow = $telerik.$(rgTask.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "task_code").value = "";
                $telerik.findElement(filterRow[0], "task_desc").value = "";
                $telerik.findElement(filterRow[0], "role_description").value = "";
                $telerik.findElement(filterRow[0], "wf_carr_name").value = "";
                $telerik.findElement(filterRow[0], "db_column").value = "";
                $telerik.findControl(filterRow[0], "rcbTaskActiveFlag").set_text("All");
                rgTask.get_masterTableView().get_filterExpressions().clear();
                rgTask.get_masterTableView().clearSelectedItems();
                BindTask();
            }

            function clearResponse() {
                var rgResponse = $find("<%= rgResponse.ClientID %>");
                var filterRow = $telerik.$(rgResponse.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "response_desc").value = "";
                $telerik.findElement(filterRow[0], "next_process").value = "";
                $telerik.findElement(filterRow[0], "next_task").value = "";
                $telerik.findElement(filterRow[0], "followup_days").value = "";
                $telerik.findControl(filterRow[0], "rcbResponseFlag").set_text("All");
                rgResponse.get_masterTableView().get_filterExpressions().clear();
                rgResponse.get_masterTableView().clearSelectedItems();
                BindResponse();
            }

            function imgProcessRefresh_OnClientClick(sender) {
                document.getElementById("<%= hfProcessId.ClientID %>").value = "";
                BindProcess();
                return false;
            }

            function imgTaskRefresh_OnClientClick(sender) {
                BindTask();
                return false;
            }

            function imgResponseRefresh_OnClientClick(sender) {
                BindResponse();
                return false;
            }

            // Process Grid and Window //

            function BindProcess() {
                $find("<%= ralpRules.ClientID  %>").show("<%= tblRules.ClientID %>");
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                PageMethods.GetProcess(rgProcess.get_sortExpressions().toString(), rgProcess.get_filterExpressions().toList(), GetProcessSuccess, GetProcessFailure);
                return false;
            }

            function GetProcessSuccess(result) {
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgProcess.set_dataSource(result);
                        rgProcess.clearSelectedItems();
                        rgProcess.dataBind();
                        rgProcess_OnGridCreated($find("<%= rgProcess.ClientID %>"), '');
                        if (rgProcess.get_selectedItems().length == 0) {
                            rgProcess.selectItem(rgProcess.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyProcess();
                    BindEmptyTask();
                    BindEmptyResponse();
                    BindEmptyProcDependencies();
                    BindEmptyTaskDependencies();
                    $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                    return false;
                }
            }

            function rcbEntity_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                sender.set_text("");
                $find("<%= rcbEntity.ClientID%>").clearItems();
                $find("<%= rcbEntity.ClientID%>").clearSelection();
                }
             }

            function GetProcessFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }

            function rgProcess_OnRowDataBound(sender, args) {
                ajaxFlag = "Y";
                if (document.getElementById("<%= hfSelectedProcessId.ClientID %>").value != "") {
                    if (document.getElementById("<%= hfSelectedProcessId.ClientID %>").value == args.get_item().get_dataItem().wf_process_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                else {
                    if (document.getElementById("<%= hfProcessId.ClientID %>").value == args.get_item().get_dataItem().wf_process_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                var cbActive = args.get_item().findElement("cbActive");
                if (args.get_item().get_dataItem().active_flag == "Y")
                    cbActive.checked = true;
                else
                    cbActive.checked = false;

                if (args.get_item().findElement("imgProcessDependent") != null)
                    args.get_item().findElement("imgProcessDependent").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            }

            function rgProcess_OnRowSelected(sender, args) {
                BindProcDependencies();
            }

            function imgProcess_OnClientClick(sender) {
                document.getElementById("<%= hfProcessId.ClientID %>").value = "";
                document.getElementById("<%= lblProcessValidation.ClientID %>").style.display = "none";
                $find("<%= rwProcess.ClientID %>").set_height("275px");                
                $find("<%= rgProcessDependency.ClientID %>").get_element().style.display = "none";
                var rfvProcessCode = document.getElementById($find("<%= rtbProcessCode.ClientID%>").get_id().replace("rtbProcessCode", "rfvProcessCode"));
                var rfvProcessDesc = document.getElementById($find("<%= rtbProcessDesc.ClientID%>").get_id().replace("rtbProcessDesc", "rfvProcessDesc"));
                var rfvEntity = document.getElementById($find("<%= rcbEntity.ClientID%>").get_id().replace("rcbEntity", "rfvEntity"));
                var rfvDispSeq = document.getElementById($find("<%= rntbDisplaySeq.ClientID%>").get_id().replace("rntbDisplaySeq", "rfvDispSeq"));
                ValidatorEnable(rfvProcessCode, false);
                ValidatorEnable(rfvProcessDesc, false);
                ValidatorEnable(rfvEntity, false);
                ValidatorEnable(rfvDispSeq, false);
                $find("<%= rwProcess.ClientID %>").show();
                $find("<%= rcbEntity.ClientID %>").enable();
                $find("<%= rtbProcessCode.ClientID %>").enable();
                $find("<%= rwProcess.ClientID %>").set_title("Add Process");
                $find("<%= rtbProcessCode.ClientID %>").focus();
                document.getElementById("<%= cbProcessActive.ClientID %>").disabled = false;
                document.getElementById("<%= cbProcessActive.ClientID %>").checked = true;
                return false;
            }

            function rgProcess_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindProcess();
                }

                if (args.get_commandName() == "Edit") {
                    $find("<%= rgProcessDependency.ClientID %>").get_element().style.display = "";
                    $find("<%= rwProcess.ClientID %>").set_height("410px");
                    $find("<%= rwProcess.ClientID %>").set_modal(true);                    
                    $find("<%= rgProcess.ClientID %>").get_masterTableView().selectItem($find("<%= rgProcess.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    BindProcessDependencies();
                    document.getElementById("<%= hfProcessId.ClientID %>").value = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_process_id"];
                    $find("<%= rtbProcessCode.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("process_code"));
                    $find("<%= rtbProcessDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("process_desc"));
                    $find("<%= rntbDisplaySeq.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq"));
                    $find("<%= rcbEntity.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("entity_type"));
                    $find("<%= rwProcess.ClientID %>").show(); 
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("editable_flag") == "N") {
                        $find("<%= rcbEntity.ClientID %>").disable();
                        $find("<%= rtbProcessCode.ClientID %>").disable();
                        $find("<%= rntbDisplaySeq.ClientID %>").focus();
                        document.getElementById("<%= lblProcessValidation.ClientID %>").style.display = "";
                    }
                    else {
                        $find("<%= rcbEntity.ClientID %>").enable();
                        $find("<%= rtbProcessCode.ClientID %>").enable();
                        $find("<%= rtbProcessCode.ClientID %>").focus();
                        document.getElementById("<%= lblProcessValidation.ClientID %>").style.display = "none";
                    }
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("active_flag") == "Y")
                        document.getElementById("<%= cbProcessActive.ClientID %>").checked = true
                    else
                        document.getElementById("<%= cbProcessActive.ClientID %>").checked = false;
                    $find("<%= rwProcess.ClientID %>").set_title("Edit Process : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("process_code"));
                    //$find("<%= rwProcess.ClientID %>").show();
                }
                if (args.get_commandName() == "Delete") {
                    $find("<%= rgProcess.ClientID %>").get_masterTableView().selectItem($find("<%= rgProcess.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    var rtbProcessCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("process_code");
                    var ProcessId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_process_id");
                    mode = "DELETE";
                    if (confirm("Are you sure you want to delete the Process - " + rtbProcessCode + "?")) {
                        PageMethods.ProcessSave(mode, "", "", "", "", "", ProcessId, ProcessSaveSuccess, ProcessSaveFailure);
                    }
                }
            }

            function cbProcessActive_OnClick(sender, args) {
                var cbProcessActive = document.getElementById("<%= cbProcessActive.ClientID %>");

                if (cbProcessActive.checked == false) {
                    if ($find("<%= rgProcessDependency.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        alert("You cannot uncheck since there are dependencies");
                        cbProcessActive.checked = true;
                    }
                    else {
                        cbProcessActive.checked = false;
                    }
                }
            }

            function rgProcessDependency_OnCommand(sender, args) { }

            function BindProcessDependencies() {
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                var ProcessId = rgProcess.get_selectedItems()[0].getDataKeyValue("wf_process_id");
                var TaskId = "";
                PageMethods.GetProcessDependencies(ProcessId, TaskId, GetProcessDependenciesSuccess, GetProcessDependenciesFailure);
                return false;
            }

            function GetProcessDependenciesSuccess(result) {
                var rgProcessDependency = $find("<%= rgProcessDependency.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgProcessDependency.set_dataSource(result);
                        rgProcessDependency.clearSelectedItems();
                        rgProcessDependency.dataBind();
                        rgProcessDependency_OnGridCreated($find("<%= rgProcessDependency.ClientID %>"), '');
                        if (rgProcessDependency.get_selectedItems().length == 0)
                            rgProcessDependency.selectItem(rgProcessDependency.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyProcessDependencies();
                    $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                    return false;
                }
            }

            function GetProcessDependenciesFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }

            function rbProcessSave_OnClientClicked(sender, args) {
                var rfvProcessCode = document.getElementById($find("<%= rtbProcessCode.ClientID%>").get_id().replace("rtbProcessCode", "rfvProcessCode"));
                var rfvProcessDesc = document.getElementById($find("<%= rtbProcessDesc.ClientID%>").get_id().replace("rtbProcessDesc", "rfvProcessDesc"));
                var rfvEntity = document.getElementById($find("<%= rcbEntity.ClientID%>").get_id().replace("rcbEntity", "rfvEntity"));
                var rfvDispSeq = document.getElementById($find("<%= rntbDisplaySeq.ClientID%>").get_id().replace("rntbDisplaySeq", "rfvDispSeq"));
                if ($find("<%= rtbProcessCode.ClientID %>").get_value() == "" || $find("<%= rtbProcessDesc.ClientID %>").get_value() == "" || $find("<%= rcbEntity.ClientID %>").get_text() == "" || $find("<%= rntbDisplaySeq.ClientID %>").get_value() == "") {
                    ValidatorEnable(rfvProcessCode, true);
                    ValidatorEnable(rfvProcessDesc, true);
                    ValidatorEnable(rfvEntity, true);
                    ValidatorEnable(rfvDispSeq, true);

                }
                else {
                    ValidatorEnable(rfvProcessCode, false);
                    ValidatorEnable(rfvProcessDesc, false);
                    ValidatorEnable(rfvEntity, false);
                    ValidatorEnable(rfvDispSeq, false);
                    $find("<%= ralpRules.ClientID%>").show("<%= tblRules.ClientID%>");
                    ajaxFlag = "Y";
                    var rtbProcessCode = $find("<%= rtbProcessCode.ClientID %>").get_value();
                    var rtbProcessDesc = $find("<%= rtbProcessDesc.ClientID %>").get_value();
                    var rcbEntity = $find("<%= rcbEntity.ClientID %>").get_text();
                    var rntbDisplaySeq = $find("<% =rntbDisplaySeq.ClientID %>").get_value();
                    var cbProcessActive = "Y";
                    if (document.getElementById("<%= cbProcessActive.ClientID %>").checked == false)
                        cbProcessActive = "N";
                    if (document.getElementById("<%= hfProcessId.ClientID %>").value == "")
                        mode = "INSERT";
                    else
                        mode = "UPDATE";
                    PageMethods.ProcessSave(mode, rtbProcessCode.trim(), rtbProcessDesc.trim(), rcbEntity, cbProcessActive, rntbDisplaySeq, document.getElementById("<%= hfProcessId.ClientID %>").value, ProcessSaveSuccess, ProcessSaveFailure);
                }
            }

            function ProcessSaveSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
                    if (mode != "DELETE")
                        document.getElementById("<%= hfProcessId.ClientID %>").value = result.split("|")[1];
                    else
                        document.getElementById("<%= hfProcessId.ClientID %>").value = "";
                    $find("<%= rwProcess.ClientID %>").close();
                    BindProcess();
                }
                else {
                    if (result.split("|")[1] == "REF_EXISTS") {
                        alert('Process cannot be deleted since it is used.');
                        $find("<%= rtbProcessCode.ClientID %>").focus();
                    }
                    else if (result.split("|")[1] == "DUPLICATE_PROCESS") {
                        alert('Process already exists.');
                        $find("<%= rtbProcessCode.ClientID %>").focus();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
                }
            }

            function ProcessSaveFailure(result) {
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
                $find("<%= rwProcess.ClientID %>").close();
                alert(result.get_message());
            }

            function rbProcessCancel_OnClientClicked(sender, args) {
                $find("<%= rwProcess.ClientID %>").close();
            }

            function rwProcess_OnClientClose(sender, args) {
                mode = "";
                $find("<%= rtbProcessCode.ClientID %>").set_value("");
                $find("<%= rtbProcessDesc.ClientID %>").set_value("");
                $find("<%= rntbDisplaySeq.ClientID %>").set_value("");
                $find("<%= rcbEntity.ClientID %>").set_text("");
                document.getElementById("<%= cbProcessActive.ClientID %>").checked = false;
                return false;
            }

            // Task Grid and Window //

            function BindTask() {
                if (ajaxFlag == "N") {
                    $find("<%= ralpRules.ClientID  %>").show("<%= tblRules.ClientID %>");
                }
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                if (rgProcess.get_dataItems().length != 0) {
                 var ProcessId = $find("<%= rgProcess.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                PageMethods.GetTask(rgTask.get_sortExpressions().toString(), rgTask.get_filterExpressions().toList(), ProcessId, GetTaskSuccess, GetTaskFailure);
            }
            else {
                BindEmptyProcDependencies();
                BindEmptyTask();
                BindEmptyTaskDependencies();
                BindEmptyResponse();
            }
                return false;
            }

            function GetTaskSuccess(result) {
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgTask.set_dataSource(result);
                        rgTask.clearSelectedItems();
                        rgTask.dataBind();
                        rgTask_OnGridCreated($find("<%= rgTask.ClientID %>"), '');
                        if (rgTask.get_selectedItems().length == 0)
                            rgTask.selectItem(rgTask.get_dataItems()[0].get_element());
                    }
                    else {
                        $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyTask();
                    BindEmptyTaskDependencies();
                    BindEmptyResponse();
                    ajaxFlag = "N";
                    $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                    return false;
                }

            }

            function GetTaskFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }

            function rgTask_OnRowDataBound(sender, args) {
                ajaxFlag = "Y";
                if (document.getElementById("<%= hfTaskId.ClientID %>").value == args.get_item().get_dataItem().wf_task_id) {
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
                }
                var cbTaskActive = args.get_item().findElement("cbTaskActive");
                if (args.get_item().get_dataItem().active_flag == "Y")
                    cbTaskActive.checked = true;
                else
                    cbTaskActive.checked = false;

                if (args.get_item().findElement("imgTaskDependent") != null)
                    args.get_item().findElement("imgTaskDependent").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
            }

            function rgTask_OnRowSelected(sender, args) {
                BindTaskDependencies();
            }

            function imgTask_OnClientClick(sender) {
                if ($find("<%= rgProcess.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select Process");
                    return false;
                }
                var process_code;
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                process_code = rgProcess.get_selectedItems()[0].get_dataItem(0).process_code;
                var process_desc = rgProcess.get_selectedItems()[0].get_dataItem(0).process_desc;
                var entity_type = rgProcess.get_selectedItems()[0].get_dataItem(0).entity_type;
                $find("<%= rtbTaskProcess.ClientID %>").set_value(process_desc);
                BindEmptyDependencies();
                $find("rwTask_C_rgDependency").get_element().style.display = "none";
                document.getElementById("<%= lblTaskValidation.ClientID %>").style.display = "none";
                document.getElementById("<%= hfTaskId.ClientID %>").value = "";
                var rfvTaskCode = document.getElementById($find("<%= rtbTaskCode.ClientID%>").get_id().replace("rtbTaskCode", "rfvTaskCode"));
                var rfvTaskDesc = document.getElementById($find("<%= rtbTaskDesc.ClientID%>").get_id().replace("rtbTaskDesc", "rfvTaskDesc"));
                var rfvTaskRole = document.getElementById($find("<%= rcbRole.ClientID%>").get_id().replace("rcbRole", "rfvTaskRole"));
                var rfvDashboardColumn = document.getElementById($find("<%= rcbDashboardColumn.ClientID%>").get_id().replace("rcbDashboardColumn", "rfvDashboardColumn"));
                var rfvTaskSeq = document.getElementById($find("<%= rntbTaskSeq.ClientID%>").get_id().replace("rntbTaskSeq", "rfvTaskSeq"));
                ValidatorEnable(rfvTaskCode, false);
                ValidatorEnable(rfvTaskDesc, false);
                ValidatorEnable(rfvTaskRole, false);
                ValidatorEnable(rfvDashboardColumn, false);
                ValidatorEnable(rfvTaskSeq, false);
                $find("<% =rwTask.ClientID %>").show();
                document.getElementById("<%= cbActiveTask.ClientID %>").disabled = false;
                $find("<%= rwTask.ClientID %>").set_height("380px");
                //$find("<%= rwTask.ClientID %>").set_width("680px");
                $find("<%= rtbTaskCode.ClientID %>").enable();
                $find("<%= rcbRole.ClientID %>").enable();
                $find("<%= rcbCarrier.ClientID %>").enable();
                $find("<%= rtbTaskCode.ClientID %>").focus();
                $find("<%= rcbDashboardColumn.ClientID %>").enable();
                $find("<%= rcbDashboardColumn.ClientID %>").set_text("Report Description");
                $find("<%= rcbDashboardColumn.ClientID %>").set_value("REPORT_DESC");
                document.getElementById("<%= cbActiveTask.ClientID %>").checked = true;
                $find("<%= rwTask.ClientID %>").set_title("Add Task for Entity: " + entity_type + " / " + " Process code: " + process_code);
                return false;
            }

            function rgTask_OnCommand(sender, args) {
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindTask();
                }
                if (args.get_commandName() == "Edit") {
                    var process_code = rgProcess.get_selectedItems()[0].get_dataItem(0).process_code;
                    var entity_type = rgProcess.get_selectedItems()[0].get_dataItem(0).entity_type;
                    $find("<%= rwTask.ClientID %>").set_height("490px");
                    $find("<%= rwTask.ClientID %>").set_modal(true);
                    $find("<%= rgDependency.ClientID %>").get_element().style.display = "";
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    BindDependency();
                    var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                    var process_desc = rgProcess.get_selectedItems()[0].get_dataItem(0).process_desc;
                    $find("<%= rtbTaskProcess.ClientID %>").set_value(process_desc);
                    document.getElementById("<%= hfTaskId.ClientID %>").value = $find("<%= rgTask.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_task_id"];
                    $find("<%= rtbTaskCode.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("task_code"));
                    $find("<%= rntbTaskSeq.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq"));
                    $find("<%= rtbTaskDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("task_desc"));
                    $find("<%= rcbRole.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role_name"));
                    $find("<%= rtbTaskRole.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role_description"));
                    $find("<%= rcbDashboardColumn.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("db_column"));
                    $find("<%= rcbDashboardColumn.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dashboard_column"));
                    $find("<%= rwTask.ClientID %>").show();
                    $find("<%= rtbTaskRole.ClientID %>").disable();
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("editable_flag") == "N") {
                        $find("<%= rtbTaskCode.ClientID %>").disable();
                        $find("<%= rtbTaskDesc.ClientID %>").focus();
                        $find("<%= rcbRole.ClientID %>").disable();
                        document.getElementById("<%= lblTaskValidation.ClientID %>").style.display = "";
                    }
                    else {
                        $find("<%= rtbTaskCode.ClientID %>").enable();
                        $find("<%= rtbTaskCode.ClientID %>").focus();
                        $find("<%= rcbRole.ClientID %>").enable();
                        document.getElementById("<%= lblTaskValidation.ClientID %>").style.display = "none";
                    }
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name") == null) {
                        $find("<%= rcbCarrier.ClientID %>").set_text("");
                        $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                    }
                    else {
                        $find("<%= rcbCarrier.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_code"));
                        $find("<%= rtbCarrierDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_name"));
                        $find("<%= rcbCarrier.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_carr_id"));
                    }
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("active_flag") == "Y")
                        document.getElementById("<%= cbActiveTask.ClientID %>").checked = true;
                    else
                        document.getElementById("<%= cbActiveTask.ClientID %>").checked = false;
                    $find("<%= rwTask.ClientID %>").set_title("Edit Task for Entity : " + entity_type + " / " + "Process code : " + process_code);

                }
                if (args.get_commandName() == "Delete") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    var rtbTaskCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("task_code");
                    var TaskId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_task_id");
                    mode = "DELETE";
                    if (confirm("Are you sure you want to delete the Task - " + rtbTaskCode + "?")) {
                        PageMethods.TaskSave(mode, "", "", "", "", "", "", TaskId, "", "", TaskSaveSuccess, TaskSaveFailure);
                    }
                }
            }

            function cbActiveTask_onclick(sender, args) {
                var cbActiveTask = document.getElementById("<%= cbActiveTask.ClientID %>");

                if (cbActiveTask.checked == false) {
                    if ($find("<%= rgDependency.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        alert("You cannot uncheck since there are dependencies");
                        cbActiveTask.checked = true;
                    }
                    else {
                        cbActiveTask.checked = false;
                    }
                }
            }

            function rcbRole_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbTaskRole.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("role_description"));
                }
            }

            function rcbRole_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbTaskRole.ClientID %>").set_value("");
                    sender.set_text("");
                    $find("<%= rcbRole.ClientID%>").clearItems();
                    $find("<%= rcbRole.ClientID%>").clearSelection();
                }
            }

            function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbCarrierDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("wf_carr_name"));
                }
            }

            function rcbCarrier_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                    sender.set_text("");
                    $find("<%= rcbCarrier.ClientID%>").clearItems();
                    $find("<%= rcbCarrier.ClientID%>").clearSelection();
                }
            }

            function rbSaveTask_OnClientClicked(sender, args) {
                var rfvTaskCode = document.getElementById($find("<%= rtbTaskCode.ClientID%>").get_id().replace("rtbTaskCode", "rfvTaskCode"));
                var rfvTaskDesc = document.getElementById($find("<%= rtbTaskDesc.ClientID%>").get_id().replace("rtbTaskDesc", "rfvTaskDesc"));
                var rfvTaskRole = document.getElementById($find("<%= rcbRole.ClientID%>").get_id().replace("rcbRole", "rfvTaskRole"));
                var rfvDashboardColumn = document.getElementById($find("<%= rcbDashboardColumn.ClientID %>").get_id().replace("rcbDashboardColumn", "rfvDashboardColumn"));
                var rfvTaskSeq = document.getElementById($find("<%= rntbTaskSeq.ClientID %>").get_id().replace("rntbTaskSeq", "rfvTaskSeq"));
                if ($find("<%= rtbTaskCode.ClientID %>").get_value() == "" || $find("<%= rtbTaskDesc.ClientID %>").get_value() == "" || $find("<%= rcbRole.ClientID %>").get_text() == "Select" ||
                     $find("<%= rcbRole.ClientID %>").get_text() == "" || $find("<%= rcbDashboardColumn.ClientID %>").get_text() == "Select" || $find("<%= rcbDashboardColumn.ClientID %>").get_text() == "" || $find("<%= rntbTaskSeq.ClientID %>").get_value() == "") {
                    ValidatorEnable(rfvTaskCode, true);
                    ValidatorEnable(rfvTaskDesc, true);
                    ValidatorEnable(rfvTaskRole, true);
                    ValidatorEnable(rfvDashboardColumn, true);
                    ValidatorEnable(rfvTaskSeq, true);
                }
                else {
                    ValidatorEnable(rfvTaskCode, false);
                    ValidatorEnable(rfvTaskDesc, false);
                    ValidatorEnable(rfvTaskRole, false);
                    ValidatorEnable(rfvDashboardColumn, false);
                    ValidatorEnable(rfvTaskSeq, false);
                    $find("<%= ralpRules.ClientID%>").show("<%= tblTask.ClientID%>");
                    var rtbTaskCode = $find("<%= rtbTaskCode.ClientID %>").get_value();
                    var rtbTaskDesc = $find("<%= rtbTaskDesc.ClientID %>").get_value();
                    var rcbRole = $find("<%= rcbRole.ClientID %>").get_text();
                    var rcbCarrier = $find("<%= rcbCarrier.ClientID %>").get_value();
                    var rntbTaskSeq = $find("<%= rntbTaskSeq.ClientID %>").get_value();
                    var rcbDashboardColumn = $find("<%= rcbDashboardColumn.ClientID %>").get_value();
                    var cbTaskActive = "Y";
                    if (document.getElementById("<%= cbActiveTask.ClientID %>").checked == false)
                        cbTaskActive = "N";
                    if (document.getElementById("<%= hfTaskId.ClientID %>").value == "")
                        mode = "INSERT";
                    else
                        mode = "UPDATE";
                    document.getElementById("<%= hfProcessId.ClientID %>").value = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem(0).wf_process_id;
                    PageMethods.TaskSave(mode, rtbTaskCode.trim(), rtbTaskDesc.trim(), rcbRole, rcbCarrier, rcbDashboardColumn, document.getElementById("<%= hfProcessId.ClientID %>").value, document.getElementById("<%= hfTaskId.ClientID %>").value, cbTaskActive, rntbTaskSeq, TaskSaveSuccess, TaskSaveFailure);
                  }
            }

            function TaskSaveSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfProcessId.ClientID %>").value = "";
                    $find("<%= ralpRules.ClientID%>").hide("<%= tblTask.ClientID%>");
                    if (mode != "DELETE")
                        document.getElementById("<%= hfTaskId.ClientID %>").value = result.split("|")[1];
                    else
                        document.getElementById("<%= hfTaskId.ClientID %>").value = "";
                    $find("<%= rwTask.ClientID %>").close();
                    BindTask();
                }
                else {
                    if (result.split("|")[1] == "REF_EXISTS") {
                        alert('Task cannot be deleted since it is used.');
                    }
                    else if (result.split("|")[1] == "DUPLICATE_TASK") {
                        alert('Task already exists.');
                        $find("<%= rtbTaskCode.ClientID %>").focus();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpRules.ClientID%>").hide("<%= tblTask.ClientID%>");

                }
            }

            function TaskSaveFailure(result) {
                $find("<%= ralpRules.ClientID%>").hide("<%= tblTask.ClientID%>");
                $find("<%= rwTask.ClientID %>").close();
                alert(result.get_message());
            }

            function rbCancelTask_OnClientClicked(sender, args) {
                $find("<%= rwTask.ClientID %>").close();
            }

            function rwTask_OnClientClose(sender, args) {
                mode = "";
                $find("<%= rtbTaskCode.ClientID %>").set_value("");
                $find("<%= rntbTaskSeq.ClientID %>").set_value("");
                $find("<%= rtbTaskDesc.ClientID %>").set_value("");
                $find("<%= rcbRole.ClientID %>").set_text("");
                $find("<%= rtbTaskRole.ClientID %>").set_value("");
                $find("<%= rcbCarrier.ClientID %>").set_text("");
                $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                $find("<%= rcbDashboardColumn.ClientID %>").set_text("");
                $find("<%= rcbDashboardColumn.ClientID %>").set_value("");
                return false;

            }

            // Dependency Grid //
            function rgDependency_OnGridCreated(sender, args) {
                var decidedHt = 120;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgDependency.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgDependency.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgDependency.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgDependency.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function BindDependency() {
                var TaskId = $find("<%= rgTask.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");
                PageMethods.GetDependencies(TaskId, BindDependencySuccess, BindDependencyFailure);
                return false;
            }

            function BindDependencySuccess(result) {
                var rgDependency = $find("<%= rgDependency.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgDependency.set_dataSource(result);
                        rgDependency.clearSelectedItems();
                        rgDependency.dataBind();
                        rgDependency_OnGridCreated($find("<%= rgDependency.ClientID %>"), '');
                        if (rgDependency.get_selectedItems().length == 0) {
                            rgDependency.selectItem(rgDependency.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyDependencies();
                    return false;
                }
                $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                ajaxFlag = "N";
            }

            function BindDependencyFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }
            function rgDependency_OnCommand(sender, args) { }

            function rgProcessDependency_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                var decidedHt = 120;

                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgProcessDependency.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgProcessDependency.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgProcessDependency.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgProcessDependency.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            // Response Grid and Window Starts //

            function BindResponse() {
                if (ajaxFlag == "N") {
                    $find("<%= ralpRules.ClientID  %>").show("<%= tblRules.ClientID %>");
                }
                var rgResponse = $find("<%= rgResponse.ClientID %>").get_masterTableView();
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                if (rgTask.get_dataItems().length != 0) {
                    document.getElementById("<%= hfTaskId.ClientID %>").value = $find("<%= rgTask.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");

                PageMethods.GetResponse(rgResponse.get_sortExpressions().toString(), rgResponse.get_filterExpressions().toList(), document.getElementById("<%= hfTaskId.ClientID %>").value, GetResponseSuccess, GetResponseFailure);
            }
            else {
                BindEmptyTaskDependencies();
                BindEmptyResponse();
            }

                return false;
            }

            function GetResponseSuccess(result) {
                var rgResponse = $find("<%= rgResponse.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgResponse.set_dataSource(result);
                        rgResponse.clearSelectedItems();
                        rgResponse.dataBind();
                        rgResponse_OnGridCreated($find("<%= rgResponse.ClientID %>"), '');
                        if (rgResponse.get_selectedItems().length == 0) {
                            rgResponse.selectItem(rgResponse.get_dataItems()[0].get_element());
                        }
                    }
                    else {
                        $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyResponse();
                    ajaxFlag = "N";
                    $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                    return false;
                }
                $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                ajaxFlag = "N";
            }

            function GetResponseFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }

            function rgResponse_OnRowDataBound(sender, args) {
                ajaxFlag = "Y";
                if (document.getElementById("<%= hfSelectedResponseId.ClientID %>").value != "") {
                    if (document.getElementById("<%= hfSelectedResponseId.ClientID %>").value == args.get_item().get_dataItem().wf_resp_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                else {
                    if (document.getElementById("<%= hfResponseId.ClientID %>").value == args.get_item().get_dataItem().wf_resp_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                var cbResponseActive = args.get_item().findElement("cbResponseActive");
                if (args.get_item().get_dataItem().active_flag == "Y")
                    cbResponseActive.checked = true;
                else
                    cbResponseActive.checked = false;

                if (args.get_item().findElement("ibResponseAttachment") != null) {
                    args.get_item().findElement("ibResponseAttachment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                }
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()]
                var ibResponseAttachment = sender.get_masterTableView().getCellByColumnUniqueName(Row, "ibResponseAttachment");
                if (args.get_dataItem().att_count != 0)
                    ibResponseAttachment.style.backgroundColor = "#FFB6C1";
                else
                    ibResponseAttachment.style.backgroundColor = "";
            }

            function rwAttachmentOnClientClose(sender, args) {
                BindResponse();
            }

            function imgResponse_OnClientClick(sender, args) {
                if ($find("<%= rgTask.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please Select task");
                    return false;
                }
                inserFlag = 'Y';
                var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                var rfvResponseDesc = document.getElementById($find("<%= rtbResponseDesc.ClientID%>").get_id().replace("rtbResponseDesc", "rfvResponseDesc"));
                var rfvDisplayDesc = document.getElementById($find("<%= rtbDisplaydesc.ClientID%>").get_id().replace("rtbDisplaydesc", "rfvDisplayDesc"));
                var rfvResSeq = document.getElementById($find("<%= rntbResSeq.ClientID%>").get_id().replace("rntbResSeq", "rfvResSeq"));
                ValidatorEnable(rfvResponseDesc, false);
                ValidatorEnable(rfvFollowUpDays, false);
                ValidatorEnable(rfvDisplayDesc, false);
                ValidatorEnable(rfvResSeq, false);
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "none";
                document.getElementById("<%= lblResponseValidation.ClientID %>").style.display = "none";
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                var process_code = rgProcess.get_selectedItems()[0].get_dataItem(0).process_code;
                var taskcode = rgTask.get_selectedItems()[0].get_dataItem(0).task_code;
                var process_desc = rgProcess.get_selectedItems()[0].get_dataItem(0).process_desc;
                var task_desc = rgTask.get_selectedItems()[0].get_dataItem(0).task_desc;
                var entity_type = rgProcess.get_selectedItems()[0].get_dataItem(0).entity_type;
                $find("<%= rtbResponseProcess.ClientID %>").set_value(process_desc);
                $find("<%= rtbResponseTask.ClientID %>").set_value(task_desc);
                $find("<%= rwResponse.ClientID %>").show();
                document.getElementById("<%= hfResponseId.ClientID %>").value = "";
                $find("<%= rtbResponseDesc.ClientID %>").focus();
                $find("<%= rtbResponseDesc.ClientID %>").enable();
                $find("<%= rcbNextProcess.ClientID %>").enable();
                $find("<%= rcbNextTask.ClientID %>").enable();
                $find("<%= rwResponse.ClientID %>").set_title("Add Response for Entity: " + entity_type + " / " + " Process: " + process_code + " / " + " Task: " + taskcode);
                return false;
            }

            function ibResponseAttachment_OnClientClick(sender) {
                var rgResponse = $find("<%= rgResponse.ClientID %>").get_masterTableView(); 
                var rowindex = sender.parentNode.parentNode.rowIndex;
                $find("<%= rgResponse.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                document.getElementById("<%= hfSelectedProcessId.ClientID %>").value = $find("<%= rgProcess.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                document.getElementById("<%= hfSelectedResponseId.ClientID %>").value = rgResponse.get_selectedItems()[0].getDataKeyValue("wf_resp_id");
                var ResponseId = rgResponse.get_selectedItems()[0].getDataKeyValue("wf_resp_id");
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "WF_RESP_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfWfRespId").value = ResponseId;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_rwAttachment_C_hfAttWndTitle").value = "Documents Required for Response: " + rgResponse.get_selectedItems()[0].getDataKeyValue("response_desc");
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
             }

            function rgResponse_OnCommand(sender, args) {
                inserFlag = 'N';
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindResponse();
                }

                if (args.get_commandName() == "Edit") {
                    var process_code = rgProcess.get_selectedItems()[0].get_dataItem(0).process_code;
                    var taskcode = rgTask.get_selectedItems()[0].get_dataItem(0).task_code;
                    var process_desc = rgProcess.get_selectedItems()[0].get_dataItem(0).process_desc;
                    var task_desc = rgTask.get_selectedItems()[0].get_dataItem(0).task_desc;
                    var entity_type = rgProcess.get_selectedItems()[0].get_dataItem(0).entity_type;
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                    document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "none";
                    ValidatorEnable(rfvFollowUpDays, false);
                    $find("<%= rtbResponseProcess.ClientID %>").set_value(process_desc);
                    $find("<%= rtbResponseTask.ClientID %>").set_value(task_desc);
                    document.getElementById("<%= hfResponseId.ClientID %>").value = $find("<%= rgResponse.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_resp_id"];
                    $find("<%= rtbResponseDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("response_desc"));
                    $find("<%= rtbDisplaydesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_description"));
                    $find("<%= rntbResSeq.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("display_seq"));
                    $find("<%= rwResponse.ClientID %>").show();
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("editable_flag") == "Y") {
                        $find("<%= rtbResponseDesc.ClientID %>").enable();
                        $find("<%= rtbResponseDesc.ClientID %>").focus();
                        document.getElementById("<%= lblResponseValidation.ClientID %>").style.display = "none";
                    }
                    else {
                        $find("<%= rtbResponseDesc.ClientID %>").disable();
                        $find("<%= rtbDisplaydesc.ClientID %>").focus();
                        document.getElementById("<%= lblResponseValidation.ClientID %>").style.display = "";
                    }
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("followup_wf_task_id") == null) {
                        $find("<%= rcbNextTask.ClientID %>").set_text("");
                        $find("<%= rtbNextTaskDesc.ClientID %>").set_value("");
                        $find("<%= rcbNextProcess.ClientID %>").enable();

                    }
                    else {
                        $find("<%= rcbNextTask.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("next_task"));
                        $find("<%= rcbNextTask.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_task_id"));
                        $find("<%= rtbNextTaskDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("next_task_desc"));
                        $find("<%= rcbNextProcess.ClientID %>").disable();
                        $find("<%= rcbNextTask.ClientID %>").enable();
                        $find("<%= rcbNextProcess.ClientID %>").clearSelection();
                        $find("<%= rcbNextProcess.ClientID %>").set_value("");
                    }
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("followup_wf_process_id") == null) {
                        $find("<%= rcbNextProcess.ClientID %>").set_text("");
                        $find("<%= rtbNextProcessDesc.ClientID %>").set_value("");
                        $find("<%= rcbNextTask.ClientID %>").enable();
                    }
                    else {
                        $find("<%= rcbNextProcess.ClientID %>").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("next_process"));
                        $find("<%= rcbNextProcess.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_process_id"));
                        $find("<%= rtbNextProcessDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("next_process_desc"));
                        $find("<%= rcbNextTask.ClientID %>").disable();
                        $find("<%= rcbNextProcess.ClientID %>").enable();
                        $find("<%= rcbNextTask.ClientID %>").clearSelection();
                        $find("<%= rcbNextTask.ClientID %>").set_value("");
                    }
                    $find("<%= rntbFollowUpDays.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("followup_days"));
                    $find("<%= rtbResponseNotes.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("notes"));
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("active_flag") == "Y")
                        document.getElementById("<%= cbActiveResponse.ClientID %>").checked = true
                    else
                        document.getElementById("<%= cbActiveResponse.ClientID %>").checked = false;
                    $find("<%= rwResponse.ClientID %>").set_title("Edit Response for Entity : " + entity_type + " / " + " Process: " + process_code + " / " + " Task : " + taskcode);
                    //$find("<%= rwResponse.ClientID %>").show(); 
                }
                if (args.get_commandName() == "Delete") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    var response_desc = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("response_desc");
                    var ResponseId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_resp_id");
                    mode = "DELETE";
                    if (confirm("Are you sure you want to delete the Response - " + response_desc + "?")) {
                        PageMethods.ResponseSave(mode, "", "", "", "", "", "", ResponseId, "", "", "", ResponseSaveSuccess, ResponseSaveFailure);
                    }
                }
            }

            function rcbNextTask_OnClientItemsRequesting(sender, args) {                
                args.get_context()["ProcessId"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
            }

            function rcbNextTask_OnClientSelectedIndexChanged(sender, args) {
                var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbNextTaskDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("task_desc"));
                    document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "";

                }
                if (sender.get_value() != "") {
                    $find("<%= rcbNextProcess.ClientID %>").disable();
                    $find("<%= rcbNextProcess.ClientID %>").clearSelection();
                    $find("<%= rcbNextProcess.ClientID %>").set_value("");
                }
            }

            function rcbNextTask_OnClientDropDownClosed(sender, args) {
                var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                if (sender.get_value() == "") {
                    $find("<%= rtbNextTaskDesc.ClientID %>").set_value("");
                    sender.set_text("");
                    $find("<%= rcbNextTask.ClientID%>").clearItems();
                    $find("<%= rcbNextTask.ClientID%>").clearSelection();
                    $find("<%= rcbNextProcess.ClientID %>").enable();
                    document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "none";
                    ValidatorEnable(rfvFollowUpDays, false);
                }
            }

            function rcbNextProcess_OnClientItemsRequesting(sender, args) {
                args.get_context()["ProcessId"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
            }

            function rcbNextProcess_OnClientSelectedIndexChanged(sender, args) {
                var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbNextProcessDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("process_desc"));
                    document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "";
                }
                $find("<%= rcbNextTask.ClientID %>").disable();
                $find("<%= rcbNextTask.ClientID %>").clearSelection();
                $find("<%= rcbNextTask.ClientID %>").set_value("");

            }

            function rcbNextProcess_OnClientDropDownClosed(sender, args) {
                var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                if (sender.get_value() == "") {
                    $find("<%= rtbNextProcessDesc.ClientID %>").set_value("");
                    sender.set_text("");
                    $find("<%= rcbNextProcess.ClientID%>").clearItems();
                    $find("<%= rcbNextProcess.ClientID%>").clearSelection();
                    $find("<%= rcbNextTask.ClientID %>").enable();
                    document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "none";
                    ValidatorEnable(rfvFollowUpDays, false);
                }
            }

            function rbResponseSave_OnClientClicked(sender, args) {
                var rfvResponseDesc = document.getElementById($find("<%= rtbResponseDesc.ClientID%>").get_id().replace("rtbResponseDesc", "rfvResponseDesc"));
                var rfvFollowUpDays = document.getElementById($find("<%= rntbFollowUpDays.ClientID%>").get_id().replace("rntbFollowUpDays", "rfvFollowUpDays"));
                var rfvDisplayDesc = document.getElementById($find("<%= rtbDisplaydesc.ClientID%>").get_id().replace("rtbDisplaydesc", "rfvDisplayDesc"));
                var rfvResSeq = document.getElementById($find("<%= rntbResSeq.ClientID%>").get_id().replace("rntbResSeq", "rfvResSeq"));
                if ($find("<%= rtbResponseDesc.ClientID %>").get_value() == "" || $find("<%= rtbDisplaydesc.ClientID %>").get_value() == "" || $find("<%= rntbResSeq.ClientID %>").get_value() == "") {
                    ValidatorEnable(rfvResponseDesc, true);
                    ValidatorEnable(rfvDisplayDesc, true);
                    ValidatorEnable(rfvResSeq, true);
                    return false;
                }
                if (document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display == "" && $find("<%= rntbFollowUpDays.ClientID %>").get_value().toString() == "") {
                    ValidatorEnable(rfvFollowUpDays, true);
                    return false;
                }
                else {
                    ValidatorEnable(rfvFollowUpDays, false);
                    document.getElementById("<%= lblrntbFollowUpDays.ClientID %>").style.display = "none";
                }
                if ($find("<%= rcbNextTask.ClientID %>").get_value() == "" && $find("<%= rcbNextProcess.ClientID %>").get_value() == "" && $find("<%= rntbFollowUpDays.ClientID %>").get_value().toString() != "") {
                    alert("Please select either Process or Task");
                    return false;
                }
                else {
                    ValidatorEnable(rfvResponseDesc, false);
                    ValidatorEnable(rfvResSeq, false);
                    $find("<%= ralpRules.ClientID%>").show("<%= tblRules.ClientID%>");
                    var rtbResponseDesc = $find("<%= rtbResponseDesc.ClientID %>").get_value();
                    var rtbDisplaydesc = $find("<%= rtbDisplaydesc.ClientID %>").get_value();
                    var rcbNextTask = $find("<%= rcbNextTask.ClientID %>").get_value();
                    var rcbNextProcess = $find("<%= rcbNextProcess.ClientID %>").get_value();
                    var rntbFollowUpDays = $find("<%= rntbFollowUpDays.ClientID %>").get_value();
                    var rntbResSeq = $find("<%= rntbResSeq.ClientID %>").get_value();
                    var notes = $find("<%= rtbResponseNotes.ClientID %>").get_value();
                    document.getElementById("<%= hfTaskId.ClientID %>").value = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem(0).wf_task_id;
                    var cbActiveResponse = "Y";
                    if (document.getElementById("<%= cbActiveResponse.ClientID %>").checked == false)
                        cbActiveResponse = "N";
                    if (document.getElementById("<%= hfResponseId.ClientID %>").value == "")
                        mode = "INSERT";
                    else
                        mode = "UPDATE";
                    PageMethods.ResponseSave(mode, rtbResponseDesc.trim(), rcbNextTask, rcbNextProcess, rntbFollowUpDays, cbActiveResponse, notes, document.getElementById("<%= hfResponseId.ClientID %>").value, document.getElementById("<%= hfTaskId.ClientID %>").value, rtbDisplaydesc.trim(), rntbResSeq, ResponseSaveSuccess, ResponseSaveFailure);
                }
            }

            function ResponseSaveSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
                    if (mode != "DELETE") {
                        document.getElementById("<%= hfResponseId.ClientID %>").value = result.split("|")[1];
                        $find("<%= rwResponse.ClientID %>").close();
                    }
                    else
                        document.getElementById("<%= hfResponseId.ClientID %>").value = "";

                    BindResponse();
                }

                else {
                    $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
                    alert(result.split("|")[1]);
                }
                return false;
            }

            function ResponseSaveFailure(result) {
                $find("<%= ralpRules.ClientID%>").hide("<%= tblRules.ClientID%>");
                $find("<%= rwResponse.ClientID %>").close();
                alert(result.get_message());
            }

            function rbResponseCancel_OnClientClicking(sender, args) {
                $find("<%= rwResponse.ClientID %>").close();
            }

            function rwResponse_OnClientClose(sender, args) {
                mode = "";
                $find("<%= rtbResponseDesc.ClientID %>").set_value("");
                $find("<%= rtbNextTaskDesc.ClientID %>").set_value("");
                $find("<%= rcbNextTask.ClientID %>").set_text("");
                $find("<%= rtbNextProcessDesc.ClientID %>").set_value("");
                $find("<%= rcbNextProcess.ClientID %>").set_text("");
                $find("<%= rntbFollowUpDays.ClientID %>").set_value("");
                $find("<%= rtbDisplaydesc.ClientID %>").set_value("");
                $find("<%= rntbResSeq.ClientID %>").set_value("");
                $find("<%= rtbResponseNotes.ClientID %>").set_value("");
                document.getElementById("<%= cbActiveResponse.ClientID %>").checked = true;
            }

            function imgHelpIcon_OnClientClick(sender) {
                $find("<%= rwNotes.ClientID %>").show();
                $find("<%= rtbResponseNotes.ClientID %>").focus();
                var task_code = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem(0).task_code;
                if (inserFlag == 'Y') {
                    $find("<%= rwNotes.ClientID %>").set_title("Add Help Text for Task: " + task_code);
                }
                if (inserFlag == 'N') {
                var response_desc = $find("<%= rgResponse.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem(0).response_desc;
                $find("<%= rwNotes.ClientID %>").set_title("Edit Help Text for Response: " + response_desc + " / " + " Task: " + task_code);
                }
                return false;
            }

            function rbNotesClose_OnClientClicked(sender, args) {
                $find("<%= rwNotes.ClientID %>").close();
                return false;
            }

            // Report //

            function rbViewDependencies_OnClientClicked(sender, args) {
                $find("<%= ralpRules.ClientID  %>").show("<%= tblRules.ClientID %>");
                var paramList = "+P_WF_PROCESS_ID=";
                PageMethods.RunWfChart(paramList, RunReportSuccess, RunReportFailure);
                return false;
            }

            function imgViewIcon_OnClientClick(sender) {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                $find("<%= rgProcess.ClientID %>").get_masterTableView().selectItem(rowindex - 1);
                var paramList = "+P_WF_PROCESS_ID=" + $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                PageMethods.RunWfChart(paramList, RunReportSuccess, RunReportFailure);
                return false;
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(retval.get_message());
            }

            // Nandhini- Added a Dependent Grid

            function OnClientItemsRequested(sender, args) {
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

            // Dependency Process

            function rgProcDependencies_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                var decidedHt = browserWinHeight - 150;
                decidedHt = 120;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                        $find("<%= rgProcDependencies.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgProcDependencies.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgProcDependencies.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgProcDependencies.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgProcDependencies_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindProcDependencies();
                }
                if (args.get_commandName() == "Delete") {
                    args.set_cancel(true);
                    var rgProcDependencies = $find("<%= rgProcDependencies.ClientID %>");
                    rgProcDependencies.clearSelectedItems();
                    rgProcDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                    var wf_cond_id = rgProcDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_cond_id");
                    var dependency_type = rgProcDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dependency_type");
                    var condition_code = rgProcDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("condition_code");
                    var process_code = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("process_code");
                    if (!confirm("Are you sure you want to delete the Process dependency " + dependency_type + " - " + condition_code + " for the Process " + process_code + "?")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpRules.ClientID %>").show("<%= tblRules.ClientID %>");
                        PageMethods.DependencySave(rgProcDependencies.get_masterTableView().get_selectedItems()[0].get_dataItem(0).wf_cond_id, "", "", "", "", "", "", "", "", "DELETE", DependencyProcSaveSuccess, DependencyProcSaveFailure);
                    }

                }
            }

            function imgAddProcDependency_OnClientClick(sender, args) {
                if ($find("<%= rgProcess.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select Process");
                    return false;
                }
                document.getElementById("<%= hfCondProcId.ClientID %>").set_value = "";
                var rfvEntType = document.getElementById($find("<%= rcbDepType.ClientID%>").get_id().replace("rcbDepType", "rfvEntType"));
                var rfvCond = document.getElementById($find("<%= rcbCondition.ClientID%>").get_id().replace("rcbCondition", "rfvCond"));
                ValidatorEnable(rfvEntType, false);
                ValidatorEnable(rfvCond, false);
                var rgProcDependencies = $find("<%= rgProcDependencies.ClientID %>");
                var process_code;
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                process_code = rgProcess.get_selectedItems()[0].get_dataItem(0).process_code;
                var process_desc = rgProcess.get_selectedItems()[0].get_dataItem(0).process_desc;
                var entity_type = rgProcess.get_selectedItems()[0].get_dataItem(0).entity_type;
                $find("<%= rwProcDependencies.ClientID %>").show();
                //$find("<%= rcbDepType.ClientID %>").findItemByValue("TASK").disable();
                $find("<%= rwProcDependencies.ClientID %>").set_title("Add Process Dependency for Entity: " + entity_type + " / " + " Process code: " + process_code);
                Entity = "PROCESS";
                $telerik.findControl(document, "rcbDepType").get_inputDomElement().focus();
                $find("<%= rcbCondProcess.ClientID %>").disable();
                $find("<%= rcbCondTask.ClientID %>").disable();
                $find("<%= rcbCondState.ClientID %>").disable();
                $find("<%= rcbCondService.ClientID %>").disable();
                return false;
            }

            function lnkProcDependencyClearFilter_OnClientClick(sender, args) {
                ClearProcDependency();
                return false;
            }

            function lnkProcDependencyShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgProcDependencies.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgProcDependencies.ClientID %>").get_element(), "lnkProcDependencyClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgProcDependencies.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgProcDependencies.ClientID %>").get_element(), "lnkProcDependencyClearFilter").style.display = "none";
                    ClearProcDependency();
                }
                return false;
            }

            function ClearProcDependency() {
                var rgProcDependencies = $find("<%= rgProcDependencies.ClientID%>");
                var filterRow = $telerik.$(rgProcDependencies.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "dependency_type").value = "";
                $telerik.findElement(filterRow[0], "entity_type").value = "";
                $telerik.findElement(filterRow[0], "condition_code").value = "";
                $telerik.findElement(filterRow[0], "dependency_cond").value = "";
                rgProcDependencies.get_masterTableView().get_filterExpressions().clear();
                rgProcDependencies.get_masterTableView().clearSelectedItems();
                BindProcDependencies();
            }

            function imgProcDependencyRefresh_OnClientClick(sender, args) {
                BindProcDependencies();
                return false;
            }

            function BindProcDependencies() {
                if ($find("<%= rgProcess.ClientID  %>").get_masterTableView().get_selectedItems().length != 0) {
                    if (ajaxFlag == "N") {
                        $find("<%= ralpRules.ClientID  %>").show("<%= tblRules.ClientID %>");
                        ajaxFlag = "Y";
                    }
                    var rgProcDependencies = $find("<%= rgProcDependencies.ClientID %>").get_masterTableView();
                    var ProcessId = ""

                    ProcessId = $find("<%= rgProcess.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                    PageMethods.GetProcTaskDependencies(rgProcDependencies.get_sortExpressions().toString(), rgProcDependencies.get_filterExpressions().toList(), ProcessId, "", GetProcDependenciesSuccess, GetProcDependenciesFailure);
                    return false;
                }
            }

            function BindEmptyProcDependencies() {
                var rgProcDependencies = $find("<%= rgProcDependencies.ClientID %>").get_masterTableView();
                rgProcDependencies.clearSelectedItems();
                rgProcDependencies.set_dataSource(new Array());
                rgProcDependencies.dataBind();
                rgProcDependencies_OnGridCreated($find("<%= rgProcDependencies.ClientID %>"), '');
            }

            function GetProcDependenciesSuccess(DependencyList) {
                var rgProcDependencies = $find("<%= rgProcDependencies.ClientID %>").get_masterTableView();
                if (DependencyList.length > 0) {
                    if (DependencyList[0].ErrMsg == "SUCCESS") {
                        rgProcDependencies.set_dataSource(DependencyList);
                        rgProcDependencies.clearSelectedItems();
                        rgProcDependencies.dataBind();
                        if (rgProcDependencies.get_selectedItems().length == 0)
                            rgProcDependencies.selectItem(rgProcDependencies.get_dataItems()[0].get_element());
                        document.getElementById("<%= hfCondProcId.ClientID %>").value = "";
                    }

                    else {
                        ajaxFlag = "N";
                        $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                        alert(DependencyList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyProcDependencies();
                }
                rgProcDependencies_OnGridCreated($find("<%= rgProcDependencies.ClientID %>"), "");
                BindTask();
            }

            function GetProcDependenciesFailure(DependencyList) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(DependencyList.get_message());
            }

            // Dependency Task

            function rgTaskDependencies_OnGridCreated(sender, args) {
                var browserWinHeight = document.body.clientHeight;
                var decidedHt = browserWinHeight - 150;
                decidedHt = 120;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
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
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 20 + "px";
                        $find("<%= rgTaskDependencies.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgTaskDependencies.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        $find("<%= rgTaskDependencies.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgTaskDependencies.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgTaskDependencies_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    BindTaskDependencies();
                }
                if (args.get_commandName() == "Delete") {
                    args.set_cancel(true);
                    var rgTaskDependencies = $find("<%= rgTaskDependencies.ClientID %>");
                    rgTaskDependencies.clearSelectedItems();
                    rgTaskDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].set_selected(true);
                    var wf_cond_id = rgTaskDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_cond_id");
                    var dependency_type = rgTaskDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dependency_type");
                    var condition_code = rgTaskDependencies.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("condition_code");
                    var process_code = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("process_code");
                    var task_code = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("task_code");

                    if (!confirm("Are you sure you want to delete the Task dependency " + dependency_type + " - " + condition_code + " for the Task " + task_code + "?")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpRules.ClientID %>").show("<%= tblRules.ClientID %>");
                        PageMethods.DependencySave(rgTaskDependencies.get_masterTableView().get_selectedItems()[0].get_dataItem(0).wf_cond_id, "", "", "", "", "", "", "", "", "DELETE", DependencyTaskSaveSuccess, DependencyTaskSaveFailure);
                    }
                }
            }

            function imgAddTaskDependency_OnClientClick(sender, args) {
                if ($find("<%= rgProcess.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select Process");
                    return false;
                }
                if ($find("<%= rgTask.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                    alert("Please select Task");
                    return false;
                }
                document.getElementById("<%= hfCondTaskId.ClientID %>").set_value = "";
                var rfvEntType = document.getElementById($find("<%= rcbDepType.ClientID%>").get_id().replace("rcbDepType", "rfvEntType"));
                var rfvCond = document.getElementById($find("<%= rcbCondition.ClientID%>").get_id().replace("rcbCondition", "rfvCond"));
                ValidatorEnable(rfvEntType, false);
                ValidatorEnable(rfvCond, false);
                var rgProcess = $find("<%= rgProcess.ClientID %>").get_masterTableView();
                var rgTask = $find("<%= rgTask.ClientID %>").get_masterTableView();
                var process_code = rgProcess.get_selectedItems()[0].get_dataItem(0).process_code;
                var taskcode = rgTask.get_selectedItems()[0].get_dataItem(0).task_code;
                var entity_type = rgProcess.get_selectedItems()[0].get_dataItem(0).entity_type;
                $find("<%= rwProcDependencies.ClientID %>").show();
                $find("<%= rwProcDependencies.ClientID %>").set_title("Add Task Dependency for Entity: " + entity_type + " / " + " Process: " + process_code + " / " + " Task: " + taskcode);
                Entity = "TASK";
                $telerik.findControl(document, "rcbDepType").get_inputDomElement().focus();
                $find("<%= rcbDepType.ClientID %>").findItemByValue("TASK").enable();
                $find("<%= rcbCondProcess.ClientID %>").disable();
                $find("<%= rcbCondTask.ClientID %>").disable();
                $find("<%= rcbCondState.ClientID %>").disable();
                $find("<%= rcbCondService.ClientID %>").disable();
                return false;
            }

            function lnkTaskDependencyClearFilter_OnClientClick(sender, args) {
                ClearTaskDependency();
                return false;
            }

            function lnkTaskDependencyShowFilter_OnClientClick(sender, args) {
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgTaskDependencies.ClientID%>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgTaskDependencies.ClientID%>").get_element(), "lnkTaskDependencyClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgTaskDependencies.ClientID%>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgTaskDependencies.ClientID%>").get_element(), "lnkTaskDependencyClearFilter").style.display = "none";
                    ClearTaskDependency();
                }
                return false;
            }

            function ClearTaskDependency() {
                var rgTaskDependencies = $find("<%= rgTaskDependencies.ClientID%>");
                var filterRow = $telerik.$(rgTaskDependencies.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "dependency_type").value = "";
                $telerik.findElement(filterRow[0], "entity_type").value = "";
                $telerik.findElement(filterRow[0], "condition_code").value = "";
                $telerik.findElement(filterRow[0], "dependency_cond").value = "";
                rgTaskDependencies.get_masterTableView().get_filterExpressions().clear();
                rgTaskDependencies.get_masterTableView().clearSelectedItems();
                BindTaskDependencies();
            }

            function imgTaskDependencyRefresh_OnClientClick(sender, args) {
                BindTaskDependencies();
                return false;
            }

            function BindTaskDependencies() {
                if ($find("<%= rgTask.ClientID  %>").get_masterTableView().get_selectedItems().length != 0) {
                    if (ajaxFlag == "N") {
                        $find("<%= ralpRules.ClientID  %>").show("<%= tblRules.ClientID %>");
                        ajaxFlag = "Y";
                    }
                    var rgTaskDependencies = $find("<%= rgTaskDependencies.ClientID %>").get_masterTableView();
                    var TaskId = "";

                    TaskId = $find("<%= rgTask.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");
                    PageMethods.GetProcTaskDependencies(rgTaskDependencies.get_sortExpressions().toString(), rgTaskDependencies.get_filterExpressions().toList(),
                                                    $find("<%= rgProcess.ClientID  %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id"),
                                                    TaskId, GetTaskDependenciesSuccess, GetTaskDependenciesFailure);
                    return false;
                }
            }

            function BindEmptyTaskDependencies() {
                var rgTaskDependencies = $find("<%= rgTaskDependencies.ClientID %>").get_masterTableView();
                rgTaskDependencies.clearSelectedItems();
                rgTaskDependencies.set_dataSource(new Array());
                rgTaskDependencies.dataBind();
                rgTaskDependencies_OnGridCreated($find("<%= rgTaskDependencies.ClientID %>"), '');
            }

            function GetTaskDependenciesSuccess(DependencyList) {
                var rgTaskDependencies = $find("<%= rgTaskDependencies.ClientID %>").get_masterTableView();
                if (DependencyList.length > 0) {
                    if (DependencyList[0].ErrMsg == "SUCCESS") {
                        rgTaskDependencies.set_dataSource(DependencyList);
                        rgTaskDependencies.clearSelectedItems();
                        rgTaskDependencies.dataBind();
                        if (rgTaskDependencies.get_selectedItems().length == 0)
                            rgTaskDependencies.selectItem(rgTaskDependencies.get_dataItems()[0].get_element());
                        document.getElementById("<%= hfCondTaskId.ClientID %>").value = "";
                    }

                    else {
                        $find("<%= ralpRules.ClientID  %>").hide("<%= tblRules.ClientID %>");
                        alert(DependencyList[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyTaskDependencies();
                }
                rgTaskDependencies_OnGridCreated($find("<%= rgTaskDependencies.ClientID %>"), "");
                BindResponse();
            }

            function GetTaskDependenciesFailure(DependencyList) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(DependencyList.get_message());
            }

            // EntityType ComboBox

            function rcbDepType_OnClientSelectedIndexChanged(sender, args) {
                var dependency_cond, dependency_type;
                if (sender.get_value() == "PROCESS") {
                    $find("<%= rcbCondProcess.ClientID %>").enable();

                    //Disable INCLUDE and EXCLUDE value in rcbCondition and Enable COMPLETED alone

                    $find("<%= rcbCondition.ClientID %>").set_value("COMPLETED");
                    $find("<%= rcbCondition.ClientID %>").set_text("COMPLETED");
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").enable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").disable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").disable();

                    // clear State details                    
                    $find("<%= rcbCondState.ClientID %>").clearSelection();
                    $find("<%= rtbCondState.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").disable();

                    // clear Task details
                    $find("<%= rcbCondTask.ClientID %>").disable();
                    $find("<%= rcbCondTask.ClientID %>").clearSelection();
                    $find("<%= rtbCondTask.ClientID %>").set_value("");

                    // clear Service details
                    $find("<%= rcbCondService.ClientID %>").disable();
                    $find("<%= rcbCondService.ClientID %>").clearSelection();
                    $find("<%= rcbCondService.ClientID %>").set_value("");
                    $find("<%= rtbService.ClientID %>").set_value("");
                }
                else if (sender.get_value() == "TASK") {
                    $find("<%= rcbCondTask.ClientID %>").enable();

                    //Disable INCLUDE and EXCLUDE value in rcbCondition and Enable COMPLETED alone

                    $find("<%= rcbCondition.ClientID %>").set_value("COMPLETED");
                    $find("<%= rcbCondition.ClientID %>").set_text("COMPLETED");
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").enable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").disable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").disable();

                    // clear State details                    
                    $find("<%= rcbCondState.ClientID %>").clearSelection();
                    $find("<%= rtbCondState.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").disable();

                    // clear Process details
                    $find("<%= rcbCondProcess.ClientID %>").disable();
                    $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                    $find("<%= rtbCondProc.ClientID %>").set_value("");

                    // clear Service details
                    $find("<%= rcbCondService.ClientID %>").disable();
                    $find("<%= rcbCondService.ClientID %>").clearSelection();
                    $find("<%= rcbCondService.ClientID %>").set_value("");
                    $find("<%= rtbService.ClientID %>").set_value("");
                }
                else if (sender.get_value() == "STATE") {
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").enable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").enable();
                    $find("<%= rcbCondition.ClientID %>").clearSelection();

                    $find("<%= rcbCondState.ClientID %>").enable();
                    if (Entity == 'PROCESS') {
                        if ($find("<%= rgProcDependencies.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgProcDependencies.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_count") > 0) {
                                for (i = 0; i < $find("<%= rgProcDependencies.ClientID %>").get_masterTableView().get_dataItems().length; i++) {
                                    dependency_type = $find("<%= rgProcDependencies.ClientID  %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_type");
                                    if (dependency_type == 'STATE') {
                                        dependency_cond = $find("<% =rgProcDependencies.ClientID %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_cond");
                                        if (dependency_cond == "EXCLUDE") {
                                            $find("<%= rcbCondition.ClientID %>").set_text("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").disable();
                                            break;
                                        }
                                        else {
                                            $find("<%= rcbCondition.ClientID %>").set_text("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").disable();
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    else {
                        if ($find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("state_count") > 0) {
                                for (i = 0; i < $find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().get_dataItems().length; i++) {
                                    dependency_type = $find("<%= rgTaskDependencies.ClientID  %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_type");
                                    if (dependency_type == 'STATE') {
                                        dependency_cond = $find("<% =rgTaskDependencies.ClientID %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_cond");
                                        if (dependency_cond == "EXCLUDE") {
                                            $find("<%= rcbCondition.ClientID %>").set_text("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").disable();
                                            break;
                                        }
                                        else {
                                            $find("<%= rcbCondition.ClientID %>").set_text("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").disable();
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    //Enable INCLUDE and EXCLUDE value in rcbCondition and disable COMPLETED alone

                    // clear Task details
                    $find("<%= rcbCondTask.ClientID %>").disable();
                    $find("<%= rcbCondTask.ClientID %>").clearSelection();
                    $find("<%= rtbCondTask.ClientID %>").set_value("");

                    // clear Process details
                    $find("<%= rcbCondProcess.ClientID %>").disable();
                    $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                    $find("<%= rtbCondProc.ClientID %>").set_value("");

                    // clear Service details
                    $find("<%= rcbCondService.ClientID %>").disable();
                    $find("<%= rcbCondService.ClientID %>").clearSelection();
                    $find("<%= rcbCondService.ClientID %>").set_value("");
                    $find("<%= rtbService.ClientID %>").set_value("");
                }
                else {
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").enable();
                    $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").enable();
                    $find("<%= rcbCondition.ClientID %>").clearSelection();
                    $find("<%= rcbCondService.ClientID %>").enable();

                    if (Entity == 'PROCESS') {
                        if ($find("<%= rgProcDependencies.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgProcDependencies.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("service_count") > 0) {
                                for (i = 0; i < $find("<%= rgProcDependencies.ClientID %>").get_masterTableView().get_dataItems().length; i++) {
                                    dependency_type = $find("<%= rgProcDependencies.ClientID  %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_type");
                                    if (dependency_type == 'SERVICE') {
                                        dependency_cond = $find("<% =rgProcDependencies.ClientID %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_cond");
                                        if (dependency_cond == "EXCLUDE") {
                                            $find("<%= rcbCondition.ClientID %>").set_text("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").disable();
                                            break;
                                        }
                                        else {
                                            $find("<%= rcbCondition.ClientID %>").set_text("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").disable();
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    else {
                        if ($find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("service_count") > 0) {
                                for (i = 0; i < $find("<%= rgTaskDependencies.ClientID %>").get_masterTableView().get_dataItems().length; i++) {
                                    dependency_type = $find("<%= rgTaskDependencies.ClientID  %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_type");
                                    if (dependency_type == 'SERVICE') {
                                        dependency_cond = $find("<% =rgTaskDependencies.ClientID %>").get_masterTableView().get_dataItems()[i].getDataKeyValue("dependency_cond");
                                        if (dependency_cond == "EXCLUDE") {
                                            $find("<%= rcbCondition.ClientID %>").set_text("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("EXCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("INCLUDE").disable();
                                            break;
                                        }
                                        else {
                                            $find("<%= rcbCondition.ClientID %>").set_text("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").set_value("INCLUDE");
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("COMPLETED").disable();
                                            $find("<%= rcbCondition.ClientID %>").findItemByValue("EXCLUDE").disable();
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // clear State details                    
                    $find("<%= rcbCondState.ClientID %>").clearSelection();
                    $find("<%= rtbCondState.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").disable();


                    // clear Task details
                    $find("<%= rcbCondTask.ClientID %>").disable();
                    $find("<%= rcbCondTask.ClientID %>").clearSelection();
                    $find("<%= rtbCondTask.ClientID %>").set_value("");

                    // clear Process details
                    $find("<%= rcbCondProcess.ClientID %>").disable();
                    $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                    $find("<%= rtbCondProc.ClientID %>").set_value("");
                }
            }

            // Condition Process ComboBox

            function rcbCondProcess_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["hfDepProcess"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                args.get_context()["entity_type"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("entity_type");
                if (Entity == "PROCESS")
                    args.get_context()["hfDepTask"] = "";
                else
                    args.get_context()["hfDepTask"] = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");
            }

            function rcbCondProcess_OnClientDropDownOpening(sender, args) {
                sender.get_items().clear();
                sender.requestItems();
            }

            function rcbCondProcess_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "")
                    $find("<%= rtbCondProc.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("process_desc"));
            }

            function rcbCondProcess_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCondProc.ClientID %>").set_value("");
                    $find("<%= rcbCondTask.ClientID %>").get_items().clear();
                    $find("<%= rcbCondTask.ClientID %>").clearSelection();
                    $find("<%= rtbCondTask.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").get_items().clear();
                    $find("<%= rcbCondState.ClientID %>").clearSelection();
                    $find("<%= rtbCondState.ClientID %>").set_value("");
                }
            }

            // Condition Task ComboBox

            function rcbCondTask_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["hfDepProcess"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                args.get_context()["entity_type"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("entity_type");
                if (Entity == "PROCESS")
                    args.get_context()["hfDepTask"] = "";
                else
                    args.get_context()["hfDepTask"] = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");            
            }

            function rcbCondTask_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "")
                    $find("<%= rtbCondTask.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("task_desc"));
            }

            function rcbCondTask_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "")
                    $find("<%= rtbCondTask.ClientID %>").set_value("");
            }

            // Condition State ComboBox

            function rcbCondState_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                if (Entity == "PROCESS") {
                    args.get_context()["hfDepProcess"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                    args.get_context()["hfDepTask"] = "";
                }
                else {
                    args.get_context()["hfDepTask"] = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");
                    args.get_context()["hfDepProcess"] = "";
                }                  
            }

            function rcbCondState_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "")
                    $find("<%= rtbCondState.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("state_name"));
            }

            function rcbCondState_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCondState.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").set_text("");
                }
            }

            //Buttons

            function rbDependencySave_OnClientClicked(sender, args) {
                var CondProcessId = "", CondTaskId = "", CondStateId = "";
                var DepProcId = "", DepTaskId = "", CondServiceId="";
                var rfvEntType = document.getElementById($find("<%= rcbDepType.ClientID%>").get_id().replace("rcbDepType", "rfvEntType"));
                var rfvCond = document.getElementById($find("<%= rcbCondition.ClientID%>").get_id().replace("rcbCondition", "rfvCond"));
                if ($find("<%= rcbDepType.ClientID %>").get_text() == "Select" || $find("<%= rcbCondition.ClientID %>").get_text() == "Select") {
                    ValidatorEnable(rfvEntType, true);
                    ValidatorEnable(rfvCond, true);
                    return false;
                }
                else if ($find("<%= rcbDepType.ClientID %>").get_value() == "PROCESS") {
                    if ($find("<%= rcbCondProcess.ClientID %>").get_value() == "") {
                        alert("Please select Process");
                        return false;
                    }
                }
                else if ($find("<%= rcbDepType.ClientID %>").get_value() == "TASK") {
                    if ($find("<%= rcbCondTask.ClientID %>").get_value() == "") {
                        alert("Please select Task");
                        return false;
                    }
                }
                else if ($find("<%= rcbDepType.ClientID %>").get_value() == "STATE") {
                    if ($find("<%= rcbCondState.ClientID %>").get_value() == "") {
                        alert("Please select State");
                        return false;
                    }
                }
                else if ($find("<%= rcbDepType.ClientID %>").get_value() == "SERVICE") {
                    if ($find("<%= rcbCondService.ClientID %>").get_value() == "") {
                        alert("Please select Service");
                        return false;
                    }
                }

                ValidatorEnable(rfvEntType, false);
                ValidatorEnable(rfvCond, false);
                $find("<%= ralpRules.ClientID %>").show("<%= tblRules.ClientID %>");
                if ($find("<%= rcbCondProcess.ClientID %>").get_value() != "")
                    CondProcessId = $find("<%= rcbCondProcess.ClientID %>").get_value();
                if ($find("<%= rcbCondTask.ClientID %>").get_value() != "")
                    CondTaskId = $find("<%= rcbCondTask.ClientID %>").get_value();
                if ($find("<%= rcbCondState.ClientID %>").get_value() != "")
                    CondStateId = $find("<%= rcbCondState.ClientID %>").get_value();
                if ($find("<%= rcbCondService.ClientID %>").get_value() != "")
                    CondServiceId = $find("<%= rcbCondService.ClientID %>").get_value();
                if (Entity == "PROCESS") {
                    var DepProcId = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem(0).wf_process_id;
                    document.getElementById("<%= hfDepTask.ClientID %>").value = "";

                    PageMethods.DependencySave("", DepProcId, document.getElementById("<%= hfDepTask.ClientID %>").value, $find("<%= rcbDepType.ClientID %>").get_value(),
                        $find("<%= rcbCondition.ClientID %>").get_text(),
                        CondProcessId, CondTaskId, CondStateId, CondServiceId,"INSERT",
                        DependencyProcSaveSuccess, DependencyProcSaveFailure);
                }
                if (Entity == "TASK") {
                    document.getElementById("<%= hfDepTask.ClientID %>").value = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].get_dataItem(0).wf_task_id;
                    var DepProcId = "";

                    PageMethods.DependencySave("", DepProcId, document.getElementById("<%= hfDepTask.ClientID %>").value, $find("<%= rcbDepType.ClientID %>").get_value(),
                        $find("<%= rcbCondition.ClientID %>").get_text(),
                        CondProcessId, CondTaskId, CondStateId, CondServiceId, "INSERT",
                        DependencyTaskSaveSuccess, DependencyTaskSaveFailure);
                }
                return false;
            }

            function DependencyProcSaveSuccess(result) {
                if (result.split("|")[0] != "ERROR") {
                    if (mode != "DELETE")
                        document.getElementById("<%= hfCondProcId.ClientID %>").value = result.split("|")[1];
                    else
                        document.getElementById("<%= hfCondProcId.ClientID %>").value = "";
                    BindProcDependencies();
                    $find("<%= rcbDepType.ClientID %>").set_text("");
                    $find("<%= rcbDepType.ClientID %>").set_value("");
                    $find("<%= rcbCondition.ClientID %>").set_text("");
                    $find("<%= rcbCondition.ClientID %>").set_value("");
                    $find("<%= rcbCondProcess.ClientID %>").get_items().clear();
                    $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                    $find("<%= rcbCondProcess.ClientID %>").set_text("");
                    $find("<%= rcbCondProcess.ClientID %>").set_value("");
                    $find("<%= rcbCondTask.ClientID %>").get_items().clear();
                    $find("<%= rcbCondTask.ClientID %>").clearSelection();
                    $find("<%= rcbCondTask.ClientID %>").set_text("");
                    $find("<%= rcbCondTask.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").get_items().clear();
                    $find("<%= rcbCondState.ClientID %>").clearSelection();
                    $find("<%= rcbCondState.ClientID %>").set_text("");
                    $find("<%= rcbCondState.ClientID %>").set_value("");
                    $find("<%= rcbCondService.ClientID %>").get_items().clear();
                    $find("<%= rcbCondService.ClientID %>").clearSelection();
                    $find("<%= rcbCondService.ClientID %>").set_text("");
                    $find("<%= rcbCondService.ClientID %>").set_value("");
                    $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                    $find("<%= rwProcDependencies.ClientID %>").close();
                    return false;
                }
                else if (result.split("|")[1] == "DUPLICATE_DEPENDENCY") {
                    $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                    alert('Process dependency already exists for this combination.');
                }
                else {
                    $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                    alert(result.split("|")[1]);

                }
            }

            function DependencyProcSaveFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }

            function DependencyTaskSaveSuccess(result) {
                if (result.split("|")[0] != "ERROR") {
                    if (mode != "DELETE")
                        document.getElementById("<%= hfCondTaskId.ClientID %>").value = result.split("|")[1];
                    else
                        document.getElementById("<%= hfCondTaskId.ClientID %>").value = "";
                    BindTaskDependencies();
                    $find("<%= rcbDepType.ClientID %>").set_text("");
                    $find("<%= rcbDepType.ClientID %>").set_value("");
                    $find("<%= rcbCondition.ClientID %>").set_text("");
                    $find("<%= rcbCondition.ClientID %>").set_value("");
                    $find("<%= rcbCondProcess.ClientID %>").get_items().clear();
                    $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                    $find("<%= rcbCondProcess.ClientID %>").set_text("");
                    $find("<%= rcbCondProcess.ClientID %>").set_value("");
                    $find("<%= rcbCondTask.ClientID %>").get_items().clear();
                    $find("<%= rcbCondTask.ClientID %>").clearSelection();
                    $find("<%= rcbCondTask.ClientID %>").set_text("");
                    $find("<%= rcbCondTask.ClientID %>").set_value("");
                    $find("<%= rcbCondState.ClientID %>").get_items().clear();
                    $find("<%= rcbCondState.ClientID %>").clearSelection();
                    $find("<%= rcbCondState.ClientID %>").set_text("");
                    $find("<%= rcbCondState.ClientID %>").set_value("");
                    $find("<%= rcbCondService.ClientID %>").get_items().clear();
                    $find("<%= rcbCondService.ClientID %>").clearSelection();
                    $find("<%= rcbCondService.ClientID %>").set_text("");
                    $find("<%= rcbCondService.ClientID %>").set_value("");
                    $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                    $find("<%= rwProcDependencies.ClientID %>").close();
                    return false;
                }
                else if (result.split("|")[1] == "DUPLICATE_DEPENDENCY") {
                    $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                    alert('Task dependency already exists for this combination.');
                }
                else {
                    $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                    alert(result.split("|")[1]);

                }
            }

            function DependencyTaskSaveFailure(result) {
                $find("<%= ralpRules.ClientID %>").hide("<%= tblRules.ClientID %>");
                alert(result.get_message());
            }

            function rbDependencyCancel_OnClientClicked(sender, args) {
                $find("<%= rcbDepType.ClientID %>").clearSelection();
                $find("<%= rcbCondition.ClientID %>").clearSelection();
                $find("<%= rcbCondProcess.ClientID %>").get_items().clear();
                $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                $find("<%= rcbCondTask.ClientID %>").get_items().clear();
                $find("<%= rcbCondTask.ClientID %>").clearSelection();
                $find("<%= rcbCondState.ClientID %>").get_items().clear();
                $find("<%= rcbCondState.ClientID %>").clearSelection();
                $find("<%= rtbCondProc.ClientID %>").set_value("");
                $find("<%= rtbCondTask.ClientID %>").set_value("");
                $find("<%= rtbCondState.ClientID %>").set_value("");
                $find("<%= rcbCondService.ClientID %>").get_items().clear();
                $find("<%= rcbCondService.ClientID %>").clearSelection();
                $find("<%= rtbService.ClientID %>").set_value("");
                $find("<%= rwProcDependencies.ClientID %>").close();
                return false;
            }

            function rgProcDependencies_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfCondProcId.ClientID %>").value == args.get_item().get_dataItem().wf_cond_id)
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
            }

            function rgTaskDependencies_OnRowDataBound(sender, args) {
                if (document.getElementById("<%= hfCondTaskId.ClientID %>").value == args.get_item().get_dataItem().wf_cond_id)
                    sender.get_masterTableView().selectItem(args.get_item().get_element());
            }

            function rwProcDependencies_OnClientClose(sender, args) {
                $find("<%= rcbDepType.ClientID %>").clearSelection();
                $find("<%= rcbCondition.ClientID %>").clearSelection();
                $find("<%= rcbCondProcess.ClientID %>").get_items().clear();
                $find("<%= rcbCondProcess.ClientID %>").clearSelection();
                $find("<%= rcbCondTask.ClientID %>").get_items().clear();
                $find("<%= rcbCondTask.ClientID %>").clearSelection();
                $find("<%= rcbCondState.ClientID %>").get_items().clear();
                $find("<%= rcbCondState.ClientID %>").clearSelection();
                $find("<%= rtbCondProc.ClientID %>").set_value("");
                $find("<%= rtbCondTask.ClientID %>").set_value("");
                $find("<%= rtbCondState.ClientID %>").set_value("");
                $find("<%= rcbCondService.ClientID %>").clearSelection();
                $find("<%= rcbCondService.ClientID %>").get_items().clear();
                $find("<%= rtbService.ClientID %>").set_value("");
            }

            function rcbCondService_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                if (Entity == "PROCESS") {
                    args.get_context()["hfDepProcess"] = $find("<%= rgProcess.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_process_id");
                    args.get_context()["hfDepTask"] = "";
                }
                else {
                    args.get_context()["hfDepTask"] = $find("<%= rgTask.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("wf_task_id");
                    args.get_context()["hfDepProcess"] = "";
                }      
            }

            function rcbCondService_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "")
                    $find("<%= rtbService.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
            }

            function rcbCondService_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbService.ClientID %>").set_value("");
                    $find("<%= rcbCondService.ClientID %>").set_text("");
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblRules" runat="server">
            <tr>
                <td>
                    <table runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td valign="top" style="width: 65%">
                                <telerik:RadGrid ID="rgProcess" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                    Width="100%" GridLines="None" PageSize="300">
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgProcess_OnCommand" OnGridCreated="rgProcess_OnGridCreated"
                                            OnRowDataBound="rgProcess_OnRowDataBound" OnRowSelected="rgProcess_OnRowSelected" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                        PageSize="300" ClientDataKeyNames="wf_process_id, entity_type, process_code, process_desc, notes, active_flag, editable_flag, display_seq">
                                        <NoRecordsTemplate>
                                            No records to display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCmdItmProcess" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px" valign="top">
                                                        <asp:ImageButton ID="imgProcess" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return imgProcess_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkAddProcess" runat="server" Text="Add Process" OnClientClick="return imgProcess_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 150px" valign="top">
                                                        <telerik:RadButton ID="rbViewDependencies" runat="server" Width="130px" Text="View Workflow Chart"
                                                            OnClientClicked="rbViewDependencies_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                        <asp:LinkButton ID="lnkProcessClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkProcessClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                        <asp:LinkButton ID="lnkProcessShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkProcessShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                        <asp:ImageButton ID="imgProcessRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgProcessRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                                AllowFiltering="false" AllowSorting="false" UniqueName="imgViewIcon">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgViewIcon" runat="server" ToolTip="View Workflow Chart" ImageUrl="~/Picture/ViewIcon.png"
                                                        OnClientClick="return imgViewIcon_OnClientClick(this);" Width="18px" Style="cursor: pointer"
                                                        Height="18px" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="5%" HorizontalAlign="Center"></HeaderStyle>
                                                <ItemStyle Width="5%" HorizontalAlign="Center" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Entity" DataField="entity_type" AutoPostBackOnFilter="true"
                                                SortExpression="entity_type" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter entity_type column"
                                                FilterControlWidth="70%">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Code" DataField="process_code" AutoPostBackOnFilter="true"
                                                SortExpression="process_code" FilterControlAltText="Filter process_code column"
                                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Description" DataField="process_desc" FilterControlWidth="80%"
                                                SortExpression="process_desc" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                FilterControlAltText="Filter process_desc column">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                               <telerik:GridBoundColumn HeaderText="Display Seq" DataField="display_seq" FilterControlWidth="50%"
                                                SortExpression="display_seq" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                FilterControlAltText="Filter display_seq column">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" Width="10%" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Wrap="true" Width="10%"/>
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="active_flag" HeaderText="Active?" AutoPostBackOnFilter="true"
                                                SortExpression="active_flag" FilterControlAltText="Filter active_flag column"
                                                UniqueName="active_flag" FilterControlWidth="125%">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbActive" runat="server" Enabled="false" />
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                        OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbActiveFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="7%"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="7%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                UniqueName="DeleteProcess">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                            <td valign="top" style="width: 35%">
                                <telerik:RadGrid ID="rgProcDependencies" runat="server" AllowFilteringByColumn="true"
                                    AllowSorting="true">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnGridCreated="rgProcDependencies_OnGridCreated" OnCommand="rgProcDependencies_OnCommand"
                                            OnRowDataBound="rgProcDependencies_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="wf_cond_id,wf_process_id,wf_task_id,
                                          dependency_type,dependency_cond,condition_code, payroll_state_id, state_count, service_count" AllowMultiColumnSorting="true">
                                        <CommandItemSettings AddNewRecordText="Add Process Dependency" ShowRefreshButton="false" />
                                        <NoRecordsTemplate>
                                            No records to display
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table id="tblCmdItmDependencies" runat="server" width="100%">
                                                <tr>
                                                    <td style="vertical-align: top; width: 20px;">
                                                        <asp:ImageButton ID="imgAddProcDependency" runat="server" ToolTip="Add Process Dependency"
                                                            ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddProcDependency_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap" valign="top">
                                                        <asp:LinkButton ID="lnkAddProcDependency" runat="server" Text="Add Process Dependency"
                                                            OnClientClick="return imgAddProcDependency_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                        <asp:LinkButton ID="lnkProcDependencyClearFilter" runat="server" Text="Clear Filter"
                                                            CommandName="ClearFilter" OnClientClick="return lnkProcDependencyClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                        <asp:LinkButton ID="lnkProcDependencyShowFilter" runat="server" Text="Show Filter"
                                                            CommandName="ShowFilter" OnClientClick="return lnkProcDependencyShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                        <asp:ImageButton ID="imgProcDependencyRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                            OnClientClick="return imgProcDependencyRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="dependency_type" HeaderText="Type" SortExpression="dependency_type"
                                                UniqueName="dependency_type" FilterControlAltText="Filter dependency_type column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="condition_code" HeaderText="Code" SortExpression="condition_code"
                                                UniqueName="condition_code" FilterControlAltText="Filter condition_code column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="dependency_cond" HeaderText="Condition" SortExpression="dependency_cond"
                                                UniqueName="dependency_cond" FilterControlAltText="Filter dependency_cond column"
                                                FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="entity_type" HeaderText="Entity" SortExpression="entity_type"
                                                UniqueName="entity_type" FilterControlAltText="Filter entity_type column" FilterControlWidth="75%"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                                Text="Delete">
                                                <HeaderStyle Width="7%" VerticalAlign="Top" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table style="table-layout: fixed; border-color: Black" frame="box">
                        <tr>
                            <td valign="top">
                                <table width="100%">
                                    <tr>
                                        <td valign="top" style="width: 65%">
                                            <telerik:RadGrid ID="rgTask" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                                Width="100%" GridLines="None" PageSize="300">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgTask_OnCommand" OnGridCreated="rgTask_OnGridCreated" OnRowDataBound="rgTask_OnRowDataBound"
                                                        OnRowSelected="rgTask_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    PageSize="300" ClientDataKeyNames="wf_task_id, task_code, task_desc, db_column, wf_role_id, wf_carr_code, role_name, role_description, wf_carr_name, active_flag, editable_flag, wf_carr_id, dashboard_column, display_seq">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTask" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px" valign="top">
                                                                    <asp:ImageButton ID="imgTask" runat="server" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgTask_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTask" runat="server" Text="Add Task" OnClientClick="return imgTask_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                                    <asp:LinkButton ID="lnkTaskClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkTaskClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                                    <asp:LinkButton ID="lnkTaskShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkTaskShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                                    <asp:ImageButton ID="imgTaskRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgTaskRefresh_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn HeaderText="Code" DataField="task_code" AutoPostBackOnFilter="true"
                                                            SortExpression="task_code" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter task_code column"
                                                            FilterControlWidth="80%">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Description" CurrentFilterFunction="StartsWith"
                                                            DataField="task_desc" FilterControlWidth="80%" SortExpression="task_desc" AutoPostBackOnFilter="true"
                                                            FilterControlAltText="Filter task_desc column">
                                                            <HeaderStyle HorizontalAlign="center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" Wrap="true" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Role" DataField="role_description" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" SortExpression="role_description" FilterControlAltText="Filter role_description column"
                                                            FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Carrier" DataField="wf_carr_name" CurrentFilterFunction="StartsWith"
                                                            FilterControlWidth="75%" SortExpression="wf_carr_name" AutoPostBackOnFilter="true"
                                                            FilterControlAltText="Filter wf_carr_name column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                          <telerik:GridBoundColumn HeaderText="Dashboard Column" DataField="db_column"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="75%" SortExpression="db_column"
                                                            AutoPostBackOnFilter="true" FilterControlAltText="Filter db_column column">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Display Seq" DataField="display_seq" FilterControlWidth="50%"
                                                SortExpression="display_seq" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                FilterControlAltText="Filter display_seq column">
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" Width="10%" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Wrap="true" Width="10%"/>
                                            </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="active_flag" HeaderText="Active?" AutoPostBackOnFilter="true"
                                                            SortExpression="active_flag" FilterControlAltText="Filter active_flag column"
                                                            UniqueName="active_flag" FilterControlWidth="125%">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbTaskActive" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbTaskActiveFlag" runat="server" Width="90%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbTaskActiveFlag_OnClientSelectedIndexChanged"
                                                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                                                    ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbTaskActiveFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbTaskActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true"
                                                                Width="7%" />
                                                            <ItemStyle HorizontalAlign="Center" Width="7%" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteProcess">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td valign="top" style="width: 35%">
                                            <telerik:RadGrid ID="rgTaskDependencies" runat="server" AllowFilteringByColumn="true"
                                                AllowSorting="true" Width="100%">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgTaskDependencies_OnGridCreated" OnCommand="rgTaskDependencies_OnCommand"
                                                        OnRowDataBound="rgTaskDependencies_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames="wf_cond_id,wf_process_id,wf_task_id,
                                                     dependency_type,dependency_cond,condition_code, state_count, service_count" AllowMultiColumnSorting="true">
                                                    <CommandItemSettings AddNewRecordText="Add Task Dependency" ShowRefreshButton="false" />
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmTaskDependencies" runat="server" width="100%">
                                                            <tr>
                                                                <td style="vertical-align: top; width: 20px;">
                                                                    <asp:ImageButton ID="imgAddTaskDependency" runat="server" ToolTip="Add Task Dependency"
                                                                        ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddTaskDependency_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTaskDependency" runat="server" Text="Add Task Dependency"
                                                                        OnClientClick="return imgAddTaskDependency_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                                    <asp:LinkButton ID="lnkTaskDependencyClearFilter" runat="server" Text="Clear Filter"
                                                                        CommandName="ClearFilter" OnClientClick="return lnkTaskDependencyClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                                    <asp:LinkButton ID="lnkTaskDependencyShowFilter" runat="server" Text="Show Filter"
                                                                        CommandName="ShowFilter" OnClientClick="return lnkTaskDependencyShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                                    <asp:ImageButton ID="imgTaskDependencyRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgTaskDependencyRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="dependency_type" HeaderText="Type" SortExpression="dependency_type"
                                                            UniqueName="dependency_type" FilterControlAltText="Filter dependency_type column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="condition_code" HeaderText="Code" SortExpression="condition_code"
                                                            UniqueName="condition_code" FilterControlAltText="Filter condition_code column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="dependency_cond" HeaderText="Condition" SortExpression="dependency_cond"
                                                            UniqueName="dependency_cond" FilterControlAltText="Filter dependency_cond column"
                                                            FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="entity_type" HeaderText="Entity" SortExpression="entity_type"
                                                            UniqueName="entity_type" FilterControlAltText="Filter entity_type column" FilterControlWidth="75%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                                            Text="Delete">
                                                            <HeaderStyle Width="7%" VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td colspan="2" valign="top">
                                            <telerik:RadGrid ID="rgResponse" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                                                Width="100%" PageSize="300">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgResponse_OnCommand" OnRowDataBound="rgResponse_OnRowDataBound"
                                                        OnGridCreated="rgResponse_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    PageSize="300" ClientDataKeyNames="wf_resp_id, response_desc, followup_days, followup_wf_process_id, followup_wf_task_id, notes, 
                                                                                active_flag, next_process, editable_flag, next_task, next_process_desc, next_task_desc, wf_process_id, wf_task_id, display_description, att_count, display_seq">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItmResponse" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px" valign="top">
                                                                    <asp:ImageButton ID="imgResponse" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        OnClientClick="return imgResponse_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" valign="top">
                                                                    <asp:LinkButton ID="lnkAddTask" runat="server" Text="Add Response" OnClientClick="return imgResponse_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                                    <asp:LinkButton ID="lnkResponseClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkResponseClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                                    <asp:LinkButton ID="lnkResponseShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkResponseShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                                    <asp:ImageButton ID="imgResponseRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgResponseRefresh_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EdiltClmn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                        </telerik:GridEditCommandColumn>
                                                          <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="ibResponseAttachment"
                                                            AllowFiltering="false" Display="true">
                                                        <ItemTemplate>
                                                            <asp:ImageButton ID="ibResponseAttachment" runat="server" ToolTip="List of Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                        Width="18px" Height="18px" OnClientClick="return ibResponseAttachment_OnClientClick(this);" />
                                                        </ItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Wrap="false" Width="3%"></HeaderStyle>
                                                     <ItemStyle HorizontalAlign="Center" Wrap="false" Width="3%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="Response" DataField="response_desc" AutoPostBackOnFilter="true"
                                                            SortExpression="response_desc" FilterControlAltText="Filter response_desc column"
                                                            FilterControlWidth="85%" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Report Description" DataField="display_description"
                                                            SortExpression="display_description" FilterControlAltText="Filter display_description column"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Next Task" DataField="next_task" FilterControlWidth="85%"
                                                            SortExpression="next_task" AutoPostBackOnFilter="true" FilterControlAltText="Filter next_task column"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Next Process" DataField="next_process" FilterControlWidth="85%"
                                                            SortExpression="next_process" AutoPostBackOnFilter="true" FilterControlAltText="Filter next_process column"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Followup Days" DataField="followup_days" FilterControlWidth="55%"
                                                            SortExpression="followup_days" AutoPostBackOnFilter="true" FilterControlAltText="Filter followup_days column"
                                                            CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Wrap="false" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Display Seq" DataField="display_seq" FilterControlWidth="50%"
                                                        SortExpression="display_seq" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        FilterControlAltText="Filter display_seq column">
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" Width="10%" />
                                                         <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Wrap="true" Width="10%"/>
                                                            </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="active_flag" HeaderText="Active?" AutoPostBackOnFilter="true"
                                                            SortExpression="active_flag" FilterControlAltText="Filter active_flag column"
                                                            UniqueName="active_flag" FilterControlWidth="90%">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbResponseActive" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbResponseFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbResponseFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbResponseActiveFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbResponseFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true"
                                                                Width="7%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="7%" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn HeaderText="Help Text" DataField="notes" FilterControlWidth="90%"
                                                            AllowFiltering="false" AllowSorting="false">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="true" />
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="DeleteProcess">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwProcess" runat="server" CenterIfModal="true" Behaviors="move,Close" Width="670px"
            VisibleStatusbar="false" OnClientClose="rwProcess_OnClientClose" KeepInScreenBounds="true"
            Modal="true">
            <ContentTemplate>
                <table runat="server" style="table-layout: fixed">
                    <tr style="height: 30px">
                        <td valign="top" style="width: 70px">
                            <asp:Label ID="lblCode" runat="server" Text="Code:"></asp:Label>
                        </td>
                        <td valign="top" style="width:350px">
                            <telerik:RadTextBox ID="rtbProcessCode" runat="server" Style="text-transform: uppercase"
                                TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                MaxLength="20" Width="330px">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblMandProcessCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </br>
                            <asp:RequiredFieldValidator ID="rfvProcessCode" runat="server" Display="Dynamic"
                                ControlToValidate="rtbProcessCode" ErrorMessage="Please enter Code" ForeColor="Red"
                                ValidationGroup="vgProcess"></asp:RequiredFieldValidator>
                        </td>
                        <td valign="top" style="width:70px;">
                            <asp:Label ID="lblDispSeq" runat="server" Text="Display Seq:"></asp:Label>
                        </td>
                        <td valign="top">
                        <telerik:RadNumericTextBox ID="rntbDisplaySeq" runat="server"  Style="text-align: right" NumberFormat-GroupSeparator=""
                                            NumberFormat-AllowRounding="false" MinValue="0" TabIndex="2"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                MaxLength="20" Width="70px">
                            </telerik:RadNumericTextBox>
                            <asp:Label ID="lblReqDisp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </br>
                            <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" Display="Dynamic"
                                ControlToValidate="rntbDisplaySeq" ErrorMessage="Please enter Display Seq" ForeColor="Red"
                                ValidationGroup="vgProcess"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr style="height: 40px">
                        <td valign="top" style="width: 80px">
                            <asp:Label ID="lblProcessDesc" runat="server" Text="Description:"></asp:Label>
                        </td>
                        <td valign="top" colspan="3">
                            <telerik:RadTextBox ID="rtbProcessDesc" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="255" Width="500px"
                                TextMode="MultiLine" Height="39px">
                            </telerik:RadTextBox>
                            <asp:Label ID="lblMandProcessDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </br>
                            <asp:RequiredFieldValidator ID="rfvProcessDesc" runat="server" Display="Dynamic"
                                ControlToValidate="rtbProcessDesc" ErrorMessage="Please enter Description" ForeColor="Red"
                                ValidationGroup="vgProcess"></asp:RequiredFieldValidator>
                        </td>
                    </tr>
                    <tr style="height: 35px">
                        <td style="width: 70px" valign="top">
                            <asp:Label ID="lblEntity" runat="server" Text="Entity: "></asp:Label>
                        </td>
                        <td  style="width: 250px;">
                            <telerik:RadComboBox ID="rcbEntity" runat="server" EnableLoadOnDemand="true" EmptyMessage="Select"
                                Width="150px" TabIndex="4" HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientDropDownClosed="rcbEntity_OnClientDropDownClosed">
                                <Items>
                                    <telerik:RadComboBoxItem Text="SCHOOL" Value="SCHOOL" />
                                    <telerik:RadComboBoxItem Text="FACILITY" Value="FACILITY" />
                                    <telerik:RadComboBoxItem Text="PROVIDER" Value="PROVIDER" />
                                    <telerik:RadComboBoxItem Text="TRAINER" Value="TRAINER" />
                                    <telerik:RadComboBoxItem Text="PROV_FACILITY" Value="PROV_FACILITY" />
                                    <telerik:RadComboBoxItem Text="CARRIER_SCHOOL" Value="CARRIER_SCHOOL" />
                                    <telerik:RadComboBoxItem Text="TRAINER_FACILITY" Value="TRAINER_FACILITY" />
                                </Items>
                            </telerik:RadComboBox>
                            <asp:Label ID="lblMandEntity" runat="server" Text="*" ForeColor="Red"></asp:Label> &nbsp &nbsp 
                                   <asp:Label ID="lblProcessActive" runat="server" Text="Active?:"></asp:Label>
                                <asp:CheckBox ID="cbProcessActive" runat="server" OnClick="return cbProcessActive_OnClick(this, event);"
                                    TabIndex="5" Height="15px" Style="vertical-align: top" />                       
                        </td>
                    </tr>
                    <tr>
                    <td style="width:70px">
                    </td>
                    <td colspan="3" style="width: 50px;">
                       <asp:RequiredFieldValidator ID="rfvEntity" runat="server" Display="Dynamic" ControlToValidate="rcbEntity"
                                ErrorMessage="Please select Entity" ForeColor="Red" ValidationGroup="vgProcess"></asp:RequiredFieldValidator>   
                                </td>  
                    </tr>
                    <tr style="height: 50px; padding-top: 20px;">
                        <td colspan="4" align="center" valign="top" style="padding-top: 20px;">
                            <telerik:RadButton ID="rbProcessSave" runat="server" Text="Save " AutoPostBack="false"
                                TabIndex="6" OnClientClicked="rbProcessSave_OnClientClicked">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbProcessCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                TabIndex="7" OnClientClicked="rbProcessCancel_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td align="center" valign="top" colspan="4">
                            <asp:Label ID="lblProcessValidation" runat="server" Style="display: none" ForeColor="Red"
                                Text="Code and Entity cannot be edited since it is referred in Onboard Txn Queue"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4">
                            <table id="Table2" runat="server" style="table-layout: fixed; width: 100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgProcessDependency" runat="server" AllowSorting="false" AllowFilteringByColumn="false"
                                            Width="100%" GridLines="None">
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="rgProcessDependency_OnCommand" OnGridCreated="rgProcessDependency_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="" CommandItemDisplay="Top">
                                                <NoRecordsTemplate>
                                                    No records to display
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblCmdItmProcess" runat="server" width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblDependency" Text="Dependencies" runat="server"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn HeaderText="Type" DataField="Type">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Code" DataField="code">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Description" DataField="code_desc">
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Relationship" DataField="dep_Type">
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridBoundColumn>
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
        <telerik:RadWindow ID="rwTask" runat="server" CenterIfModal="true" Behaviors="Close"
            VisibleStatusbar="false" Modal="true" OnClientClose="rwTask_OnClientClose" Width="750px">
            <ContentTemplate>
                <table id="tblTask" runat="server" style="table-layout: fixed">
                    <tr>
                        <td>
                            <fieldset runat="server">
                                <legend>
                                    <asp:Label ID="lblInfo" runat="server" Text="[ Process Info ]"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td style="width: 75px;">
                                            <asp:Label ID="lblTaskProcess" runat="server" Text="Process:"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadTextBox ID="rtbTaskProcess" runat="server" Width="515px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                    <tr style="height: 30px">
                        <td>
                            <table width="100%">
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblTaskCode" runat="server" Text="Code:"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbTaskCode" runat="server" Width="150px" Style="text-transform: uppercase"
                                            TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="20">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandTaskCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvTaskCode" runat="server" Display="Dynamic" ControlToValidate="rtbTaskCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgTask"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblActive" runat="server" Text="Active ?"></asp:Label>
                                        <asp:CheckBox ID="cbActiveTask" runat="server" TabIndex="2" Height="15px" onclick="return cbActiveTask_onclick(this, event);"
                                            Style="vertical-align: top" />
                                    </td>
                                </tr>
                                <tr style="width: 40px">
                                    <td valign="top" style="width: 80px;">
                                        <asp:Label ID="lblTaskDesc" runat="server" Text="Description:"></asp:Label>
                                    </td>
                                    <td valign="top" colspan="2">
                                        <telerik:RadTextBox ID="rtbTaskDesc" runat="server" TextMode="MultiLine" TabIndex="3"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="255" Height="39px" Width="515px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandTaskDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvTaskDesc" runat="server" Display="Dynamic" ControlToValidate="rtbTaskDesc"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgTask"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblRole" runat="server" Text="Role: "></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 160px;">
                                        <telerik:RadComboBox ID="rcbRole" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                            Width="150px" DropDownWidth="450px" TabIndex="4" AutoPostBack="false" EnableLoadOnDemand="true"
                                            DataValueField="role_name" DataTextField="role_name" EnableTextSelection="true"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbRole_OnClientDropDownClosed"
                                            OnClientItemsRequested="OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                            OnClientDropDownOpening="OnClientDropDownOpening" HighlightTemplatedItems="true"
                                            OnClientSelectedIndexChanged="rcbRole_OnClientSelectedIndexChanged">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;">
                                                            <asp:Label ID="lblRolecode" runat="server" Text="Name">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 200px;">
                                                            <asp:Label ID="lblRoleName" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        #= Text #
                                                    </td>
                                                    <td align="left" style="width: 200px;">
                                                        #= Attributes.role_description #
                                                    </td>
                                                </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetRole">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandTaskRole" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvTaskRole" runat="server" Display="Dynamic" ControlToValidate="rcbRole"
                                            ErrorMessage="Please select Role" ForeColor="Red" ValidationGroup="vgTask"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbTaskRole" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" Width="350px" Enabled="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>                              
                                 <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblCarrCode" runat="server" Text="Carrier: "></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                            Width="150px" DropDownWidth="400px" TabIndex="5" AutoPostBack="false" EnableLoadOnDemand="true"
                                            DataValueField="wf_carr_id" DataTextField="wf_carr_code" EnableTextSelection="true"
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbCarrier_OnClientDropDownClosed"
                                            OnClientItemsRequested="OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbCarrier_OnClientSelectedIndexChanged"
                                            OnClientDropDownOpening="OnClientDropDownOpening">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;">
                                                            <asp:Label ID="lblcarrcode" runat="server" Text="Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 200px;">
                                                            <asp:Label ID="lblCarrName" runat="server" Text="Name">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 150px;">
                                                        #= Text #
                                                    </td>
                                                    <td align="left" style="width: 200px;">
                                                        #= Attributes.wf_carr_name #
                                                    </td>
                                                </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetCarrier">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbCarrierDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" Width="350px" Enabled="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top">
                                        <asp:Label ID="lblDashboardColumn" runat="server" Text="Dashboard Column: "></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadComboBox ID="rcbDashboardColumn" runat="server" EnableLoadOnDemand="true"
                                            EmptyMessage="Select" Width="150px" TabIndex="6" HighlightTemplatedItems="true"
                                            MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="Report Description" Value="REPORT_DESC" />
                                                <telerik:RadComboBoxItem Text="Resolved Date" Value="RESOLVED_DATE" />
                                                <telerik:RadComboBoxItem Text="Network Status" Value="NETWORK_STATUS" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandDashboardColumn" runat="server" Text="*" ForeColor="Red"></asp:Label> 
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDashboardColumn" runat="server" Display="Dynamic"
                                            ControlToValidate="rcbDashboardColumn" ErrorMessage="Please select Dashboard Column"
                                            ForeColor="Red" ValidationGroup="vgTask"></asp:RequiredFieldValidator>
                                    </td>
                                      <td valign="top" style="width: 175px; float: left">
                                        <asp:Label ID="lblTaskDispSeq" runat ="server" Text ="Display Seq:"></asp:Label>&nbsp
                                         <telerik:RadNumericTextBox ID="rntbTaskSeq" runat="server" Style="text-align: right" NumberFormat-GroupSeparator=""
                                            NumberFormat-AllowRounding="false" MinValue="0"
                                            TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="3" Width="53px">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandTaskSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvTaskSeq" runat="server" Display="Dynamic"
                                         ControlToValidate="rntbTaskSeq" ErrorMessage="Please enter Display Seq" ForeColor="Red"
                                         ValidationGroup="vgTask"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr style="height: 50px;">
                                    <td colspan="3" align="center">
                                        <telerik:RadButton ID="rbSaveTask" runat="server" Text="Save " AutoPostBack="false"
                                            TabIndex="8" ToolTip="Save" OnClientClicked="rbSaveTask_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancelTask" runat="server" Text="Cancel" AutoPostBack="false"
                                            ToolTip="Cancel" TabIndex="9" OnClientClicked="rbCancelTask_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center" valign="top" colspan="3">
                                        <asp:Label ID="lblTaskValidation" runat="server" ForeColor="Red" Text="Code and Role cannot be edited since it is referred in Onboard Txn Queue"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table style="table-layout: fixed; width: 100%">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgDependency" runat="server" AllowSorting="false" AllowFilteringByColumn="false"
                                            Width="100%" GridLines="None">
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnCommand="rgDependency_OnCommand" OnGridCreated="rgDependency_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="" CommandItemDisplay="Top">
                                                <NoRecordsTemplate>
                                                    No records to display
                                                </NoRecordsTemplate>
                                                <CommandItemTemplate>
                                                    <table id="tblCmdItmProcess" runat="server" width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblDependency" Text="Dependencies" runat="server"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn HeaderText="Type" DataField="Type">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Code" DataField="code">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Description" DataField="code_desc">
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn HeaderText="Relationship" DataField="dep_Type">
                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Wrap="false" />
                                                        <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="true" />
                                                    </telerik:GridBoundColumn>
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
        <telerik:RadWindow ID="rwResponse" runat="server" CenterIfModal="true" Behaviors="move,Close"
            Width="680px" Height="370px" VisibleStatusbar="false" Modal="true" OnClientClose="rwResponse_OnClientClose">
            <ContentTemplate>
                <table id="tblResponse" runat="server" style="table-layout: fixed">
                    <tr>
                        <td>
                            <fieldset runat="server">
                                <legend>
                                    <asp:Label ID="lblResponseInfo" runat="server" Text="[ Info ] "></asp:Label>
                                </legend>
                                <table>
                                    <tr style="height: 30px">
                                        <td style="width: 95px;">
                                            <asp:Label ID="lblResponseProcess" runat="server" Text="Process Desc:"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbResponseProcess" runat="server" Width="520px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr style="height: 30px">
                                        <td style="width: 95px;">
                                            <asp:Label ID="lblReponseTask" runat="server" Text="Task Desc:"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbResponseTask" runat="server" Width="520px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table>
                                <tr style="height: 30px">
                                    <td valign="top" style="width: 30px">
                                        <asp:Label ID="lblResponseDesc" runat="server" Text="Response:" Width="60px"></asp:Label>
                                    </td>
                                    <td colspan="3" valign="top" style="width: 565px">
                                        <telerik:RadTextBox ID="rtbResponseDesc" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="255" Width="520px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandResponse" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvResponseDesc" runat="server" Display="Dynamic"
                                            ControlToValidate="rtbResponseDesc" ErrorMessage="Please enter Response" ForeColor="Red"
                                            ValidationGroup="vgResponse"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr style="height: 30px;">
                                    <td valign="top" style="width: 100px">
                                        <asp:Label ID="lblDisplaydesc" runat="server" Text="Report Desc:" Width="100px" Style="vertical-align: top"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 40px">
                                        <telerik:RadTextBox ID="rtbDisplaydesc" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="20" Width="150px">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDisplaydesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDisplayDesc" runat="server" Display="Dynamic"
                                            ControlToValidate="rtbDisplaydesc" Style="white-space: nowrap" ErrorMessage="Please enter Report description"
                                            ForeColor="Red" ValidationGroup="vgResponse"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top" style="width: 50px">
                                        <asp:Label ID="lblResponseActive" runat="server" Text="Active?" Style="vertical-align: top"></asp:Label>
                                        &nbsp;
                                        <asp:CheckBox ID="cbActiveResponse" runat="server" TabIndex="3" Checked="true" Height="15px"
                                            Style="vertical-align: top" />
                                        &nbsp;&nbsp;
                                        <asp:Label ID="lblHelpText" runat="server" Text="Help Text:" Style="vertical-align: top"></asp:Label>
                                        &nbsp;
                                        <asp:ImageButton ID="imgHelpIcon" runat="server" TabIndex="4" ImageUrl="~/Picture/helpIcon.jpg"
                                            ToolTip="Help Text" OnClientClick="return imgHelpIcon_OnClientClick(this)" Height="20px"
                                            Style="vertical-align: top" />
                                    </td>
                                </tr>
                                <tr style="height: 30px">
                                    <td valign="top">
                                        <asp:Label ID="lblNextTask" runat="server" Text="Next Task: " Width="70px"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 150px">
                                        <telerik:RadComboBox ID="rcbNextTask" runat="server" AppendDataBoundItems="true"
                                            EmptyMessage="Select" Width="150px" DropDownWidth="750px" TabIndex="5" AutoPostBack="false"
                                            EnableLoadOnDemand="true" DataValueField="wf_task_id" DataTextField="task_code"
                                            EnableTextSelection="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbNextTask_OnClientItemsRequesting"
                                            OnClientDropDownClosed="rcbNextTask_OnClientDropDownClosed" OnClientItemsRequested="OnClientItemsRequested"
                                            OnClientDropDownOpening="OnClientDropDownOpening" OnClientKeyPressing="OnClientKeyPressing"
                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbNextTask_OnClientSelectedIndexChanged">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" valign="top" style="width: 180px;">
                                                            <asp:Label ID="lblNxtTaskcode" runat="server" Text="Task Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 180px;">
                                                            <asp:Label ID="lblNxtTaskDesc" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 150px;">
                                                            <asp:Label ID="lblNextEntity" runat="server" Text="Entity">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" valign="top" style="width: 180px;">
                                                            <asp:Label ID="lblNxtProcesscode" runat="server" Text="Process Code">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                        <td align="left" valign="top" style="width: 180px;">
                                                                 #= Text #
                                                        </td>
                                                         <td align="left" valign="top" style="width: 180px;">
                                                            #= Attributes.task_desc #
                                                        </td>
                                                        <td align="left" valign="top" style="width: 150px;">
                                                                 #= Attributes.entity_type #
                                                              </td>
                                                            <td align="left" valign="top" style="width: 180px;">
                                                                #= Attributes.process_code #
                                                            </td>
                                                         </tr>
                                                    </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetNextTask">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td valign="top" style="width: 180px">
                                        <telerik:RadTextBox ID="rtbNextTaskDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" Width="350px" Enabled="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr style="height: 30px">
                                    <td valign="top" style="width: 90px">
                                        <asp:Label ID="lblNextProcess" runat="server" Text="Next Process:" Width="90px"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 160px">
                                        <telerik:RadComboBox ID="rcbNextProcess" runat="server" AppendDataBoundItems="true"
                                            EmptyMessage="Select" Width="150px" DropDownWidth="600px" TabIndex="6" AutoPostBack="false"
                                            EnableLoadOnDemand="true" DataValueField="wf_process_id" DataTextField="process_code"
                                            EnableTextSelection="true" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientDropDownOpening="OnClientDropDownOpening" OnClientDropDownClosed="rcbNextProcess_OnClientDropDownClosed"
                                            OnClientItemsRequested="OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbNextProcess_OnClientItemsRequesting"
                                            HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbNextProcess_OnClientSelectedIndexChanged">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;" valign="top">
                                                            <asp:Label ID="lblNxtEntity" runat="server" Text="Entity">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 150px;" valign="top">
                                                            <asp:Label ID="lblNxtProcesscode" runat="server" Text="Code">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 250px;" valign="top">
                                                            <asp:Label ID="lblNxtProcessDesc" runat="server" Text="Description">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                       <td align="left" valign="top" style="width: 150px;">
                                                            #= Attributes.entity_type #
                                                        </td>
                                                        <td align="left" valign="top" style="width: 150px;">
                                                          #= Text #
                                                       </td>
                                                      <td align="left" valign="top" style="width: 250px;">
                                                        #= Attributes.process_desc #
                                                      </td>
                                                    </tr>
                                             </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetNextProcess">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td valign="top" style="width: 180px">
                                        <telerik:RadTextBox ID="rtbNextProcessDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" Width="350px" Enabled="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr style="height: 30px">
                                    <td valign="top" style="width: 100px">
                                        <asp:Label ID="lblFollowUpDays" runat="server" Text="Followup Days:" Width="100px"
                                            Style="vertical-align: top"></asp:Label>
                                    </td>
                                    <td valign="top" style="width: 50px">
                                        <telerik:RadNumericTextBox ID="rntbFollowUpDays" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-GroupSeparator=""
                                            NumberFormat-AllowRounding="false" MinValue="0" MaxLength="3" Width="40px" TabIndex="7"
                                            Style="text-align: right; vertical-align: top">
                                        </telerik:RadNumericTextBox> &nbsp &nbsp
                                        <asp:Label ID="lblrntbFollowUpDays" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvFollowUpDays" runat="server" Display="Dynamic"
                                            ControlToValidate="rntbFollowUpDays" ErrorMessage="Please enter Followup Days"
                                            ForeColor="Red" ValidationGroup="vgResponse"></asp:RequiredFieldValidator>
                                    </td> 
                                    <td valign="top">
                                     <asp:Label ID="lblResSeq" runat="server" Text="Display Seq :"></asp:Label>   &nbsp &nbsp
                                     <telerik:RadNumericTextBox ID="rntbResSeq" runat="server" Style="text-align: right" NumberFormat-GroupSeparator=""
                                     NumberFormat-AllowRounding="false" MinValue="0"
                                     TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                     MaxLength="3" Width="50px">
                                    </telerik:RadNumericTextBox>
                                     <asp:Label ID="lblMandResSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                     </br>
                                     <asp:RequiredFieldValidator ID="rfvResSeq" runat="server" Display="Dynamic"
                                            ControlToValidate="rntbResSeq" ErrorMessage="Please enter Display Seq"
                                            ForeColor="Red" ValidationGroup="vgResponse"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr style="height: 30px">
                                    <td colspan="4" align="center" valign="top">
                                        <telerik:RadButton ID="rbResponseSave" runat="server" Text="Save " AutoPostBack="false"
                                            TabIndex="9" OnClientClicked="rbResponseSave_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbResponseCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            TabIndex="10" OnClientClicking="rbResponseCancel_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center" valign="top" colspan="4">
                                        <asp:Label ID="lblResponseValidation" runat="server" ForeColor="Red" Text="Response cannot be edited since it is referred in Onboard Txn Queue"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:HiddenField ID="hfProcessId" runat="server" />
                                        <asp:HiddenField ID="hfTaskId" runat="server" />
                                        <asp:HiddenField ID="hfResponseId" runat="server" />
                                        <asp:HiddenField ID="hfParam" runat="server" />
                                        <asp:HiddenField ID="hfDepTask" runat="server" />
                                        <asp:HiddenField ID="hfSelectedProcessId" runat="server" />
                                        <asp:HiddenField ID="hfSelectedResponseId" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwNotes" runat="server" Behaviors="Move,Resize" VisibleStatusbar="false"
            Width="670px" Height="370px" Opacity="100" Modal="true" CenterIfModal="true">
            <ContentTemplate>
                <table>
                    <tr>
                        <td>
                            <telerik:RadTextBox ID="rtbResponseNotes" runat="server" MaxLength="4000" TextMode="MultiLine"
                                Width="600px" Height="260px" SkinID="clsPreAuthrtbFont">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td align="center">
                            <telerik:RadButton ID="rbNotesClose" runat="server" OnClientClicked="rbNotesClose_OnClientClicked"
                                AutoPostBack="false" Text="Close">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwProcDependencies" runat="server" Behaviors="move,close"
            Width="800px" Height="300px" VisibleStatusbar="false" Modal="true" KeepInScreenBounds="true"
            OnClientClose="rwProcDependencies_OnClientClose">
            <ContentTemplate>
                <table id="tblProcDep" runat="server" style="table-layout: fixed">
                    <tr visible="false">
                        <td>
                            <table>
                                <tr>
                                    <td style="width: 90px;">
                                        <asp:Label ID="lblInfoEntityType" runat="server" Text="Entity:"></asp:Label>
                                    </td>
                                    <td style="border-right: 1px solid; width: 310px;">
                                        <telerik:RadTextBox ID="rtbInfoEntityType" runat="server" Width="300px" TabIndex="1"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ReadOnly="true" Visible="false">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 60px;">
                                        <asp:Label ID="lblInfoProcess" runat="server" Text="Process:"></asp:Label>
                                    </td>
                                    <td width="100px">
                                        <telerik:RadTextBox ID="rtbInfoProcess" runat="server" Width="300px" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ReadOnly="true" Visible="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td style="width: 80px;">
                                        <asp:Label ID="lblInfoTask" runat="server" Text="Task:"></asp:Label>
                                    </td>
                                    <td width="260px">
                                        <telerik:RadTextBox ID="rtbInfoTask" runat="server" Width="300px" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Visible="false">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td style="vertical-align: top; width: 90px;">
                                        &nbsp;&nbsp;
                                        <asp:Label ID="lblEntityType" runat="server" Text="Type:"></asp:Label>
                                    </td>
                                    <td style="vertical-align: top; width: 160px;">
                                        <telerik:RadComboBox ID="rcbDepType" runat="server" Width="150px" EmptyMessage="Select"
                                            MarkFirstMatch="true" TabIndex="1" AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbDepType_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="PROCESS" Value="PROCESS" />
                                                <telerik:RadComboBoxItem Text="STATE" Value="STATE" />
                                                <telerik:RadComboBoxItem Text="TASK" Value="TASK" />
                                                <telerik:RadComboBoxItem Text="SERVICE" Value="SERVICE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandEntTyp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvEntType" runat="server" Display="Dynamic" ControlToValidate="rcbDepType"
                                            ErrorMessage="Please select Type" ForeColor="Red" ValidationGroup="vgDependency"></asp:RequiredFieldValidator>
                                    </td>
                                    <td style="vertical-align: top; width: 20px;">
                                        <asp:Label ID="lblCondition" runat="server" Text="Condition:"></asp:Label>
                                    </td>
                                    <td style="vertical-align: top; width: 160px;">
                                        <telerik:RadComboBox ID="rcbCondition" runat="server" Width="150px" EmptyMessage="Select"
                                            MarkFirstMatch="true" TabIndex="2" AppendDataBoundItems="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="COMPLETED" Value="COMPLETED" />
                                                <telerik:RadComboBoxItem Text="EXCLUDE" Value="EXCLUDE" />
                                                <telerik:RadComboBoxItem Text="INCLUDE" Value="INCLUDE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandCond" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvCond" runat="server" Display="Dynamic" ControlToValidate="rcbCondition"
                                            ErrorMessage="Please select Condition" ForeColor="Red" ValidationGroup="vgDependency"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table>
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblConditionInfo" runat="server" Text="[ Condition For ]"></asp:Label>
                                            </legend>
                                            <table>
                                                <tr>
                                                    <td style="vertical-align: top; width: 80px;">
                                                        <asp:Label ID="lblCondProcess" runat="server" Text="Process:"></asp:Label>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadComboBox ID="rcbCondProcess" runat="server" EmptyMessage="Select" Width="150px"
                                                            DropDownWidth="645px" EnableLoadOnDemand="true" TabIndex="3" MarkFirstMatch="true"
                                                            OnClientItemsRequesting="rcbCondProcess_OnClientItemsRequesting" DataTextField="process_code"
                                                            DataValueField="wf_process_id" OnClientItemsRequested="OnClientItemsRequested"
                                                            AppendDataBoundItems="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            OnClientSelectedIndexChanged="rcbCondProcess_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbCondProcess_OnClientDropDownClosed"
                                                            OnClientDropDownOpening="rcbCondProcess_OnClientDropDownOpening">
                                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetCondProcess">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table width="410px">
                                                                    <tr>
                                                                        <td valign="top" style="width: 120px;">
                                                                            <asp:Label ID="lblProcEntityType" runat="server" Text="Entity"></asp:Label>
                                                                        </td>
                                                                        <td valign="top" align="left" style="width: 160px;">
                                                                            <asp:Label ID="lblProccode" runat="server" Text="Code"></asp:Label>
                                                                        </td>
                                                                        <td valign="top " align="left">
                                                                            <asp:Label ID="lblProcDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td valign="top" style="width: 120px;">
                                                                                            #= Attributes.entity_type #
                                                                                        </td>
                                                                                        <td valign="top" align="left" style="width: 160px;">
                                                                                            #= Text #
                                                                                        </td>
                                                                                       <td valign="top "align="left">
                                                                                            #= Attributes.process_desc #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadTextBox ID="rtbCondProc" runat="server" Width="480px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="vertical-align: top; width: 80px;">
                                                        <asp:Label ID="lblCondTask" runat="server" Text="Task:"></asp:Label>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadComboBox ID="rcbCondTask" runat="server" EmptyMessage="Select" Width="150px"
                                                            DataValueField="cond_task_id" DataTextField="task_code" TabIndex="4" MarkFirstMatch="true"
                                                            EnableLoadOnDemand="true" HighlightTemplatedItems="true" DropDownWidth="750px"
                                                            AppendDataBoundItems="true" OnClientItemsRequested="OnClientItemsRequested" OnClientItemsRequesting="rcbCondTask_OnClientItemsRequesting"
                                                            OnClientSelectedIndexChanged="rcbCondTask_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            OnClientDropDownClosed="rcbCondTask_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                            <asp:Label ID="lblHdrEntTyp" runat="server" Text="Entity"></asp:Label>
                                                                        </td>
                                                                        <td align="left" valign="top" style="width: 180px;">
                                                                            <asp:Label ID="lblHdrProcCode" runat="server" Text="Process Code"></asp:Label>
                                                                        </td>
                                                                        <td align="left" valign="top" style="width: 180px;">
                                                                            <asp:Label ID="lblHdrTaskCode" runat="server" Text="Task Code"></asp:Label>
                                                                        </td>
                                                                        <td align="left" valign="top" style="width: 180px;">
                                                                            <asp:Label ID="lblHdrTaskDesc" runat="server" Text="Description"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>     
                                                                                        <td align="left" valign="top" style="width: 150px;">
                                                                                            #= Attributes.entity_type #
                                                                                         </td>                                                                                                                                                                           
                                                                                         <td align="left" valign="top" style="width: 180px;">
                                                                                            #= Attributes.process_code #
                                                                                         </td>                                                                                         
                                                                                         <td align="left" valign="top" style="width: 180px;">
                                                                                            #= Text #
                                                                                        </td>
                                                                                        <td align="left" valign="top" style="width: 180px;">
                                                                                            #= Attributes.task_desc #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetCondTask">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadTextBox ID="rtbCondTask" runat="server" Width="480px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="vertical-align: top; width: 80px;">
                                                        <asp:Label ID="lblCondState" runat="server" Text="State:"></asp:Label>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadComboBox ID="rcbCondState" runat="server" EmptyMessage="Select" Width="150px"
                                                            HighlightTemplatedItems="true" TabIndex="5" MarkFirstMatch="true" DropDownWidth="460px"
                                                            EnableLoadOnDemand="true" DataValueField="payroll_state_id" DataTextField="state_code"
                                                            OnClientItemsRequesting="rcbCondState_OnClientItemsRequesting" AppendDataBoundItems="true"
                                                            OnClientItemsRequested="OnClientItemsRequested" OnClientSelectedIndexChanged="rcbCondState_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbCondState_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td valign="top" style="width: 100px;">
                                                                            <asp:Label ID="lblhrdStateCode" runat="server" Text="State Code"></asp:Label>
                                                                        </td>
                                                                        <td valign="top " align="left">
                                                                            <asp:Label ID="lblhrdStateName" runat="server" Text="State Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td valign="top" style="width: 100px;">
                                                                                            #= Text #
                                                                                        </td>
                                                                                        <td valign="top "align="left">
                                                                                            #= Attributes.state_name #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetCondState">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadTextBox ID="rtbCondState" runat="server" Width="480px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="vertical-align: top; width: 80px;">
                                                        <asp:Label ID="lblService" runat="server" Text="Service:"></asp:Label>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadComboBox ID="rcbCondService" runat="server" EmptyMessage="Select" Width="150px"
                                                            HighlightTemplatedItems="true" TabIndex="6" MarkFirstMatch="true" DropDownWidth="460px"
                                                            EnableLoadOnDemand="true" DataValueField="adm_serv_id" DataTextField="adm_serv_code"
                                                            OnClientItemsRequesting="rcbCondService_OnClientItemsRequesting" AppendDataBoundItems="true"
                                                            OnClientItemsRequested="OnClientItemsRequested" OnClientSelectedIndexChanged="rcbCondService_OnClientSelectedIndexChanged"
                                                            OnClientKeyPressing="OnClientKeyPressing" OnClientDropDownClosed="rcbCondService_OnClientDropDownClosed">
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td valign="top" style="width: 100px;">
                                                                            <asp:Label ID="lblhrdServiceCode" runat="server" Text="Code"></asp:Label>
                                                                        </td>
                                                                        <td valign="top " align="left">
                                                                            <asp:Label ID="lblhrdServiceName" runat="server" Text="Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td valign="top" style="width: 100px;">
                                                                                         #= Text #
                                                                                        </td>
                                                                                        <td valign="top "align="left">
                                                                                        #= Attributes.description #
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                            </ClientItemTemplate>
                                                            <WebServiceSettings Path="SetupOnboardRules.aspx" Method="GetCondService">
                                                            </WebServiceSettings>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td style="vertical-align: top; width: 160px;">
                                                        <telerik:RadTextBox ID="rtbService" runat="server" Width="480px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Enabled="false">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <table align="center">
                                <tr>
                                    <td>
                                        <telerik:RadButton ID="rbDependencySave" runat="server" Text="Save " ValidationGroup="vgDependency"
                                            AutoPostBack="false" TabIndex="6" OnClientClicked="rbDependencySave_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDependencyCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                            TabIndex="7" OnClientClicked="rbDependencyCancel_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                    <td>
                                        <asp:HiddenField ID="hfDepProcess" runat="server" />
                                        <asp:HiddenField ID="hfCondProcId" runat="server" />
                                        <asp:HiddenField ID="hfCondTaskId" runat="server" />
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <table>
            <tr>
                <td>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
         <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
