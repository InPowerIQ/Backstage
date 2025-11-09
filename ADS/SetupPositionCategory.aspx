<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupPositionCategory.aspx.vb" Inherits="ADS_SetupPositionCategory" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmGeneralLists" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpSetupPositionCategory" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbSetupPositionCategory" runat="server">
                <script language="javascript" type="text/javascript">
                    
                    function pageLoad() {
                        if ($find("<%= rgPositionCategory.ClientID %>") != null) {
                            if ($telerik.findElement($find("<%= rgPositionCategory.ClientID %>").get_element(), "lnkPositionCategoryShowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgPositionCategory.ClientID %>").get_element(), "lnkPositionCategoryShowHideFilter").click();
                                BindEmptyPositionCategory();
                            }
                        }

                        if ($find("<%= rgPosition.ClientID %>").get_masterTableView() != null) {
                            if ($telerik.findElement($find("<%= rgPosition.ClientID %>").get_element(), "lnkPositionShowHideFilter").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgPosition.ClientID %>").get_element(), "lnkPositionShowHideFilter").click();
                            }
                        }
                    }

                    function lnkPositionCategoryShowHideFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rcbSport.ClientID%>").get_value() == "") {
                                alert("Please select Sport");
                                return false;
                            } else {
                                $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgPositionCategory.ClientID%>").get_element(), "lnkPositionCategoryClearFilter").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgPositionCategory.ClientID%>").get_element(), "lnkPositionCategoryClearFilter").style.display = "none";
                            clearPositionCategoryFilter();
                        }
                        return false;
                    }

                    function lnkPositionShowHideFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {                            
                            if ($find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                alert("Please select Position Category");
                                return false;
                            }
                            else {
                                $find("<%= rgPosition.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgPosition.ClientID%>").get_element(), "lnkPositionClearFilter").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgPosition.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgPosition.ClientID%>").get_element(), "lnkPositionClearFilter").style.display = "none";
                            clearPositionFilter();
                        }
                        return false;
                    }

                    function lnkPositionClearFilter_OnClientClick(sender) {
                        clearPositionFilter();
                        return false;
                    }

                    function clearPositionFilter() {
                        var rgPosition = $find("<%=rgPosition.ClientID %>");
                        var filterRow = $telerik.$(rgPosition.get_element()).find(".rgFilterRow");
                        var sport_pos_code = $telerik.findElement(filterRow[0], "sport_pos_code");
                        var description = $telerik.findElement(filterRow[0], "description");
                        rgPosition.get_masterTableView().get_filterExpressions().clear();
                        if (sport_pos_code.value != "" || description.value != "") {
                            BindPosition();
                        }
                        sport_pos_code.value = "";
                        description.value = "";
                        return false;
                    }

                    function lnkPositionCategoryClearFilter_OnClientClick(sender) {
                        clearPositionCategoryFilter();
                        return false;
                    }

                    function clearPositionCategoryFilter() {
                        var rgPositionCategory = $find("<%=rgPositionCategory.ClientID %>");
                        var filterRow = $telerik.$(rgPositionCategory.get_element()).find(".rgFilterRow");
                       
                        var category_description = $telerik.findElement(filterRow[0], "category_description");
                        rgPositionCategory.get_masterTableView().get_filterExpressions().clear();
                        if (category_description.value != "") {
                            BindPositionCategory();
                        }                        
                        category_description.value = "";
                        return false;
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
                        if (args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                            sender.showDropDown();
                        }
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function SetupPositionCategoryFailure(result) {
                        $find("<%=ralpSetupPositionCategory.ClientID %>").hide("<%= tblSetupPositionCategory.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function SetupPositionCategory_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;                            
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;                           
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;                           
                        }
                        if (sender.get_id() == "rgPositionCategory") {
                            if ($find("<%= rgPositionCategory.ClientID %>") != null) {
                                var rgPositionCategory = $find("<%= rgPositionCategory.ClientID %>");
                                var scrollArea = rgPositionCategory.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 450;
                                if (scrollArea != null) {
                                    var dataHeight = rgPositionCategory.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgPositionCategory.GridHeaderDiv.style.marginRight = "0px";
                                        rgPositionCategory.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgPositionCategory.GridHeaderDiv.style.marginRight = "17px";
                                        rgPositionCategory.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                        if (sender.get_id() == "rgPosition") {
                            if ($find("<%= rgPosition.ClientID %>") != null) {
                                var rgPosition = $find("<%= rgPosition.ClientID %>");
                                var scrollArea = rgPosition.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 500;
                                if (scrollArea != null) {
                                    var dataHeight = rgPosition.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgPosition.GridHeaderDiv.style.marginRight = "0px";
                                        rgPosition.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgPosition.GridHeaderDiv.style.marginRight = "17px";
                                        rgPosition.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                    }
                    
                    function rgPositionCategory_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            if ($find("<%= rcbSport.ClientID%>").get_value() == "") {
                                args.set_cancel(true);
                            } else {
                                BindPositionCategory();
                            }
                            return false;
                        }

                        var rgPositionCategory = $find("<%= rgPositionCategory.ClientID %>").get_masterTableView();

                        if (args.get_commandName() == "Edit") {
                            var editedIndex = args.get_commandArgument();
                            rgPositionCategory.clearSelectedItems();
                            rgPositionCategory.get_dataItems()[editedIndex].set_selected(true);
                            document.getElementById("<%= hfPosCatID.ClientID %>").value = rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("pos_cat_id");
                            $find("<%= rtbrwPositionCategoryDesc.ClientID%>").set_value(rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("category_description"));
                            document.getElementById("<%= lblrwPositionCategorySport.ClientID %>").innerHTML = rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("sport_description");
                            document.getElementById("<%= hfSportID.ClientID %>").value = rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("sport_id");
                            $find("<%= rwPositionCategory.ClientID %>").set_title("Edit Position Category");
                            $find("<%= rwPositionCategory.ClientID %>").show();
                            $find("<%= rtbrwPositionCategoryDesc.ClientID%>").focus();
                        }

                        if (args.get_commandName() == "Delete") {
                            var editedIndex = args.get_commandArgument();
                            var sport_id = rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("sport_id");
                            var category_description = rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("category_description");
                            var pos_cat_id = rgPositionCategory.get_dataItems()[editedIndex].getDataKeyValue("pos_cat_id");
                            if (confirm(" Are you sure you want to delete the Position Category - " + category_description + "?")) {
                                PageMethods.ManagePositionCategory("DELETE", sport_id, "", pos_cat_id, ManagePositionCategorySuccess, SetupPositionCategoryFailure);
                                return false;
                            }
                        }
                    }

                    function rgPositionCategory_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfPosCatID.ClientID%>").value == args.get_dataItem()["pos_cat_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfPosCatID.ClientID%>").value = "";
                        }
                    }

                    
                    function BindPositionCategory() {
                        $find("<%=ralpSetupPositionCategory.ClientID %>").show("<%= tblSetupPositionCategory.ClientID %>");
                        var masterTableView = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView();
                        PageMethods.GetPositionCategoryRecords(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), $find("<%= rcbSport.ClientID%>").get_value(), GetPositionCategoryRecordsSuccess, SetupPositionCategoryFailure);
                        return false;
                    }

                    function GetPositionCategoryRecordsSuccess(result) {
                        var rgPositionCategory = $find("<%= rgPositionCategory.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgPositionCategory.set_virtualItemCount(result[0].RowCount);
                                rgPositionCategory.set_dataSource(result);
                                rgPositionCategory.clearSelectedItems();
                                rgPositionCategory.dataBind();
                                rgPositionCategory.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyPositionCategory();
                        }
                        SetupPositionCategory_OnGridCreated($find("<%= rgPositionCategory.ClientID%>"), '');
                        $find("<%=ralpSetupPositionCategory.ClientID %>").hide("<%= tblSetupPositionCategory.ClientID %>");
                      
                    }                    

                    function BindEmptyPositionCategory() {
                        var masterTableView = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView();
                        masterTableView.clearSelectedItems();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        BindEmptyPosition();
                        $find("<%= rgPositionCategory.ClientID %>").GridDataDiv.style.height = "25px";
                        return false;
                    }

                    function rgPositionCategory_OnRowSelected(sender, args) {
                        BindPosition();
                    }

                    function rgPosition_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            if ($find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                                args.set_cancel(true);
                            }
                            else {
                                BindPosition();
                            }
                            return false;
                        }

                        var rgPosition = $find("<%= rgPosition.ClientID %>").get_masterTableView();

                        if (args.get_commandName() == "Delete") {
                            var editedIndex = args.get_commandArgument();
                            var sport_id = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sport_id");
                            var pos_cat_id = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pos_cat_id");
                            var desc = rgPosition.get_dataItems()[editedIndex].getDataKeyValue("description");
                            var sport_pos_id = rgPosition.get_dataItems()[editedIndex].getDataKeyValue("sport_pos_id");
                            if (confirm(" Are you sure you want to delete the Position - " + desc + "?")) {
                                PageMethods.ManagePosition("DELETE", sport_id, pos_cat_id, sport_pos_id, ManagePositionSuccess, SetupPositionCategoryFailure);
                                return false;
                            }
                        }
                    }

                    function rgPosition_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfSportPosID.ClientID%>").value == args.get_dataItem()["sport_pos_id"]) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfSportPosID.ClientID%>").value = "";
                        }
                    }                   

                                        
                    function BindPosition() {
                        $find("<%=ralpSetupPositionCategory.ClientID %>").show("<%= tblSetupPositionCategory.ClientID %>");
                        var masterTableView = $find("<%= rgPosition.ClientID%>").get_masterTableView();
                        PageMethods.GetPositionRecords(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(),
                            masterTableView.get_filterExpressions().toList(), $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pos_cat_id"),
                            $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sport_id"), GetPositionRecordsSuccess, SetupPositionCategoryFailure);
                        return false;
                    }

                    function GetPositionRecordsSuccess(result) {
                        var rgPosition = $find("<%= rgPosition.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgPosition.set_virtualItemCount(result[0].RowCount);
                                rgPosition.set_dataSource(result);
                                rgPosition.clearSelectedItems();
                                rgPosition.dataBind();
                                rgPosition.get_dataItems()[0].set_selected(true);
                            }
                            else {
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyPosition();
                        }
                        SetupPositionCategory_OnGridCreated($find("<%= rgPosition.ClientID%>"), '')
                        $find("<%=ralpSetupPositionCategory.ClientID %>").hide("<%= tblSetupPositionCategory.ClientID %>");
                    }                    

                    function BindEmptyPosition() {
                        var masterTableView = $find("<%= rgPosition.ClientID%>").get_masterTableView();
                        masterTableView.set_virtualItemCount(0);
                        masterTableView.set_dataSource(new Array());
                        masterTableView.dataBind();
                        $find("<%= rgPosition.ClientID %>").GridDataDiv.style.height = "25px";
                        return false;
                    }                    

                    function imgAddPositionCategory_OnClientClick(sender, args) {                      
                        if ($find("<%= rcbSport.ClientID%>").get_value() == "") {
                            alert("Please select Sport");
                            return false;
                        } else {
                            document.getElementById("<%= hfPosCatID.ClientID%>").value = "";
                            document.getElementById("<%=hfSportID.ClientID %>").value = $find("<%= rcbSport.ClientID%>").get_value();
                            document.getElementById("<%= lblrwPositionCategorySport.ClientID %>").innerHTML = $find("<%= rcbSport.ClientID%>").get_text();                            
                            $find("<%= rwPositionCategory.ClientID %>").set_title("Add Position Category");
                            $find("<%= rwPositionCategory.ClientID%>").show();
                            $find("<%= rtbrwPositionCategoryDesc.ClientID%>").focus();
                        }
                        return false;
                    }

                    function imgAddPosition_OnClientClick(sender, args) {                     
                        if ($find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Position Category");
                            return false;
                        }
                        else {                            
                            $find("<%= rwPositions.ClientID %>").set_title("Add Position");
                            $find("<%= rwPositions.ClientID%>").show();
                            $find("<%= rcbPosCode.ClientID%>").get_inputDomElement().focus();
                        }
                        return false;
                    }

                    function rcbSport_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        return false;
                    }
                    function rcbSport_OnClientDropDownClosed(sender, args) {
                        if ($find("<%= rcbSport.ClientID%>").get_value() != "")
                            BindPositionCategory();
                        else
                            BindEmptyPositionCategory();
                    }

                    function rcbPosCode_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["sport_id"] = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sport_id");
                        args.get_context()["pos_cat_id"] = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pos_cat_id");                        
                    }

                    function rcbPosCode_OnClientSelectedIndexChanged(sender, args) {                       
                        if ($find("<%= rcbPosCode.ClientID%>").get_value() != "") {
                            $find("<%= rtbPosDesc.ClientID%>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }                      
                    }

                    function rcbPosCode_OnClientDropDownClosed(sender, args) {
                        if ($find("<%= rcbPosCode.ClientID%>").get_value() == "") {
                            $find("<%= rtbPosDesc.ClientID%>").clear();
                        }
                    }                    

                    function rwPositionCategory_OnClientClose(sender, args) {
                        $find("<%= rtbrwPositionCategoryDesc.ClientID%>").clear();
                        document.getElementById("<%= lblrwPositionCategorySport.ClientID %>").innerHTML = "";
                        document.getElementById("<%=hfSportID.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvPosCatDes.ClientID %>"), false);
                    }              

                    
                    function rwPositions_OnClientClose(sender, args) {
                        $find("<%= rcbPosCode.ClientID%>").clearSelection();
                        $find("<%= rcbPosCode.ClientID%>").clearItems();
                        $find("<%= rtbPosDesc.ClientID%>").clear();
                        ValidatorEnable(document.getElementById("<%= rfvPosCode.ClientID %>"), false);
                    }                  
                                        

                    function rbrwPositionCategoryCancel_OnClientClicked() {
                        $find("<%= rwPositionCategory.ClientID%>").close();
                    }

                    function rbrwPositionCategorySave_OnClientClicking(sender, args) {                      
                        ValidatorEnable(document.getElementById("<%= rfvPosCatDes.ClientID %>"), true);
                        if (!Page_ClientValidate("vgPositionCategory")) {
                            args.set_cancel(true);                           
                            return false;
                        }
                        $find("<%=ralpSetupPositionCategory.ClientID %>").show("<%= tblSetupPositionCategory.ClientID %>");
                        var sport_id = "", posCatDesc = "";
                        sport_id = document.getElementById("<%=hfSportID.ClientID %>").value;
                        posCatDesc = $find("<%=rtbrwPositionCategoryDesc.ClientID %>").get_value();
                        if (document.getElementById("<%=hfPosCatID.ClientID %>").value == "") {
                            PageMethods.ManagePositionCategory("INSERT", sport_id, posCatDesc, "", ManagePositionCategorySuccess, SetupPositionCategoryFailure);
                             return false;
                        }                           
                        else {
                            PageMethods.ManagePositionCategory("UPDATE", sport_id, posCatDesc, document.getElementById("<%=hfPosCatID.ClientID %>").value, ManagePositionCategorySuccess, SetupPositionCategoryFailure);
                            return false;
                        }                        
                    }

                    function ManagePositionCategorySuccess(result) {
                        $find("<%= ralpSetupPositionCategory.ClientID %>").hide("<%= tblSetupPositionCategory.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfPosCatID.ClientID%>").value = result.split("|")[1];
                            $find("<%= rwPositionCategory.ClientID%>").close();
                            BindPositionCategory();
                            return false;
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }                   
                   

                    function rbRWPositionsSave_OnClientClicking(sender, args) {
                        ValidatorEnable(document.getElementById("<%= rfvPosCode.ClientID %>"), true);
                        if (!Page_ClientValidate("vgPosition")) {
                            args.set_cancel(true);
                            return false;
                        }
                        $find("<%=ralpSetupPositionCategory.ClientID %>").show("<%= tblSetupPositionCategory.ClientID %>");
                        var sportID = "", posCatID = "";
                        sportID = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("sport_id");
                        posCatID = $find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pos_cat_id");
                        PageMethods.ManagePosition("INSERT", sportID, posCatID, $find("<%= rcbPosCode.ClientID%>").get_value(), ManagePositionSuccess, SetupPositionCategoryFailure);
                        return false;
                    }

                    function ManagePositionSuccess(result) {
                        $find("<%= ralpSetupPositionCategory.ClientID %>").hide("<%= tblSetupPositionCategory.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfSportPosID.ClientID%>").value =result.split("|")[1]
                            $find("<%= rwPositions.ClientID%>").close();
                            BindPosition();
                            return false;
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }                   

                    function rbRWPositionsCancel_OnClientClicked() {
                        $find("<%= rwPositions.ClientID %>").close();
                    }

                    function imgPositionCategoryRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rcbSport.ClientID%>").get_value() == "") {
                            alert("Please select Sport");
                            return false;
                        } else {
                            BindPositionCategory();
                        }
                        return false;
                    }

                    function imgPositionRefresh_OnClientClick(sender, args) {                    
                        if ($find("<%= rgPositionCategory.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Position Category");
                            return false;
                        }
                        else {
                            BindPosition();
                        }
                        return false;
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblSetupPositionCategory" runat="server" width="100%">
                <tr>
                    <td>
                        <asp:Label ID="lblSport" runat="server" Text="Sport:"></asp:Label>
                        <telerik:RadComboBox ID="rcbSport" runat="server" Width="200px" MarkFirstMatch="true" DropDownWidth="200px" ChangeTextOnKeyBoardNavigation="true"
                            AutoPostBack="false" AppendDataBoundItems="true" EnableLoadOnDemand="true" DataValueField="sport_id" DataTextField="description" Height="500px" Filter="StartsWith"
                            OnClientItemsRequesting="rcbSport_OnClientItemsRequesting" OnClientDropDownClosed="rcbSport_OnClientDropDownClosed" TabIndex="1" OnClientKeyPressing="OnClientKeyPressing"
                            OnClientItemsRequested = "OnClientItemsRequested" HighlightTemplatedItems="true">
                            <ClientItemTemplate>
                              <table>                                  
                                     <tr>
                                 <td align="left">
                                     #= Text #
                                 </td>                               
                                    </tr>
                                    </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="SetupPositionCategory.aspx" Method="SportsCombo"></WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td></td>
                </tr>
                <tr>
                    <td>
                        <table id="tblPositionCategory" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgPositionCategory" runat="server" AllowSorting="true"
                                        AllowFilteringByColumn="true" AutoGenerateColumns="false" PagerStyle-PageButtonCount="5"
                                        AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true" HeaderStyle-Font-Bold="true" ShowStatusBar="false" Width="48%" GridLines="None">                                     
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="SetupPositionCategory_OnGridCreated" OnCommand="rgPositionCategory_OnCommand"
                                                OnRowDataBound="rgPositionCategory_OnRowDataBound" OnRowSelected="rgPositionCategory_OnRowSelected" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top"
                                            ClientDataKeyNames="pos_cat_id,sport_id,category_description,sport_description" AllowMultiColumnSorting="true">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table runat="server">
                                                    <tr>
                                                        <td style="width: 20px" valign="top">
                                                            <asp:ImageButton ID="imgAddPositionCategory" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                ToolTip="Add Position Category" TabIndex="2" OnClientClick="return imgAddPositionCategory_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap; width: 1000px">
                                                            <asp:LinkButton ID="lnkAddPositionCategory" runat="server" Text="Add Position Category"
                                                                ToolTip="Add Position Category" TabIndex="3" SkinID="NoBold" OnClientClick="return imgAddPositionCategory_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="70px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkPositionCategoryClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                OnClientClick="return lnkPositionCategoryClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="63px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkPositionCategoryShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                OnClientClick="return lnkPositionCategoryShowHideFilter_OnClientClick(this);" TabIndex="4">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap;" width="30px">
                                                            <asp:ImageButton ID="imgPositionCategoryRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" CommandName="RebindGrid"
                                                                Width="18px" Height="18px" ToolTip="Refresh" TabIndex="5" OnClientClick="return imgPositionCategoryRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10px"
                                                        Wrap="false" />
                                                    <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="5px"
                                                        Wrap="false" />
                                                </telerik:GridEditCommandColumn>                                                
                                                <telerik:GridBoundColumn DataField="category_description" HeaderText="Category" UniqueName="category_description"
                                                    SortExpression="category_description" AutoPostBackOnFilter="true" FilterControlWidth="250px"
                                                    CurrentFilterFunction="StartsWith" AllowSorting="true" FilterControlAltText="Filter category_description column">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="90px" VerticalAlign="Top" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="90px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="DeleteCommandColumn" CommandName="Delete">                                                    
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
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
                    <td></td>
                </tr>
                <tr>
                    <td>
                        <table id="tblPosition" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgPosition" runat="server" AllowSorting="true"
                                        AllowFilteringByColumn="true" AutoGenerateColumns="false" PagerStyle-PageButtonCount="5"
                                        AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true" HeaderStyle-Font-Bold="true" ShowStatusBar="false" Width="48%" GridLines="None">                                       
                                        <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="SetupPositionCategory_OnGridCreated" OnCommand="rgPosition_OnCommand" OnRowDataBound="rgPosition_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top"
                                            ClientDataKeyNames="description,sport_pos_id" AllowMultiColumnSorting="true">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table runat="server">
                                                    <tr>
                                                        <td style="width: 20px" valign="top">
                                                            <asp:ImageButton ID="imgAddPosition" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                ToolTip="Add Position" TabIndex="6" OnClientClick="return imgAddPosition_OnClientClick(this);" />
                                                        </td>
                                                        <td style="white-space: nowrap; width: 700px">
                                                            <asp:LinkButton ID="lnkAddPosition" runat="server" Text="Add Position"
                                                                ToolTip="Add Position" TabIndex="7" SkinID="NoBold" OnClientClick="return imgAddPosition_OnClientClick(this);"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="70px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkPositionClearFilter" runat="server" Text="Clear Filter"
                                                                CommandName="ClearFilter" OnClientClick="return lnkPositionClearFilter_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="63px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkPositionShowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkPositionShowHideFilter_OnClientClick(this);"
                                                                TabIndex="8" CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap;" width="30px">
                                                            <asp:ImageButton ID="imgPositionRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" CommandName="RebindGrid"
                                                                Width="18px" Height="18px" ToolTip="Refresh" TabIndex="9" OnClientClick="return imgPositionRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>                                              
                                                <telerik:GridBoundColumn DataField="sport_pos_code" HeaderText="Code" UniqueName="sport_pos_code"
                                                    SortExpression="sport_pos_code" AutoPostBackOnFilter="true" FilterControlWidth="130px"
                                                    FilterControlAltText="Filter sport_pos_code column" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="50px" VerticalAlign="Top" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="description" HeaderText="Description" UniqueName="description"
                                                    SortExpression="description" AutoPostBackOnFilter="true" FilterControlWidth="250px"
                                                    FilterControlAltText="Filter description column" CurrentFilterFunction="StartsWith">
                                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="120px" VerticalAlign="Top" />
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">                                                   
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" />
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
            <telerik:RadWindow ID="rwPositionCategory" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                KeepInScreenBounds="true" Width="420px" Height="170px" OnClientClose="rwPositionCategory_OnClientClose" >
                <ContentTemplate>
                    <table>
                        <tr>
                            <td style="padding-top: 10px; width: 55px">
                                <asp:Label ID="lblPosSport" runat="server" Text="Sport: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 5px;">                                
                                <asp:Label ID="lblrwPositionCategorySport" runat="server"  Width="200px" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>                  
                        <tr>
                            <td style="padding-top: 10px; width: 30px">
                                <asp:Label ID="lblPosCatDes" runat="server" Text="Category: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 5px;">
                                <telerik:RadTextBox ID="rtbrwPositionCategoryDesc" runat="server"
                                    Width="300px" MaxLength="60" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase;">
                                </telerik:RadTextBox>
                                 <asp:Label ID="lblrtbrwPositionCategoryDescMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>                            
                        </tr>
                        <tr>
                            <td valign="top"></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvPosCatDes" runat="server" Display="Dynamic" ControlToValidate="rtbrwPositionCategoryDesc"
                                    ErrorMessage="Please enter Category" ForeColor="Red" ValidationGroup="vgPositionCategory" style="padding-left:5px"></asp:RequiredFieldValidator>
                            </td>
                        </tr>                 
                        <tr>
                            <td colspan="2" align="center" style="width:500px;padding-top:10px">
                                <telerik:RadButton ID="rbrwPositionCategorySave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" OnClientClicking="rbrwPositionCategorySave_OnClientClicking" TabIndex="2">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbrwPositionCategoryCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel"
                                    OnClientClicked="rbrwPositionCategoryCancel_OnClientClicked" Width="80px" TabIndex="3">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <telerik:RadWindow ID="rwPositions" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                KeepInScreenBounds="true" Width="650px" Height="150px" OnClientClose="rwPositions_OnClientClose">
                <ContentTemplate>
                    <table>
                        <tr>
                            <td style="padding-top: 10px; width: 30px">
                                <asp:Label ID="lblPosCode" runat="server" Text="Code: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 5px;">
                                <telerik:RadComboBox ID="rcbPosCode" runat="server" Width="280px" MarkFirstMatch="true" DropDownWidth="280px" DataValueField="" DataTextField=""
                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true" Filter="StartsWith"
                                    TabIndex="1" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequesting="rcbPosCode_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbPosCode_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbPosCode_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested = "OnClientItemsRequested">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 70px">
                                                    <asp:Label ID="lblPositionCode" runat="server" Text="Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">                                               
                                                    <asp:Label ID="lblPosDesc" runat="server" Text="Description">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                              <table>                                  
                                     <tr>
                                <td align="left" style="width: 70px;"> 
                                     #= Text #
                                 </td>
                                         <td align="left" style="word-break:break-all;">                                
                                     #= Attributes.description #
                                   </td>
                                    </tr>
                                    </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="SetupPositionCategory.aspx" Method="PositionCodeCombobox"></WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblPosCodeMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>

                            <td style="padding-top: 10px; width: 30px; padding-left: 12px;">
                                <telerik:RadTextBox ID="rtbPosDesc" runat="server"
                                    Width="250px" TabIndex="2" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                         <tr>
                            <td valign="top"></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvPosCode" runat="server" Display="Dynamic" ControlToValidate="rcbPosCode"
                                    ErrorMessage="Please select Code" ForeColor="Red" ValidationGroup="vgPosition" style="padding-left:5px"></asp:RequiredFieldValidator>
                            </td>
                        </tr>                  
                        <tr>
                            <td colspan="3" align="center" style="width:500px;padding-top:10px;padding-left:25px;">
                                <telerik:RadButton ID="rbRWPositionsSave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="3" OnClientClicking="rbRWPositionsSave_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbRWPositionsCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="4" OnClientClicked="rbRWPositionsCancel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
            <asp:HiddenField ID="hfPosCatID" runat="server" />
             <asp:HiddenField ID="hfSportID" runat="server" />
            <asp:HiddenField ID="hfSportPosID" runat="server" />
        </div>
    </form>
</body>
</html>
