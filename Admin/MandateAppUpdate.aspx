<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MandateAppUpdate.aspx.vb"
    Inherits="Admin_MandateAppUpdate" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpMandateAppUpdate" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmMandateAppUpdate" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbMandateAppUpdate" runat="server">
            <script type="text/javascript">

    function pageLoad() {
        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
        if ($telerik.findElement($find("<%= rgMandateAppUpdate.ClientID %>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter")
            $telerik.findElement($find("<%= rgMandateAppUpdate.ClientID %>").get_element(), "lnkShowHideFilter").click();        
        BindrgMandateAppUpdate();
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

    // create a grid
    function rgMandateAppUpdate_OnGridCreated(sender, args) {
        var browserWinHeight;
        if (typeof (window.innerWidth) == 'number') {
            browserWinHeight = window.innerHeight;
        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
            browserWinHeight = document.documentElement.clientHeight;
        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
            browserWinHeight = document.body.clientHeight;
        }

        var scrollArea = $find("<%= rgMandateAppUpdate.ClientID %>").GridDataDiv;
        var Height = browserWinHeight - 135;
        if (scrollArea != null) {
            var dataHeight = $find("<%= rgMandateAppUpdate.ClientID %>").get_masterTableView().get_element().clientHeight;
            if (Height > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
                $find("<%= rgMandateAppUpdate.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                $find("<%= rgMandateAppUpdate.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
            else {
                scrollArea.style.height = Height + "px";
                $find("<%= rgMandateAppUpdate.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                $find("<%= rgMandateAppUpdate.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
            }
        }
    }

    window.onresize = function () {
        rgMandateAppUpdate_OnGridCreated($find("<%= rgMandateAppUpdate.ClientID %>"), '');
    }

    function BindrgMandateAppUpdate() {
        $find("<%=ralpMandateAppUpdate.ClientID %>").show("<%=tblMandateAppUpdate.ClientID %>");
        var rgMandateAppUpdate = $find("<%=rgMandateAppUpdate.ClientID %>").get_masterTableView();
        PageMethods.GetMandateAppUpdate(rgMandateAppUpdate.get_currentPageIndex(), rgMandateAppUpdate.get_pageSize(), rgMandateAppUpdate.get_sortExpressions().toString(), rgMandateAppUpdate.get_filterExpressions().toList(),
            GetAppUpdateVersionSuccess, GetAppUpdateVersionFailure);
        return false;
    }

    function GetAppUpdateVersionSuccess(result) {
        var rgMandateAppUpdate = $find("<%=rgMandateAppUpdate.ClientID %>").get_masterTableView();
        if (result.length > 0) {
            if (result[0].ErrMsg == "SUCCESS") {
                rgMandateAppUpdate.set_dataSource(result);
                rgMandateAppUpdate.clearSelectedItems();
                rgMandateAppUpdate.set_virtualItemCount(result[0].RowCount);
                rgMandateAppUpdate.dataBind();
                rgMandateAppUpdate_OnGridCreated($find("<%= rgMandateAppUpdate.ClientID%>"), '');
                $find("<%=ralpMandateAppUpdate.ClientID %>").hide("<%=tblMandateAppUpdate.ClientID %>");
                if (rgMandateAppUpdate.get_selectedItems().length == 0) {
                    rgMandateAppUpdate.selectItem(rgMandateAppUpdate.get_dataItems()[0].get_element());
                }
            }
            else {
                alert(result[0].ErrMsg);
            }
        }
        else {
            EmptyrgMandateAppUpdate();

        }
        $find("<%=ralpMandateAppUpdate.ClientID %>").hide("<%=tblMandateAppUpdate.ClientID %>");
        return false;
    }
    function GetAppUpdateVersionFailure() {
        $find('<%= ralpMandateAppUpdate.ClientID %>').hide('<%= tblMandateAppUpdate.ClientID %>');
        alert(result.get_message());
    }

    //empty Grid
    function EmptyrgMandateAppUpdate() {
        var rgMandateAppUpdate = $find("<%= rgMandateAppUpdate.ClientID %>").get_masterTableView();
        rgMandateAppUpdate.clearSelectedItems();
        rgMandateAppUpdate.set_virtualItemCount(0);
        rgMandateAppUpdate.set_dataSource(new Array());
        rgMandateAppUpdate.dataBind();
        rgMandateAppUpdate_OnGridCreated($find("<%= rgMandateAppUpdate.ClientID %>"), '');
        return false;
    }

    function rgMandateAppUpdate_OnCommand(sender, args) {
        args.set_cancel(true);
        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
            BindrgMandateAppUpdate();
        }
        if (args.get_commandName() == "Edit") {
            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
            document.getElementById("<%= hfMandateAppID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mand_app_upd_id");
            $telerik.findControl(document, "rcbDeviceType").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("device_type"));
            $telerik.findControl(document, "rcbDeviceType").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("device_type"));
            $telerik.findControl(document, "rcbAppName").set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("app_name"));
            $telerik.findControl(document, "rtbVersionNumber").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("version_number"));
            $telerik.findControl(document, "rtbSequenceNumber").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("sequence_number"));
            var mandateFlag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mandate_flag");
            if (mandateFlag == "Y") {
                document.getElementById("<%=cbMandateFlag.ClientID%>").checked = true;
            } else {
                document.getElementById("<%=ralpMandateAppUpdate.ClientID%>").checked = false;
            }
            var submissionDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("store_submission_timestamp");
            if (submissionDate != null) {
                $telerik.findControl(document, "rdtpStoreSubmissionTimestamp").set_selectedDate(new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("store_submission_timestamp")));
            }
            else {
                $telerik.findControl(document, "rdtpStoreSubmissionTimestamp").set_selectedDate(null);
            }
            var releaseDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("store_release_timestamp");
            if (releaseDate != null) {
                $telerik.findControl(document, "rdtpStoreReleaseTimestamp").set_selectedDate(new Date(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("store_release_timestamp")));
            }
            else {
                $telerik.findControl(document, "rdtpStoreReleaseTimestamp").set_selectedDate(null);
            }
            $telerik.findControl(document, "rtbReleaseNotes").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("release_notes"));
            var versionNumber = $telerik.findControl(document, "rtbVersionNumber").get_value();
            $find("<%= rwMandateAppUpdate.ClientID %>").set_title("Edit Mandatory App Version - " + versionNumber);
            $find("<%= rwMandateAppUpdate.ClientID %>").show();
            $telerik.findControl(document, "rcbAppName").get_inputDomElement().focus();
        }
        if (args.get_commandName() == "Delete") {
            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
            var appName = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("app_name");
            var versionNumber = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("version_number");
            document.getElementById("<%= hfMandateAppID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mand_app_upd_id");
            if (confirm(" Are you sure you want to delete the App Version - " + appName + " (" + versionNumber + ")" + "?")) {
                PageMethods.MandateAppUpdate("DELETE", document.getElementById("<%= hfMandateAppID.ClientID %>").value, "", "", "", "", "", "", "", "", GetMandateAppUpdateSuccess, GetMandateAppUpdateFailure);
            }
        }
        return false;
    }

    function lnkShowHideFilter_OnClientClick(sender) {
        if (sender.innerHTML == "Show Filter") {
            $find("<%= rgMandateAppUpdate.ClientID%>").get_masterTableView().showFilterItem();
            sender.innerHTML = "Hide Filter";
            $telerik.findElement($find("<%= rgMandateAppUpdate.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
        }
        else {
            $find("<%= rgMandateAppUpdate.ClientID%>").get_masterTableView().hideFilterItem();
            sender.innerHTML = "Show Filter";
            $telerik.findElement($find("<%= rgMandateAppUpdate.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
            clearFilter();
        }
        return false;
    }
    //clear filter
    function lnkClearFilter_OnClientClick(Sender) {
        clearFilter();
        return false;
    }
    //for clear filter
    function clearFilter() {
        var rgMandateAppUpdate = $find("<%=rgMandateAppUpdate.ClientID %>");
        var filterRow = $telerik.$(rgMandateAppUpdate.get_element()).find(".rgFilterRow");
        var app_name = $telerik.findElement(filterRow[0], "app_name");
        var version_number = $telerik.findElement(filterRow[0], "version_number");
        var device_type = $telerik.findElement(filterRow[0], "device_type");
        var sequence_number = $telerik.findElement(filterRow[0], "sequence_number");
        var mandate_flag = $telerik.findControl(filterRow[0], "rcbmandateflag");
        if (mandate_flag.get_value() != "All")
            mandate_flag.findItemByText("All").select();
        var store_submission_timestamp = $telerik.findControl(filterRow[0], "store_submission_timestamp");
        var store_release_timestamp = $telerik.findControl(filterRow[0], "store_release_timestamp");
        var release_notes = $telerik.findElement(filterRow[0], "release_notes");

        rgMandateAppUpdate.get_masterTableView().get_filterExpressions().clear();
        if (app_name.value != "" || version_number.value != "" || device_type.value != "" || sequence_number.value != "" || store_submission_timestamp.value != "" || store_release_timestamp.value != "" || release_notes.value != "") {
            BindrgMandateAppUpdate();
        }
        app_name.value = "";
        version_number.value = "";
        device_type.value = "";
        sequence_number.value = "";
        store_submission_timestamp.clear();
        store_release_timestamp.clear();
        release_notes.value = "";
        return false;
    }
    // refresh
    function imgRefresh_OnClientClick(sender, args) {
        BindrgMandateAppUpdate();
        return false;
    }

    function rgMandateAppUpdate_OnRowDataBound(sender, args) {
        if (document.getElementById("<%=hfMandateAppID.ClientID%>").value == args.get_dataItem()["mand_app_upd_id"]) {
            sender.get_masterTableView().selectItem(args.get_item().get_element());
            document.getElementById("<%=hfMandateAppID.ClientID%>").value = "";
        }
        var mandateFlag = args.get_dataItem()["mandate_flag"];
        var chkmandateflag = args.get_item().findElement("chkmandateflag");
        if (chkmandateflag != null) {
            if (mandateFlag == "Y") {
                chkmandateflag.checked = true;
            }
            else {
                chkmandateflag.checked = false;
            }
        }
        var gridItem = args.get_item(); 
        var dataItem = args.get_dataItem(); 
            var deleteButton = gridItem.get_cell("DeleteCommandColumn");
            var commandCell = gridItem.get_cell("DeleteCommandColumn");
            if (commandCell) {
                var deleteButton = commandCell.querySelector(".btndel"); 
                if (dataItem["highest_sequence_flag"] == "Y") {
                    deleteButton.style.display = "block";
                }
                else {
                    deleteButton.style.display = "none"; 
                }
            }
        return false;
    }
    //to add new record
    function AddAppVersionUpdate_OnclientClick(sender) {
        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), false);
        ValidatorEnable(document.getElementById("<%= rfvDeviceType.ClientID %>"), false);
        ValidatorEnable(document.getElementById("<%= rfvVersionNumber.ClientID %>"), false);
        ValidatorEnable(document.getElementById("<%= rfvSequenceNumber.ClientID %>"), false);
        var masterTableView = $find("<%=rgMandateAppUpdate.ClientID %>").get_masterTableView();
        $telerik.findControl(document, "rcbAppName").set_value("");
        $telerik.findControl(document, "rcbAppName").set_text("");
        $telerik.findControl(document, "rtbVersionNumber").set_value("");
        $telerik.findControl(document, "rcbDeviceType").set_value("");
        $telerik.findControl(document, "rcbDeviceType").set_text("");
        $telerik.findControl(document, "rtbSequenceNumber").set_value("");
        document.getElementById("<%= cbMandateFlag.ClientID %>").checked = false;
        $find("<%= rdtpStoreSubmissionTimestamp.ClientID %>").clear();
        $find("<%= rdtpStoreReleaseTimestamp.ClientID %>").clear();
        document.getElementById("rwMandateAppUpdate_C_lblCustomValidationMsg").innerHTML = "";
        $telerik.findControl(document, "rtbReleaseNotes").set_value("");
        document.getElementById("<%=hfMandateAppID.ClientID %>").value = "";
        $find("<%= rwMandateAppUpdate.ClientID %>").set_title("Add Mandatory App Version");
        $find("<%= rwMandateAppUpdate.ClientID %>").show();
        $telerik.findControl(document, "rcbAppName").get_inputDomElement().focus();
        return false;
    }

    // for save
    function rbSaveCaption_OnClientClicking(sender, args) {
        ValidatorEnable(document.getElementById("<%= rfvAppName.ClientID %>"), true);
        ValidatorEnable(document.getElementById("<%= rfvDeviceType.ClientID %>"), true);
        ValidatorEnable(document.getElementById("<%= rfvVersionNumber.ClientID %>"), true);
        ValidatorEnable(document.getElementById("<%= rfvSequenceNumber.ClientID %>"), true);
        if (!Page_ClientValidate("vgMandateAppUpdate")) {
            args.set_cancel(true);
        }
        else {
            $find("<%=ralpMandateAppUpdate.ClientID %>").show("<%=rwMandateAppUpdate.ClientID %>");
            var deviceType = $find("<%=rcbDeviceType.ClientID %>").get_text();
            var appName = $telerik.findControl(document, "rcbAppName").get_text();
            var versionNumber = $telerik.findControl(document, "rtbVersionNumber").get_value();
            var sequenceNumber = $telerik.findControl(document, "rtbSequenceNumber").get_value();
            var cbMandateFlag = (document.getElementById("<%= cbMandateFlag.ClientID%>").checked == true) ? "Y" : "N";
            var storeSubmissionTimestamp = $find("<%= rdtpStoreSubmissionTimestamp.ClientID %>").get_selectedDate();
            var storeReleaseTimestamp = $find("<%= rdtpStoreReleaseTimestamp.ClientID %>").get_selectedDate();
            var releaseNotes = $telerik.findControl(document, "rtbReleaseNotes").get_value();

            if (document.getElementById("<%=hfMandateAppID.ClientID %>").value == "") {
                PageMethods.MandateAppUpdate("INSERT", "", appName, deviceType, versionNumber, sequenceNumber, cbMandateFlag, storeSubmissionTimestamp, storeReleaseTimestamp, releaseNotes, GetMandateAppUpdateSuccess, GetMandateAppUpdateFailure);
            }
            else {
                PageMethods.MandateAppUpdate("UPDATE", document.getElementById("<%=hfMandateAppID.ClientID%>").value, appName, deviceType, versionNumber, sequenceNumber, cbMandateFlag, storeSubmissionTimestamp, storeReleaseTimestamp, releaseNotes, GetMandateAppUpdateSuccess, GetMandateAppUpdateFailure);
            }
        }
    }

    //success event for save
    function GetMandateAppUpdateSuccess(result) {
        $find("<%=ralpMandateAppUpdate.ClientID %>").hide("<%=rwMandateAppUpdate.ClientID %>");
        if (result.split("|")[0] == "SUCCESS") {
            document.getElementById("<%= hfMandateAppID.ClientID%>").value = result.split("|")[1];
            $find("<%= rwMandateAppUpdate.ClientID%>").close();
            BindrgMandateAppUpdate();
            return false;
        }
        else {
            alert(result.split("|")[1]);
        }
    }

    //failure event for save
    function GetMandateAppUpdateFailure(result) {
        $find("<%=ralpMandateAppUpdate.ClientID %>").hide("<%=rwMandateAppUpdate.ClientID %>");
        alert(result.get_message());
    }
    //close or cancel the window
    function rbCancelCaption_OnClientClicked(sender, args) {
        $find("<%=rwMandateAppUpdate.ClientID %>").close();
        return false;
    }
    function rcbAppName_OnClientKeyPressing(sender, args) {
        if (sender.get_highlightedItem() != null) {
            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                sender.set_value(sender.get_highlightedItem().get_value());
            }
        }
        else {
            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                if (sender.get_text() != "" && sender.get_value() == "") {
                    sender.requestItems("", true);
                }
            }
        }
    }

    function rcbDeviceType_OnClientKeyPressing(sender, args) {    //To fix issue with hard coded comboboxes
        if (sender.get_highlightedItem() != null) {
            if (args.get_domEvent().keyCode == "9") {
                sender.get_highlightedItem().select();
            }
        }
    }

    function RestrictEnterKey(sender, args) {
        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13 || (args.get_keyCode() == 8))) {
            args.set_cancel(true);
        }
    }
    function CheckBox_OnKeyDown(sender, args) {
        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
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
    function rcbAppName_OnClientTextChange(sender, args) {
        if (sender.get_value() == null) {
            $find("<%= rcbAppName.ClientID %>").set_value("");
            $find("<%= rcbAppName.ClientID %>").set_text("");
        }
    }
    function rcbAppName_OnClientSelectedIndexChanged(sender, args) {
        if ($find("<%= rcbAppName.ClientID%>").get_value() != null) {
        }
        else {
            $find("<%=hfMandateAppID.ClientID %>").set_value("");
            $find("<%= rcbAppName.ClientID %>").set_text("");
        }
    }
    function rcbAppName_OnClientItemsRequesting(sender, args) {
        args.get_context()["matchStr"] = sender.get_text();
        return false;
    }
    function rcbAppName_OnClientDropDownOpened(sender, args) {
        sender.requestItems();
        sender.clearItems();
    }
    function rtbSequenceNumber_validateSequenceNumber(sender, args) {
        var value = parseInt(sender.get_value(), 10);
        // Check if the input value is 0
        if (isNaN(value) || value === 0) {
            sender.clear(); // Clear the invalid values
        }
    }
    function rtbSequenceNumber_isNumericKey(event) {
        // Get the ASCII code of the pressed key
        var charCode = (event.which) ? event.which : event.keyCode;

        // Allow numeric values (0-9), backspace (8), and tab (9)
        if (charCode >= 48 && charCode <= 57 || charCode === 8 || charCode === 9) {
            return true;
        } else {
            return false;
        }
    }
    function rtbVersionNumber_isNumericKey(event) {
        // Get the ASCII code of the pressed key
        var charCode = (event.which) ? event.which : event.keyCode;

        // Allow numeric values (0-9), backspace (8), and tab (9)
        if (charCode >= 48 && charCode <= 57 || charCode === 46 || charCode === 8 || charCode === 9) {
            return true;
        } else {
            return false;
        }
    }
    function validate(sender, args) {
        var displayfrom = $find("<%= rdtpStoreSubmissionTimestamp.ClientID %>");
        var displayto = $find("<%= rdtpStoreReleaseTimestamp.ClientID%>");

        var DisplayTimeFrom = new Date(displayfrom.get_selectedDate());
        var DisplayTimeTo = new Date(displayto.get_selectedDate());
        if (DisplayTimeTo < DisplayTimeFrom) {
            document.getElementById("rwMandateAppUpdate_C_lblCustomValidationMsg").innerHTML = "Store Release Timestamp should be greater than Store Submission Timestamp";
            args.IsValid = false;
        }
        else {
            document.getElementById("rwMandateAppUpdate_C_lblCustomValidationMsg").innerHTML = "";
            args.IsValid = true;
        }
    }
    function RowDataBound(sender, args) {
        var gridItem = args.get_item(); // Get the current row/item
        var dataItem = args.get_dataItem(); // Get the associated data object
        // Check the value of the column and modify the row
        if (dataItem["highest_sequence_flag"] === "Y") {
            var deleteButton = gridItem.get_element().querySelector("#btnActiveDelete");
            if (deleteButton) {
                deleteButton.style.display = "block"; // Make it visible if "highest_sequence_flag" is "Y"
            } else {
                deleteButton.style.display = "none"; // Hide the delete button otherwise
            }
        }
    }

            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblMandateAppUpdate" style="table-layout:fixed" runat="server">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfMandateAppID" runat="server" />
                        <telerik:RadGrid ID="rgMandateAppUpdate" runat="server" AllowFilteringByColumn="true" 
                            AllowSorting="true" AutoGenerateColumns="false" AllowPaging="true" PageSize="25" onkeydown="PreventBackSpaceTemp(this, event);">
                            <PagerStyle AlwaysVisible="true" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgMandateAppUpdate_OnGridCreated" OnCommand="rgMandateAppUpdate_OnCommand"
                                    OnRowDataBound="rgMandateAppUpdate_OnRowDataBound" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="vgMandateAppUpdate" />
                            <MasterTableView AllowSorting="true" AutoGenerateColumns="false" CommandItemDisplay="Top"
                                AllowMultiColumnSorting="true" ClientDataKeyNames="app_name,version_number,device_type,mand_app_upd_id,sequence_number,mandate_flag,store_submission_timestamp,store_release_timestamp,release_notes,bundle_name,highest_sequence_flag">
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" SkinID="noBold" ToolTip="Add Mandatory App Version"
                                                    OnClientClick="return AddAppVersionUpdate_OnclientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddAppVersionUpdate" runat="server" CommandName="InitInsert"
                                                    Text="Add Mandatory App Version" SkinID="NoBold" OnClientClick="return AddAppVersionUpdate_OnclientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkShowHideFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div style="text-align: center">
                                        No Records to Display.                                   
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn DataField="app_name" FilterControlAltText="Filter app_name column"
                                        HeaderText="App Name" UniqueName="app_name" SortExpression="app_name" FilterControlWidth="60%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="100px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="100px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="device_type" FilterControlAltText="Filter device_type column"
                                        HeaderText="Device Type" UniqueName="device_type" SortExpression="device_type"
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="80px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="sequence_number" FilterControlAltText="Filter sequence_number column"
                                        HeaderText="Sequence Number" UniqueName="sequence_number" SortExpression="sequence_number"
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True" Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="True" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="version_number" FilterControlAltText="Filter version_number column"
                                        HeaderText="Version Number " UniqueName="version_number" SortExpression="version_number" 
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="80px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="True" Width="80px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn HeaderText="Mandate Update Flag" DataField="mandate_flag"
                                        SortExpression="mandate_flag" AutoPostBackOnFilter="true" UniqueName="mandate_flag"
                                        FilterControlAltText="Filter mandate_flag column">
                                        <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemStyle Width="80px" HorizontalAlign="Center" VerticalAlign="top" Wrap="true" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="chkmandateflag" runat="server" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox runat="server" ID="rcbmandateflag" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("MANDATE_FLAG").CurrentFilterValue %>'
                                                Width="90%" Filter="StartsWith" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbMandateFlag_SelectedIndexChanged">
                                                <Items>
                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbmandateflag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbMandateFlag_SelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("mandate_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("mandate_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridDateTimeColumn DataField="store_submission_timestamp" FilterDateFormat="MM-dd-yyyy hh:mm:ss tt"
                                        HeaderText="Store Submission Timestamp (CST)" UniqueName="store_submission_timestamp" SortExpression="store_submission_timestamp"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" DataType="System.DateTime">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="120px" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="store_release_timestamp" FilterControlAltText="Filter store_release_timestamp column" FilterDateFormat="MM-dd-yyyy hh:mm:ss tt"
                                        HeaderText="Store Release Timestamp (CST)" UniqueName="store_release_timestamp" SortExpression="store_release_timestamp"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" DataType="System.DateTime">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="110px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="110px" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="release_notes" FilterControlAltText="Filter release_notes column"
                                        HeaderText="Release Notes" UniqueName="release_notes" SortExpression="release_notes"
                                        FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="200px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" ButtonCssClass="btndel"  CommandName="Delete" UniqueName="DeleteCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <table id="tblEdit" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwMandateAppUpdate" runat="server" Modal="true" KeepInScreenBounds="true"
                            Behaviors="Move,Close" Width="750px" Height="380px" VisibleStatusbar="false">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <table style="margin-top: 10px; margin-left: 20px; margin-bottom: 10px">
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblAppName" runat="server" Text="App Name :" Width="135px"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadComboBox ID="rcbAppName" Width="165px" runat="server" AppendDataBoundItems="true" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            OnClientKeyPressing="rcbAppName_OnClientKeyPressing" OnClientTextChange="rcbAppName_OnClientTextChange" OnClientItemsRequesting="rcbAppName_OnClientItemsRequesting"
                                                            OnClientSelectedIndexChanged="rcbAppName_OnClientSelectedIndexChanged" onkeydown="PreventBackSpaceTemp(this, event);" AutoPostBack="false" EnableLoadOnDemand="true"
                                                            DropDownWidth="350px" HighlightTemplatedItems="true" DataTextField="bundle_name" DataValueField="bundle_name" OnClientDropDownOpened="rcbAppName_OnClientDropDownOpened">
                                                            <WebServiceSettings Method="GetAppName" Path="MandateAppUpdate.aspx">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 225px">
                                                                            <asp:Label ID="lblBundleName" runat="server" Text="Bundle Name"></asp:Label>
                                                                        </td>
                                                                        <td align="left" style="width: 100px">
                                                                            <asp:Label ID="lblAppName" runat="server" Text="App Name"></asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                                 <table>
                                                                     <tr>
                                                                         <td align="left" width="225px">
                                                                             #= Text#
                                                                         </td>
                                                                         <td align="left" width="100px" style="word-break:break-all;">
                                                                             #= Attributes.app_name #
                                                                         </td>
                                                                     </tr>
                                                                 </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblAppNameVal" runat="server" ForeColor="Red" Text="*">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAppName" runat="server" Display="Dynamic" ErrorMessage="Please enter App Name"
                                                            ForeColor="red" ValidationGroup="vgMandateAppUpdate" ControlToValidate="rcbAppName">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblDeviceType" runat="server" Text="Device Type :" Width="135px"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbDeviceType" runat="server" Width="165px" Filter="StartsWith" OnClientKeyPressing="rcbDeviceType_OnClientKeyPressing"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2" EmptyMessage="Select" MarkFirstMatch="true" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="APPLE" Value="APPLE" />
                                                                <telerik:RadComboBoxItem runat="server" Text="ANDROID" Value="ANDROID" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblDeviceTypeVal" runat="server" ForeColor="Red" Text="*">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDeviceType" runat="server" Display="Dynamic" ErrorMessage="Please select Device Type"
                                                            ForeColor="red" ValidationGroup="vgMandateAppUpdate" ControlToValidate="rcbDeviceType">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <asp:Label ID="lblSequenceNumber" runat="server" Text="Sequence Number :" Width="135px"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <telerik:RadTextBox ID="rtbSequenceNumber" runat="server" TabIndex="3" onkeydown="PreventBackSpaceTemp(this, event)" ClientEvents-OnValueChanged="rtbSequenceNumber_validateSequenceNumber"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="165px" onkeypress="return rtbSequenceNumber_isNumericKey(event);" MaxLength="10">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblSequenceNumberVal" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvSequenceNumber" runat="server" Display="Dynamic" ForeColor="red"
                                                            ErrorMessage="Please enter Sequence Number" ValidationGroup="vgMandateAppUpdate" ControlToValidate="rtbSequenceNumber">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <asp:Label ID="lblVersionNumber" runat="server" Text="Version Number :" Width="135px"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <telerik:RadTextBox ID="rtbVersionNumber" runat="server" TabIndex="4" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="20"
                                                            onkeypress="return rtbVersionNumber_isNumericKey(event);" ClientEvents-OnKeyPress="RestrictEnterKey" Width="165px">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblVersionNumberVal" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvVersionNumber" runat="server" Display="Dynamic" 
                                                            ErrorMessage="Please enter Version Number" ForeColor="red" ValidationGroup="vgMandateAppUpdate" ControlToValidate="rtbVersionNumber">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="padding-top: 4px">
                                                        <asp:Label runat="server" Text="Mandate Update Flag :"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 4px">
                                                        <asp:CheckBox ID="cbMandateFlag" runat="server" TabIndex="5" Checked="false" onkeydown="return CheckBox_OnKeyDown(this, event);" Style="vertical-align: top"></asp:CheckBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 20px; padding-top: 7px; vertical-align: top;">
                                                        <asp:Label ID="lblStoreSubmissionTimestamp" runat="server" Text="Store Submission Timestamp (CST) :"></asp:Label>
                                                    </td>
                                                    <td style="width: 35px; padding-top: 9px; vertical-align: top !important;">
                                                        <telerik:RadDateTimePicker ID="rdtpStoreSubmissionTimestamp" runat="server" Width="180px" TabIndex="6">
                                                            <DateInput ID="diStoreSubmissionTimestamp" runat="server" DateFormat="MM-dd-yyyy HH:mm:ss"></DateInput>
                                                        </telerik:RadDateTimePicker>
                                                    </td>
                                                    <td style="width: 20px; padding-top: 7px; vertical-align: top;">
                                                        <asp:Label ID="lblStoreReleaseTimestamp" runat="server" Text="Store Release Timestamp (CST) :"></asp:Label>
                                                    </td>
                                                    <td style="width: 35px; padding-top: 9px; vertical-align: top !important;">
                                                        <telerik:RadDateTimePicker ID="rdtpStoreReleaseTimestamp" runat="server" Width="180px" TabIndex="7">
                                                            <DateInput ID="diStoreReleaseTimestamp" runat="server" DateFormat="MM-dd-yyyy HH:mm:ss"></DateInput>
                                                        </telerik:RadDateTimePicker>
                                                        <br />
                                                        <asp:CustomValidator ID="cvStoreReleaseTimestamp" EnableClientScript="true" runat="server" Display="Dynamic"
                                                            ControlToValidate="rdtpStoreReleaseTimestamp" ClientValidationFunction="validate" ValidationGroup="vgMandateAppUpdate">
                                                        </asp:CustomValidator>
                                                        <asp:Label ID="lblCustomValidationMsg" runat="server" ForeColor="Red" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                </tr>

                                            </table>
                                            <table style="margin-left: 20px; margin-bottom: 10px">
                                                <tr>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <asp:Label ID="lblReleaseNotes" runat="server" Text="Release Notes :" Width="135px"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <telerik:RadTextBox ID="rtbReleaseNotes" runat="server" TabIndex="8" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine" Width="465px" Height="50px">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr align="center">
                                                    <td style="padding-top: 10px; padding-left: 50px;">
                                                        <telerik:RadButton ID="rbSaveCaption" runat="server" Text="Save" AutoPostBack="false"
                                                            TabIndex="9" CausesValidation="true" ValidationGroup="vgMandateAppUpdate" ToolTip="Save"
                                                            OnClientClicking="rbSaveCaption_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelCaption" runat="server" Text="Cancel" AutoPostBack="false"
                                                            TabIndex="10" ToolTip="Cancel" OnClientClicked="rbCancelCaption_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
