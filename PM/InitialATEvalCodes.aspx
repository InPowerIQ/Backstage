<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InitialATEvalCodes.aspx.vb"
    Inherits="PM_InitialATEvalCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmInitialATEvalCodes" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmInitialATEvalCodes" runat="server" EnablePageMethods="true"
                AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpInitialATEvalCodes" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbInitialATEvalCodes" runat="server">
                <script type="text/javascript">

                    var browserWinHeight, mode, alertFlag = "YES";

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

                    function pageLoad() {
                        var rgInitialATEvalCodes = $find("<%= rgInitialATEvalCodes.ClientID %>");
                        var rgInitialEvalTypes = $find("<%= rgInitialEvalTypes.ClientID %>");
                        BindRecordInitATEvalCodes();
                        rgInitialATEvalCodes.get_masterTableView().hideFilterItem();
                        $telerik.findElement(rgInitialATEvalCodes.get_element(), "lbClearFilter").style.display = "none";
                        $telerik.findElement(rgInitialEvalTypes.get_element(), "lnkEvalTypesClearFilter").style.display = "none";
                        rgInitialEvalTypes.get_masterTableView().hideFilterItem();
                    }

                    function lbClearFilter_OnClientClick(sender) {
                        clearInitialATEvalCode();
                        BindRecordInitATEvalCodes();
                        return false;
                    }

                    function clearInitialATEvalCode() {
                        var rgInitialATEvalCodes = $find("<%= rgInitialATEvalCodes.ClientID %>");
                        var filterRow = $telerik.$(rgInitialATEvalCodes.get_element()).find(".rgFilterRow");
                        rgInitialATEvalCodes.get_masterTableView().get_filterExpressions().clear();

                        var rcbFilterDispFlg = $telerik.findControl(filterRow[0], "rcbFilterDispFlg");
                        if (rcbFilterDispFlg.get_value() != "All") {
                            rcbFilterDispFlg.findItemByText("All").select();
                        }

                        var rcbFilterDefFlg = $telerik.findControl(filterRow[0], "rcbFilterDefFlg");
                        if (rcbFilterDefFlg.get_value() != "All") {
                            rcbFilterDefFlg.findItemByText("All").select();
                        }

                        $telerik.findElement(filterRow[0], "InitEvalCode").value = "";
                        $telerik.findElement(filterRow[0], "InitEvalDesc").value = "";
                        $telerik.findElement(filterRow[0], "DisplaySeq").value = "";                      
                        return false;
                    }
   
                    function rgInitialATEvalCodes_OnGridCreated(sender, args) {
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
                        if (sender != null) {
                            var scrollArea = sender.GridDataDiv;
                            browserWinHeight = window.innerHeight;
                            var providecideHt = browserWinHeight - 200;
                            if (scrollArea != null) {
                                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                                if (providecideHt > dataHeight)
                                    scrollArea.style.height = dataHeight + 17 + "px";
                                else
                                    scrollArea.style.height = providecideHt + "px";
                            }
                        }
                    }

                    function lbShowHideFilter_OnClientClick(sender) {
                        var rgInitialATEvalCodes = $find("<%= rgInitialATEvalCodes.ClientID %>");
                        if (sender.innerHTML == "Show Filter") {
                            sender.innerHTML = "Hide Filter";
                            rgInitialATEvalCodes.get_masterTableView().showFilterItem();
                            $telerik.findElement(rgInitialATEvalCodes.get_element(), "lbClearFilter").style.display = "";
                        }
                        else {
                            sender.innerHTML = "Show Filter";
                            rgInitialATEvalCodes.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgInitialATEvalCodes.get_element(), "lbClearFilter").style.display = "none";
                             clearInitialATEvalCode();
                             BindRecordInitATEvalCodes();
                        }
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {
                        BindRecordInitATEvalCodes();
                        return false;
                    }

                    function BindRecordInitATEvalCodes() {                      
                        var masterTableView = $find("<%= rgInitialATEvalCodes.ClientID %>").get_masterTableView();
                        if (masterTableView != null) {
                            $find("<%= ralpInitialATEvalCodes.ClientID %>").show("<%= tblInitialATEvalCodes.ClientID %>");
                            PageMethods.GetRecordInitATEvalCodes(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordInitATEvalCodesSuccess, GetRecordInitATEvalCodesFailure);
                        }
                        return false;
                    }

                    function GetRecordInitATEvalCodesSuccess(retList) {  
                        var masterTableView = $find("<%= rgInitialATEvalCodes.ClientID %>").get_masterTableView();
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= tblInitialATEvalCodes.ClientID %>");
                        if (retList.length > 0) {
                            if (retList[0].ErrMsg == "SUCCESS") {
                                masterTableView.set_virtualItemCount(retList[0].InitialATEvalCodeRowCount);
                                masterTableView.set_dataSource(retList);
                                masterTableView.clearSelectedItems();
                                masterTableView.dataBind();                               
                                if (document.getElementById("<%= hfEvalCodeToSelect.ClientID %>").value == "")
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                                else if (masterTableView.get_selectedItems().length == 0)
                                    masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                                else
                                    document.getElementById("<%= hfEvalCodeToSelect.ClientID %>").value = "";
                            }
                            else {
                                $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= tblInitialATEvalCodes.ClientID %>");
                                alert(retList[0].ErrMsg);
                                return false;
                            }
                        }
                        else {
                            BindEmptyInitATEvalCodeRecords();
                        }
                        
                        rgInitialATEvalCodes_OnGridCreated($find("<%= rgInitialATEvalCodes.ClientID %>"), "");    
                        return false;
                    }

                    function GetRecordInitATEvalCodesFailure(result) {
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= tblInitialATEvalCodes.ClientID %>");
                        alert(result.get_message());
                        BindEmptyInitATEvalCodeRecords();
                        return false;
                    }

                    // To assign empty Grid
                    function BindEmptyInitATEvalCodeRecords() {
                        var masterTableView = $find("<%= rgInitialATEvalCodes.ClientID %>").get_masterTableView();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgInitialATEvalCodes_OnGridCreated($find("<%= rgInitialATEvalCodes.ClientID %>"), "");
                        return false;
                    }

                    function rgInitialATEvalCodes_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        var selectedItemIndex = "";
                        if ((args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize")) {
                            BindRecordInitATEvalCodes();
                        }

                        if (args.get_commandName() == "Edit") {
                            var rgInitialATEvalCodes = $find("<%= rgInitialATEvalCodes.ClientID %>").get_masterTableView();
                            var editedIndex = args.get_commandArgument();
                            document.getElementById("<%= hfAthTrainInitEvalID.ClientID %>").value = rgInitialATEvalCodes.get_dataItems()[editedIndex].get_dataItem()["AthTrainInitEvalID"];
                            mode = "UPDATE";

                            rgInitialATEvalCodes.clearSelectedItems();
                            rgInitialATEvalCodes.get_dataItems()[editedIndex].set_selected(true);
                            $find("<%= rwInitATEvalCodes.ClientID %>").set_title("Edit Initial Eval Codes");

                            $find("<%= rtbInitEvalCode.ClientID %>").set_value(rgInitialATEvalCodes.get_dataItems()[editedIndex].get_dataItem()["InitEvalCode"]);
                            $find("<%= rtbEvalDesc.ClientID %>").set_value(rgInitialATEvalCodes.get_dataItems()[editedIndex].get_dataItem()["InitEvalDesc"]);
                            $find("<%= rntDispSeq.ClientID %>").set_value(rgInitialATEvalCodes.get_dataItems()[editedIndex].get_dataItem()["DisplaySeq"]);
                            document.getElementById("<%= cbDisplay.ClientID %>").checked = rgInitialATEvalCodes.get_dataItems()[editedIndex].get_dataItem()["DisplayFlag"];
                            document.getElementById("<%= cbDefault.ClientID %>").checked = rgInitialATEvalCodes.get_dataItems()[editedIndex].get_dataItem()["DefaultFlag"];
                            $find("<%= rwInitATEvalCodes.ClientID %>").show();
                        }

                        if (args.get_commandName() == "Delete") {
                            mode = "DELETE";
                            var InitEvalCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("InitEvalCode");
                            var AthTrainInitEvalID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("AthTrainInitEvalID");
                            if (confirm("Are you sure you want to delete the Initial Eval Code - " + InitEvalCode + "?")) {
                                PageMethods.ManageATEvalCodes(mode, AthTrainInitEvalID, "", "", "", "", "", ManageATEvalCodesSuccess, ManageATEvalCodesFailure); 
                            }
                        }
                    }

                    function rbSave_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvEvalCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvEvalDesc.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvDispSeq.ClientID %>"), true);
                        if (!Page_ClientValidate("vgInitATEvalCode")) {
                            args.set_cancel(true);
                            return false;
                        }
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").show("<%= rwInitATEvalCodes.ClientID %>");
                        if (mode == "INSERT") {
                            document.getElementById("<%= hfAthTrainInitEvalID.ClientID %>").value = "";
                        }
                        var EvalCode = $find("<%= rtbInitEvalCode.ClientID %>").get_value();
                        var EvalDesc = $find("<%= rtbEvalDesc.ClientID %>").get_value();
                        var DispFlg = document.getElementById("<%= cbDisplay.ClientID %>").checked == true ? "Y" : "N";
                        var DefFlag = document.getElementById("<%= cbDefault.ClientID %>").checked == true ? "Y" : "N";
                        var DispSeq = $find("<%= rntDispSeq.ClientID %>").get_value("");
                        PageMethods.ManageATEvalCodes(mode, document.getElementById("<%= hfAthTrainInitEvalID.ClientID %>").value, EvalCode, EvalDesc, DispFlg, DefFlag, DispSeq, ManageATEvalCodesSuccess, ManageATEvalCodesFailure);
                    }

                    function ManageATEvalCodesSuccess(retval) {
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= rwInitATEvalCodes.ClientID %>");
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfAthTrainInitEvalID.ClientID %>").value = retval.split("|")[1];
                            document.getElementById("<%= hfEvalCodeToSelect.ClientID%>").value = retval.split("|")[1];
                            $find("<%= rwInitATEvalCodes.ClientID %>").close();
                            BindRecordInitATEvalCodes();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }
                    

                    function ManageATEvalCodesFailure(result) {
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= rwInitATEvalCodes.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function rgInitialATEvalCodes_OnRowDataBound(sender, args) {                      
                        if (args.get_dataItem()["AthTrainInitEvalID"] == document.getElementById("<%= hfAthTrainInitEvalID.ClientID %>").value) {
                            var masterTableView = sender.get_masterTableView();
                            masterTableView.clearSelectedItems();
                            masterTableView.selectItem(args.get_item().get_element());
                        }

                        if (document.getElementById("<%= hfEvalCodeToSelect.ClientID %>").value == args.get_dataItem()["AthTrainInitEvalID"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }    
                    }

                    function addNewRecordInitATEvalCode_OnClientClick(sener) {
                        mode = "INSERT";
                        var masterTableView = $find("<%= rgInitialATEvalCodes.ClientId %>").get_masterTableView();

                        document.getElementById("<%= cbDisplay.ClientID %>").checked = true;
                        document.getElementById("<%= cbDefault.ClientID %>").checked = false;
                        $find("<%= rwInitATEvalCodes.ClientID %>").set_title("Add Initial Eval Codes");
                        $find("<%= rwInitATEvalCodes.ClientID %>").show();
                        return false;
                    }

                    function rwInitATEvalCodes_OnClientClose(sender, args) {
                        mode = "";
                        $find("<%= rtbInitEvalCode.ClientID %>").set_value("");
                        $find("<%= rtbEvalDesc.ClientID %>").set_value("");
                        $find("<%= rntDispSeq.ClientID %>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvEvalCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvEvalDesc.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvDispSeq.ClientID %>"), false);
                        $find("<%= rwInitATEvalCodes.ClientID %>").close();
                    }

                    function rgInitialATEvalCodes_OnRowSelecting(sender, args) {
                        document.getElementById("<%=hfAthTrainInitEvalID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("AthTrainInitEvalID"); 
                        BindRecordInitEvalTypes();                       
                    }

                    function rcbPrcCode_OnClientSelectedIndexChanged(sender, args) { 
                        if (sender.get_value() != "") {
                            $find("<%= rtbPrcDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("prc_desc"));
                            document.getElementById("<%= hfPrcID.ClientID%>").value = sender.get_value();
                        }
                    }

                    function rcbPrcCode_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "10")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbPrcCode_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbPrcDesc.ClientID %>").set_value("");
                            $find("<%= rcbPrcCode.ClientID %>").set_value("");
                            $find("<%= rcbPrcCode.ClientID %>").set_text("");
                            document.getElementById("<%= hfPrcID.ClientID%>").value = "";
                        }
                    }

                    function rcbPrcCode_OnClientItemsRequested(sender, args) {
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

                    function rcbPrcCode_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }
                    // Added by Murali 07-06-2019 - Start                   

                    function rgInitialEvalTypes_OnCommand(sender, args) { 
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindRecordInitEvalTypes();
                        }

                        if (args.get_commandName() == "Edit") {                            
                            var rgInitialEvalTypes = $find("<%= rgInitialEvalTypes.ClientID %>").get_masterTableView();
                            var editedIndex = args.get_commandArgument();
                            document.getElementById("<%= hfInitEvalTypeID.ClientID %>").value = rgInitialEvalTypes.get_dataItems()[editedIndex].get_dataItem()["InitEvalTypeID"];
                            mode = "UPDATE";
                            rgInitialEvalTypes.clearSelectedItems();
                            rgInitialEvalTypes.get_dataItems()[editedIndex].set_selected(true);
                            $find("<%= rwInitialEvalTypes.ClientID %>").set_title("Edit Initial Eval Types");                            
                            $find("<%= rcbInitEvalTypes.ClientID %>").set_text(rgInitialEvalTypes.get_dataItems()[args.get_commandArgument()].getDataKeyValue("InitEvalType"));
                            $find("<%= rcbInitEvalTypes.ClientID%>").set_value(rgInitialEvalTypes.get_dataItems()[args.get_commandArgument()].getDataKeyValue("InitEvalType"));
                            $find("<%= rcbPrcCode.ClientID %>").set_value(rgInitialEvalTypes.get_dataItems()[args.get_commandArgument()].getDataKeyValue("PrcID"));
                            $find("<%= rcbPrcCode.ClientID %>").set_text(rgInitialEvalTypes.get_dataItems()[args.get_commandArgument()].getDataKeyValue("PrcCode"));
                            document.getElementById("<%= hfPrcID.ClientID%>").value = rgInitialEvalTypes.get_dataItems()[args.get_commandArgument()].getDataKeyValue("PrcID");
                            $find("<%= rtbPrcDesc.ClientID %>").set_value(rgInitialEvalTypes.get_dataItems()[editedIndex].get_dataItem()["PrcDesc"]);
                            $find("<%= rntbChargeAmount.ClientID %>").set_value(rgInitialEvalTypes.get_dataItems()[editedIndex].get_dataItem()["ChargeAmt"]);
                            document.getElementById("<%= rntbChargeAmount.ClientID %>")
                            $find("<%= rwInitialEvalTypes.ClientID %>").show();
                        }

                        if (args.get_commandName() == "Delete") {
                            mode = "DELETE";
                            var PrcCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("PrcCode");
                            var InitEvalType = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("InitEvalType");
                            var InitEvalTypeID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("InitEvalTypeID");
                            if (confirm("Are you sure you want to delete the Procedure Code - " + PrcCode + " " + "with the Eval Type - " + InitEvalType + "?")) {
                                PageMethods.ManageEvalTypes(mode, "", InitEvalTypeID, "", "", "", ManageEvalTypesSuccess, ManageEvalTypesFailure);
                            }
                        }
                    }

                    function rgInitialEvalTypes_OnRowDataBound(sender, args) {     
                        if (document.getElementById("<%= hfInitEvalTypeID.ClientID%>").value == args.get_dataItem()["InitEvalTypeID"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                        if (document.getElementById("<%= hfEvalTypeToSelect.ClientID %>").value == args.get_dataItem()["InitEvalTypeID"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                        }
                        
                    }

                    function rgInitialEvalTypes_OnGridCreated(sender, args) { 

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
                        var scrollArea = $find("<%=rgInitialEvalTypes.ClientID %>").GridDataDiv;
                        if (scrollArea != null) {
                            var dataHeight = $find("<%=rgInitialEvalTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                            if (200 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                $find("<%= rgInitialEvalTypes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgInitialEvalTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = "200px";
                                $find("<%= rgInitialEvalTypes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgInitialEvalTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }

                    }

                     function lnkEvalTypesClearFilter_OnClientClick(sender) {
                        clearEvalTypes();
                        BindRecordInitEvalTypes();
                        return false;
                    }

                    function clearEvalTypes() {
                        var rgInitialEvalTypes = $find("<%= rgInitialEvalTypes.ClientID %>");
                        var filterRow = $telerik.$(rgInitialEvalTypes.get_element()).find(".rgFilterRow");
                        rgInitialEvalTypes.get_masterTableView().get_filterExpressions().clear();

                        var PrcCode = $telerik.findElement(filterRow[0], "PrcCode");
                        var InitEvalType = $telerik.findElement(filterRow[0], "InitEvalType");
                        var ChargeAmt = $telerik.findElement(filterRow[0], "ChargeAmt");
                        if (PrcCode.value != "" || InitEvalType.value != "" || ChargeAmt.value != "") {
                            BindRecordInitEvalTypes();
                        }
                        PrcCode.value = "";
                        InitEvalType.value = "";
                        ChargeAmt.value = "";
                        return false;
                    }
   
                    function lnkEvalTypesShowHideFilter_OnClientClick(sender) {
                        var rgInitialEvalTypes = $find("<%= rgInitialEvalTypes.ClientID %>");
                        if (sender.innerHTML == "Show Filter") {
                            sender.innerHTML = "Hide Filter";
                            BindRecordInitEvalTypes();
                            rgInitialEvalTypes.get_masterTableView().showFilterItem();
                            $telerik.findElement(rgInitialEvalTypes.get_element(), "lnkEvalTypesClearFilter").style.display = "";           
                        }          
                        else {
                            sender.innerHTML = "Show Filter";
                            rgInitialEvalTypes.get_masterTableView().hideFilterItem();
                            $telerik.findElement(rgInitialEvalTypes.get_element(), "lnkEvalTypesClearFilter").style.display = "none";     
                            clearEvalTypes();
                        }
                        return false;
                    }

                    function imgEvalTypesRefresh_OnClientClick(sender) {
                        BindRecordInitEvalTypes();
                        return false;
                    }

                    function BindEmptyRecordEvalTypes() {
                        var masterTableView = $find("<%= rgInitialEvalTypes.ClientID %>").get_masterTableView();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        rgInitialEvalTypes_OnGridCreated($find("<%= rgInitialEvalTypes.ClientID %>"), "");
                        return false;
                    }

                     function BindRecordInitEvalTypes() {
                        var rgInitialEvalTypes = $find("<%= rgInitialEvalTypes.ClientID %>").get_masterTableView();
                         $find("<%= ralpInitialATEvalCodes.ClientID %>").show("<%= tblInitialATEvalCodes.ClientID %>");
                        PageMethods.GetRecordInitEvalTypes(document.getElementById("<%=hfAthTrainInitEvalID.ClientID %>").value,
                         rgInitialEvalTypes.get_currentPageIndex(), rgInitialEvalTypes.get_pageSize(), rgInitialEvalTypes.get_sortExpressions().toString(),
                         rgInitialEvalTypes.get_filterExpressions().toList(), GetRecordInitEvalTypesSuccess, GetRecordInitEvalTypesFailure);
                        return false;
                    }

                    function GetRecordInitEvalTypesSuccess(retList) {
                        var rgInitialEvalTypes = $find("<%= rgInitialEvalTypes.ClientID %>").get_masterTableView();
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= tblInitialATEvalCodes.ClientID%>");
                        if (retList.length > 0) {
                            if (retList[0].ErrMsg == "SUCCESS") {
                                rgInitialEvalTypes.set_virtualItemCount(retList[0].InitEvalTypesRowCount);
                                rgInitialEvalTypes.set_dataSource(retList);
                                rgInitialEvalTypes.clearSelectedItems();
                                rgInitialEvalTypes.dataBind();
                                 if (document.getElementById("<%= hfEvalTypeToSelect.ClientID %>").value == "")
                                    rgInitialEvalTypes.selectItem(rgInitialEvalTypes.get_dataItems()[0].get_element());
                                else if (rgInitialEvalTypes.get_selectedItems().length == 0)
                                    rgInitialEvalTypes.selectItem(rgInitialEvalTypes.get_dataItems()[0].get_element());
                                else
                                    document.getElementById("<%= hfEvalTypeToSelect.ClientID %>").value = "";
                            }
                            else {
                                alert(retList[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyRecordEvalTypes();
                        }
                        rgInitialEvalTypes_OnGridCreated($find("<%= rgInitialEvalTypes.ClientID %>"), "");

                        return false;
                    }

                    function GetRecordInitEvalTypesFailure(result) {
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= tblInitialATEvalCodes.ClientID%>");
                        alert(result[0].ErrMsg);
                        return false;
                    }

                    function addEvalTypes_OnClientClick(sender, args) {
                        mode = "INSERT";                        
                        document.getElementById("<%= hfPrcID.ClientID%>").value = "";
                        $find("<%= rwInitialEvalTypes.ClientID %>").set_title("Add Initial Eval Types");
                        $find("<%= rwInitialEvalTypes.ClientID %>").show();
                        return false;
                    }

                    function rbSaveEvalTypes_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvInitEvalTypes.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvChargeAmount.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvPrcCode.ClientID %>"), true);
                        if (!Page_ClientValidate("vgInitEvalTypes")) {
                            args.set_cancel(true);
                            return false;
                        }
                        if (mode == "INSERT") {
                            document.getElementById("<%= hfInitEvalTypeID.ClientID %>").value = "";
                        }
                            $find("<%= ralpInitialATEvalCodes.ClientID %>").show("<%= rwInitialEvalTypes.ClientID%>");
                            var EvalType = $find("<%= rcbInitEvalTypes.ClientID %>").get_value();
                            var PrcID = document.getElementById("<%= hfPrcID.ClientID%>").value;
                            var ChargeAmt = $find("<%= rntbChargeAmount.ClientID %>").get_value();
                            PageMethods.ManageEvalTypes(mode, document.getElementById("<%= hfAthTrainInitEvalID.ClientID %>").value, document.getElementById("<%= hfInitEvalTypeID.ClientID %>").value, EvalType, PrcID, ChargeAmt, ManageEvalTypesSuccess, ManageEvalTypesFailure); 
                    }

                    function ManageEvalTypesSuccess(retval) {
                         $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= rwInitialEvalTypes.ClientID%>");
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfEvalTypeToSelect.ClientID%>").value = retval.split("|")[1];
                            $find("<%= rwInitialEvalTypes.ClientID %>").close();
                            BindRecordInitEvalTypes();
                        }
                        else {   
                            alert(retval.split("|")[1]);
                        }
                        return false;
                    }

                    function ManageEvalTypesFailure(result) {
                        $find("<%= ralpInitialATEvalCodes.ClientID %>").hide("<%= tblInitialATEvalCodes.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }
                    
                   
                    function rwInitialEvalTypes_OnClientClose(sender, args) {                       
                        mode = "";
                        $find("<%= rcbInitEvalTypes.ClientID %>").set_value("");
                        $find("<%= rcbInitEvalTypes.ClientID %>").set_text("");
                        $find("<%= rcbPrcCode.ClientID %>").set_value("");
                        $find("<%= rcbPrcCode.ClientID %>").set_text("");
                        $find("<%= rtbPrcDesc.ClientID %>").set_value("");
                        $find("<%= rntbChargeAmount.ClientID %>").set_value("");
                        document.getElementById("<%= hfPrcID.ClientID%>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvInitEvalTypes.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvChargeAmount.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvPrcCode.ClientID %>"), false);
                        $find("<%= rwInitialEvalTypes.ClientID %>").close();
                    }      
                    // Added by Murali 07-06-2019 - End
                </script>
            </telerik:RadScriptBlock>
            <table id="tblInitialATEvalCodes" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgInitialATEvalCodes" runat="server" AllowMultiColumnSorting="true"
                            GridLines="None" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                            Width="100%" AllowSorting="true" PageSize="50" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgInitialATEvalCodes_OnCommand" OnRowDataBound="rgInitialATEvalCodes_OnRowDataBound" OnRowSelecting="rgInitialATEvalCodes_OnRowSelecting"
                                    OnGridCreated="rgInitialATEvalCodes_OnGridCreated" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed"
                                ClientDataKeyNames="AthTrainInitEvalID, InitEvalCode, InitEvalDesc, DisplayFlag, DisplaySeq, DefaultFlag"
                                AllowMultiColumnSorting="true">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to display.
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemSettings AddNewRecordText="Add Initial Eval Codes" RefreshText="" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="ibaddNewRecordInitATEvalCode" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return addNewRecordInitATEvalCode_OnClientClick(this);" ToolTip="Add Initial Eval Codes" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbaddNewRecordInitATEvalCode" runat="server" OnClientClick="return addNewRecordInitATEvalCode_OnClientClick(this);"
                                                    Text="Add Initial Eval Code" SkinID="NoBold" ToolTip="Add Initial Eval Codes"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lbClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lbShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lbShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="InitailATEvalCodeEditColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn DataField="InitEvalCode" DataType="System.String" FilterControlAltText="Filter InitEvalCode column"
                                        HeaderText="Evaluation Code" SortExpression="InitEvalCode" UniqueName="InitEvalCode"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="InitEvalDesc" DataType="System.String" FilterControlAltText="Filter InitEvalDesc column"
                                        HeaderText="Evaluation Desc" SortExpression="InitEvalDesc" UniqueName="InitEvalDesc"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="DisplaySeq" DataType="System.Int32" FilterControlAltText="Filter DisplaySeq column"
                                        HeaderText="Seq" SortExpression="DisplaySeq" UniqueName="DisplaySeq" FilterControlWidth="50%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="20px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridCheckBoxColumn DataField="DisplayFlag" FilterControlAltText="Filter DisplayFlag column"
                                        DataType="System.Boolean" HeaderText="Display?" SortExpression="DisplayFlag"
                                        AllowFiltering="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                                        UniqueName="DisplayFlag" AutoPostBackOnFilter="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbFilterDispFlg" runat="server" OnClientSelectedIndexChanged="rcbFilterDispFlg_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbPrcCode_OnClientKeyPressing"
                                                Width="100%">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" Selected="true" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbFilterDispFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbFilterDispFlg_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DisplayFlag", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DisplayFlag", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridCheckBoxColumn DataField="DefaultFlag" FilterControlAltText="Filter DefaultFlag column"
                                        DataType="System.Boolean" HeaderText="Default?" SortExpression="DefaultFlag"
                                        AllowFiltering="true" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                                        UniqueName="DefaultFlag" AutoPostBackOnFilter="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbFilterDefFlg" runat="server" OnClientSelectedIndexChanged="rcbFilterDefFlg_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbPrcCode_OnClientKeyPressing"
                                                Width="100%">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" Selected="true" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbFilterDefFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbFilterDefFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("DefaultFlag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("DefaultFlag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                        UniqueName="InitialATEvalCodehDeleteColumn">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="20px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="20px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfAthTrainInitEvalID" runat="server" />
                        <asp:HiddenField ID="hfInitEvalTypeID" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgInitialEvalTypes" runat="server" AllowMultiColumnSorting="true"
                            GridLines="None" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                            Width="60%" AllowSorting="true" PageSize="50" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnCommand="rgInitialEvalTypes_OnCommand" OnRowDataBound="rgInitialEvalTypes_OnRowDataBound"
                                    OnGridCreated="rgInitialEvalTypes_OnGridCreated " />
                            </ClientSettings>
                            <MasterTableView ClientDataKeyNames="InitEvalTypeID, AthTrainInitEvalID,InitEvalType,PrcID,PrcCode,ChargeAmt" AutoGenerateColumns="false" CommandItemDisplay="Top" TableLayout="Fixed" AllowMultiColumnSorting="true">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemSettings AddNewRecordText="Add Initial Eval Types" RefreshText="" />
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="imgAddEvalTypes" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return addEvalTypes_OnClientClick(this);" ToolTip="Add Initial Eval Types" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddEvalTypes" runat="server" OnClientClick="return addEvalTypes_OnClientClick(this);"
                                                    Text="Add Initial Eval Types" SkinID="NoBold" ToolTip="Add Initial Eval Types"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkEvalTypesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkEvalTypesClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkEvalTypesShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkEvalTypesShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgEvalTypesRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgEvalTypesRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="InitEvalTypesEditColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="Procedure Code" DataField="PrcCode" UniqueName="PrcCode" FilterControlAltText="Filter PrcCode Column"
                                         SortExpression="PrcCode" FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px"/>
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30px"/>
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Evaluation Types" DataField="InitEvalType" UniqueName="InitEvalType" FilterControlAltText="Filter InitEvalType Column"
                                         SortExpression="InitEvalType" FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"> 
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Charge Amount" DataField="ChargeAmt" UniqueName="ChargeAmt" FilterControlAltText="Filter ChargeAmt Column"
                                         SortExpression="ChargeAmt" FilterControlWidth="80%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" >
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="30px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                        UniqueName="InitEvalTypesDeleteColumn">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="7px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="7px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwInitATEvalCodes" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="650px" Height="210px" OnClientClose="rwInitATEvalCodes_OnClientClose">
                            <ContentTemplate>
                                <validationsummary id="vgInitATEvalCode" showsummary="true" runat="server" />
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 100px">
                                            <asp:Label ID="lblEvalCode" runat="server" Text="Eval Code: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top" id="tdEvalCodeTextBox" style="width: 180px">
                                            <telerik:RadTextBox ID="rtbInitEvalCode" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="160px" MaxLength="20" />
                                            <asp:Label ID="lblErrEvalCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvEvalCode" runat="server" ControlToValidate="rtbInitEvalCode"
                                            ValidationGroup="vgInitATEvalCode" Display="Dynamic" ErrorMessage="Please enter Eval Code"
                                            ForeColor="Red" />
                                        </td>
                                        <td align="left" valign="top" style="width: 100px">
                                            <asp:Label ID="lblEvalDesc" runat="server" Text="Eval Desc: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top" id="tdEvalDescTextBox">
                                            <telerik:RadTextBox ID="rtbEvalDesc" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" TextMode="MultiLine"
                                                Width="220px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblErrEvalDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvEvalDesc" runat="server" ControlToValidate="rtbEvalDesc"
                                            ValidationGroup="vgInitATEvalCode" Display="Dynamic" ErrorMessage="Please enter Eval Desc"
                                            ForeColor="Red" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 100px">
                                            <asp:Label ID="lblDispSeq" runat="server" Text="Display Seq: "></asp:Label>
                                        </td>
                                        <td style="width: 170px">
                                            <telerik:RadNumericTextBox ID="rntDispSeq" runat="server" MaxLength="4" TabIndex="5"
                                                NumberFormat-DecimalDigits="0" ClientEvents-OnKeyPress="RestrictEnterKey" MinValue="0"
                                                Width="160px">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblErrDispSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" ControlToValidate="rntDispSeq"
                                                ValidationGroup="vgInitATEvalCode" Display="Dynamic" ErrorMessage="</br>Please enter Display Seq"
                                                ForeColor="Red" />
                                        </td>
                                        <td align="left" valign="top" style="width: 100px">
                                            <asp:Label ID="lblDisplayFlg" runat="server" Text="Display? "></asp:Label>
                                        </td>
                                        <td align="left" valign="top" id="tdDispaly">
                                            <asp:CheckBox ID="cbDisplay" runat="server" TabIndex="6" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="left" style="width: 100px">
                                            <asp:Label ID="lblDefault" runat="server" Text="Default?" Width="50px"></asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 170px">
                                            <asp:CheckBox ID="cbDefault" runat="server" Width="10px" TabIndex="7" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center">
                                            <telerik:RadButton ID="rbSave" runat="server" OnClientClicking="rbSave_OnClientClicking"
                                                Text="Save" TabIndex="8" Width="100px" ToolTip="Save" AutoPostBack="false">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancel" runat="server" TabIndex="9" Text="Cancel" ToolTip="Cancel"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rwInitATEvalCodes_OnClientClose">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwInitialEvalTypes" runat="server" Modal="true" VisibleStatusbar="false" VisibleOnPageLoad="false" 
                            Behaviors="Move, Close" Width="690px" Height="190px" OnClientClose="rwInitialEvalTypes_OnClientClose">
                            <ContentTemplate>
                                <validationsummary id="vgInitEvalTypes" showsummary="true" runat="server" />
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 100px">
                                            <asp:Label ID="lblPrcCode" runat="server" Text="Procedure Code: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbPrcCode" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                                OnClientSelectedIndexChanged="rcbPrcCode_OnClientSelectedIndexChanged" TabIndex="1"
                                                Width="100px" EmptyMessage="Select" OnClientKeyPressing="rcbPrcCode_OnClientKeyPressing" OnClientDropDownClosed="rcbPrcCode_OnClientDropDownClosed"
                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="prc_id" AutoPostBack="false" DataTextField="prc_code"
                                                OnClientItemsRequested="rcbPrcCode_OnClientItemsRequested" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" AppendDataBoundItems="true" OnClientItemsRequesting="rcbPrcCode_OnClientItemsRequesting"
                                                DropDownWidth="380px" EnableLoadOnDemand="true">
                                                <WebServiceSettings Path="InitialATEvalCodes.aspx" Method="GetPrcCode"></WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 75px;">
                                                                <asp:Label ID="lblProcedureCode" runat="server" Text="Procedure Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lblProcedureDesc" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 75px;">
                                                                       #= Text #
                                                                    </td>
                                                                    <td align="left">
                                                                        #= Attributes.prc_desc #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblErrPrcCod" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                            <asp:RequiredFieldValidator ID="rfvPrcCode" runat="server" ControlToValidate="rcbPrcCode"
                                                ValidationGroup="vgInitEvalTypes" Display="Dynamic" ErrorMessage="Please select Procedure Code"
                                                ForeColor="Red" />
                                        </td>
                                        <td valign="top" style="width: 100px">
                                            <asp:Label ID="lblPrcDesc" runat="server" Text="Procedure Desc: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbPrcDesc" runat="server" Width="290px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" TextMode="MultiLine">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="padding-bottom: 15px">
                                            <asp:Label ID="lblEvalTypes" runat="server" Text="Evaluation Types: "></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbInitEvalTypes" runat="server" MarkFirstMatch="true" TabIndex="3" Width="80px"
                                                EmptyMessage="Select" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" HighlightTemplatedItems="true"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" AppendDataBoundItems="true" DropDownWidth="250px" EnableLoadOnDemand="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="AT" Value="AT" />
                                                    <telerik:RadComboBoxItem Text="PT" Value="PT" />
                                                    <telerik:RadComboBoxItem Text="MD" Value="MD" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblErrEvalTypes" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvInitEvalTypes" runat="server" ControlToValidate="rcbInitEvalTypes"
                                            ValidationGroup="vgInitEvalTypes" Display="Dynamic" ErrorMessage="Please select Eval Type"
                                            ForeColor="Red" />
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblChargeAmount" runat="server" Text="Charge Amount: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadNumericTextBox ID="rntbChargeAmount" runat="server" MaxLength="12" TabIndex="4"
                                                NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MinValue="0"
                                                Width="160px">
                                            </telerik:RadNumericTextBox>
                                            <asp:Label ID="lblErrChargeAmount" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvChargeAmount" runat="server" ControlToValidate="rntbChargeAmount"
                                            ValidationGroup="vgInitEvalTypes" Display="Dynamic" ErrorMessage="Please enter Charge Amount"
                                            ForeColor="Red" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="4" align="center">
                                            <telerik:RadButton ID="rbSaveEvalTypes" runat="server" OnClientClicking="rbSaveEvalTypes_OnClientClicking"
                                                Text="Save" TabIndex="4" Width="100px" ToolTip="Save" AutoPostBack="false" CausesValidation="true">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelEvalTypes" runat="server" TabIndex="5" Text="Cancel" ToolTip="Cancel"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rwInitialEvalTypes_OnClientClose">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:HiddenField ID="hfPrcID" runat="server" />
                                            <asp:HiddenField ID="hfEvalTypeToSelect" runat="server" />
                                            <asp:HiddenField ID="hfEvalCodeToSelect" runat="server" />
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
