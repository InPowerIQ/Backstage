<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CobraEvtDateType.aspx.vb"
    Inherits="CobraEvtDateType" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadGrid .rgBatchChanged
        {
            text-transform: uppercase !important;
        }
    </style>
</head>
<body>
    <form id="frmCobraEvtDateTypesClient" runat="server">
    <telerik:RadScriptManager ID="rsmCobraEvtDateTypesClient" runat="server" EnablePageMethods="true"
        AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxManager ID="ramCobraEvtDateTypesClient" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbImportTextFiles">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCobraEvtDateTypesClient" LoadingPanelID="ralpCobraEvtDateTypesClient" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCobraEvtDateTypesClient" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCobraEvtDateTypesClient" runat="server">
        <script type="text/javascript">
            var populateRecFlag = "N";
            var editMode = "";
            function pageLoad() {
                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                rgCobraEvtDateTypesClient.get_masterTableView().hideFilterItem();
                $telerik.findElement(rgCobraEvtDateTypesClient.get_element(), "lbClearFilter").style.display = "none";
                BindCobraEvtTypes();
            }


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


            function BindCobraEvtTypes() {
                $find("<%=ralpCobraEvtDateTypesClient.ClientID %>").show("<%=tblCobraEvtDateTypesClient.ClientID%>");
                var masterTableView = $find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                var CobraEvtTypes_HasChanges = $find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView());
                if (CobraEvtTypes_HasChanges == true) {
                    ClearBatchEditingChanges($find("<%= rgCobraEvtDateTypesClient.ClientID%>"));
                    DeleteNegativeIndexItem($find("<%= rgCobraEvtDateTypesClient.ClientID%>"));
                }
                PageMethods.GetCobraEvtTypes(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), getFilterExpressionQuery(), GetCobraEvtTypesSuccess, GetCobraEvtTypesFailure);
                return false;
            }


            function BindEmptyCobraEvtTypes() {
                var masterTableView = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                masterTableView.clearSelectedItems();
                masterTableView.set_virtualItemCount(0);
                masterTableView.set_dataSource(new Array());
                masterTableView.dataBind();
                rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID %>"), '');
                return false;
            }


            function ClearBatchEditingChanges(sender) {
                $find("<%= rlbCobraEvtDateType.ClientID %>").get_items().clear();
                CobraEvtDateTypesXML = "";
                sender.get_batchEditingManager()._changes = {};
                $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged');
                sender.repaint();
                return false;
            }


            function DeleteNegativeIndexItem(sender) {
                var masterTableView = sender.get_masterTableView();
                var itemCount = masterTableView.get_dataItems().length;
                if (itemCount > 0) {
                    for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                        if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                        }
                        else
                            break;
                    }
                }
            }


            function GetCobraEvtTypesSuccess(Result) {
                var masterTableView = $find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                if (Result.length > 0) {
                    if (Result[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_virtualItemCount(Result[0].CobraEvtDateClientRowCount);
                        masterTableView.clearSelectedItems();
                        masterTableView.set_dataSource(Result);
                        masterTableView.dataBind();
                        rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID %>"), '');
                        if (masterTableView.get_selectedItems().length == 0)
                            masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(Result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyCobraEvtTypes();
                }
                ClearBatchEditingChanges($find("<%=rgCobraEvtDateTypesClient.ClientID %>"));
                rgCobraEvtDateTypesClient_OnGridCreated($find("<%=rgCobraEvtDateTypesClient.ClientID %>"), '');
                $find("<%=ralpCobraEvtDateTypesClient.ClientID %>").hide("<%=tblCobraEvtDateTypesClient.ClientID %>");
                return false;
            }


            function GetCobraEvtTypesFailure(result) {
                $find("<%=ralpCobraEvtDateTypesClient.ClientID %>").hide("<%=tblCobraEvtDateTypesClient.ClientID %>");
                alert(result.get_message());
                return false;
            }


            function rgCobraEvtDateTypesClient_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {

                    browserWinHeight = window.innerHeight;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {

                    browserWinHeight = document.documentElement.clientHeight;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {

                    browserWinHeight = document.body.clientHeight;
                }
                browserWinHeight = (browserWinHeight - 200);

                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.80;


                if (provdecidedHt < 50)
                    provdecidedHt = 50;
                if (scrollArea != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgCobraEvtDateTypesClient.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgCobraEvtDateTypesClient.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgCobraEvtDateTypesClient.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgCobraEvtDateTypesClient.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }


            function imgRefresh_OnClientClick(sender) {
                var rgCobraEvtDateTypesClient = $find("<%=rgCobraEvtDateTypesClient.ClientID %>");
                var masterTableView = $find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                var GridHasChanges = rgCobraEvtDateTypesClient.get_batchEditingManager().hasChanges(masterTableView);
                if (GridHasChanges == false) {
                    BindCobraEvtTypes();
                }
                else {
                    alert("Please Save or Cancel changes");
                }
                return false;
            }


            function lbShowHideFilter_OnClientClick(sender) {

                if ($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if (($find("rgCobraEvtDateTypesClient").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) || ($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView())) == true) {
                        alert("Please save or cancel changes.");
                        return false;
                    }
                }

                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_element(), "lbClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_element(), "lbClearFilter").style.display = "none";
                    clearFilterCobraEvtDateTypes();

                }
                rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID %>"), '');
                return false;
            }


            function lbClearFilter_OnClientClick(sender) {
                clearFilterCobraEvtDateTypes();
                return false;
            }


            function clearFilterCobraEvtDateTypes() {
                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                var filterRow = $telerik.$(rgCobraEvtDateTypesClient.get_element()).find(".rgFilterRow");
                rgCobraEvtDateTypesClient.get_masterTableView().get_filterExpressions().clear();
                $telerik.findElement(filterRow[0], "CBR_EVT_DT_CODE").value = "";
                $telerik.findElement(filterRow[0], "DESCRIPTION").value = "";
                var rcbsystemflag = $telerik.findControl(filterRow[0], "rcbsystemflag");
                if (rcbsystemflag.get_value() != "All") {
                    rcbsystemflag.findItemByText("All").select();
                }

                filterFunCobraEvtDateTypes();
                rgCobraEvtDateTypesClient.get_masterTableView().get_filterExpressions().clear();
                BindCobraEvtTypes();
                return false;
            }


            function filterFunCobraEvtDateTypes() {

                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                rgCobraEvtDateTypesClient.get_masterTableView().getColumnByUniqueName("CBR_EVT_DT_CODE").set_filterFunction("EqualTo");
                rgCobraEvtDateTypesClient.get_masterTableView().getColumnByUniqueName("DESCRIPTION").set_filterFunction("StartsWith");
                rgCobraEvtDateTypesClient.get_masterTableView().getColumnByUniqueName("SYSTEM_FLAG").set_filterFunction("StartsWith");
                return false;
            }


            function rgCobraEvtDateTypesClient_OnCommand(sender, args) {
                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgEvtDateTypes")) {
                        args.set_cancel(true);
                    }
                }
                else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                    Page_BlockSubmit = false;
                }
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                    BindCobraEvtTypes();
                }
            }


            function rgCobraEvtDateTypesClient_OnRowDataBound(sender, args) {
                var cbflag = args.get_item().findElement("cbflag");
                if (cbflag != null) {
                    if (args.get_dataItem()["SYSTEM_FLAG"] == "Y")
                        cbflag.checked = true;
                    else
                        cbflag.checked = false;
                }

                if (args.get_item().findElement("CobraEvtClientDelCmdClmn") != null) {
                    document.getElementById(args.get_item().findElement("CobraEvtClientDelCmdClmn").id).setAttribute("CBR_EVT_DT_TYP_ID", args.get_dataItem()["CBR_EVT_DT_TYP_ID"]);
                    document.getElementById(args.get_item().findElement("CobraEvtClientDelCmdClmn").id).setAttribute("CBR_EVT_DT_CODE", args.get_dataItem()["CBR_EVT_DT_CODE"]);
                    document.getElementById(args.get_item().findElement("CobraEvtClientDelCmdClmn").id).setAttribute("INDEX", args.get_item().get_itemIndexHierarchical());
                    document.getElementById(args.get_item().findElement("CobraEvtClientDelCmdClmn").id).setAttribute("onclick", "javascript:return DeleteCBR_EVT_DT_CODE(this);");
                }
            }


            function DeleteCBR_EVT_DT_CODE(sender) {
                var masterTableView = $find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                var CBR_EVT_DT_TYP_ID = sender.getAttribute("CBR_EVT_DT_TYP_ID");
                var CBR_EVT_DT_CODE = sender.getAttribute("CBR_EVT_DT_CODE");
                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID%>");
                masterTableView.selectItem(masterTableView.get_dataItems()[sender.getAttribute("INDEX")].get_element());              
                if (confirm("Are you sure you want to delete the Code - " + CBR_EVT_DT_CODE + "?")) {
                    if (rgCobraEvtDateTypesClient.get_batchEditingManager().hasChanges(rgCobraEvtDateTypesClient.get_masterTableView()) == false) {
                        CobraEvtDateTypesXML = "";
                        CobraEvtDateTypes_XMLForm(CBR_EVT_DT_TYP_ID, '', '', 'DELETE');
                        PageMethods.ManageCobraEvtDateTypesXML("<COBRA_EVENTS>" + CobraEvtDateTypesXML + "</COBRA_EVENTS>", ManageCobraEvtDateTypesXMLSuccess, ManageCobraEvtDateTypesXMLFailure);
                    }
                    else {
                        alert("Please save or cancel the changes");
                    }
                }
                return false;
            }


            function ibDescSaveChanges_OnClientClick(sender) {
                var currEditRow;
                currEditRow = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                if (currEditRow == null) {
                    var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                    var masterTableView = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                    var result;
                    var GridHasChanges = rgCobraEvtDateTypesClient.get_batchEditingManager().hasChanges(masterTableView);
                    if (GridHasChanges == true) {
                        result = FormCobraEvtDateTypesXML();
                        if (result == false) {
                            return false;
                        }
                        PageMethods.ManageCobraEvtDateTypesXML("<COBRA_EVENTS>" + CobraEvtDateTypesXML + "</COBRA_EVENTS>", ManageCobraEvtDateTypesXMLSuccess, ManageCobraEvtDateTypesXMLFailure);
                    }
                    else {
                        alert("No Changes to Save");
                    }
                    return false;
                }
                else {
                    return false;
                }
            }


            function ibDescCancelChanges_OnClientClick() {
                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                if (rgCobraEvtDateTypesClient.get_batchEditingManager().hasChanges(rgCobraEvtDateTypesClient.get_masterTableView()) == true) {
                    if (!confirm("There are unsaved changes. Are you sure you want to continue?")) {
                        return false;
                    }
                }
                DeleteNegativeIndexItem(rgCobraEvtDateTypesClient);
                BindCobraEvtTypes();
                return false;
            }


            function ManageCobraEvtDateTypesXMLSuccess(result) {
                if (result.split("|")[0] == "ERROR") {
                    alert(result.split("|")[1]);
                }
                else {
                    BindCobraEvtTypes();
                }
            }


            function ManageCobraEvtDateTypesXMLFailure(result) {
                alert(result.get_message());
            }


            function addNewRecordCobraEvtDateTypes_OnClientClick(sender) {

                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                var lbShowHideFilter = $telerik.findElement($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_element(), "lbShowHideFilter");
                if (lbShowHideFilter.innerHTML == "Hide Filter") {
                    alert("Please Hide Filter");
                    return false;
                }
                else {
                    IsInsert = true;
                    rgCobraEvtDateTypesClient.get_batchEditingManager().addNewRecord(rgCobraEvtDateTypesClient.get_masterTableView());
                    return false;
                }
                
                if ($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                    var rgCobraEvtDateTypesClient = $find("<%=rgCobraEvtDateTypesClient.ClientID %>");
                    rgCobraEvtDateTypesClient.clearSelectedItems();
                    rgCobraEvtDateTypesClient.ClientSettings.AllowRowSelect = false;
                    rgCobraEvtDateTypesClient.get_batchEditingManager().addNewRecord(rgCobraEvtDateTypesClient.get_masterTableView());
                }
                rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID%>"), '');
                return false;
            }


            function FormCobraEvtDateTypesXML() {
                CobraEvtDateTypesXML = "";
                var ReplaceSpecialChars = { "<": "~CHR(60)~", ">": "~CHR(62)~", "&": "~CHR(38)~", '"': "~CHR(34)~", "'": "~CHR(39)~" };          
          
                //Insert
                var masterTableView = $find("<%=rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                var rgCobraEvtDateTypesClient = $find("<%=rgCobraEvtDateTypesClient.ClientID %>");
                var dataItemCount = masterTableView.get_dataItems().length;
                for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                    var dataItem = masterTableView.get_dataItems()[itemIndex];
                    if (dataItem.get_itemIndexHierarchical() < 0) {

                        var CBR_EVT_DT_CODE = rgCobraEvtDateTypesClient.get_batchEditingManager().getCellValue(dataItem.get_cell("CBR_EVT_DT_CODE"));
                        var DESCRIPTION = rgCobraEvtDateTypesClient.get_batchEditingManager().getCellValue(dataItem.get_cell("DESCRIPTION"));
                        if (DESCRIPTION != null) {
                            DESCRIPTION = DESCRIPTION.replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                        }
                        else {
                            DESCRIPTION = "";
                        }                                                       
                        CobraEvtDateTypes_XMLForm("", CBR_EVT_DT_CODE, DESCRIPTION, "INSERT");
                    }
                    else {
                        break;
                    }
                }
                //Update
                var rlbCobraEvtDateType = $find("<%=rlbCobraEvtDateType.ClientID %>");
                var listBoxItemCount = rlbCobraEvtDateType.get_items().get_count();
                for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                    var item = rlbCobraEvtDateType.getItem(listItemIndex);
                    var Description = item.get_text().split("|")[1].replace(/<|>|&|"|'/g, function (match) { return ReplaceSpecialChars[match] });
                    CobraEvtDateTypes_XMLForm(item.get_value(), item.get_text().split("|")[0], Description, "UPDATE");
                }
            }


            function CobraEvtDateTypes_XMLForm(CBR_EVT_DT_TYP_ID, CBR_EVT_DT_CODE, DESCRIPTION, Mode) {

                CobraEvtDateTypesXML = CobraEvtDateTypesXML + "<CBR_EVENT_DATES><CBR_EVT_DT_TYP_ID>" + CBR_EVT_DT_TYP_ID + "</CBR_EVT_DT_TYP_ID>";
                CobraEvtDateTypesXML = CobraEvtDateTypesXML + "<CBR_EVT_DT_CODE>" + CBR_EVT_DT_CODE + "</CBR_EVT_DT_CODE>";
                CobraEvtDateTypesXML = CobraEvtDateTypesXML + "<DESCRIPTION>" + DESCRIPTION + "</DESCRIPTION>";
                CobraEvtDateTypesXML = CobraEvtDateTypesXML + "<OPMODE>" + Mode + "</OPMODE></CBR_EVENT_DATES>";

            }


            function rgCobraEvtDateTypesClient_OnBatchEditCellValueChanged(sender, args) {
                if (args.get_row().id.toString().indexOf("-") == -1) {
                    if (args.get_columnUniqueName() == "DESCRIPTION") {
                        var dataItem = args.get_row().control;
                        var CBR_EVT_DT_TYP_ID = dataItem.getDataKeyValue("CBR_EVT_DT_TYP_ID");
                        var old_description = dataItem.getDataKeyValue("DESCRIPTION");
                        var DESCRIPTION = args.get_editorValue();
                        var code = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "CBR_EVT_DT_CODE"));
                        var sysflg;
                        if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "SYSTEM_FLAG")) == true) {
                            sysflg = "Y";
                        }
                        else {
                            sysflg = "N";
                        }
                        var rlbCobraEvtDateType = $find("<%=rlbCobraEvtDateType.ClientID%>");
                        var matchItem = rlbCobraEvtDateType.findItemByValue(CBR_EVT_DT_TYP_ID);
                        if (matchItem == null) {
                            var item = new Telerik.Web.UI.RadListBoxItem();
                            item.set_text(code + "|" + DESCRIPTION + "|" + sysflg);
                            item.set_value(CBR_EVT_DT_TYP_ID);
                            rlbCobraEvtDateType.trackChanges();
                            rlbCobraEvtDateType.get_items().add(item);
                            rlbCobraEvtDateType.commitChanges();
                        }
                        else {
                            if (DESCRIPTION != old_description) {
                                matchItem.set_text(DESCRIPTION);
                            }
                            else {
                                rlbCobraEvtDateType.trackChanges();
                                rlbCobraEvtDateType.get_items().remove(matchItem);
                                rlbCobraEvtDateType.commitChanges();
                            }
                        }
                    }
                }
            }


            function rgCobraEvtDateTypesClient_OnBatchEditOpened(sender, args) {

                if (args.get_columnUniqueName() == "SYSTEM_FLAG") {
                    if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                        var element = document.createElement("input");
                        element.setAttribute("type", "checkbox");
                        element.setAttribute("disabled", "true");
                        element.style.textAlign = "center";
                        args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                        args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                    }
                }

                if (populateRecFlag == "Y") {


                    var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                    var masterTableView = sender.get_masterTableView();

                    if (args.get_columnUniqueName() == "CBR_EVT_DT_CODE") {
                        var CBR_EVT_DT_CODE = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "CBR_EVT_DT_CODE").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbcode").set_value(CBR_EVT_DT_CODE.trim());
                    }

                    if (args.get_columnUniqueName() == "DESCRIPTION") {
                        var DESCRIPTION = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "DESCRIPTION").children[0].innerHTML;
                        $telerik.findControl(args.get_cell(), "rtbDesc").set_value(DESCRIPTION.trim());
                    }

                    if (args.get_columnUniqueName() == "SYSTEM_FLAG") {
                        if (selectedItemToCopy.getDataKeyValue("SYSTEM_FLAG") == "Y") {
                            $telerik.findElement(args.get_cell(), "cbflag").checked = true;
                        }
                        else {
                            $telerik.findElement(args.get_cell(), "cbflag").checked = false;
                        }
                    }

                }
            }


            function rgCobraEvtDateTypesClient_OnBatchEditOpening(sender, args) {
                if (args.get_row().id.split("__")[1] >= 0) {
                    if (args.get_columnUniqueName() == "CBR_EVT_DT_CODE") {
                        args.set_cancel(true);
                    }
                    if (args.get_columnUniqueName() == "SYSTEM_FLAG") {
                        args.set_cancel(true);
                    }
                }
            }


            function rgCobraEvtDateTypesClient_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "CBR_EVT_DT_TYP_ID") {

                    rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID%>"), '');
                }
                return false;
            }
           
            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }


            function rbEvtDateTypes_OnClientClicking(sender, args) {
                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                var filterRow = $telerik.$(rgCobraEvtDateTypesClient.get_element()).find(".rgFilterRow");
                var CBR_EVT_DT_CODE = $telerik.findElement(filterRow[0], "CBR_EVT_DT_CODE");
                var DESCRIPTION = $telerik.findElement(filterRow[0], "DESCRIPTION");
                var SYSTEM_FLAG = $telerik.findControl(filterRow[0], "rcbsystemflag");
                if (CBR_EVT_DT_CODE.value == "" && DESCRIPTION.value == "" && SYSTEM_FLAG.get_value() == "") {
                    alert("Please enter any one filter citeria");
                    args.set_cancel(true);
                }
                else {
                    BindCobraEvtTypes();
                }
                return false;
            }


            function getFilterExpressionQuery() {
                var FilterExpressionQuery = "";
                var l_filterExpression = "";
                var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID%>");
                var FilterRow = $telerik.$(rgCobraEvtDateTypesClient.get_element()).find(".rgFilterRow");
                if (FilterRow.length >= 1) {
                    var CBR_EVT_DT_CODE = $telerik.findElement(FilterRow[0], "CBR_EVT_DT_CODE");
                    var DESCRIPTION = $telerik.findElement(FilterRow[0], "DESCRIPTION");
                    var rcbsystemflag = $telerik.findControl(FilterRow[0], "rcbsystemflag");

                    if (CBR_EVT_DT_CODE.value != "") {
                        FilterExpressionQuery = getFilterQuery("CBR_EVT_DT_CODE", CBR_EVT_DT_CODE.value, rgCobraEvtDateTypesClient.get_masterTableView().getColumnByUniqueName("CBR_EVT_DT_CODE").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (DESCRIPTION.value != "") {
                        FilterExpressionQuery = getFilterQuery("DESCRIPTION", DESCRIPTION.value, rgCobraEvtDateTypesClient.get_masterTableView().getColumnByUniqueName("DESCRIPTION").get_filterFunction());
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    if (rcbsystemflag.get_value() != "") {
                        var FilterFunction = "";
                        if (rcbsystemflag.get_value() == "All") {
                            FilterFunction = "NoFilter";
                        }
                        else {
                            FilterFunction = "EqualTo";
                        }
                        FilterExpressionQuery = getFilterQuery("SYSTEM_FLAG", rcbsystemflag.get_value(), FilterFunction);
                        if (FilterExpressionQuery != "") {
                            l_filterExpression = l_filterExpression + " AND " + FilterExpressionQuery;
                        }
                    }
                    return l_filterExpression;
                }
                else
                    return l_filterExpression;
            }


            function getFilterQuery(fieldName, FieldValue, filterFunction) {
                var FilterExpressionVal = "";
                var strExpression;
                switch (filterFunction) {
                    case "NoFilter":
                        FilterExpressionVal = " 1 = 1";
                        break;
                    case "Contains":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '%{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "DoesNotContain":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} NOT LIKE '%{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "StartsWith":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '{1}%' ", fieldName, FieldValue);
                            break;
                        }
                    case "EndsWith":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} LIKE '%{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "EqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "NotEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "GreaterThan":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} > '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "LessThan":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} < '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "GreaterThanOrEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} >= '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "LessThanOrEqualTo":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <= '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "Between":
                        if (FieldValue != "") {
                            strExpression = FieldValue.split(" ")
                            FilterExpressionVal = String.format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, new Date(strExpression[0]).format("dd-MMM-yy"), new Date(strExpression[1]).format("dd-MMM-yy"));
                            break;
                        }
                    case "NotBetween":
                        if (FieldValue != "") {
                            strExpression = FieldValue.split(" ")
                            FilterExpressionVal = String.format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression[0], strExpression[1]);
                            break;
                        }
                    case "IsEmpty":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} = '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "NotIsEmpty":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} <> '{1}' ", fieldName, FieldValue);
                            break;
                        }
                    case "IsNull":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" {0} IS NULL ", fieldName);
                            break;
                        }
                    case "NotIsNull":
                        if (FieldValue != "") {
                            FilterExpressionVal = String.format(" NOT {0} IS NULL ", fieldName);
                            break;
                        }
                }
                return FilterExpressionVal;
            }


            function rgCobraEvtDateTypesClient_OnKeyDown(sender, event) {
                //F8 Shortcut
                if (event.keyCode == 119) {
                    $telerik.findElement($find("<% =rgCobraEvtDateTypesClient.ClientID %>").get_element(), "rbEvtDateTypes").click();
                    return false;
                }
                //F6 Shortcut
                else if (event.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                    event.preventDefault();
                    if ($find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                        rgCobraEvtDateTypesClient.clearSelectedItems();
                        rgCobraEvtDateTypesClient.ClientSettings.AllowRowSelect = false;
                        rgCobraEvtDateTypesClient.get_batchEditingManager().addNewRecord(rgCobraEvtDateTypesClient.get_masterTableView());
                    }
                    rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID%>"), '');
                }

                //F4 Shortcut
                else if (event.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                    event.preventDefault();
                    var rgCobraEvtDateTypesClient = $find("<%= rgCobraEvtDateTypesClient.ClientID %>");
                    rgCobraEvtDateTypesClient.get_batchEditingManager()._tryClosedEdits;
                    if (rgCobraEvtDateTypesClient.get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a record to copy");
                        return false;
                    }
                    populateRecFlag = "Y";
                    rgCobraEvtDateTypesClient.get_masterTableView().fireCommand("InitInsert", "");
                    populateRecFlag = "N";
                }
                rgCobraEvtDateTypesClient_OnGridCreated($find("<%= rgCobraEvtDateTypesClient.ClientID%>"), '');
            }


            function imgHotKeys_OnMouseOver(sender, args) {
                var grid = sender.id.split("_")[0];
                var radToolTip = $find("<%= ucHotKeys.ClientID %>" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                if (grid == "rgCobraEvtDateTypesClient") {
                    ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N');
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


            function GetSelectedItem() {
                var masterTableView = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                var currentRecIndex = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                if (currentRecIndex < 0) {
                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }
                    selectedItem = masterTableView.get_selectedItems()[0];
                    if (currentRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;
                }
                else if (currentRecIndex == 0) {
                    alert("No record to copy.");
                    return false;
                }
                else {
                    selectedItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                }
            }


            function rtbcode_OnKeyDown(sender, event) {
                if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    event.preventDefault();
                    var masterTableView = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                    var CBR_EVT_DT_CODE = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        CBR_EVT_DT_CODE = masterTableView.getCellByColumnUniqueName(selectedItem, "CBR_EVT_DT_CODE").children[0].innerHTML;
                    else
                        CBR_EVT_DT_CODE = masterTableView.getCellByColumnUniqueName(selectedItem, "CBR_EVT_DT_CODE").children[0].innerHTML;
                    sender.control.set_value(CBR_EVT_DT_CODE.trim());
                }

            }


            function rtbDesc_OnKeyDown(sender, event) {
                if (event.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    event.preventDefault();
                    var masterTableView = $find("<%= rgCobraEvtDateTypesClient.ClientID %>").get_masterTableView();
                    var DESCRIPTION = "";

                    if (GetSelectedItem() == false)
                        return false;

                    if (selectedItem.get_itemIndexHierarchical() < 0)
                        DESCRIPTION = masterTableView.getCellByColumnUniqueName(selectedItem, "DESCRIPTION").children[0].innerHTML;
                    else
                        DESCRIPTION = masterTableView.getCellByColumnUniqueName(selectedItem, "DESCRIPTION").children[0].innerHTML;
                    sender.control.set_value(DESCRIPTION.trim());
                }

            }

        </script>
    </telerik:RadScriptBlock>
    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
    <div>
        <table id="tblCobraEvtDateTypesClient" runat="server" width="65%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCobraEvtDateTypesClient" runat="server" Width="100%" AllowSorting="true"
                        AutoGenerateColumns="false" AllowFilteringByColumn="true" PageSize="100" PagerStyle-AlwaysVisible="true"
                        GroupPanelPosition="Top" GridLines="None" HeaderStyle-HorizontalAlign="Center"
                        HeaderStyle-Font-Bold="true" AllowMultiColumnSorting="true" OnKeyDown="rgCobraEvtDateTypesClient_OnKeyDown(this,event);">
                        <ValidationSettings ValidationGroup="vgEvtDateTypes" CommandsToValidate="InitInsert,Update"
                            EnableValidation="true" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgCobraEvtDateTypesClient_OnGridCreated" OnCommand="rgCobraEvtDateTypesClient_OnCommand"
                                OnBatchEditOpened="rgCobraEvtDateTypesClient_OnBatchEditOpened" OnRowDataBound="rgCobraEvtDateTypesClient_OnRowDataBound"
                                OnBatchEditOpening="rgCobraEvtDateTypesClient_OnBatchEditOpening" OnBatchEditClosed="rgCobraEvtDateTypesClient_OnBatchEditClosed"
                                OnBatchEditCellValueChanged="rgCobraEvtDateTypesClient_OnBatchEditCellValueChanged" />
                            <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                            InsertItemPageIndexAction="ShowItemOnCurrentPage" EditMode="Batch" ClientDataKeyNames="CBR_EVT_DT_TYP_ID,DESCRIPTION,CBR_EVT_DT_CODE,SYSTEM_FLAG">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <CommandItemSettings AddNewRecordText="Add Cobra Event DateTypes " RefreshText="" />
                            <CommandItemTemplate>
                                <table>
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibaddNewRecordCobraEvents" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return addNewRecordCobraEvtDateTypes_OnClientClick(this);" ToolTip="Add COBRA Event Date Type" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lbaddNewRecordCobraEvents" runat="server" Text="Add COBRA Event Date Type"
                                                CommandName="InitInsert" SkinID="NoBold" OnClientClick="return addNewRecordCobraEvtDateTypes_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 40px; white-space: nowrap" align="left">
                                            <asp:ImageButton ID="ibDescSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                ToolTip="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)" />
                                        </td>
                                        <td style="width: 10px; white-space: nowrap;" align="left">
                                            <asp:LinkButton ID="lbDescSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibDescSaveChanges_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="left">
                                            <asp:ImageButton ID="ibDescCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                ToolTip="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this);" />
                                        </td>
                                        <td align="left" style="width: 23000px; white-space: nowrap;">
                                            <asp:LinkButton ID="lbDescCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibDescCancelChanges_OnClientClick(this)">
                                            </asp:LinkButton>
                                            &nbsp;
                                            <telerik:RadButton ID="rbEvtDateTypes" runat="server" Text="Get Event Date Types(F8)"
                                                OnClientClicking="rbEvtDateTypes_OnClientClicking" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lbClearFilter_OnClientClick(this);"
                                                CommandName="ClearFilter" Visible="true">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lbShowHideFilter" runat="server" Text="Show Filter" OnClientClick="return lbShowHideFilter_OnClientClick(this);"
                                                CommandName="ShowFilter" Visible="true">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 25px">
                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" ImageUrl="~/Picture/HotKeys.png"
                                                Height="18px" Width="18px" OnMouseOver="return imgHotKeys_OnMouseOver(this);" />
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" OnClientClick="return imgRefresh_OnClientClick(this)" ToolTip="Refresh"
                                                CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="CBR_EVT_DT_CODE" FilterControlAltText="Filter CBR_EVT_DT_CODE column"
                                    CurrentFilterFunction="StartsWith" HeaderText="Code" UniqueName="CBR_EVT_DT_CODE"
                                    FilterControlWidth="210px" SortExpression="CBR_EVT_DT_CODE" AutoPostBackOnFilter="false">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbcode" runat="server" Width="215px" OnKeyDown="return rtbcode_OnKeyDown(this,event);"
                                            MaxLength="10" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCode" runat="server" Text="*" ForeColor="Red"> </asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbcode"
                                            ValidationGroup="vgEvtDateTypes" ValidateEmptyText="true" ErrorMessage="Please Enter Code"
                                            ForeColor="Red" Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                              #= CBR_EVT_DT_CODE #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="55px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" HeaderText="Description" UniqueName="DESCRIPTION"
                                    FilterControlAltText="Filter DESCRIPTION column" FilterControlWidth="305px" AutoPostBackOnFilter="false"
                                    SortExpression="DESCRIPTION" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" SkinID="NoBold" Width="300px" OnKeyDown="return rtbDesc_OnKeyDown(this,event);"
                                            MaxLength="60" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDesc" runat="server" Text="*" ForeColor="Red"> </asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                            ValidationGroup="vgEvtDateTypes" ValidateEmptyText="true" ErrorMessage="Please Enter Description"
                                            ForeColor="Red" Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                            #= DESCRIPTION #
                                    </ClientItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="75px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="75px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SYSTEM_FLAG" FilterControlAltText="Filter SYSTEM_FLAG column"
                                    HeaderText="System?" UniqueName="SYSTEM_FLAG" SortExpression="SYSTEM_FLAG" AutoPostBackOnFilter="false"
                                    FilterControlWidth="40px">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbflag" runat="server" Enabled="false" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbflag" runat="server" Enabled="false" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbsystemflag" runat="server" Width="75px" SelectedValue='<%#TryCast(Container,GridItem).OwnerTableView.GetColumn("SYSTEM_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            AutoPostBackOnFilter="false">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="20px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="CobraEvtClientDelCmdClmn"
                                    FilterControlAltText="Filter DelCobraEvt column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="20px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <telerik:RadListBox ID="rlbCobraEvtDateType" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
