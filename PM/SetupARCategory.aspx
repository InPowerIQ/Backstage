<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupARCategory.aspx.vb"
    Inherits="PM_SetupARQueue" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmSetupARQueue" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpSetupARQueue" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramSetupARQueue" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblSetupARQueue">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblSetupARQueue" LoadingPanelID="ralpSetupARQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div id="divARQueue" runat="server">
        <telerik:RadScriptBlock ID="rscCobraLetters" runat="server">
            <script type="text/javascript" language="javascript">
                var SelectedIndex;
                var AllowRowSelect = "Y";
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                var browserWinHeight;
                function rgARAllocationCode_OnGridCreated(sender, args) {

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

                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decidedHt = usableHt * 0.5;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = "110px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }

                    if (scrollArea.clientHeight < decidedHt) {
                        usableHt = usableHt - scrollArea.clientHeight;
                    }
                    else {
                        usableHt = usableHt - decidedHt;
                    }

                    if ($find("<%= rgARAllocationCode.ClientID %>") != null) {
                        var rgARAllocationCode = $find("<%= rgARAllocationCode.ClientID %>").GridDataDiv;
                        var ARAllocationCode = $find("<%= rgARAllocationCode.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var rgARAllocationCodeHt = usableHt * 0.4;

                        if (rgARAllocationCodeHt > ARAllocationCode) {
                            rgARAllocationCode.style.height = ARAllocationCode + "px";
                            $find("<%= rgARAllocationCode.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgARAllocationCode.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgARAllocationCode.style.height = rgARAllocationCodeHt + "px";
                            $find("<%= rgARAllocationCode.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgARAllocationCode.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgARAllocationCode.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgARAllocationCode.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }

                    }
                }

                function rgSetupARQueue_OnGridCreated(sender, args) {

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

                    var otherCtrlHt = 200;
                    var usableHt = browserWinHeight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decidedHt = usableHt * 0.5;

                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = "110px";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                    }

                    if (scrollArea.clientHeight < decidedHt) {
                        usableHt = usableHt - scrollArea.clientHeight;
                    }
                    else {
                        usableHt = usableHt - decidedHt;
                    }


                    if ($find("<%= rgSetupARQueue.ClientID %>") != null) {
                        var rgSetupARQueue = $find("<%= rgSetupARQueue.ClientID %>").GridDataDiv;
                        var SetupARQueue = $find("<%= rgSetupARQueue.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var SetupARQueueHt = usableHt * 0.4;

                        if (SetupARQueueHt > SetupARQueue) {
                            rgSetupARQueue.style.height = SetupARQueue + "px";
                            $find("<%= rgSetupARQueue.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgSetupARQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgSetupARQueue.style.height = SetupARQueueHt + "px";
                            $find("<%= rgSetupARQueue.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgSetupARQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgSetupARQueue.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgSetupARQueue.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }

                    }

                    if ($find("<%= rgARActions.ClientID %>") != null) {
                        var rgARActions = $find("<%= rgARActions.ClientID %>").GridDataDiv;
                        var ARActions = $find("<%= rgARActions.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var rgARActionsHt = usableHt * 0.4;

                        if (rgARActionsHt > ARActions) {
                            rgARActions.style.height = ARActions + "px";
                            $find("<%= rgARActions.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgARActions.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgARActions.style.height = rgARActionsHt + "px";
                            $find("<%= rgARActions.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgARActions.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                    }

                    if ($find("<%= rgARResponses.ClientID %>") != null) {
                        var rgARResponses = $find("<%= rgARResponses.ClientID %>").GridDataDiv;
                        var ARResponses = $find("<%= rgARResponses.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var rgARResponsesHt = usableHt * 0.4;

                        if (rgARResponsesHt > ARResponses) {
                            rgARResponses.style.height = ARResponses + 17 + "px";
                            $find("<%= rgARResponses.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgARResponses.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgARResponses.style.height = rgARResponsesHt + "px";
                            $find("<%= rgARResponses.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgARResponses.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        //                        if ($find("<%= rgARResponses.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        //                            scrollArea.scrollTop = $find("<%= rgARResponses.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        //                        }

                    }

                    if ($find("<%= rgResPattern.ClientID %>") != null) {
                        var rgResPattern = $find("<%= rgResPattern.ClientID %>").GridDataDiv;
                        var ARResponsesPat = $find("<%= rgResPattern.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var rgResPatternHt = usableHt * 0.4;

                        if (rgResPatternHt > ARResponsesPat) {
                            rgResPattern.style.height = ARResponsesPat + "px";
                            $find("<%= rgResPattern.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgResPattern.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            rgResPattern.style.height = rgResPatternHt + "px";
                            $find("<%= rgResPattern.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgResPattern.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                    }
                }

                window.onresize = function () {
                    rgSetupARQueue_OnGridCreated($find("<%= rgSetupARQueue.ClientID %>"), '');
                }

                function rcbCategory_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function rcbAllocCode_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbAllocCode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["Pm_ARcategory_id"] = $find("rgSetupARQueue").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PM_AR_CAT_ID")
                }

                function rcbAllocCode_OnClientSelectedIndexChanged(sender, args) {
                    var alloccode = document.getElementById(sender.get_id().replace("rcbAllocCode", "lblAllocationCode"));
                    var setalloccode = sender.get_selectedItem().get_attributes().getAttribute("AllocationCode");
                    alloccode.innerHTML = setalloccode;

                    var description = document.getElementById(sender.get_id().replace("rcbAllocCode", "lblDescription"));
                    var setDesc = sender.get_selectedItem().get_attributes().getAttribute("Description");
                    description.innerHTML = setDesc;

                }

                function rcbAllocCode_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbAllocCode", "lblDescription")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbAllocCode", "lblAllocationCode")).innerHTML = "";
                    }

                }

                function radgrid_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function radgrid_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function rgARResponses_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("VgARResp")) {
                            return false;
                        }

                        if ($find("<%=rgARResponses.ClientID %>").get_masterTableView().get_insertItem() != null) {
                            var l_child = $find("<%= rgARResponses.ClientID %>").get_masterTableView().get_insertItem().cells[0].firstChild;
                            if (l_child != undefined) {
                                var cbNeedAction = l_child.id.replace("PerformInsertButton", "cbNeedAction");
                                var ReceipientName = l_child.id.replace("PerformInsertButton", "rcbRecipient");

                                if (document.getElementById(cbNeedAction).checked == true) {
                                    if ($find(ReceipientName).get_value() == "") {
                                        alert("Please select Recipient");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                            }
                        }

                        else if ($find("<%=rgARResponses.ClientID %>").get_masterTableView().get_editItems() != null) {
                            var l_child = $find("<%= rgARResponses.ClientID %>").get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild;
                            if (l_child != undefined) {
                                var cbNeedAction = l_child.id.replace("UpdateButton", "cbNeedAction");
                                var ReceipientName = l_child.id.replace("UpdateButton", "rcbRecipient");

                                if (document.getElementById(cbNeedAction).checked == true) {
                                    if ($find(ReceipientName).get_value() == "") {
                                        alert("Please select Recipient");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                }
                            }
                        }
                    }
                }

                function AddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                }

                function AddNewAllocCode_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                    if ($find("rgSetupARQueue").get_selectedItems().length == 0) {
                        alert("Please select AR Catgory");
                        return false;

                    }
                }

                function AddNewPattern_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                    if ($find("rgSetupARQueue").get_selectedItems().length == 0) {
                        alert("Please select AR Catgory");
                        return false;

                    }
                }

                function AddNewResponse_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                    if ($find("rgSetupARQueue").get_selectedItems().length == 0) {
                        alert("Please select AR Catgory");
                        return false;

                    }
                }

                function AddNewAction_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                    if ($find("rgSetupARQueue").get_selectedItems().length == 0) {
                        alert("Please select AR Catgory");
                        return false;

                    }
                }

                function rgSetupARQueue_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("VgARCategory")) {
                            return false;
                        }
                    }
                }
                var ARAllocInsert = "Y";
                var ARAllocUpdate = "Y";
                var HealthFlag = "";
                var AthleticFlag = "";
                var NutritionFlag = "";
                var CounselFlag = "";

                function rgARAllocationCode_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    var rgARAllocationCode = $find("<%= rgARAllocationCode.ClientID %>");
                    var AllocRowIndex = args.get_commandArgument();
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgAllocationCode")) {
                            return false;
                        }
                        else {
                            if (document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "cbAthlectic")).checked == true) {
                                AthleticFlag = "Y"
                            }
                            else {
                                AthleticFlag = "N"
                            }
                            if (document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "cbHealth")).checked == true) {
                                HealthFlag = "Y";
                            }
                            else {
                                HealthFlag = "N";
                            }

                            if (document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "cbCounsel")).checked == true) {
                                CounselFlag = "Y";
                            }
                            else {
                                CounselFlag = "N";
                            }
                            if (document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "cbNutrition")).checked == true) {
                                NutritionFlag = "Y";
                            }
                            else {
                                NutritionFlag = "N";
                            }

                            if ((AthleticFlag == "N") && (HealthFlag == "N") && (CounselFlag == "N") && (NutritionFlag == "N")) {
                                alert("Please Select Atleast one Application");
                                args.set_cancel(true);
                                return false;
                            }
                            var AllocID = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbAllocCode")).get_value();
                            var AllocCode = document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "lblAllocationCode")).innerHTML;

                            if (AllocID != "") {
                                if (ARAllocInsert == "Y") {
                                    args.set_cancel(true);
                                    PageMethods.GetAllocationCodes(AllocID, AthleticFlag, NutritionFlag, HealthFlag, CounselFlag, AllocationCodeSuccess, AllocationCodeFailure);
                                }
                            }


                            function AllocationCodeSuccess(Result) {
                                var CategoryCode = "";
                                var AlertMsg = "";
                                var Flagvalues = "";

                                if (Result[0].ErrMsg == "SUCCESS") {
                                    if (Result[0].RowCount > 0) {
                                        if (Result[0].RowCount > 1) {

                                            for (var item = 0; item < Result[0].RowCount; item++) {
                                                Flagvalues = ""
                                                CategoryCode = Result[item].Category
                                                if (Result[item].AthleticFlag == "Y") {
                                                    Flagvalues = "Athletic"
                                                }

                                                if (Result[item].NutritionFlag == "Y") {
                                                    if (Flagvalues != "") {
                                                        Flagvalues = Flagvalues + ",Nutrition"
                                                    }
                                                    else {
                                                        Flagvalues = "Nutrition"
                                                    }
                                                }
                                                if (Result[item].HealthFlag == "Y") {
                                                    if (Flagvalues != "") {
                                                        Flagvalues = Flagvalues + ",Health"
                                                    }
                                                    else {
                                                        Flagvalues = "Health"
                                                    }
                                                }
                                                if (Result[item].CounselFlag == "Y") {
                                                    if (Flagvalues != "") {
                                                        Flagvalues = Flagvalues + ",Counsel"
                                                    }
                                                    else {
                                                        Flagvalues = "Counsel"
                                                    }
                                                }


                                                if (AlertMsg == "") {
                                                    AlertMsg = "Allocation Code already exists in Category - '" + CategoryCode + "' with '" + Flagvalues + "'"
                                                }
                                                else {
                                                    AlertMsg = AlertMsg + " and Category - '" + CategoryCode + "' with '" + Flagvalues + "'"
                                                }

                                            }
                                            alert(AlertMsg)

                                        }
                                        else {
                                            CategoryCode = Result[0].Category
                                            if (Result[0].AthleticFlag == "Y") {
                                                Flagvalues = "Athletic"
                                            }

                                            if (Result[0].NutritionFlag == "Y") {
                                                if (Flagvalues != "") {
                                                    Flagvalues = Flagvalues + ",Nutrition"
                                                }
                                                else {
                                                    Flagvalues = "Nutrition"
                                                }
                                            }

                                            if (Result[0].HealthFlag == "Y") {
                                                if (Flagvalues != "") {
                                                    Flagvalues = Flagvalues + ",Health"
                                                }
                                                else {
                                                    Flagvalues = "Health"
                                                }
                                            }
                                            if (Result[0].CounselFlag == "Y") {
                                                if (Flagvalues != "") {
                                                    Flagvalues = Flagvalues + ",Counsel"
                                                }
                                                else {
                                                    Flagvalues = "Counsel"
                                                }

                                            }
                                            alert("Allocation Code already exists in Category - '" + CategoryCode + "' with '" + Flagvalues + "'");
                                            args.set_cancel(true);
                                        }
                                    }
                                    else {

                                        ARAllocInsert = "N";
                                        rgARAllocationCode.get_masterTableView().fireCommand("PerformInsert", "");
                                        ARAllocInsert = "Y";

                                    }
                                }
                                else {
                                    alert(Result[0].ErrMsg);
                                }
                            }
                            function AllocationCodeFailure(Result) {
                                alert(Result.get_message());
                            }
                        }
                    }
                    if (args.get_commandName() == "Update") {
                        if (document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "cbAthlectic")).checked == true) {
                            AthleticFlag = "Y"
                        }
                        else {
                            AthleticFlag = "N"
                        }

                        if (document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "cbNutrition")).checked == true) {
                            NutritionFlag = "Y";
                        }
                        else {
                            NutritionFlag = "N";
                        }

                        if (document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "cbHealth")).checked == true) {
                            HealthFlag = "Y";
                        }
                        else {
                            HealthFlag = "N";
                        }

                        if (document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "cbCounsel")).checked == true) {
                            CounselFlag = "Y";
                        }
                        else {
                            CounselFlag = "N";
                        }
                        if ((AthleticFlag == "N") && (HealthFlag == "N") && (CounselFlag == "N") && (NutritionFlag == "N")) {
                            alert("Please Select Atleast one Application");
                            args.set_cancel(true);
                            return false;
                        }
                        var AllocID = rgARAllocationCode.get_masterTableView().get_dataItems()[AllocRowIndex].getDataKeyValue("CLM_ALLOC_ID");
                        var ARCatID = rgARAllocationCode.get_masterTableView().get_dataItems()[AllocRowIndex].getDataKeyValue("PM_AR_CAT_ID");
                        var PmARAllocId = rgARAllocationCode.get_masterTableView().get_dataItems()[AllocRowIndex].getDataKeyValue("PM_AR_CAT_ALLOC_CODE_ID");

                        if (AllocID != "") {
                            if (ARAllocUpdate == "Y") {
                                args.set_cancel(true);
                                PageMethods.GetEditAllocations(AllocID, ARCatID, AthleticFlag, NutritionFlag, HealthFlag, CounselFlag, PmARAllocId, GetEditAllocationsSuccess, GetEditAllocationsFailure)
                            }
                        }

                        function GetEditAllocationsSuccess(Result) {
                            var CategoryCode = "";
                            var AlertMsg = "";
                            var Flagvalues = ""

                            if (Result[0].ErrMsg == "SUCCESS") {
                                if (Result[0].RowCount > 0) {
                                    if (Result[0].RowCount > 1) {

                                        for (var item = 0; item < Result[0].RowCount; item++) {
                                            Flagvalues = ""
                                            CategoryCode = Result[item].Category
                                            if (Result[item].AthleticFlag == "Y") {
                                                Flagvalues = "Athletic"
                                            }

                                            if (Result[item].NutritionFlag == "Y") {
                                                if (Flagvalues != "") {
                                                    Flagvalues = Flagvalues + ",Nutrition"
                                                }
                                                else {
                                                    Flagvalues = "Nutrition"
                                                }
                                            }

                                            if (Result[item].HealthFlag == "Y") {
                                                if (Flagvalues != "") {
                                                    Flagvalues = Flagvalues + ",Health"
                                                }
                                                else {
                                                    Flagvalues = "Health"
                                                }
                                            }
                                            if (Result[item].CounselFlag == "Y") {
                                                if (Flagvalues != "") {
                                                    Flagvalues = Flagvalues + ",Counsel"
                                                }
                                                else {
                                                    Flagvalues = "Counsel"
                                                }
                                            }

                                            if (AlertMsg == "") {
                                                AlertMsg = "Allocation Code already exists in Category - '" + CategoryCode + "' with '" + Flagvalues + "'"
                                            }
                                            else {
                                                AlertMsg = AlertMsg + " and Category - '" + CategoryCode + "' with '" + Flagvalues + "'"
                                            }

                                        }
                                        alert(AlertMsg)

                                    }
                                    else {
                                        CategoryCode = Result[0].Category
                                        if (Result[0].AthleticFlag == "Y") {
                                            Flagvalues = "Athletic"
                                        }

                                        if (Result[0].NutritionFlag == "Y") {
                                            if (Flagvalues != "") {
                                                Flagvalues = Flagvalues + ",Nutrition"
                                            }
                                            else {
                                                Flagvalues = "Nutrition"
                                            }
                                        }

                                        if (Result[0].HealthFlag == "Y") {
                                            if (Flagvalues != "") {
                                                Flagvalues = Flagvalues + ",Health"
                                            }
                                            else {
                                                Flagvalues = "Health"
                                            }
                                        }
                                        if (Result[0].CounselFlag == "Y") {
                                            if (Flagvalues != "") {
                                                Flagvalues = Flagvalues + ",Counsel"
                                            }
                                            else {
                                                Flagvalues = "Counsel"
                                            }

                                        }
                                        alert("Allocation Code already exists in Category - '" + CategoryCode + "' with '" + Flagvalues + "'");
                                        args.set_cancel(true);
                                    }
                                }
                                else {
                                    ARAllocUpdate = "N";
                                    rgARAllocationCode.get_masterTableView().fireCommand("Update", AllocRowIndex);
                                    ARAllocUpdate = "Y";
                                }
                            }
                            else {

                                alert(Result[0].ErrMsg)
                                args.set_cancel(true);

                            }
                        }

                        function GetEditAllocationsFailure(Result) {
                            alert(Result.get_message());
                        }
                    }
                }

                function rgResPattern_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgResPattern")) {
                            return false;
                        }
                    }
                }

                function rgARActions_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("VgARActions")) {
                            return false;
                        }
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSetupARQueue" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td valign="top" colspan="2">
                    <table width="100%" style="table-layout: fixed;">
                        <tr>
                            <td valign="top">
                                <telerik:RadGrid ID="rgSetupARQueue" runat="server" DataSourceID="edsARCategories"
                                    AllowSorting="true" AutoGenerateColumns="False" Width="100%" AllowAutomaticInserts="true"
                                    AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" GridLines="None" GroupPanelPosition="Top"
                                    AllowFilteringByColumn="false">
                                    <ValidationSettings ValidationGroup="VgARCategory" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" />
                                        <ClientEvents OnGridCreated="rgSetupARQueue_OnGridCreated" OnCommand="rgSetupARQueue_OnCommand"
                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_AR_CAT_ID" Width="100%"
                                        ClientDataKeyNames="PM_AR_CAT_ID" AllowMultiColumnSorting="true" DataSourceID="edsARCategories"
                                        CommandItemDisplay="Top" EditMode="InPlace">
                                        <CommandItemTemplate>
                                            <table id="tblCategory" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return AddNewButton_OnClientClick(this);" CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkARQueue" runat="server" Text="Add AR Category" CommandName="InitInsert"
                                                            OnClientClick="return AddNewButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkARQueueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkARQueueShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="ARCategoryEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="CATEGORY_CODE" FilterControlAltText="Filter CATEGORY_CODE column"
                                                HeaderText="Code" SortExpression="CATEGORY_CODE" UniqueName="CATEGORY_CODE" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                <InsertItemTemplate>
                                                    <telerik:RadTextBox ID="rtbCategory" TabIndex="1" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        Width="85%" Style="text-transform: uppercase;" runat="server" Text='<%# Bind("CATEGORY_CODE") %>'>
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rtbCategory"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter AR Category Code" ForeColor="Red"
                                                        ValidationGroup="VgARCategory"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("CATEGORY_CODE") %>' SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("CATEGORY_CODE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="9%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="9%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbDescription" TabIndex="2" MaxLength="60" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter Description" ForeColor="Red"
                                                        ValidationGroup="VgARCategory"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="16%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="16%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PRIORITY" FilterControlAltText="Filter PRIORITY column"
                                                HeaderText="Priority" SortExpression="PRIORITY" UniqueName="PRIORITY" CurrentFilterFunction="EqualTo"
                                                AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbPriority" runat="server" Width="50%" MaxLength="3"
                                                        MinValue="0" Style="text-align: right" NumberFormat-DecimalDigits="0" Text='<%# Bind("PRIORITY") %>'
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfPriority" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvPriority" runat="server" ControlToValidate="rntbPriority"
                                                        Display="Dynamic" ErrorMessage="<br/>Please enter Priority" ForeColor="Red" ValidationGroup="VgARCategory"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPriority" runat="server" Text='<%# Eval("PRIORITY") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="4%" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="4%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DEF_TO_ACC_MGR_FLAG" FilterControlAltText="Filter DEF_TO_ACC_MGR_FLAG column"
                                                HeaderText="Default to Acc Manager?" SortExpression="DEF_TO_ACC_MGR_FLAG" UniqueName="DEF_TO_ACC_MGR_FLAG">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAccMngr" Width="100%" MarkFirstMatch="true" runat="server"
                                                        Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEF_TO_ACC_MGR_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbAccMngr_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAccMngr" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbAccMngr_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DEF_TO_ACC_MGR_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DEF_TO_ACC_MGR_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbAccMngr" runat="server" Checked='<%# IIF(Eval("DEF_TO_ACC_MGR_FLAG") = "Y", "True", "False") %>'
                                                        TabIndex="3" />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbAccMngr" runat="server" TabIndex="4" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAccMngr" runat="server" Checked='<%# IIF(Eval("DEF_TO_ACC_MGR_FLAG") = "Y", "True", "False") %>'
                                                        Enabled="False" />
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="4%" />
                                                <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="4%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="SYS_DEFINED_FLAG" FilterControlAltText="Filter SYS_DEFINED_FLAG column"
                                                AllowFiltering="true" HeaderText="System Defined?" SortExpression="SYS_DEFINED_FLAG"
                                                UniqueName="SYS_DEFINED_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbSystemDefined" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SYS_DEFINED_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbSystemDefined_OnClientSelectedIndexChanged"
                                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                        ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbSystemDefined" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbSystemDefined_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("SYS_DEFINED_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("SYS_DEFINED_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbSystemDefined" runat="server" Checked='<%# If(Eval("SYS_DEFINED_FLAG") Is DBNull.Value, "False", IIF(Eval("SYS_DEFINED_FLAG")="Y","True","False")) %>'
                                                        TabIndex="4" />
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbSystemDefined" runat="server" Checked='<%# If(Eval("SYS_DEFINED_FLAG") Is DBNull.Value, "False", IIF(Eval("SYS_DEFINED_FLAG")="Y","True","False")) %>'
                                                        TabIndex="4" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbSystemDefinedIt" runat="server" Checked='<%# IIF(Eval("SYS_DEFINED_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="4%"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AR_COMBINE_FLAG" FilterControlAltText="Filter AR_COMBINE_FLAG column"
                                                AllowFiltering="true" HeaderText="Combine?" SortExpression="AR_COMBINE_FLAG"
                                                UniqueName="AR_COMBINE_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                CurrentFilterFunction="StartsWith">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbCombine" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AR_COMBINE_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbCombine_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbCombine" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbCombine_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("AR_COMBINE_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("AR_COMBINE_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbCombine" runat="server" Checked='<%# If(Eval("AR_COMBINE_FLAG") Is DBNull.Value, "False", IIF(Eval("AR_COMBINE_FLAG")="Y","True","False")) %>'
                                                        TabIndex="4" />
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbCombine" runat="server" Checked='<%# If(Eval("AR_COMBINE_FLAG") Is DBNull.Value, "False", IIF(Eval("AR_COMBINE_FLAG")="Y","True","False")) %>'
                                                        TabIndex="4" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbCombine" runat="server" Checked='<%# IIF(Eval("AR_COMBINE_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="4%"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="4%" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ARCategoryDelcmdClmn"
                                                ConfirmTextFormatString="Are you sure you want to delete AR Category Code - {0}?"
                                                ConfirmTextFields="CATEGORY_CODE">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsARCategories" runat="server" DefaultContainerName="ARQueueEntities"
                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="PM_AR_CATEGORIES" OrderBy="it.PRIORITY, it.DESCRIPTION">
                                    <InsertParameters>
                                        <asp:Parameter Name="DEF_TO_ACC_MGR_FLAG" DbType="String" />
                                        <asp:Parameter Name="SYS_DEFINED_FLAG" DbType="String" />
                                        <asp:Parameter Name="AR_COMBINE_FLAG" DbType="String" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="DEF_TO_ACC_MGR_FLAG" DbType="String" />
                                        <asp:Parameter Name="SYS_DEFINED_FLAG" DbType="String" />
                                        <asp:Parameter Name="AR_COMBINE_FLAG" DbType="String" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top" colspan="2" style="width: 100%;">
                    <fieldset>
                        <table width="100%;" style="table-layout: fixed;">
                            <tr>
                                <td valign="top">
                                    <telerik:RadGrid ID="rgARResponses" runat="server" DataSourceID="edsARResponses"
                                        AllowSorting="true" AutoGenerateColumns="False" Width="100%" AllowAutomaticInserts="true"
                                        AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" GridLines="None" AllowFilteringByColumn="false">
                                        <ValidationSettings ValidationGroup="VgARResp" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" FrozenColumnsCount="3" />
                                            <ClientEvents OnGridCreated="rgSetupARQueue_OnGridCreated" OnCommand="rgARResponses_OnCommand"
                                                OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="AR_RESP_ID" DataSourceID="edsARResponses"
                                            AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top" EditMode="InPlace">
                                            <CommandItemTemplate>
                                                <table id="tblCategory" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                CommandName="InitInsert" OnClientClick="return AddNewResponse_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkARRespons" runat="server" Text="Add AR Response" CommandName="InitInsert"
                                                                SkinID="NoBold" OnClientClick="return AddNewResponse_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkARRespClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkARRespShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="ARRespEditCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="AR_RESP_CODE" FilterControlAltText="Filter AR_RESP_CODE column"
                                                    HeaderText="Code" SortExpression="AR_RESP_CODE" UniqueName="AR_RESP_CODE" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                    <InsertItemTemplate>
                                                        <telerik:RadTextBox ID="rtbRespCode" TabIndex="1" Width="80%" MaxLength="20" Style="text-transform: uppercase;"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("AR_RESP_CODE") %>'>
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfRespCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvRespCode" runat="server" ControlToValidate="rtbRespCode"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter AR Response Code" ForeColor="Red"
                                                            ValidationGroup="VgARResp"></asp:RequiredFieldValidator>
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblRespCodes" runat="server" Text='<%# Eval("AR_RESP_CODE") %>' SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblRespCodes" runat="server" Text='<%# Eval("AR_RESP_CODE") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbDescription" TabIndex="2" TextMode="MultiLine" MaxLength="255"
                                                            Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblResDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvResDesc" runat="server" ControlToValidate="rtbDescription"
                                                            Display="Dynamic" ErrorMessage="<br/>Please Enter Description" ForeColor="Red"
                                                            ValidationGroup="VgARResp"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="230px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="230px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="NEED_OUTBOUND_ACTION" FilterControlAltText="Filter NEED_OUTBOUND_ACTION column"
                                                    HeaderText="Need Action?" SortExpression="NEED_OUTBOUND_ACTION" UniqueName="NEED_OUTBOUND_ACTION">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbNeedAction" Width="100%" runat="server" MarkFirstMatch="true"
                                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NEED_OUTBOUND_ACTION").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbNeedAction_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbNeedAction" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbNeedAction_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("NEED_OUTBOUND_ACTION", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("NEED_OUTBOUND_ACTION", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbNeedAction" runat="server" Checked='<%# IIF(Eval("NEED_OUTBOUND_ACTION") = "Y", "True", "False") %>'
                                                            TabIndex="3" />
                                                    </EditItemTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbNeedAction" runat="server" TabIndex="3" />
                                                    </InsertItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbNeedAction" runat="server" Checked='<%# IIF(Eval("NEED_OUTBOUND_ACTION") = "Y", "True", "False") %>'
                                                            Enabled="False" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="RECIPIENT" FilterControlAltText="Filter RECIPIENT column"
                                                    HeaderText="Recipient" SortExpression="RECIPIENT" AllowFiltering="true" AllowSorting="true"
                                                    UniqueName="RECIPIENT" FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbRecipientF" MaxLength="10" TabIndex="2" runat="server"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("RECIPIENT").CurrentFilterValue %>'
                                                            Width="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="TitleIndexChanged"
                                                            ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CARRIER" Value="CARRIER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="PCP" Value="PCP" />
                                                                <telerik:RadComboBoxItem runat="server" Text="STATE" Value="STATE" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbRecipient" runat="server">
                                                            <script type="text/javascript">
                                                                function TitleIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() != "All")
                                                                        tableView.filter("RECIPIENT", args.get_item().get_value(), "EqualTo");
                                                                    else
                                                                        tableView.filter("RECIPIENT", args.get_item().get_value(), "NoFilter");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbRecipient" MaxLength="10" EmptyMessage="Select" TabIndex="4"
                                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                            ChangeTextOnKeyBoardNavigation="true" runat="server" SelectedValue='<%# Bind("RECIPIENT") %>'
                                                            Width="90%">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="" Value="" />
                                                                <telerik:RadComboBoxItem runat="server" Text="CARRIER" Value="CARRIER" />
                                                                <telerik:RadComboBoxItem runat="server" Text="PCP" Value="PCP" />
                                                                <telerik:RadComboBoxItem runat="server" Text="STATE" Value="STATE" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblReceipientIT" runat="server" SkinID="NoBold" Text='<%# Eval("RECIPIENT") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px"
                                                        Wrap="False" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="False" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ATHLETIC_FLAG" FilterControlAltText="Filter ATHLETIC_FLAG column"
                                                    AllowFiltering="true" HeaderText="Athletic?" SortExpression="ATHLETIC_FLAG" UniqueName="ATHLETIC_FLAG"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbAthletic" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ATHLETIC_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbAthletic_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbARFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbAthletic_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("ATHLETIC_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("ATHLETIC_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbAthletic" runat="server" Checked='<%# If(Eval("ATHLETIC_FLAG") Is DBNull.Value, "True", IIF(Eval("ATHLETIC_FLAG")="Y","True","False")) %>'
                                                            TabIndex="5" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbAthletic" runat="server" Checked='<%# If(Eval("ATHLETIC_FLAG") Is DBNull.Value, "False", IIF(Eval("ATHLETIC_FLAG")="Y","True","False")) %>'
                                                            TabIndex="5" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbAthleticIt" runat="server" Checked='<%# IIF(Eval("ATHLETIC_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="80px" />
                                                </telerik:GridTemplateColumn>
                                                

                                                <telerik:GridTemplateColumn DataField="NUTRITION_FLAG" FilterControlAltText="Filter NUTRITION_FLAG column"
                                                                AllowFiltering="true" HeaderText="Nutrition?" SortExpression="NUTRITION_FLAG"
                                                                UniqueName="NUTRITION_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                                CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbNutritionFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NUTRITION_FLAG").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbNutritionFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbNutritionFlag" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbNutritionFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("NUTRITION_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("NUTRITION_FLAG", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:CheckBox ID="cbNutrition" runat="server" Checked='<%# If(Eval("NUTRITION_FLAG") Is DBNull.Value, "True", IIF(Eval("NUTRITION_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="6" />
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbNutrition" runat="server" Checked='<%# If(Eval("NUTRITION_FLAG") Is DBNull.Value, "False", IIF(Eval("NUTRITION_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="6" />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbNutrition" runat="server" Checked='<%# IIF(Eval("NUTRITION_FLAG")="Y","True","False") %>'
                                                                        Enabled="false" />
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="75px"
                                                                    Wrap="true" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="75px" />
                                                            </telerik:GridTemplateColumn>



                                                <telerik:GridTemplateColumn DataField="HEALTH_FLAG" FilterControlAltText="Filter HEALTH_FLAG column"
                                                    AllowFiltering="true" HeaderText="Health?" SortExpression="HEALTH_FLAG" UniqueName="HEALTH_FLAG"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbHealthCenter" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("HEALTH_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbHealthCenter_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbHealthCenter" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("HEALTH_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("HEALTH_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbHealthCenter" runat="server" Checked='<%# If(Eval("HEALTH_FLAG") Is DBNull.Value, "True", IIF(Eval("HEALTH_FLAG")="Y","True","False")) %>'
                                                            TabIndex="7" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbHealthCenter" runat="server" Checked='<%# If(Eval("HEALTH_FLAG") Is DBNull.Value, "False", IIF(Eval("HEALTH_FLAG")="Y","True","False")) %>'
                                                            TabIndex="7" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbHealthCenterIt" runat="server" Checked='<%# IIF(Eval("HEALTH_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="75px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="COUNSEL_FLAG" FilterControlAltText="Filter COUNSEL_FLAG column"
                                                    AllowFiltering="true" HeaderText="Counsel?" SortExpression="COUNSEL_FLAG" UniqueName="COUNSEL_FLAG"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCounsel" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("COUNSEL_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbCounsel_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCounsel" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCounsel_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("COUNSEL_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("COUNSEL_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbCounsel" runat="server" Checked='<%# If(Eval("COUNSEL_FLAG") Is DBNull.Value, "True", IIF(Eval("COUNSEL_FLAG")="Y","True","False")) %>'
                                                            TabIndex="8" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbCounsel" runat="server" Checked='<%# If(Eval("COUNSEL_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSEL_FLAG")="Y","True","False")) %>'
                                                            TabIndex="8" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbCounselIt" runat="server" Checked='<%# IIF(Eval("COUNSEL_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="75px"
                                                        Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="CARRY_OVER_RESP_FLAG" FilterControlAltText="Filter CARRY_OVER_RESP_FLAG column"
                                                    AllowFiltering="true" HeaderText="Carry Over Resp?" SortExpression="CARRY_OVER_RESP_FLAG"
                                                    UniqueName="CARRY_OVER_RESP_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                    CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbCarryOver" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CARRY_OVER_RESP_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbCarryOver_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbCarryOver" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbCarryOver_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("CARRY_OVER_RESP_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("CARRY_OVER_RESP_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbCarryOver" runat="server" Checked='<%# If(Eval("CARRY_OVER_RESP_FLAG") Is DBNull.Value, "False", IIF(Eval("CARRY_OVER_RESP_FLAG")="Y","True","False")) %>'
                                                            TabIndex="9" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbCarryOver" runat="server" Checked='<%# If(Eval("CARRY_OVER_RESP_FLAG") Is DBNull.Value, "False", IIF(Eval("CARRY_OVER_RESP_FLAG")="Y","True","False")) %>'
                                                            TabIndex="9" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbCarryOverIt" runat="server" Checked='<%# IIF(Eval("CARRY_OVER_RESP_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PM_AR_CATEGORIES1.CATEGORY_CODE" HeaderText="Next AR Category"
                                                    FilterControlAltText="Filter PM_AR_CATEGORIES1.CATEGORY_CODE column" SortExpression="PM_AR_CATEGORIES1.CATEGORY_CODE"
                                                    UniqueName="PM_AR_CATEGORIES1.CATEGORY_CODE" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="67%">
                                                    <EditItemTemplate>
                                                        <telerik:RadComboBox ID="rcbCategory" runat="server" TabIndex="10" DataSourceID="sdsCategory"
                                                            ResolvedRenderMode="Classic" SelectedValue='<%# Bind("NEXT_PM_AR_CAT_ID") %>'
                                                            DataValueField="pm_ar_cat_id" DataTextField="category_code" DropDownWidth="150%"
                                                            Height="150px" Width="80%" MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true"
                                                            ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" OnClientKeyPressing="rcbCategory_OnClientKeyPressing">
                                                        </telerik:RadComboBox>
                                                        <asp:Label ID="lblrfCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rcbCategory"
                                                            Display="Dynamic" ErrorMessage="<br/>Please Select Next AR Category" ForeColor="Red"
                                                            ValidationGroup="VgARResp"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCategory" runat="server" Text='<%# Eval("PM_AR_CATEGORIES1.CATEGORY_CODE") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="True" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="NEXT_ACTION_IN_DAYS" FilterControlAltText="Filter NEXT_ACTION_IN_DAYS column"
                                                    HeaderText="Next Action Days" SortExpression="NEXT_ACTION_IN_DAYS" UniqueName="NEXT_ACTION_IN_DAYS"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                    <EditItemTemplate>
                                                        <telerik:RadNumericTextBox ID="rntbActionDays" TabIndex="11" MaxLength="3" Width="85%"
                                                            NumberFormat-DecimalDigits="0" MinValue="0" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            Style="text-align: right" runat="server" Text='<%# Bind("NEXT_ACTION_IN_DAYS") %>'>
                                                        </telerik:RadNumericTextBox>
                                                        <asp:Label ID="lblrfActionDays" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvActionDays" runat="server" ControlToValidate="rntbActionDays"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter Action Days" ForeColor="Red"
                                                            ValidationGroup="VgARResp"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblActionDays" runat="server" Text='<%# Eval("NEXT_ACTION_IN_DAYS") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="ALLOWED_TO_EDIT_DAYS" FilterControlAltText="Filter ALLOWED_TO_EDIT_DAYS column"
                                                    HeaderText="Allow Edit?" SortExpression="ALLOWED_TO_EDIT_DAYS" UniqueName="ALLOWED_TO_EDIT_DAYS">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbAllowedDays" Width="100%" MarkFirstMatch="true" runat="server"
                                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOWED_TO_EDIT_DAYS").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbAllowedDays_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbAllowEditFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbAllowedDays_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("ALLOWED_TO_EDIT_DAYS", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("ALLOWED_TO_EDIT_DAYS", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbEditDay" runat="server" Checked='<%# IIF(Eval("ALLOWED_TO_EDIT_DAYS") = "Y", "True", "False") %>'
                                                            TabIndex="12" />
                                                    </EditItemTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbEditDay" runat="server" TabIndex="12" />
                                                    </InsertItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbEditDay" runat="server" Checked='<%# IIF(Eval("ALLOWED_TO_EDIT_DAYS") = "Y", "True", "False") %>'
                                                            Enabled="False" />
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                                        Wrap="true" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                    AllowFiltering="true" HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbDisplayF" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbDisplay_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbDisFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbDisplay_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbDisplay" runat="server" Checked='<%# If(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>'
                                                            TabIndex="13" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbDisplay" runat="server" Checked='<%# If(Eval("DISPLAY_FLAG") Is DBNull.Value, "False", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>'
                                                            TabIndex="13" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbDisplayIt" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="80px"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="80px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="NO_INS_CHECK_FLAG" FilterControlAltText="Filter NO_INS_CHECK_FLAG column"
                                                    AllowFiltering="true" HeaderText="No Ins Check?" SortExpression="NO_INS_CHECK_FLAG"
                                                    UniqueName="NO_INS_CHECK_FLAG" AutoPostBackOnFilter="true" FilterControlWidth="60%"
                                                    CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbNoInsChkFlg" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NO_INS_CHECK_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbNoInsChkFlg_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbchkFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbNoInsChkFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("NO_INS_CHECK_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("NO_INS_CHECK_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbNoInsChk" runat="server" Checked='<%# If(Eval("NO_INS_CHECK_FLAG") Is DBNull.Value, "False", IIF(Eval("NO_INS_CHECK_FLAG")="Y","True","False")) %>'
                                                            TabIndex="14" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbNoInsChk" runat="server" Checked='<%# If(Eval("NO_INS_CHECK_FLAG") Is DBNull.Value, "False", IIF(Eval("NO_INS_CHECK_FLAG")="Y","True","False")) %>'
                                                            TabIndex="14" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbNoInsChkIt" runat="server" Checked='<%# IIF(Eval("NO_INS_CHECK_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px"
                                                        Wrap="False" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ARRespDelcmdClmn"
                                                    ConfirmTextFormatString="Are you sure you want to delete AR Response Code - {0}?"
                                                    ConfirmTextFields="AR_RESP_CODE">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsCategory" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	                                                     ca.pm_ar_cat_id 
                                                         , ca.category_code
                                                         , ca.description                                                        
                                                    FROM 
                                                         pm_ar_categories ca"></asp:SqlDataSource>
                                    <asp:EntityDataSource ID="edsARResponses" runat="server" DefaultContainerName="ARQueueEntities"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="AR_RESPONSES" Include="PM_AR_CATEGORIES1" OrderBy="it.DESCRIPTION">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="rgSetupARQueue" DbType="Int32" Name="PM_AR_CAT_ID"
                                                PropertyName="SelectedValue" />
                                            <asp:Parameter Name="ALLOWED_TO_EDIT_DAYS" DbType="String" />
                                            <asp:Parameter Name="NEED_OUTBOUND_ACTION" DbType="String" />
                                            <asp:Parameter Name="ATHLETIC_FLAG" DbType="String" />
                                            <asp:Parameter Name="NUTRITION_FLAG" DbType="String" />
                                            <asp:Parameter Name="HEALTH_FLAG" DbType="String" />
                                            <asp:Parameter Name="COUNSEL_FLAG" DbType="String" />
                                            <asp:Parameter Name="CARRY_OVER_RESP_FLAG" DbType="String" />
                                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            <asp:Parameter Name="NO_INS_CHECK_FLAG" DbType="String" />
                                            <asp:Parameter Name="AR_RPT_NEG_RESP" DbType ="String" DefaultValue="N" />
                                        </InsertParameters>
                                        <UpdateParameters>
                                            <asp:ControlParameter ControlID="rgSetupARQueue" DbType="Int32" Name="PM_AR_CAT_ID"
                                                PropertyName="SelectedValue" />
                                            <asp:Parameter Name="ALLOWED_TO_EDIT_DAYS" DbType="String" />
                                            <asp:Parameter Name="NEED_OUTBOUND_ACTION" DbType="String" />
                                            <asp:Parameter Name="ATHLETIC_FLAG" DbType="String" />
                                            <asp:Parameter Name="NUTRITION_FLAG" DbType="String" />
                                            <asp:Parameter Name="HEALTH_FLAG" DbType="String" />
                                            <asp:Parameter Name="COUNSEL_FLAG" DbType="String" />
                                            <asp:Parameter Name="CARRY_OVER_RESP_FLAG" DbType="String" />
                                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                            <asp:Parameter Name="NO_INS_CHECK_FLAG" DbType="String" />
                                        </UpdateParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <telerik:RadGrid ID="rgARActions" runat="server" DataSourceID="edsARActions" AutoGenerateColumns="False"
                                        Width="100%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                                        GridLines="None" GroupPanelPosition="Top" AllowSorting="true" AllowFilteringByColumn="false">
                                        <ValidationSettings ValidationGroup="VgARActions" />
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" />
                                            <ClientEvents OnGridCreated="rgSetupARQueue_OnGridCreated" OnCommand="rgARActions_OnCommand"
                                                OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="AR_ACTION_ID" DataSourceID="edsARActions"
                                            AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top" EditMode="InPlace">
                                            <CommandItemTemplate>
                                                <table id="tblAction" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                CommandName="InitInsert" OnClientClick="return AddNewAction_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkARActions" runat="server" Text="Add AR Action" CommandName="InitInsert"
                                                                SkinID="NoBold" OnClientClick="return AddNewAction_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkARActionsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                                            <asp:LinkButton ID="lnkARActionsShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="ARActionEditCmdClmn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="1.5%" Wrap="false" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="1.5%" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="ACTION_CODE" FilterControlAltText="Filter ACTION_CODE column"
                                                    HeaderText="Code" SortExpression="ACTION_CODE" UniqueName="ACTION_CODE" CurrentFilterFunction="StartsWith"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                    <InsertItemTemplate>
                                                        <telerik:RadTextBox ID="rtbAction" TabIndex="1" Width="90%" MaxLength="20" Style="text-transform: uppercase;"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("ACTION_CODE") %>'>
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfAction" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvAction" runat="server" ControlToValidate="rtbAction"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter AR Action Code" ForeColor="Red"
                                                            ValidationGroup="VgARActions"></asp:RequiredFieldValidator>
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblAction" runat="server" Text='<%# Eval("ACTION_CODE") %>' SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblAction" runat="server" Text='<%# Eval("ACTION_CODE") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="9%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="9%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbDescription" TextMode="MultiLine" TabIndex="2" MaxLength="255"
                                                            Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblActDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvActDesc" runat="server" ControlToValidate="rtbDescription"
                                                            Display="Dynamic" ErrorMessage="<br/>Please enter Action Description" ForeColor="Red"
                                                            ValidationGroup="VgARActions"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                    AllowFiltering="true" HeaderText="Display?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbDisplayAR" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbDisplayAR_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbDisplayAR" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbDisplayAR_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");

                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <InsertItemTemplate>
                                                        <asp:CheckBox ID="cbDisplayAR" runat="server" Checked='<%# If(Eval("DISPLAY_FLAG") Is DBNull.Value, "True", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>'
                                                            TabIndex="3" />
                                                    </InsertItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbDisplayAR" runat="server" Checked='<%# If(Eval("DISPLAY_FLAG") Is DBNull.Value, "False", IIF(Eval("DISPLAY_FLAG")="Y","True","False")) %>'
                                                            TabIndex="3" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbDisplayARIt" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="3.5%"
                                                        Wrap="True" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="3.5%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ARActionDelcmdClmn"
                                                    ConfirmTextFormatString="Are you sure you want to delete AR Action Code - {0}?"
                                                    ConfirmTextFields="ACTION_CODE">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="2%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="2%" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsARActions" runat="server" DefaultContainerName="ARQueueEntities"
                                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                        EntitySetName="AR_ACTIONS" OrderBy="it.DESCRIPTION">
                                        <InsertParameters>
                                            <asp:ControlParameter ControlID="rgSetupARQueue" DbType="Int32" Name="PM_AR_CAT_ID"
                                                PropertyName="SelectedValue" />
                                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                        </InsertParameters>
                                        <UpdateParameters>
                                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                        </UpdateParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table width="100%">
                                        <tr>
                                            <td valign="top" style="width: 65%">
                                                <telerik:RadGrid ID="rgARAllocationCode" runat="server" DataSourceID="edsARAllocationCode"
                                                    AutoGenerateColumns="false" Width="100%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                    AllowAutomaticDeletes="true" GridLines="None" GroupPanelPosition="Top" AllowSorting="true"
                                                    AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgAllocationCode" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" />
                                                        <ClientEvents OnGridCreated="rgARAllocationCode_OnGridCreated" OnCommand="rgARAllocationCode_OnCommand"
                                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="PM_AR_CAT_ALLOC_CODE_ID, PM_AR_CAT_ID"
                                                        ClientDataKeyNames="PM_AR_CAT_ALLOC_CODE_ID,CLM_ALLOC_ID,PM_AR_CAT_ID" DataSourceID="edsARAllocationCode"
                                                        AllowMultiColumnSorting="true" Width="100%" EditMode="InPlace" CommandItemDisplay="Top">
                                                        <CommandItemTemplate>
                                                            <table id="tblAllocation" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px;">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            OnClientClick="return AddNewAllocCode_OnClientClick(this);" CommandName="InitInsert" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkARAllocCode" runat="server" Text="Add AR Allocation Code"
                                                                            CommandName="InitInsert" OnClientClick="return AddNewAllocCode_OnClientClick(this);"
                                                                            SkinID="NoBold"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkARAllocClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkARAllocShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="ARAllocEditCmdClmn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE" FilterControlAltText="Filter CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE column"
                                                                HeaderText="Allocation Type" SortExpression="CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE"
                                                                UniqueName="CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                                <InsertItemTemplate>
                                                                    <telerik:RadComboBox ID="rcbAllocCode" runat="server" TabIndex="1" EnableLoadOnDemand="true"
                                                                        AppendDataBoundItems="true" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbAllocCode_OnClientSelectedIndexChanged"
                                                                        OnClientItemsRequesting="rcbAllocCode_OnClientItemsRequesting" ResolvedRenderMode="Classic"
                                                                        OnClientDropDownClosed="rcbAllocCode_OnClientDropDownClosed" DropDownWidth="500%"
                                                                        Height="150px" Width="80%" MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true"
                                                                        ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" OnClientKeyPressing="rcbAllocCode_OnClientKeyPressing">
                                                                        <WebServiceSettings Method="GetAllocCode" Path="SetupARCategory.aspx">
                                                                        </WebServiceSettings>
                                                                        <HeaderTemplate>
                                                                            <table width="400px">
                                                                                <tr>
                                                                                    <td align="center" style="width: 100px;">
                                                                                        <asp:Label ID="lblallocationtype" runat="server" Text="AllocationType"></asp:Label>
                                                                                    </td>
                                                                                    <td align="center" style="width: 100px;">
                                                                                        <asp:Label ID="lblallocationcode" runat="server" Text="AllocationCode"></asp:Label>
                                                                                    </td>
                                                                                    <td align="center" style="width: 200px;">
                                                                                        <asp:Label ID="lbldescription" runat="server" Text="Description"></asp:Label>
                                                                                    </td>
                                                                                    <td style="visibility: hidden;">
                                                                                        <asp:Label ID="lblclmid" runat="server" Text="ClmAllocId"></asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                                        <table width="400px">
                                                        <tr>
                                                        <td valign="top" align="left" style="width: 100px;">
                                                        #= Text #
                                                        </td>
                                                        <td valign="top" align="left" style="width: 100px;">
                                                       #= Attributes.AllocationCode #
                                                        </td>
                                                        <td valign="top" align="left" style="width: 200px;">
                                                       #= Attributes.Description #
                                                        </td>
                                                         <td style="visibility: hidden;">
                                                       #= Attributes.ClmAllcId #
                                                        </td>
                                                        </tr>
                                                        </table>
                                                                        </ClientItemTemplate>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblallocode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                    <asp:RequiredFieldValidator ID="rfvalloccode" runat="server" ControlToValidate="rcbAllocCode"
                                                                        Display="Dynamic" ErrorMessage="<br/>Please select <br/> Allocation Code" ForeColor="Red"
                                                                        ValidationGroup="vgAllocationCode"></asp:RequiredFieldValidator>
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblEditAlloctype" runat="server" Text='<%# Eval("CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblallocationtype" runat="server" Text='<%# Eval("CLAIM_ALLOCATION_CODES.ALLOCATION_TYPE") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="17%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="17%" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="CLAIM_ALLOCATION_CODES.ALLOCATION_CODE" FilterControlAltText="Filter CLAIM_ALLOCATION_CODES.ALLOCATION_CODE column"
                                                                HeaderText="Allocation Code" SortExpression="CLAIM_ALLOCATION_CODES.ALLOCATION_CODE"
                                                                UniqueName="CLAIM_ALLOCATION_CODES.ALLOCATION_CODE" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblAllocationCode" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIM_ALLOCATION_CODES.ALLOCATION_CODE") %>'>>
                                                                    </asp:Label>
                                                                </EditItemTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblAllocationCode" runat="server" SkinID="NoBold">
                                                                    </asp:Label>
                                                                </InsertItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblAllocationCode" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIM_ALLOCATION_CODES.ALLOCATION_CODE") %>'>>
                                                                    </asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="14%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="14%" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="CLAIM_ALLOCATION_CODES.DESCRIPTION" FilterControlAltText="Filter CLAIM_ALLOCATION_CODES.DESCRIPTION column"
                                                                HeaderText="Description" SortExpression="CLAIM_ALLOCATION_CODES.DESCRIPTION"
                                                                UniqueName="CLAIM_ALLOCATION_CODES.DESCRIPTION" CurrentFilterFunction="StartsWith"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                                <InsertItemTemplate>
                                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold"></asp:Label>
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIM_ALLOCATION_CODES.DESCRIPTION") %>'>>
                                                                    </asp:Label>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIM_ALLOCATION_CODES.DESCRIPTION") %>'>>
                                                                    </asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="34%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="34%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="ATHLETIC_FLAG" FilterControlAltText="Filter ATHLETIC_FLAG column"
                                                                AllowFiltering="true" HeaderText="Athletic?" SortExpression="ATHLETIC_FLAG" UniqueName="ATHLETIC_FLAG"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbAthlectic" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ATHLETIC_FLAG").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbAthlectic_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbAthlecticFlag" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbAthlectic_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("ATHLETIC_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("ATHLETIC_FLAG", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:CheckBox ID="cbAthlectic" runat="server" Checked='<%# If(Eval("ATHLETIC_FLAG") Is DBNull.Value, "True", IIF(Eval("ATHLETIC_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="2" />
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbAthlectic" runat="server" Checked='<%# If(Eval("ATHLETIC_FLAG") Is DBNull.Value, "False", IIF(Eval("ATHLETIC_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="2" />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbAthlectic" runat="server" Checked='<%# IIF(Eval("ATHLETIC_FLAG")="Y","True","False") %>'
                                                                        Enabled="false" />
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="12%"
                                                                    Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="12%" />
                                                            </telerik:GridTemplateColumn>
                                                            
                                                            <telerik:GridTemplateColumn DataField="NUTRITION_FLAG" FilterControlAltText="Filter NUTRITION_FLAG column"
                                                                AllowFiltering="true" HeaderText="Nutrition?" SortExpression="NUTRITION_FLAG" UniqueName="NUTRITION_FLAG"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbNutrition" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("NUTRITION_FLAG").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbNutrition_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbNutritionFlag" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbNutrition_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("NUTRITION_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("NUTRITION_FLAG", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:CheckBox ID="cbNutrition" runat="server" Checked='<%# If(Eval("NUTRITION_FLAG") Is DBNull.Value, "True", IIF(Eval("NUTRITION_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="3" />
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbNutrition" runat="server" Checked='<%# If(Eval("NUTRITION_FLAG") Is DBNull.Value, "False", IIF(Eval("NUTRITION_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="3" />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbNutrition" runat="server" Checked='<%# IIF(Eval("NUTRITION_FLAG")="Y","True","False") %>'
                                                                        Enabled="false" />  
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="11%"
                                                                    Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="11%" />
                                                            </telerik:GridTemplateColumn>


                                                            <telerik:GridTemplateColumn DataField="HEALTH_FLAG" FilterControlAltText="Filter HEALTH_FLAG column"
                                                                AllowFiltering="true" HeaderText="Health?" SortExpression="HEALTH_FLAG" UniqueName="HEALTH_FLAG"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbHealth" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("HEALTH_FLAG").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbHealth_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbHealthFlag" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbHealth_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("HEALTH_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("HEALTH_FLAG", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:CheckBox ID="cbHealth" runat="server" Checked='<%# If(Eval("HEALTH_FLAG") Is DBNull.Value, "True", IIF(Eval("HEALTH_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="4" />
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbHealth" runat="server" Checked='<%# If(Eval("HEALTH_FLAG") Is DBNull.Value, "False", IIF(Eval("HEALTH_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="4" />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbHealth" runat="server" Checked='<%# IIF(Eval("HEALTH_FLAG")="Y","True","False") %>'
                                                                        Enabled="false" />
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="11%"
                                                                    Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="11%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn DataField="COUNSEL_FLAG" FilterControlAltText="Filter COUNSEL_FLAG column"
                                                                AllowFiltering="true" HeaderText="Counsel?" SortExpression="COUNSEL_FLAG" UniqueName="COUNSEL_FLAG"
                                                                AutoPostBackOnFilter="true" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                                                <FilterTemplate>
                                                                    <telerik:RadComboBox ID="rcbCounsel" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("COUNSEL_FLAG").CurrentFilterValue %>'
                                                                        OnClientSelectedIndexChanged="rcbCounsel_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                        <Items>
                                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                        </Items>
                                                                    </telerik:RadComboBox>
                                                                    <telerik:RadScriptBlock ID="rsbCounsel" runat="server">
                                                                        <script type="text/javascript">
                                                                            function rcbCounsel_OnClientSelectedIndexChanged(sender, args) {
                                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                                if (args.get_item().get_value() == "All")
                                                                                    tableView.filter("COUNSEL_FLAG", args.get_item().get_value(), "NoFilter");
                                                                                else
                                                                                    tableView.filter("COUNSEL_FLAG", args.get_item().get_value(), "EqualTo");

                                                                            }
                                                                        </script>
                                                                    </telerik:RadScriptBlock>
                                                                </FilterTemplate>
                                                                <InsertItemTemplate>
                                                                    <asp:CheckBox ID="cbCounsel" runat="server" Checked='<%# If(Eval("COUNSEL_FLAG") Is DBNull.Value, "True", IIF(Eval("COUNSEL_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="5" />
                                                                </InsertItemTemplate>
                                                                <EditItemTemplate>
                                                                    <asp:CheckBox ID="cbCounsel" runat="server" Checked='<%# If(Eval("COUNSEL_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSEL_FLAG")="Y","True","False")) %>'
                                                                        TabIndex="5" />
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:CheckBox ID="cbCounsel" runat="server" Checked='<%# IIF(Eval("COUNSEL_FLAG")="Y","True","False") %>'
                                                                        Enabled="false" />
                                                                </ItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="12%"
                                                                    Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="12%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ARAllocDelcmdClmn"
                                                                ConfirmTextFormatString="Are you sure you want to delete AR Allocation Code - {0}?"
                                                                ConfirmTextFields="CLAIM_ALLOCATION_CODES.ALLOCATION_CODE">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsARAllocationCode" runat="server" DefaultContainerName="ARQueueEntities"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    Include="CLAIM_ALLOCATION_CODES" EntitySetName="PM_AR_CAT_ALLOC_CODES" OrderBy="it.CLAIM_ALLOCATION_CODES.DESCRIPTION">
                                                    <InsertParameters>
                                                        <asp:Parameter Name="CLM_ALLOC_ID" DbType="Int32" />
                                                        <asp:Parameter Name="PM_AR_CAT_ID" DbType="Int32" />
                                                        <asp:Parameter Name="ATHLETIC_FLAG" DbType="String" />
                                                        <asp:Parameter Name="NUTRITION_FLAG" DbType="String" />
                                                        <asp:Parameter Name="HEALTH_FLAG" DbType="String" />
                                                        <asp:Parameter Name="COUNSEL_FLAG" DbType="String" />
                                                    </InsertParameters>
                                                    <UpdateParameters>
                                                        <asp:Parameter Name="ATHLETIC_FLAG" DbType="String" />
                                                        <asp:Parameter Name="NUTRITION_FLAG" DbType="String" />
                                                        <asp:Parameter Name="HEALTH_FLAG" DbType="String" />
                                                        <asp:Parameter Name="COUNSEL_FLAG" DbType="String" />
                                                    </UpdateParameters>
                                                </asp:EntityDataSource>
                                            </td>
                                            <td valign="top" width="35%">
                                                <telerik:RadGrid ID="rgResPattern" runat="server" DataSourceID="edsARResPattern"
                                                    AutoGenerateColumns="false" Width="100%" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                    AllowAutomaticDeletes="true" GridLines="None" GroupPanelPosition="Top" AllowSorting="true"
                                                    AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgResPattern" />
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" />
                                                        <ClientEvents OnGridCreated="rgSetupARQueue_OnGridCreated" OnCommand="rgResPattern_OnCommand"
                                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                    </ClientSettings>
                                                    <MasterTableView AutoGenerateColumns="false" DataKeyNames="PM_AR_CAT_CLAIM_RESP_ID"
                                                        DataSourceID="edsARResPattern" AllowMultiColumnSorting="true" Width="100%" EditMode="InPlace"
                                                        CommandItemDisplay="Top">
                                                        <CommandItemTemplate>
                                                            <table id="tblARResPattern" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 20px;">
                                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            OnClientClick="return AddNewPattern_OnClientClick(this);" CommandName="InitInsert" />
                                                                    </td>
                                                                    <td style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lnkARResPattern" runat="server" Text="Add EDI Response Code"
                                                                            CommandName="InitInsert" OnClientClick="return AddNewPattern_OnClientClick(this);"
                                                                            SkinID="NoBold"></asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                                        <asp:LinkButton ID="lnkARResPatternClearFilter" runat="server" Text="Clear Filter"
                                                                            CommandName="ClearFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                                        <asp:LinkButton ID="lnkARResPatternShowFilter" runat="server" Text="Show Filter"
                                                                            CommandName="ShowFilter">
                                                                        </asp:LinkButton>
                                                                    </td>
                                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Save" UniqueName="AREDIRespEditCmdClmn">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                            </telerik:GridEditCommandColumn>
                                                            <telerik:GridTemplateColumn DataField="RESPONSE_PATTERN" FilterControlAltText="Filter RESPONSE_PATTERN column"
                                                                HeaderText="Response Pattern" SortExpression="RESPONSE_PATTERN" UniqueName="RESPONSE_PATTERN"
                                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="62%">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbResPattern" TextMode="MultiLine" TabIndex="1" MaxLength="255"
                                                                        Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" Text='<%# Bind("RESPONSE_PATTERN") %>'>
                                                                    </telerik:RadTextBox>
                                                                    <asp:Label ID="lblActDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                    <asp:RequiredFieldValidator ID="rfvActDesc" runat="server" ControlToValidate="rtbResPattern"
                                                                        Display="Dynamic" ErrorMessage="<br/>Please enter Response Pattern" ForeColor="Red"
                                                                        ValidationGroup="vgResPattern"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("RESPONSE_PATTERN") %>'
                                                                        SkinID="NoBold"></asp:Label>
                                                                </ItemTemplate>
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80%" />
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80%" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="AREDIRespDelcmdClmn"
                                                                ConfirmTextFormatString="Are you sure you want to delete EDI Response Code - {0}?"
                                                                ConfirmTextFields="RESPONSE_PATTERN">
                                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                            </telerik:GridButtonColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                                <asp:EntityDataSource ID="edsARResPattern" runat="server" DefaultContainerName="ARQueueEntities"
                                                    EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                    EntitySetName="PM_AR_CAT_CLM_RES_PATTERNS" OrderBy="it.RESPONSE_PATTERN">
                                                    <InsertParameters>
                                                        <asp:ControlParameter ControlID="rgSetupARQueue" DbType="Int32" Name="PM_AR_CAT_ID"
                                                            PropertyName="SelectedValue" />
                                                    </InsertParameters>
                                                </asp:EntityDataSource>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
