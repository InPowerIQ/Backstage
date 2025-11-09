<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSPayees.aspx.vb" Inherits="_1099_IRSPayees"
    EnableEventValidation="false" %>

<%@ Register Src="~/Tools/ucIRSPayees.ascx" TagName="ucIRSPayees" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style runat="server" type="text/css">
        .rbDecorated
        {
            width: 60px;
        }
    </style>
</head>
<body>
    <form id="fmIRSPayees" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIRSPayees" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpIRSPayees" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramIRSPayees" runat="server">
                <ClientEvents OnRequestStart="OnRequestStart" />
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblIRSPayees">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblIRSPayees" LoadingPanelID="ralpIRSPayees" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpIRSPayees" />
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbIRSPayees" runat="server">
                <script type="text/javascript">
                    var name, first_name, pty_id, address, assignSelectedItemFlag = "N", currEditRow;

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                    function pageLoad() {
                        var rgACHAgreements = $find("<%= rgACHAgreements.ClientID %>");
                        rgACHAgreements.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgACHAgreements.get_element(), "lnkACHClearFilter").style.display = "none";
                        BindACHAgrGrid();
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

                    function OnRequestStart(sender, args) {
                        if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                            args.set_enableAjax(false);
                        }
                    }

                    function rntbYear_OnBlur(sender, args) {
                        var length = sender.get_value().toString().length;
                        if (length != 4 && length != 0) {
                            alert("The year should be in the format 'YYYY'");
                            return false;
                        }
                    }

                    function ibSearchPayee_OnClientClick() {
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        if (grid.get_batchEditingManager() != null) {
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                                var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                                if (res == false)
                                    return false;
                            }
                        }
                        ucIRSPayeeSearch();
                        return false;
                    }

                    function ucIRSPayeeSearchReturn(irs_payee_id, tin, year) {
                        document.getElementById("<%= hfIRSPayeeID.ClientID %>").value = irs_payee_id;
                        document.getElementById("<%= hfIRSYear.ClientID %>").value = year;
                        document.getElementById("<%= hfInsTin.ClientID %>").value = tin;
                        $find("<%= rbHiddenForPostBack.ClientID %>").click();
                    }

                    function rbUpdate_OnClientClicking(sender, args) {
                        if (Page_ClientValidate("vgIRSPayees") == false) {
                            Page_BlockSubmit = false;
                            return false;
                        }
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false) {
                                args.set_cancel(true);
                                return false;
                            }
                        }
                        if (sender.get_id().indexOf("rbUpdate") != -1) {
                            ws1099.CheckPrinted1099(document.getElementById("<%= hfIRSPayeeID.ClientID %>").value, CheckPrinted1099Success, CheckPrinted1099Failure);
                            args.set_cancel(true);
                        }
                        if (sender.get_id().indexOf("rbDelete") != -1) {
                            if (confirm("Are you sure you want to delete this Payee?") == false) {
                                args.set_cancel(true);
                            }
                        }
                    }

                    function CheckPrinted1099Success(retVal) {
                        retVal = retVal.split("|");
                        if (retVal[0] == "SUCCESS" && retVal[1] == undefined) {
                            updateIRSPayeeFlag = "Y";
                            $telerik.findControl(document, "rbUpdate").click();
                        }
                        else if (retVal[0] == "SUCCESS" && retVal[1] != undefined) {
                            alert("For this Payee, the system found " + retVal[1] + " Form(s) of 1099 to be Re-Printed if the current information changes. Please change the information using Payee Updation Screen");
                        }
                        else {
                            alert(retVal[1]);
                        }
                    }

                    function CheckPrinted1099Failure(result) {
                        alert(result.get_message());
                    }

                    // for multiple selection of providers
                    function ibSearchProvider_OnClientClick(sender, args) {
                        var ptyID = $telerik.findControl($find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[2], "rtbPtyID").get_value();
                        // assign value for currEditRow if the pty_id is entered for the row so that it will not be overwritten.
                        if (ptyID != "")
                            currEditRow = "";
                        else
                            currEditRow = $find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager().get_currentlyEditedRow();
                        $find("<%= rtbName.ClientID %>").set_value("");
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rgAssignProviders.ClientID %>").clearSelectedItems();
                        $find("<%= rwAssignProviders.ClientID %>").show();
                        EmptyProvidersGrid();
                        return false;
                    }

                    function rgAssignProviders_OnCommand(sender, args) {
                        BindProvidersGrid();
                        args.set_cancel(true);
                    }

                    function rbProviderFind_OnClientClicked(sender, args) {
                        BindProvidersGrid();
                    }

                    function BindProvidersGrid() {
                        $find("<%= ralpIRSPayees.ClientID %>").show("<%= tblIRSPayees.ClientID %>");
                        var filterCond = "";
                        var masterTableView = $find("<%= rgAssignProviders.ClientID %>").get_masterTableView();

                        if ($find("<%= rtbName.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND p.name LIKE '" + $find("<%= rtbName.ClientID %>").get_value() + "%'";
                        }
                        if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                            filterCond = filterCond + " AND p.first_name LIKE '" + $find("<%= rtbFirstName.ClientID %>").get_value() + "%'";
                        }
                        var payee_tin = "";
                        if ($telerik.findControl(document, "rtbTin") != null) {
                            payee_tin = $telerik.findControl(document, "rtbTin").get_value();
                        }
                        PageMethods.GetProvidersList(payee_tin, masterTableView.get_sortExpressions().toString(), filterCond, GetProvidersListSuccess, GetProvidersListFailure);
                    }

                    function GetProvidersListSuccess(ProvidersList) {
                        var rgAssignProviders = $find("<%= rgAssignProviders.ClientID %>").get_masterTableView();
                        if (ProvidersList.length > 0) {
                            if (ProvidersList[0].ErrMsg == "SUCCESS") {
                                rgAssignProviders.set_virtualItemCount(ProvidersList[0].RowCount);
                                rgAssignProviders.set_dataSource(ProvidersList);
                                rgAssignProviders.dataBind();
                                rgIRSPayeeProviders_OnGridCreated($find("<%= rgIRSPayeeProviders.ClientID %>"), '');
                            }
                            else {
                                alert(ProvidersList[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyProvidersGrid();
                        }
                        $find("<%= rwAssignProviders.ClientID %>").set_height(document.getElementById("<%= tblIRSProviders.ClientID %>").clientHeight + 50);
                        $find("<%= rtbName.ClientID %>").focus();
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%= tblIRSPayees.ClientID %>");
                        return false;
                    }

                    function GetProvidersListFailure(result) {
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%= tblIRSPayees.ClientID %>");
                        alert(result.get_message());
                    }

                    function EmptyProvidersGrid() {
                        $find("<%= rgAssignProviders.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgAssignProviders.ClientID %>").get_masterTableView().dataBind();
                        $find("<%= rwAssignProviders.ClientID %>").set_height(document.getElementById("<%= tblIRSProviders.ClientID %>").clientHeight + 50);
                        $find("<%= rtbName.ClientID %>").focus();
                        rgIRSPayeeProviders_OnGridCreated($find("<%= rgIRSPayeeProviders.ClientID %>"), '');
                        rgIRSPayeeProviders_OnGridCreated($find("<%= rgAttachments.ClientID %>"), '');
                    }

                    function ProviderSearchTextBoxKeyPress(sender, event) {
                        if (event.keyCode == 13 || event.keyCode == 10) {
                            BindProvidersGrid();
                        }
                    }

                    function rbOk_OnClientClicked(sender, args) {
                        var rgAssignProviders = $telerik.findControl(document, "rgAssignProviders");
                        var selectedItemsCount = rgAssignProviders.get_selectedItems().length;
                        for (selectedItemIndex = 0; selectedItemIndex < selectedItemsCount; selectedItemIndex++) {
                            name = rgAssignProviders.get_selectedItems()[selectedItemIndex]._dataItem["Name"];
                            first_name = rgAssignProviders.get_selectedItems()[selectedItemIndex]._dataItem["FirstName"];
                            pty_id = rgAssignProviders.get_selectedItems()[selectedItemIndex]._dataItem["PtyID"];
                            if (currEditRow != "" && selectedItemIndex == 0) {
                                $find("<%= rgIRSPayeeProviders.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                                $telerik.findElement($find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[0], "lblEdName").innerHTML = name;
                                if (first_name != null)
                                    $telerik.findElement($find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[1], "lblEdFirstName").innerHTML = first_name;
                                $telerik.findControl($find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().cells[2], "rtbPtyID").set_value(pty_id);
                            }
                            else {
                                assignSelectedItemFlag = "Y";
                                $find("<%= rgIRSPayeeProviders.ClientID %>").get_masterTableView().fireCommand("InitInsert", '');
                                assignSelectedItemFlag = "N";
                            }
                        }
                        $find("<%= rwAssignProviders.ClientID %>").close();
                    }

                    function rbCancel_OnClientClicked(sender, args) {
                        $find("<%= rwAssignProviders.ClientID %>").close();
                    }

                    function rgIRSPayeeProviders_OnCommand(sender, args) {
                        if (document.getElementById("<%= hfIRSPayeeID.ClientID %>").value == "") {
                            alert("Please select/add Payee.");
                            args.set_cancel(true);
                        }
                        if ($find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager() != null && (args.get_commandName() != "BatchEdit" && args.get_commandName() != "RebindGrid" && args.get_commandName() != "InitInsert" && args.get_commandName() != "Delete")) {
                            if ($find("<%= rgIRSPayeeProviders.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgIRSPayeeProviders.ClientID %>").get_masterTableView())) {
                                var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                                if (res == false)
                                    args.set_cancel(true);
                            }
                        }
                    }

                    function rgIRSPayeeProviders_OnGridCreated(sender, args) {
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
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (((browserWinHeight - 250) / 2) - 40 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            //                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                            //                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = ((browserWinHeight - 250) / 2) - 40 + "px";
                            //                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                            //                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = scrollArea.getElementsByTagName("table")[0].clientWidth + "px";
                        }
                        if (sender.get_id().indexOf("rgIRSPayeeProviders") != -1) {
                            if (window.innerWidth < 1100) {
                                sender.get_element().style.width = 100 + "%";
                            }
                            else {
                                sender.get_element().style.width = "1100px";
                            }
                        }
                        if (sender.get_id().indexOf("rgACHAgreements") != -1) {
                            if (window.innerWidth < 1500) {
                                sender.get_element().style.width = 100 + "%";
                            }
                            else {
                                sender.get_element().style.width = "1500px";
                            }
                        }
                        if (sender.get_id().indexOf("rgACHAttachments") != -1) {
                            if (window.innerWidth < 550) {
                                sender.get_element().style.width = 100 + "%";
                            }
                            else {
                                sender.get_element().style.width = "550px";
                            }
                            if (((browserWinHeight - 250) / 2) - 40 > dataHeight) {
                                scrollArea.style.height = dataHeight + 27 + "px";
                            }
                            else {
                                scrollArea.style.height = ((browserWinHeight - 250) / 2) - 40 + "px";
                            }
                        }
                        if (sender.get_id().indexOf("rgAttachments") != -1) {
                            if (window.innerWidth < 550) {
                                sender.get_element().style.width = 100 + "%";
                            }
                            else {
                                sender.get_element().style.width = "550px";
                            }
                        }
                    }

                    function rgIRSPayeeProviders_OnRowDeleted() {
                        rgIRSPayeeProviders_OnGridCreated($find('<%= rgIRSPayeeProviders.ClientID%>'), '');
                    }

                    function rgIRSPayeeProviders_OnBatchEditOpening(sender, args) {
                        if (args.get_row().id.toString().indexOf("-") == -1)
                            args.set_cancel(true);
                    }

                    function rgIRSPayeeProviders_OnBatchEditOpened(sender, args) {
                        if (assignSelectedItemFlag == "Y") {
                            if (args.get_columnUniqueName() == "PTY_ID") {
                                var rtbPtyID = $telerik.findControl(args.get_cell(), "rtbPtyID");
                                rtbPtyID.set_value(pty_id);
                            }
                            if (args.get_columnUniqueName() == "NAME") {
                                var lblEdName = $telerik.findElement(args.get_cell(), "lblEdName");
                                lblEdName.innerHTML = name;
                            }
                            if (args.get_columnUniqueName() == "FIRST_NAME") {
                                var lblEdFirstName = $telerik.findElement(args.get_cell(), "lblEdFirstName");
                                if (first_name != null)
                                    lblEdFirstName.innerHTML = first_name;
                            }
                        }
                        if (args.get_columnUniqueName() == "ADDRESS") {
                            var lblEdAddress = $telerik.findElement(args.get_cell(), "lblEdAddress");
                            lblEdAddress.innerHTML = "100";
                            if (args.get_row().id.indexOf("-") != -1) {
                                for (var i = 0; i < $find('<%= rgIRSPayeeProviders.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                    var row = $find('<%= rgIRSPayeeProviders.ClientID%>').get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        $find('<%= rgIRSPayeeProviders.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "Delete").style.visibility = "hidden";
                                    else
                                        break;
                                }
                            }
                            rgIRSPayeeProviders_OnGridCreated($find('<%= rgIRSPayeeProviders.ClientID%>'), '');
                        }
                    }

                    function rgIRSPayeeProviders_OnBatchEditClosed(sender, args) {
                        if (args.get_columnUniqueName() == "ADDRESS") {
                            if (args.get_row().id.indexOf("-") != -1) {
                                for (var i = 0; i < $find('<%= rgIRSPayeeProviders.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                                    var row = $find('<%= rgIRSPayeeProviders.ClientID%>').get_masterTableView().get_dataItems()[i];
                                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                                        $find('<%= rgIRSPayeeProviders.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "Delete").style.visibility = "";
                                    else
                                        break;
                                }
                            }
                            rgIRSPayeeProviders_OnGridCreated($find('<%= rgIRSPayeeProviders.ClientID%>'), '');
                        }
                    }

                    function ibAddNewRecord_Click(sender, args) {
                        if (document.getElementById("<%= hfIRSPayeeID.ClientID %>").value == "") {
                            alert("Please select/add Payee.");
                            return false;
                        }
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        grid.get_masterTableView().fireCommand("InitInsert", "");
                        return false;
                    }

                    function ibSaveChanges_OnClientClick(sender, args) {
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        var ptyIdList = new Array(), l_pty_id;
                        var dataItemCount = grid.get_masterTableView().get_dataItems().length;
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) { // check whether the new items has duplicate only if the table has changes.
                            for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                                if (grid.get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0) {    // Check only for new items as edit is not allowed.
                                    if ($telerik.findControl(grid.get_masterTableView().getCellByColumnUniqueName(grid.get_masterTableView().get_dataItems()[itemIndex], "PTY_ID"), "rtbPtyID") != null)
                                        l_pty_id = $telerik.findControl(grid.get_masterTableView().getCellByColumnUniqueName(grid.get_masterTableView().get_dataItems()[itemIndex], "PTY_ID"), "rtbPtyID").get_value();
                                    else
                                        l_pty_id = grid.get_masterTableView().getCellByColumnUniqueName(grid.get_masterTableView().get_dataItems()[itemIndex], "PTY_ID").innerText;
                                    ptyIdList.push(l_pty_id);       // add all the party id in the array.                               
                                }
                                else
                                    break;
                            }
                            ptyIdList.sort();  // sort the array.                        
                            var listCount = ptyIdList.length;
                            for (arrayIndex = 0; arrayIndex < listCount - 1; arrayIndex++) {
                                if (parseInt(ptyIdList[arrayIndex]) == parseInt(ptyIdList[arrayIndex + 1])) {       // Check for duplicate. 
                                    alert("Same Provider is assigned more than once. Party ID '" + ptyIdList[arrayIndex] + "'");
                                    return false;
                                }
                            }
                        }
                        if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            alert("No changes to save.");
                            return false;
                        }
                        grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                        return false;
                    }

                    function ibCancelChanges_OnClientClick(sender, args) {
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                        grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                        return false;
                    }

                    function lbAssProvClearFilter_OnClientClick() {
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        if (grid.get_batchEditingManager() != null) {
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                                var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                                if (res == false)
                                    return false;
                            }
                        }
                    }

                    function ucAttachmentClose() {
                        document.getElementById("<%= hfSelItemIndexForAttach.ClientID %>").value = "";
                    }

                    function imgAttachment_OnClientClick(pty_id, item_index) {
                        var grid = $find("<%= rgIRSPayeeProviders.ClientID %>");
                        if (grid.get_batchEditingManager() != null) {
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                                var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                                if (res == false)
                                    return false;
                            }
                        }
                        $find("<%= rgIRSPayeeProviders.ClientID %>").get_masterTableView().selectItem(item_index);
                        // Modified by Karthik on 10-06-2016
                        document.getElementById("<%= hfSelItemIndexForAttach.ClientID %>").value = item_index;
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "PTY_ID";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfPtyId").value = pty_id;

                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();

                        return false;
                    }

                    function ibViewAttachmentPayees_OnClientClick(att_id, item_index) {
                        $find("<%= ralpIRSPayees.ClientID %>").show("<%= tblIRSPayees.ClientID %>");
                        $find("<%= rgAttachments.ClientID %>").get_masterTableView().selectItem(item_index);
                        wsBackStage.GetAttachmentImage(att_id, GetAttachmentImageSuccess, GetAttachmentImageFailure);
                        return false;
                    }

                    function GetAttachmentImageSuccess(retval) {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                        if (retval.split("|")[0] != "SUCCESS") {
                            alert(retval.split("|")[0]);
                        }
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%= tblIRSPayees.ClientID %>");
                    }

                    function GetAttachmentImageFailure(retval) {
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%= tblIRSPayees.ClientID %>");
                        alert(retval.get_message());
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

                    //ACHAgreements

                    function rgACHAgreements_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Edit") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfACHAgrID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ach_agr_id");
                            $find("<%=rtbBankName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_name"));
                            var rcbAccType = $find("<%=rcbAccType.ClientID %>");
                            rcbAccType.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("account_type"));
                            rcbAccType.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("account_type"));
                            $find("<%=rtbRoutingNumber.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("routing_number"));
                            $find("<%=rtbAccNumber.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("account_number"));
                            $find("<%=rtbTaxID.ClientID %>").set_value(document.getElementById("<%= hfInsTin.ClientID %>").value);
                            $find("<%=rtbBankAddress.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_street_address"));
                            $find("<%=rtbBankCity.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_city"));
                            $find("<%=rtbBankState.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_state"));
                            $find("<%=rntbBankZip.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_zip"));
                            $find("<%=rtbPhoneNum.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_phone_num"));
                            $find("<%=rtbContact.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_contact_person"));
                            $find("<%=rtbContactName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contact"));
                            $find("<%=rtbContactEmail.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contact_email"));
                            $find("<%=rtbContactNum.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("contact_phone_num"));
                            $find("<%=rdpEffectiveDate.ClientID %>").get_dateInput().set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("effective_date"));
                            $find("<%=rtbComments.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("comments"));
                            ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), false);
                            $('#' + "<%=rtbBankName.ClientID %>").attr('readonly', false);
                            $('#' + "<%=rtbRoutingNumber.ClientID %>").attr('readonly', false);
                            $('#' + "<%=rtbAccNumber.ClientID %>").attr('readonly', false);
                            $('#' + "<%=rtbTaxID.ClientID %>").attr('readonly', true);
                            $find("<%=rdpEffectiveDate.ClientID %>").set_enabled(true);
                            $find("<%=rcbAccType.ClientID %>").enable();
                            var termDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("termination_date");
                            if (termDate != "" || termDate != null)
                                $find("<%=rdpTerminationDate.ClientID %>").get_dateInput().set_value(termDate);
                            else
                                $find("<%=rdpTerminationDate.ClientID %>").get_dateInput().set_value("");
                            PageMethods.EditACHAgreements(document.getElementById("<%= hfACHAgrID.ClientID %>").value, EditACHAgreementsSuccess, EditACHAgreementsFailure);
                            $find("<%= rwACHAgreement.ClientID %>").set_title("Edit Bank: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_name"));
                            $find("<%= rwACHAgreement.ClientID %>").show();
                        }
                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Bank Detail - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("bank_name") + "?")) {
                                wsClaims.InsertUpdDelACHAgreement("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ach_agr_id"), "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", InsertUpdDelACHAgreementSuccess, InsertUpdDelACHAgreementFailure);
                            }
                        }

                        if ((args.get_commandName() == "Page" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter")) {
                            BindACHAgrGrid();
                        }
                    }

                    function EditACHAgreementsSuccess(result) {
                        if (result.split("|")[0] != 0) {
                            $('#' + "<%=rtbBankName.ClientID %>").attr('readonly', true);
                            $('#' + "<%=rtbRoutingNumber.ClientID %>").attr('readonly', true);
                            $('#' + "<%=rtbAccNumber.ClientID %>").attr('readonly', true);
                            $('#' + "<%=rtbTaxID.ClientID %>").attr('readonly', true);
                            $find("<%=rdpEffectiveDate.ClientID %>").set_enabled(false);
                            $find("<%=rcbAccType.ClientID %>").disable();
                        }
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%= tblIRSPayees.ClientID %>");
                    }

                    function EditACHAgreementsFailure(result) {
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%=tblIRSPayees.ClientID %>");
                        $find("<%= rwACHAgreement.ClientID %>").close();
                        alert(result.get_message());
                    }

                    function BindACHAgrGrid(sender, args) {
                        $find("<%=ralpIRSPayees.ClientID %>").show("<%=tblIRSPayees.ClientID %>");
                        var masterTableView = $find("<%= rgACHAgreements.ClientID%>").get_masterTableView();
                        wsClaims.GetACHAgreements(document.getElementById("<%= hfIRSPayeeID.ClientID %>").value, "", masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetACHAgreementsSuccess, GetACHAgreementsFailure);
                    }

                    function GetACHAgreementsSuccess(result) {
                        var rgACHAgreements = $find("<%= rgACHAgreements.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgACHAgreements.set_dataSource(result);
                                rgACHAgreements.dataBind();
                                rgIRSPayeeProviders_OnGridCreated($find("<%= rgACHAgreements.ClientID %>"), '');
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            EmptyACHAgrGrid();
                            $find("<%=ralpIRSPayees.ClientID %>").hide("<%=tblIRSPayees.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpIRSPayees.ClientID %>").hide("<%=tblIRSPayees.ClientID %>");
                    }

                    function GetACHAgreementsFailure(result) {
                        $find("<%=ralpIRSPayees.ClientID %>").hide("<%=tblIRSPayees.ClientID %>");
                        alert(result.get_message());
                    }

                    function EmptyACHAgrGrid() {
                        $find("<%=rgACHAgreements.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                        $find("<%=rgACHAgreements.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%=rgACHAgreements.ClientID %>").get_masterTableView().dataBind();
                        rgIRSPayeeProviders_OnGridCreated($find("<%= rgACHAgreements.ClientID %>"), '');
                        rgIRSPayeeProviders_OnGridCreated($find("<%= rgACHAttachments.ClientID %>"), '');
                    }

                    function addACHAgreements_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfIRSPayeeID.ClientID %>").value == "") {
                            alert("Please select/add Payee. ");
                            return false;
                        }
                        else if (document.getElementById("<%= hfInsYear.ClientID %>").value != 0) {
                            alert("Please select the year - [0]. ");
                            return false;
                        }

                        $('#' + "<%=rtbBankName.ClientID %>").attr('readonly', false);
                        $('#' + "<%=rtbRoutingNumber.ClientID %>").attr('readonly', false);
                        $('#' + "<%=rtbAccNumber.ClientID %>").attr('readonly', false);
                        $find("<%=rtbTaxID.ClientID %>").set_value(document.getElementById("<%= hfInsTin.ClientID %>").value);
                        $('#' + "<%=rtbTaxID.ClientID %>").attr('readonly', true);
                        ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), false);
                        $find("<%=rdpEffectiveDate.ClientID %>").set_selectedDate(new Date);
                        $find("<%=rcbAccType.ClientID %>").set_text("CHECKING");
                        $find("<%=rcbAccType.ClientID %>").set_value("CHECKING");
                        $find("<%=rdpEffectiveDate.ClientID %>").set_enabled(true);
                        ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), true);
                        $find("<%=rcbAccType.ClientID %>").enable();
                        $find("<%= rwACHAgreement.ClientID %>").set_title("Add ACH Agreements");
                        $find("<%= rwACHAgreement.ClientID %>").show();
                        $find("<%=rtbBankName.ClientID %>").focus();
                        return false;
                    }

                    function lnkACHShowFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if (document.getElementById("<%= hfIRSPayeeID.ClientID %>").value == "") {
                                alert("Please select/add Payee. ");
                                return false;
                            }
                            else {
                                $find("<%= rgACHAgreements.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgACHAgreements.ClientID%>").get_element(), "lnkACHClearFilter").style.display = "";
                                ClearAddFilterACH();
                            }
                        }
                        else {
                            $find("<%= rgACHAgreements.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgACHAgreements.ClientID%>").get_element(), "lnkACHClearFilter").style.display = "none";
                            ClearAddFilterACH();
                        }
                        return false;
                    }

                    function lnkACHClearFilter_OnClientClick(sender) {
                        ClearAddFilterACH();
                        return false;
                    }

                    function ClearAddFilterACH() {
                        var rgACHAgreements = $find("<%= rgACHAgreements.ClientID %>");
                        var filterRow = $telerik.$(rgACHAgreements.get_element()).find(".rgFilterRow");
                        var bankName = $telerik.findElement(filterRow[0], "bank_name");
                        var accType = $telerik.findElement(filterRow[0], "account_type");
                        var routingNumber = $telerik.findElement(filterRow[0], "routing_number");
                        var accNumber = $telerik.findElement(filterRow[0], "account_number");
                        var taxID = $telerik.findElement(filterRow[0], "tax_id");
                        var bankAddress = $telerik.findElement(filterRow[0], "bank_street_address");
                        var bankCity = $telerik.findElement(filterRow[0], "bank_city");
                        var bankState = $telerik.findElement(filterRow[0], "bank_state");
                        var bankZip = $telerik.findElement(filterRow[0], "bank_zip");
                        var phoneNum = $telerik.findElement(filterRow[0], "bank_phone_num");
                        var contact = $telerik.findElement(filterRow[0], "bank_contact_person");
                        var contactName = $telerik.findElement(filterRow[0], "contact");
                        var contactEmail = $telerik.findElement(filterRow[0], "contact_email");
                        var contactNum = $telerik.findElement(filterRow[0], "contact_phone_num");
                        var comment = $telerik.findElement(filterRow[0], "comments");
                        var effDate = $telerik.findElement(filterRow[0], "effective_date");
                        var termDate = $telerik.findElement(filterRow[0], "termination_date");
                        rgACHAgreements.get_masterTableView().get_filterExpressions().clear();

                        if (bankName.value != "" || accType.value != "" || routingNumber.value != "" || accNumber.value != "" || taxID.value != "" || bankAddress.value != "" || bankCity.value != "" || bankState.value != "" || bankZip.value != "" || phoneNum.value != "" || contact.value != "" || contactName.value != "" || contactEmail.value != "" || contactNum.value != "" || comment.value != "" || effDate.value != "" || termDate.value != "") {
                            if (document.getElementById("<%= hfACHAgrID.ClientID %>").value != "") {
                                BindACHAgrGrid();
                            }
                        }
                        bankName.value = "";
                        accType.value = "";
                        routingNumber.value = "";
                        accNumber.value = "";
                        taxID.value = "";
                        bankAddress.value = "";
                        bankCity.value = "";
                        bankState.value = "";
                        bankZip.value = "";
                        phoneNum.value = "";
                        contact.value = "";
                        contactName.value = "";
                        contactEmail.value = "";
                        contactNum.value = "";
                        comment.value = "";
                        effDate.value = "";
                        termDate.value = "";
                        BindACHAgrGrid();
                        return false;
                    }

                    function imgRefreshACH_OnClientClick(sender, args) {
                        BindACHAgrGrid();
                        return false;
                    }

                    function rbSaveACH_OnClientClicked(sender, args) {
                        var mode = "";
                        var effectiveDate, achagrID, irsPayeeID;
                        var rdpTerminationDate = "";
                        ValidatorEnable(document.getElementById("<%= rfvBankName.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAccType.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvRoutingNumber.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAccNumber.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), true);
                        if (!Page_ClientValidate("vgBank")) {
                            return false;
                        }
                        irsPayeeID = document.getElementById("<%= hfIRSPayeeID.ClientID %>").value;
                        achagrID = document.getElementById("<%= hfACHAgrID.ClientID %>").value;
                        effectiveDate = $find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var termDate = "";
                        if (($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != "")) {
                            termDate = $find("<%=rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        effectiveDate = new Date(effectiveDate);
                        termDate = new Date(termDate);
                        if (document.getElementById("<%= hfACHAgrID.ClientID %>").value == "") {
                            mode = "INSERT";
                            if (termDate < effectiveDate) {
                                if (confirm("This bank account record will be considered as termed or deleted record .  Are you sure you want to change this ? ") == false) {
                                    ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), false);
                                }
                            }
                        }
                        else {
                            mode = "UPDATE";
                            if (termDate < effectiveDate) {
                                if (confirm("This bank account record will be considered as termed or deleted record .  Are you sure you want to change this ? ") == false) {
                                    ValidatorEnable(document.getElementById("<%= cvTerminationDate.ClientID %>"), false);
                                }
                            }
                        }
                        if (($find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate() != "")) {
                            var rdpEffectiveDate = $find("<%=rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        if (($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpTerminationDate.ClientID %>").get_selectedDate() != "")) {
                            rdpTerminationDate = $find("<%=rdpTerminationDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        var rtbBankName = $find("<%=rtbBankName.ClientID %>").get_value();
                        var rcbAccType = $find("<%=rcbAccType.ClientID %>").get_value();
                        var rtbRoutingNumber = $find("<%=rtbRoutingNumber.ClientID %>").get_value();
                        var len = $find("<%=rtbRoutingNumber.ClientID %>").get_value().toString().length;
                        if (len != 9) {
                            alert("Routing number should be 9 digit.");
                            return false;
                        }
                        var rtbAccNumber = $find("<%=rtbAccNumber.ClientID %>").get_value();
                        var rtbTaxID = $find("<%=rtbTaxID.ClientID %>").get_value();
                        var rtbBankAddress = $find("<%=rtbBankAddress.ClientID %>").get_value();
                        var rtbBankCity = $find("<%=rtbBankCity.ClientID %>").get_value();
                        var rtbBankState = $find("<%=rtbBankState.ClientID %>").get_value();
                        var rtbPhoneNum = $find("<%=rtbPhoneNum.ClientID %>").get_value();
                        var rtbContact = $find("<%=rtbContact.ClientID %>").get_value();
                        var rtbContactName = $find("<%=rtbContactName.ClientID %>").get_value();
                        var rtbContactEmail = $find("<%=rtbContactEmail.ClientID %>").get_value();
                        var rtbContactNum = $find("<%=rtbContactNum.ClientID %>").get_value();
                        var rtbComments = $find("<%=rtbComments.ClientID %>").get_value();
                        var rntbBankZip = $find("<%=rntbBankZip.ClientID %>").get_value();
                        var length = $find("<%=rntbBankZip.ClientID %>").get_value().toString().length;
                        if (length != "" && length != 5 && length != 9) {
                            alert("Please enter a valid Zip code");
                            return false;
                        }
                        wsClaims.InsertUpdDelACHAgreement(mode, achagrID, irsPayeeID, "", rtbBankName, rcbAccType, rtbRoutingNumber, rtbAccNumber, rtbTaxID, rdpEffectiveDate, rdpTerminationDate, rtbBankAddress, rtbBankCity, rtbBankState, rntbBankZip, rtbPhoneNum, rtbContact, rtbContactName, rtbContactEmail, rtbContactNum, rtbComments, InsertUpdDelACHAgreementSuccess, InsertUpdDelACHAgreementFailure);
                        $find("<%= ralpIRSPayees.ClientID %>").show("<%=tblIRSPayees.ClientID %>");
                        return false;
                    }

                    function InsertUpdDelACHAgreementSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= ralpIRSPayees.ClientID %>").hide("<%=rwACHAgreement.ClientID %>");
                            $find("<%= rwACHAgreement.ClientID %>").close();
                            BindACHAgrGrid();
                            rgIRSPayeeProviders_OnGridCreated($find("<%= rgACHAgreements.ClientID %>"), '');
                        }
                        else if ((result.split("|")[0] >= 1) && (result.split("|")[1] >= 1)) {
                            alert("Cannot delete this record since it has transaction/attachments.");
                        }
                        else if (result.split("|")[0] >= 1) {
                            alert("Cannot delete this record since it has attachments");
                        }
                        else if (result.split("|")[1] >= 1) {
                            alert("Cannot delete this record since it has transaction.");
                        }
                        else if (result.split("|")[0] != "SUCCESS") {
                            alert("Already Active Record exists in ACH_AGREEMENTS.");
                        }
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%= tblIRSPayees.ClientID %>");
                    }

                    function InsertUpdDelACHAgreementFailure(result) {
                        $find("<%= ralpIRSPayees.ClientID %>").hide("<%=tblIRSPayees.ClientID %>");
                        $find("<%= rwACHAgreement.ClientID %>").close();
                        alert(result.get_message());
                    }

                    function rwACHAgreement_OnClientClose(sender, args) {
                        $find("<%=rtbBankName.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvBankName.ClientID %>"), false);
                        $find("<%=rcbAccType.ClientID %>").clearSelection();
                        ValidatorEnable(document.getElementById("<%= rfvAccType.ClientID %>"), false);
                        $find("<%=rtbRoutingNumber.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvRoutingNumber.ClientID %>"), false);
                        $find("<%=rtbAccNumber.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvAccNumber.ClientID %>"), false);
                        $find("<%=rtbTaxID.ClientID %>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvTaxID.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), false);
                        $find("<%=rdpTerminationDate.ClientID %>").clear();
                        document.getElementById("<%= hfACHAgrID.ClientID%>").value = "";
                        $find("<%=rtbBankAddress.ClientID %>").clear();
                        $find("<%=rtbBankState.ClientID %>").clear();
                        $find("<%=rtbBankCity.ClientID %>").clear();
                        $find("<%=rntbBankZip.ClientID %>").clear();
                        $find("<%=rtbPhoneNum.ClientID %>").clear();
                        $find("<%=rtbContact.ClientID %>").clear();
                        $find("<%=rtbContactName.ClientID %>").clear();
                        $find("<%=rtbContactEmail.ClientID %>").clear();
                        $find("<%=rtbContactNum.ClientID %>").clear();
                        $find("<%=rtbComments.ClientID %>").clear();
                        $find("<%= rcbAccType.ClientID %>").hideDropDown();
                    }

                    function rbCancelACH_OnClientClicked(sender, args) {
                        $find("<%= rwACHAgreement.ClientID %>").close();
                    }

                    function imgACHAttachment_onclick(sender) {
                        var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                        var achAgrID = $find("<%= rgACHAgreements.ClientID %>").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("ach_agr_id");
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfCurrentContextAttchmtId").value = "IRS_PAYEE_ID";
                        document.getElementById("<%=ucClientAttachments.ClientID %>_hfACHAgrID").value = achAgrID;
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfPtyId").value = "";
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                        return false;
                    }

                    function rtsIRSPayeesTabs_OnClientTabSelected(sender, args) {
                        if (sender.get_selectedTab().get_value() == "AssignedProv") {
                            BindProvidersGrid();
                        }
                        if (sender.get_selectedTab().get_value() == "ACHAgreements") {
                            BindACHAgrGrid();
                        }
                    }

                    function ibViewACHAttachment_OnClientClick(att_id, item_index) {
                        $find("<%= ralpIRSPayees.ClientID %>").show("<%= tblACHAgr.ClientID %>");
                        $find("<%= rgACHAttachments.ClientID %>").get_masterTableView().selectItem(item_index);
                        wsBackStage.GetAttachmentImage(att_id, GetAttachmentImageSuccess, GetAttachmentImageFailure);
                        return false;
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblIRSPayees" runat="server" style="table-layout: fixed;">
                <tr>
                    <td>
                        <UC:ucIRSPayees ID="ucIRSPayees" runat="server" />
                        <telerik:RadButton ID="rbHiddenForPostBack" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <telerik:RadDataForm ID="rdfIRSPayees" runat="server" DataSourceCount="0" ResolvedRenderMode="Classic"
                            DataKeyNames="IRS_PAYEE_ID" ValidationSettings-ValidationGroup="vgIRSPayees"
                            DataSourceID="edsIRSPayees">
                            <ItemTemplate>
                            </ItemTemplate>
                             <InsertItemTemplate>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 42px;">
                                        <asp:ImageButton ID="ibInsSearchPayee" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Payee" Width="18px" Height="18px" OnClientClick="return ibSearchPayee_OnClientClick(this);" />
                                    </td>
                                    <td style="width: 22px;">
                                        <asp:Label ID="lblInsTin" runat="server" Text="TIN" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 114px;">
                                        <telerik:RadTextBox ID="rtbInsTin" runat="server" Text='<%# Bind("PAYEE_TIN") %>'
                                            MaxLength="9" Style="text-transform: uppercase;" Width="100px" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblTinMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 53px;">
                                        <asp:Label ID="lblInsTinType" runat="server" Text="TIN Type" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 134px;">
                                        <telerik:RadComboBox ID="rcbInsTinType" runat="server" Width="120px" SelectedValue='<%# Bind("TIN_TYPE") %>'
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" TabIndex="2">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="EIN" Value="1" runat="server" />
                                                <telerik:RadComboBoxItem Text="SSN/TIN" Value="2" runat="server" Selected="true" />
                                                <telerik:RadComboBoxItem Text="N/A" Value="3" runat="server" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td style="width: 27px;">
                                        <asp:Label ID="lblInsYear" runat="server" Text="Year" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 114px;">
                                        <telerik:RadNumericTextBox ID="rntbInsYear" runat="server" DataType="INT32" DbValue='<%# Bind("IRS_YEAR") %>'
                                            MaxLength="4" Width="100px" TabIndex="3">
                                            <ClientEvents OnBlur="rntbYear_OnBlur" />
                                            <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblYearMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 100px;">
                                        <asp:Label ID="lblInsFirstPayeeName" runat="server" Text="First Payee Name" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 340px;">
                                        <telerik:RadTextBox ID="rtbInsFirstPayeeName" runat="server" Text='<%# Bind("FIRST_PAYEE_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="330px" TabIndex="4">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblFirstPayeeNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsTin" runat="server" ControlToValidate="rtbInsTin"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter TIN</asp:RequiredFieldValidator>
                                    </td>
                                    <td colspan="3">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsYear" runat="server" ControlToValidate="rntbInsYear"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter Year</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsFirstPayeeName" runat="server" ControlToValidate="rtbInsFirstPayeeName"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter First Payee Name</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblInsSecPayeeName" runat="server" Text="Second Payee Name" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 350px;">
                                        <telerik:RadTextBox ID="rtbInsSecPayeeName" runat="server" Text='<%# Bind("SECOND_PAYEE_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="337px" TabIndex="5">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 101px;">
                                        <asp:Label ID="lblInsAddress" runat="server" Text="Address" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 340px;">
                                        <telerik:RadTextBox ID="rtbInsAddress" runat="server" Text='<%# Bind("ADDRESS") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="330px" TabIndex="6">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAddressMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsAddress" runat="server" ControlToValidate="rtbInsAddress"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter Address</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblInsEcsAddress" runat="server" Text="ECS Address" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbInsEcsAddress" runat="server" Text='<%# Bind("ECS_ADDRESS") %>'
                                            MaxLength="180" Width="783px" TabIndex="7">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInsEcsAddressMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsEcsAddress" runat="server" ControlToValidate="rtbInsEcsAddress"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter ECS Address</asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblInsCity" runat="server" Text="City" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 415px;">
                                        <telerik:RadTextBox ID="rtbInsCity" runat="server" Text='<%# Bind("CITY") %>' MaxLength="40"
                                            Style="text-transform: uppercase;" Width="401px" TabIndex="8">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCityMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 31px;">
                                        <asp:Label ID="lblInsState" runat="server" Text="State" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 44px;">
                                        <telerik:RadTextBox ID="rtbInsState" runat="server" Text='<%# Bind("STATE") %>' MaxLength="2"
                                            Style="text-transform: uppercase;" Width="30px" TabIndex="9">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInsStateMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 20px;">
                                        <asp:Label ID="lblInsZip" runat="server" Text="Zip" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 104px;">
                                        <telerik:RadTextBox ID="rtbInsZip" runat="server" Text='<%# Bind("ZIP") %>' MaxLength="9"
                                            Style="text-transform: uppercase;" Width="90px" TabIndex="10">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblInsZipMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 37px;">
                                        <asp:Label ID="lblInsPhone" runat="server" Text="Phone" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 135px;">
                                        <telerik:RadTextBox ID="rtbInsPhone" runat="server" Text='<%# Bind("PHONE") %>' MaxLength="15"
                                            Style="text-transform: uppercase;" Width="126px" TabIndex="11">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsCity" runat="server" ControlToValidate="rtbInsCity"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter City</asp:RequiredFieldValidator>
                                    </td>
                                    <td colspan="2">
                                        <asp:RequiredFieldValidator ID="rfvInsState" runat="server" ControlToValidate="rtbInsState"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter<br />State</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvInsZip" runat="server" ControlToValidate="rtbInsZip"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter Zip</asp:RequiredFieldValidator>
                                    </td>
                                    <td colspan="3">
                                    </td>
                                </tr>
                            </table>
                            <table width="945px;" cellspacing="1" cellpadding="0" id="tblButtons" style="white-space: nowrap;
                                table-layout: fixed;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblInsAccNum" runat="server" Text="Account Number" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 174px;">
                                        <telerik:RadTextBox ID="rtbInsAccNum" runat="server" Text='<%# Bind("ACCOUNT_NUMBER") %>'
                                            Style="text-transform: uppercase;" MaxLength="20" Width="160px" TabIndex="12">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 107px;">
                                        <asp:CheckBox ID="cbInsForCorp" runat="server" Text="Foreign Corp?" TabIndex="13" />
                                    </td>
                                    <td style="width: 97px;">
                                        <asp:CheckBox ID="cbInsSecNotice" runat="server" Text="2nd Notice?" Checked="true"
                                            TabIndex="14" />
                                    </td>
                                    <td style="width: 63px;">
                                        <asp:CheckBox ID="cbIns1099" runat="server" Text="1099?" Checked="true" TabIndex="15" />
                                    </td>
                                    <td style="width: 100px;">
                                        <asp:CheckBox ID="cbInsW9Verified" runat="server" Text="W9 Verified?" TabIndex="16" />
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbInsAddVer" runat="server" Text="Address Verified?" TabIndex="18" />
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr align="center">
                                    <td colspan="9" style="padding-left: 10px;">
                                        <telerik:RadButton ID="rbSave" runat="server" Text="Save" CommandName="PerformInsert"
                                            TabIndex="19" ValidationGroup="vgIRSPayees">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                            TabIndex="20">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </InsertItemTemplate>
                        <EditItemTemplate>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 42px;">
                                        <asp:ImageButton ID="ibSearchPayee" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                            ToolTip="Search Payee" Width="18px" Height="18px" OnClientClick="return ibSearchPayee_OnClientClick(this);" />
                                        <asp:ImageButton ID="ibAddReceipt" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            OnClientClick="return lbAssProvClearFilter_OnClientClick(this)" Width="18px"
                                            Height="18px" CommandName="InitInsert" ToolTip="Add Payee" />
                                    </td>
                                    <td style="width: 22px;">
                                        <asp:Label ID="lblTin" runat="server" Text="TIN" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 114px;">
                                        <telerik:RadTextBox ID="rtbTin" runat="server" Text='<%# Bind("PAYEE_TIN") %>' MaxLength="9"
                                            Style="text-transform: uppercase;" Width="100px" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblTinMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 53px;">
                                        <asp:Label ID="lblTinType" runat="server" Text="TIN Type" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 134px;">
                                        <telerik:RadComboBox ID="rcbTinType" runat="server" Width="120px" SelectedValue='<%# Bind("TIN_TYPE") %>'
                                            ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" TabIndex="2">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="EIN" Value="1" runat="server" />
                                                <telerik:RadComboBoxItem Text="SSN/TIN" Value="2" runat="server" />
                                                <telerik:RadComboBoxItem Text="N/A" Value="3" runat="server" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td style="width: 27px;">
                                        <asp:Label ID="lblYear" runat="server" Text="Year" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 114px;">
                                        <telerik:RadNumericTextBox ID="rntbYear" runat="server" DataType="INT32" DbValue='<%# Bind("IRS_YEAR") %>'
                                            MaxLength="4" Width="100px" TabIndex="3">
                                            <ClientEvents OnBlur="rntbYear_OnBlur" />
                                            <NumberFormat DecimalDigits="0" GroupSeparator="" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblYearMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 100px;">
                                        <asp:Label ID="lblFirstPayeeName" runat="server" Text="First Payee Name" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 340px;">
                                        <telerik:RadTextBox ID="rtbFirstPayeeName" runat="server" Text='<%# Bind("FIRST_PAYEE_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="330px" TabIndex="4">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblFirstPayeeNameMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvTin" runat="server" ControlToValidate="rtbTin"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter TIN</asp:RequiredFieldValidator>
                                    </td>
                                    <td colspan="3">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter Year</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvFirstPayeeName" runat="server" ControlToValidate="rtbFirstPayeeName"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter First Payee Name</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblSecPayeeName" runat="server" Text="Second Payee Name" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 350px;">
                                        <telerik:RadTextBox ID="rtbSecPayeeName" runat="server" Text='<%# Bind("SECOND_PAYEE_NAME") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="337px" TabIndex="5">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 101px;">
                                        <asp:Label ID="lblAddress" runat="server" Text="Address" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 340px;">
                                        <telerik:RadTextBox ID="rtbAddress" runat="server" Text='<%# Bind("ADDRESS") %>'
                                            Style="text-transform: uppercase;" MaxLength="40" Width="330px" TabIndex="6">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAddressMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvAddress" runat="server" ControlToValidate="rtbAddress"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter Address</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                            </table>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblEcsAddress" runat="server" Text="ECS Address" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbEcsAddress" runat="server" Text='<%# Bind("ECS_ADDRESS") %>'
                                            MaxLength="180" Width="783px" TabIndex="7">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblEcsAddressMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvEcsAddress" runat="server" ControlToValidate="rtbEcsAddress"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter ECS Address</asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                            <table cellspacing="1" cellpadding="0" style="white-space: nowrap; table-layout: fixed;
                                width: 100%;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblCity" runat="server" Text="City" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 415px;">
                                        <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' MaxLength="40"
                                            Style="text-transform: uppercase;" Width="401px" TabIndex="8">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCityMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 31px;">
                                        <asp:Label ID="lblState" runat="server" Text="State" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 44px;">
                                        <telerik:RadTextBox ID="rtbState" runat="server" Text='<%# Bind("STATE") %>' MaxLength="2"
                                            Style="text-transform: uppercase;" Width="30px" TabIndex="9">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblStateMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 20px;">
                                        <asp:Label ID="lblZip" runat="server" Text="Zip" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 104px;">
                                        <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' MaxLength="9"
                                            Style="text-transform: uppercase;" Width="90px" TabIndex="10">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblZipMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td style="width: 37px;">
                                        <asp:Label ID="lblPhone" runat="server" Text="Phone" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 135px;">
                                        <telerik:RadTextBox ID="rtbPhone" runat="server" Text='<%# Bind("PHONE") %>' MaxLength="15"
                                            Style="text-transform: uppercase;" Width="126px" TabIndex="11">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter City</asp:RequiredFieldValidator>
                                    </td>
                                    <td colspan="2">
                                        <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter<br />State</asp:RequiredFieldValidator>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                        <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                            Display="Dynamic" ForeColor="Red" ValidationGroup="vgIRSPayees">Please enter Zip</asp:RequiredFieldValidator>
                                    </td>
                                    <td colspan="3">
                                    </td>
                                </tr>
                            </table>
                            <table width="945px" cellspacing="1" cellpadding="0" id="tblButtons" style="white-space: nowrap;
                                table-layout: fixed;">
                                <tr>
                                    <td style="width: 43px;">
                                    </td>
                                    <td style="width: 116px;">
                                        <asp:Label ID="lblAccNum" runat="server" Text="Account Number" Font-Bold="true"></asp:Label>
                                    </td>
                                    <td style="width: 174px;">
                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" Text='<%# Bind("ACCOUNT_NUMBER") %>'
                                            Style="text-transform: uppercase;" MaxLength="20" Width="160px" TabIndex="12">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td style="width: 107px;">
                                        <asp:CheckBox ID="cbForCorp" runat="server" Text="Foreign Corp?" Checked='<%# IIf(Eval("FOREIGN_CORP_FLAG") Is DBNull.Value, "FALSE", IIf(Eval("FOREIGN_CORP_FLAG") = "Y", "TRUE", "FALSE")) %>'
                                            TabIndex="13" />
                                    </td>
                                    <td style="width: 97px;">
                                        <asp:CheckBox ID="cbSecNotice" runat="server" Text="2nd Notice?" Checked='<%# IIf(Eval("SECOND_TIN_NOTICE") = "Y", "TRUE", "FALSE") %>'
                                            TabIndex="14" />
                                    </td>
                                    <td style="width: 63px;">
                                        <asp:CheckBox ID="cb1099" runat="server" Text="1099?" Checked='<%# IIf(Eval("GENERATE_FLAG") Is DBNull.Value, "FALSE", IIf(Eval("GENERATE_FLAG") = "Y", "TRUE", "FALSE")) %>'
                                            TabIndex="15" />
                                    </td>
                                    <td style="width: 100px;">
                                        <asp:CheckBox ID="cbW9Verified" runat="server" Text="W9 Verified?" Checked='<%# IIf(Eval("W9_VERIFIED") = "Y", "TRUE", "FALSE") %>'
                                            TabIndex="16" />
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbAddVer" runat="server" Text="Address Verified?" Checked='<%# IIf(Eval("ADDRESS_VERIFIED") = "Y", "TRUE", "FALSE") %>'
                                            TabIndex="18" />
                                    </td>
                                    <td>
                                    </td>
                                </tr>
                                <tr align="center">
                                    <td colspan="9" style="padding-left: 10px;">
                                        <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                            OnClientClicking="rbUpdate_OnClientClicking" TabIndex="19" ValidationGroup="vgIRSPayees">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                            TabIndex="20" OnClientClicking="rbUpdate_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                            TabIndex="21" ValidationGroup="vgIRSPayees" OnClientClicking="rbUpdate_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </EditItemTemplate>
                    </telerik:RadDataForm>
                        <asp:EntityDataSource ID="edsIRSPayees" runat="server" DefaultContainerName="IRSPayeesEntity"
                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                            EntitySetName="IRS_PAYEES" Where="it.IRS_PAYEE_ID=@P_IRS_PAYEE_ID">
                            <WhereParameters>
                                <asp:ControlParameter ControlID="hfIRSPayeeID" Name="P_IRS_PAYEE_ID" DefaultValue="0"
                                    Type="Int32" PropertyName="Value" />
                            </WhereParameters>
                        </asp:EntityDataSource>
                        <asp:HiddenField ID="hfIRSPayeeID" runat="server" Value="" />
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfSelItemIndexForAttach" runat="server" Value="" />
                        <asp:HiddenField ID="hfInsYear" runat="server" Value="" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsIRSPayeesTabs" runat="server" MultiPageID="rmpIRSPayeesTabs" OnClientTabSelected="rtsIRSPayeesTabs_OnClientTabSelected">
                            <Tabs>
                                <telerik:RadTab Text="Assigned Providers" runat="server" PageViewID="rpvAssignedProv" Value="AssignedProv"
                                    Selected="true" PostBack="true">
                                </telerik:RadTab>
                                <telerik:RadTab Text="ACH Agreements" PageViewID="rpvACHAgreements" Value="ACHAgreements"
                                    runat="server" PostBack="true">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpIRSPayeesTabs" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvAssignedProv" runat="server" Width="100%">
                                <table runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgIRSPayeeProviders" runat="server" DataSourceID="edsIRSPayeeProviders"
                                                AllowAutomaticDeletes="true" AllowSorting="true" AllowAutomaticInserts="true"
                                                AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                ValidationSettings-ValidationGroup="vgPayeeProviders">
                                                <ClientSettings>
                                                    <ClientEvents OnBatchEditOpened="rgIRSPayeeProviders_OnBatchEditOpened" OnBatchEditOpening="rgIRSPayeeProviders_OnBatchEditOpening"
                                                        OnCommand="rgIRSPayeeProviders_OnCommand" OnGridCreated="rgIRSPayeeProviders_OnGridCreated"
                                                        OnRowDeleted="rgIRSPayeeProviders_OnRowDeleted" OnBatchEditClosed="rgIRSPayeeProviders_OnBatchEditClosed" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="IRS_PAY_PROV_ID,PTY_ID" AllowMultiColumnSorting="true"
                                                    AutoGenerateColumns="false" DataSourceID="edsIRSPayeeProviders" EditMode="Batch"
                                                    CommandItemDisplay="Top">
                                                    <BatchEditingSettings EditType="Row" />
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItemTemp" width="100%" runat="server">
                                                            <tr>
                                                                <td id="tdAddNewRecord" runat="server" style="width: 20px">
                                                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                                                        ToolTip="Assign Provider" OnClientClick="return ibAddNewRecord_Click(this);" />
                                                                </td>
                                                                <td style="width: 85px">
                                                                    <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Assign Provider" OnClientClick="return ibAddNewRecord_Click(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                                        ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td style="width: 75px">
                                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                                        ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbAssProvClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbAssProvClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return lbAssProvClearFilter_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn DataField="PARTIES.NAME" FilterControlAltText="Filter column column"
                                                            AutoPostBackOnFilter="true" HeaderText="Name" UniqueName="NAME" SortExpression="PARTIES.NAME"
                                                            FilterControlWidth="210px">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEdName" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblName" runat="server" Text='<%# Eval("PARTIES.NAME") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PARTIES.FIRST_NAME" FilterControlAltText="Filter column1 column"
                                                            AutoPostBackOnFilter="true" HeaderText="First Name" UniqueName="FIRST_NAME" SortExpression="PARTIES.FIRST_NAME"
                                                            FilterControlWidth="160px">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEdFirstName" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("PARTIES.FIRST_NAME") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PTY_ID" DataType="System.Int32" FilterControlAltText="Filter PTY_ID column"
                                                            HeaderText="Party ID" SortExpression="PTY_ID" UniqueName="PTY_ID" FilterControlWidth="130px"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <asp:ImageButton ID="ibSearchProvider" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                                    Style="vertical-align: middle;" ToolTip="Search Provider" Width="18px" Height="18px"
                                                                    OnClientClick="return ibSearchProvider_OnClientClick(this);" />
                                                                <telerik:RadTextBox ID="rtbPtyID" runat="server" Text='<%# Bind("PTY_ID") %>' ReadOnly="true"
                                                                    Style="vertical-align: top;" Width="100px" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblPtyIDMand" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvPtyID" runat="server" ControlToValidate="rtbPtyID"
                                                                    Display="Dynamic" ForeColor="Red" ValidationGroup="vgPayeeProviders">Please select Provider</asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPtyID" runat="server" Text='<%# Eval("PTY_ID") %>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="170px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn FilterControlAltText="Filter column2 column" HeaderText=""
                                                            UniqueName="ATTACHBUTTON" AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                                    Visible='<%# IIf((TypeOf (Container) Is GridDataInsertItem), "False", "True")%>'
                                                                    Width="18px" Height="18px" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn FilterControlAltText="Filter column2 column" HeaderText="Address"
                                                            UniqueName="ADDRESS" FilterControlWidth="70%" AllowFiltering="false">
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEdAddress" runat="server" SkinID="NoBold"></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblAddress" runat="server" SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsIRSPayeeProviders" runat="server" DefaultContainerName="IRSPayeesEntity"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" Include="PARTIES"
                                                EnableUpdate="True" EntitySetName="IRS_PAYEE_PROVIDERS" OrderBy="it.PARTIES.NAME">
                                                <WhereParameters>
                                                    <asp:ControlParameter ControlID="hfIRSPayeeID" Name="P_IRS_PAYEE_ID" DefaultValue="0"
                                                        Type="Int32" PropertyName="Value" />
                                                </WhereParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgAttachments" runat="server" DataSourceID="edsAttachments"
                                                AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                Width="600px" AllowSorting="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgIRSPayeeProviders_OnGridCreated" OnCommand="rgIRSPayeeProviders_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ATT_ID" CommandItemDisplay="Top"
                                                    DataSourceID="edsAttachments" AllowMultiColumnSorting="true">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItemTemp" width="100%" runat="server">
                                                            <tr>
                                                                <td id="tdAddNewRecord" runat="server">
                                                                    <asp:Label ID="lblW9Attach" Text="W9 Attachments" runat="server"></asp:Label>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbAttClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbAssProvClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbAttFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lbAssProvClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibAttRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                                        OnClientClick="return lbAssProvClearFilter_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="PTY_ID" FilterControlAltText="Filter PTY_ID column"
                                                            HeaderText="Prov ID" UniqueName="PTY_ID" AutoPostBackOnFilter="true" FilterControlWidth="90px">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="180px">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="CREATION_DATE" FilterControlAltText="Filter CREATION_DATE column"
                                                            AutoPostBackOnFilter="true" HeaderText="Creation Dt" UniqueName="CREATION_DATE"
                                                            DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn FilterControlAltText="Filter column2 column" HeaderText=""
                                                            UniqueName="VIEWATTACHMENT" AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                    Width="18px" Height="18px" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsAttachments" runat="server" DefaultContainerName="IRSPayeesEntity"
                                                Include="ATTACHMENT_TYPES" EnableFlattening="False" EntitySetName="ATTACHMENTS"
                                                OrderBy="it.ATT_ID DESC">
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>

                            <telerik:RadPageView ID="rpvACHAgreements" runat="server" Width="100%">
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgACHAgreements" runat="server" GridLines="None" Width="100%" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AutoGenerateColumns="false"
                                                EnableViewState="false" AllowFilteringByColumn="true">
                                                <ClientSettings EnablePostBackOnRowClick="false">
                                                    <ClientEvents OnGridCreated="rgIRSPayeeProviders_OnGridCreated" OnCommand="rgACHAgreements_OnCommand" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                                    <Selecting AllowRowSelect="true" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" ClientDataKeyNames=" ach_agr_id, bnk_acc_id, irs_payee_id, bank_name, account_type, routing_number, account_number, effective_date, termination_date, 
                                                          bank_street_address, bank_city, bank_state, bank_zip, bank_phone_num, bank_contact_person, contact, contact_email, contact_phone_num, comments"
                                                    AllowSorting="true" AllowMultiColumnSorting="true">
                                                    <CommandItemSettings AddNewRecordText="Add Bank" RefreshText="" />
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblBankCmItmTmplte" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add ACH Agreements" CommandName="InitInsert" OnClientClick="return addACHAgreements_OnClientClick (this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="addACHAgreements" runat="server" Text="Add ACH Agreements" ForeColor="White"
                                                                        CommandName="InitInsert" OnClientClick="return addACHAgreements_OnClientClick (this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkACHClearFilter" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkACHClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkACHShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkACHShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgRefreshACH" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshACH_OnClientClick (this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACHAgreements">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn HeaderText="" FilterControlAltText="Filter column2 column" UniqueName="ATTACHBUTTON" AllowFiltering="false" Display="true">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="imgACHAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                                    Width="18px" Height="18px" CommandName="PlnAttachment" OnClientClick="return imgACHAttachment_onclick(this);" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="bank_name" FilterControlAltText="Filter bank_name column"
                                                            HeaderText="Bank Name" SortExpression="bank_name" UniqueName="bank_name" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="88%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="250px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="False" Width="250px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="account_type" FilterControlAltText="Filter account_type column"
                                                            HeaderText="Account Type" SortExpression="account_type" UniqueName="account_type" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="routing_number" FilterControlAltText="Filter routing_number column"
                                                            HeaderText="Routing Number" SortExpression="routing_number" UniqueName="routing_number" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="account_number" FilterControlAltText="Filter account_number column"
                                                            HeaderText="Account Number" SortExpression="account_number" UniqueName="account_number"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="tax_id" FilterControlAltText="Filter tax_id column"
                                                            HeaderText="Tax ID" SortExpression="tax_id" UniqueName="tax_id"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Effective Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="120px"
                                                            DataType="System.DateTime" PickerType="None" SortExpression="effective_date" FilterDateFormat="MM-dd-yyyy"
                                                            UniqueName="effective_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                            HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Termination Date"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" HeaderStyle-Width="130px"
                                                            DataType="System.DateTime" PickerType="None" SortExpression="termination_date" FilterDateFormat="MM-dd-yyyy"
                                                            UniqueName="termination_date" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                            ItemStyle-Width="130px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                            HeaderStyle-Font-Bold="true" CurrentFilterFunction="Equalto" AutoPostBackOnFilter="true">
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn DataField="bank_street_address" FilterControlAltText="Filter bank_street_address column"
                                                            HeaderText="Bank Street Address" SortExpression="bank_street_address" UniqueName="bank_street_address" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="170px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="170px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_city" FilterControlAltText="Filter bank_city column"
                                                            HeaderText="Bank City" SortExpression="bank_city" UniqueName="bank_city" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_state" FilterControlAltText="Filter bank_state column"
                                                            HeaderText="Bank State" SortExpression="bank_state" UniqueName="bank_state" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_zip" FilterControlAltText="Filter bank_zip column"
                                                            HeaderText="Bank ZIP" SortExpression="bank_zip" UniqueName="bank_zip" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="80px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="80px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_phone_num" FilterControlAltText="Filter bank_phone_num column"
                                                            HeaderText="Bank Phone Number" SortExpression="bank_phone_num" UniqueName="bank_phone_num" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="140px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="140px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="bank_contact_person" FilterControlAltText="Filter bank_contact_person column"
                                                            HeaderText="Bank Contact Person" SortExpression="bank_contact_person" UniqueName="bank_contact_person"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="140px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="140px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contact" FilterControlAltText="Filter contact column"
                                                            HeaderText="Provider's Contact Person" SortExpression="contact" UniqueName="contact"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="160px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="160px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contact_email" FilterControlAltText="Filter contact_email column"
                                                            HeaderText="Provider's Contact Email" SortExpression="contact_email" UniqueName="contact_email"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="180px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="180px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="contact_phone_num" FilterControlAltText="Filter contact_phone_num column"
                                                            HeaderText="Provider's Contact Number" SortExpression="contact_phone_num" UniqueName="contact_phone_num"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="170px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="170px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="comments" FilterControlAltText="Filter comments column" HeaderText="Comments"
                                                            SortExpression="comments" UniqueName="comments" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="False"
                                                                Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="top" Wrap="true" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteACHAgreements">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgACHAttachments" runat="server" DataSourceID="sdsACHAttachments"
                                                AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                Width="600px" AllowSorting="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgIRSPayeeProviders_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="ach_agr_id, description, att_id" CommandItemDisplay="Top"
                                                    DataSourceID="sdsACHAttachments" AllowMultiColumnSorting="true">
                                                    <CommandItemTemplate>
                                                        <table id="tblCmdItemACHAtt" width="100%" runat="server">
                                                            <tr>
                                                                <td id="tdAddNewRec" runat="server">
                                                                    <asp:Label ID="lblACHAttachments" Text="ACH Attachments" runat="server"></asp:Label>
                                                                </td>
                                                                <td style="width: 70px" align="right">
                                                                    <asp:LinkButton ID="lbACHAttClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 65px" align="right">
                                                                    <asp:LinkButton ID="lbACHAttFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px" align="right">
                                                                    <asp:ImageButton ID="ibACHAttRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="ach_agr_id" FilterControlAltText="Filter ach_agr_id column"
                                                            HeaderText="ACH AGR ID" UniqueName="ach_agr_id" AutoPostBackOnFilter="true" FilterControlWidth="90px">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                            HeaderText="Description" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="180px">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="creation_date" FilterControlAltText="Filter creation_date column"
                                                            AutoPostBackOnFilter="true" HeaderText="Creation Dt" UniqueName="CREATION_DATE"
                                                            DataType="System.DateTime" DataFormatString="{0:MM-dd-yyyy}">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="130px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn FilterControlAltText="Filter column2 column" HeaderText=""
                                                            UniqueName="VIEWATTACHMENT" AllowFiltering="false">
                                                            <ItemTemplate>
                                                                <asp:ImageButton ID="ibViewACHAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                    Width="18px" Height="18px" />
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsACHAttachments" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT
                                                                    a.ach_agr_id
                                                                    , a.description
                                                                    , a.creation_date
                                                                    , a.att_id                                                
                                                                FROM
                                                                    attachment_types        at
                                                                    JOIN attachments        a       ON (at.att_typ_id = a.att_typ_id)
                                                                    JOIN ach_agreements     aa      ON (a.ach_agr_id = aa.ach_agr_id)
                                                                WHERE
                                                                    aa.irs_payee_id = :P_IRS_PAYEE_ID
                                                                    AND at.att_typ_code = 'ACH_AGR'
                                                                ORDER BY
                                                                    a.att_id DESC ">
                                                <SelectParameters>
                                                    <asp:ControlParameter ControlID="hfIRSPayeeID" Name="P_IRS_PAYEE_ID" DefaultValue="0"
                                                        Type="Int32" PropertyName="Value" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
            </table>
            <div>
                <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
            </div>
            <telerik:RadWindow ID="rwAssignProviders" runat="server" AutoSize="true" Behaviors="Close,Move"
                Modal="true" Title="Assign Providers to Payee" KeepInScreenBounds="true" VisibleStatusbar="false"
                Width="720px">
               <ContentTemplate>
                <table id="tblIRSProviders" width="100%" runat="server" style="table-layout: fixed;">
                    <tr>
                        <td style="width: 30px;">
                        </td>
                        <td style="width: 37px;">
                            <asp:Label ID="lblName" runat="server" Text="Name:"></asp:Label>
                        </td>
                        <td style="width: 185px;">
                            <telerik:RadTextBox ID="rtbName" runat="server" onkeydown="return ProviderSearchTextBoxKeyPress(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 65px;">
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name:">
                            </asp:Label>
                        </td>
                        <td style="width: 180px;">
                            <telerik:RadTextBox ID="rtbFirstName" runat="server" onkeydown="return ProviderSearchTextBoxKeyPress(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 50px;">
                            <asp:Label ID="lblPartyID" runat="server" Text="Party ID:">
                            </asp:Label>
                        </td>
                        <td style="width: 110px;">
                            <telerik:RadTextBox ID="rtbSearchPtyID" runat="server" onkeydown="return ProviderSearchTextBoxKeyPress(this, event);"
                                Width="100px">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="8" align="center">
                            <telerik:RadButton ID="rbProviderFind" runat="server" Text="Find" OnClientClicked="rbProviderFind_OnClientClicked"
                                AutoPostBack="false">
                            </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="8">
                                <telerik:RadGrid ID="rgAssignProviders" runat="server" Width="700px" AllowMultiRowSelection="true"
                                    AllowSorting="true">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings ClientEvents-OnCommand="rgAssignProviders_OnCommand" Selecting-AllowRowSelect="true"
                                        Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Middle"
                                        CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No records found</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="Name" SortExpression="Name"
                                                HeaderStyle-Wrap="false" ItemStyle-Wrap="false" HeaderStyle-Width="300px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="First_Name"
                                                HeaderStyle-Wrap="false" ItemStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Pty Id" DataField="PtyID" SortExpression="pty_id"
                                                HeaderStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="8" align="center">
                                <telerik:RadButton ID="rbOk" runat="server" Text="OK" OnClientClicked="rbOk_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" OnClientClicked="rbCancel_OnClientClicked"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwACHAgreement" runat="server" Modal="true" VisibleStatusbar="false" KeepInScreenBounds="true"
                Behaviors="Move, Close" Title="Insurance Info" Width="1000px" Height="480px" OnClientClose="rwACHAgreement_OnClientClose">
                <ContentTemplate>
                    <fieldset id="fsFinInst" style="border-width: 2px; width: 930px;">
                        <legend>
                            <asp:Label ID="lblFinInst" runat="server" Text="[ Financial Institution Information ]" Font-Bold="true"
                                Font-Size="12px" Style="vertical-align: text-top;"></asp:Label>
                        </legend>
                        <table id="tblACHAgr" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <table width="720px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 80px" valign="top">
                                                <asp:Label ID="lblBankName" runat="server" Text="Bank Name"></asp:Label>
                                            </td>
                                            <td style="width: 210px" valign="top">
                                                <telerik:RadTextBox ID="rtbBankName" runat="server" MaxLength="40" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblManName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvBankName" runat="server" ControlToValidate="rtbBankName"
                                                    Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 80px" valign="top" nowrap="nowrap">
                                                <asp:Label ID="lblAccType" runat="server" Text="Account Type"></asp:Label>
                                            </td>
                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                <telerik:RadComboBox ID="rcbAccType" runat="server" MarkFirstMatch="true" EmptyMessage="" MaxLength="10" Filter="StartsWith" HighlightTemplatedItems="true"
                                                    ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" DropDownWidth="150px" Width="90%" EnableLoadOnDemand="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="CHECKING" Value="CHECKING" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="SAVING" Value="SAVING" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <asp:Label ID="lblManAccType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAccType" runat="server" ControlToValidate="rcbAccType"
                                                    Display="Dynamic" ErrorMessage="Please select Account Type" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                <asp:Label ID="lblRoutingNumber" runat="server" Text="Routing Number"></asp:Label>
                                            </td>
                                            <td style="width: 210px" valign="top">
                                                <telerik:RadTextBox ID="rtbRoutingNumber" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="9" Width="190px" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblManRoutingNumber" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvRoutingNumber" runat="server" ControlToValidate="rtbRoutingNumber"
                                                    Display="Dynamic" ErrorMessage="Please enter Routing Number" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="720px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 80px" valign="top">
                                                <asp:Label ID="lblAccNumber" runat="server" Text="Account Number"></asp:Label>
                                            </td>
                                            <td style="width: 210px;" valign="top">
                                                <telerik:RadTextBox ID="rtbAccNumber" MaxLength="20" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" runat="server"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="190px" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblManAccNumber" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvAccNumber" runat="server" ControlToValidate="rtbAccNumber"
                                                    Display="Dynamic" ErrorMessage="Please enter Account Number" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 80px" valign="top">
                                                <asp:Label ID="lblTaxID" runat="server" Text="Tax ID"></asp:Label>
                                            </td>
                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                <telerik:RadTextBox ID="rtbTaxID" MaxLength="20" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Width="190px" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                                <asp:Label ID="lblManTaxID" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvTaxID" runat="server" ControlToValidate="rtbTaxID"
                                                    Display="Dynamic" ErrorMessage="Please enter Tax ID" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                            </td>
                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                <asp:Label ID="lblEffectiveDate" runat="server" Text="Effective Date"></asp:Label>
                                            </td>
                                            <td style="width: 210px;" valign="top">
                                                <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Style="width: 100px;" AutoPostBack="false"
                                                    MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                    <DateInput ID="diEffectiveDate" runat="server" DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <br />
                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                                                    Display="Dynamic" ErrorMessage="Please enter Effective Date" ForeColor="Red" ValidationGroup="vgBank"></asp:RequiredFieldValidator>
                                            </td>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="720px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 80px;" valign="top">
                                                <asp:Label ID="lblTerminationDate" runat="server" Text="Termination Date"></asp:Label>
                                            </td>
                                            <td style="width: 210px" valign="top">
                                                <telerik:RadDatePicker ID="rdpTerminationDate" runat="server" Style="width: 100px;" AutoPostBack="false"
                                                    MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                    <DateInput ID="diTerminationDate" runat="server" DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <br />
                                                <asp:CompareValidator ID="cvTerminationDate" runat="server" ControlToCompare="rdpEffectiveDate"
                                                    ErrorMessage="Termination Date should be greater than or equal to Effective Date."
                                                    ForeColor="Red" ControlToValidate="rdpTerminationDate" Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="vgBank"></asp:CompareValidator>
                                            </td>
                                            <td style="width: 80px" valign="top">
                                                <asp:Label ID="lblAddress" runat="server" Text="Bank Street Address"></asp:Label>
                                            </td>
                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                <telerik:RadTextBox ID="rtbBankAddress" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                <asp:Label ID="lblCity" runat="server" Text="Bank City"></asp:Label>
                                            </td>
                                            <td style="width: 210px;" valign="top">
                                                <telerik:RadTextBox ID="rtbBankCity" runat="server" MaxLength="30" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>

                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="720px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 80px;" valign="top">
                                                <asp:Label ID="lblState" runat="server" Text="Bank State"></asp:Label>
                                            </td>
                                            <td style="width: 210px" valign="top">
                                                <telerik:RadTextBox ID="rtbBankState" runat="server" InputType="Text" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey" Width="80px" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 80px" valign="top">
                                                <asp:Label ID="lblZip" runat="server" Text="Bank ZIP"></asp:Label>
                                            </td>
                                            <td style="width: 210px; padding-left: 15px;" valign="top">
                                                <telerik:RadTextBox ID="rntbBankZip" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    Width="80px" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td style="width: 80px; padding-left: 15px;" valign="top">
                                                <asp:Label ID="lblPhoneNum" runat="server" Text="Bank Phone Number"></asp:Label>
                                            </td>
                                            <td style="width: 210px;" valign="top">
                                                <telerik:RadNumericTextBox ID="rtbPhoneNum" runat="server" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" Width="190px" Style="text-transform: uppercase">
                                                </telerik:RadNumericTextBox>
                                            </td>

                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="720px" style="table-layout: fixed;">
                                        <tr>
                                            <td style="width: 26px;" valign="top">
                                                <asp:Label ID="lblContact" runat="server" Text="Bank Contact Person"></asp:Label>
                                            </td>
                                            <td style="width: 210px" valign="top">
                                                <telerik:RadTextBox ID="rtbContact" runat="server" MaxLength="40" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                    <fieldset style="border-width: 2px; width: 930px;">
                        <legend>
                            <asp:Label ID="lblContactPerson" runat="server" Text="[ Provider's Contact Person ]" Font-Bold="true"
                                Font-Size="12px" Style="vertical-align: text-top;"></asp:Label>
                        </legend>
                        <table id="tblContact" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <table width="900px" style="table-layout: fixed;">
                                        <td style="width: 80px" valign="top">
                                            <asp:Label ID="lblContactName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                        <td style="width: 210px;" valign="top">
                                            <telerik:RadTextBox ID="rtbContactName" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 80px" valign="top">
                                            <asp:Label ID="lblContactEmail" runat="server" Text="Email"></asp:Label>
                                        </td>
                                        <td style="width: 210px; padding-left: 15px;" valign="top">
                                            <telerik:RadTextBox ID="rtbContactEmail" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 80px; padding-left: 15px;" valign="top">
                                            <asp:Label ID="lblContactNum" runat="server" Text="Phone Number"></asp:Label>
                                        </td>
                                        <td style="width: 210px" valign="top">
                                            <telerik:RadNumericTextBox ID="rtbContactNum" runat="server" MaxLength="60" Width="190px" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                </td>
                            </tr>
                        </table>
                        </td>
                            </tr>
                        </table>                        
                    </fieldset>
                    <table id="tblBankSave" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <table width="720px" style="table-layout: fixed;">
                                    <tr style="padding-top: 5px;">
                                        <td style="width: 50px" valign="top">
                                            <asp:Label ID="lblComments" runat="server" Text="Comments"></asp:Label>
                                        </td>
                                        <td style="padding-left: 45px;">
                                            <telerik:RadTextBox ID="rtbComments" Width="813px" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine" Rows="4" MaxLength="4000"></telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr align="center">
                                        <td width="350px"></td>
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbSaveACH" runat="server" Text="Save" AutoPostBack="false" ValidationGroup="vgBank" OnClientClicked="rbSaveACH_OnClientClicked"
                                                Width="100px" CausesValidation="true">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelACH" runat="server" Text="Cancel" OnClientClicked="rbCancelACH_OnClientClicked"
                                                AutoPostBack="false" Width="100px" CausesValidation="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:HiddenField ID="hfIRSYear" runat="server" Value="" />
            <asp:HiddenField ID="hfACHAgrID" runat="server" Value="" />
            <asp:HiddenField ID="hfInsTin" runat="server" Value="" />
        </div>
    </form>
</body>
</html>
