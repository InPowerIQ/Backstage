<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetUpStrengthTraining.aspx.vb"
    Inherits="ADS_SetUpStrengthTraining" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
    <style type="text/css">
        .rcbItem ul, .rcbHovered ul, .rcbDisabled ul {
            width: 100%;
            display: inline;
            margin: 0;
            padding: 0;
            list-style-type: none;
        }

        .rcbHeader ul, .rcbFooter ul {
            width: 100%;
            margin: 0;
            padding: 0;
            list-style-type: none;
            min-height: 0;
            _zoom: 1;
        }

            .rcbHeader ul:after, .rcbFooter ul:after {
                content: "";
                clear: both;
                display: block;
            }

        .column1header {
            float: left;
            width: 80px;
            margin: 0;
            padding: 0 5px 0 25px;
        }

        .column2header {
            float: left;
            margin: 0;
            padding: 0 0px 0 0px;
        }

        .column1 {
            float: left;
            width: 75px;
            margin: 0;
            padding: 0 5px 0 10px;
        }

        .column2 {
            float: left;
            width: 260px;
            margin: 0;
            padding: 0 0px 0 0px;
        }


        div.RadComboBoxDropDown .rcbCheckBox, div.RadComboBoxDropDown .rcbCheckAllItemsCheckBox {
            vertical-align: middle;
            float: left;
            margin: 0;
            padding: 0 5px 0 0;
            line-height: 14px;
        }
    </style>
</head>
<body>
    <form id="frmSkeletalPoints" runat="server">
        <telerik:RadScriptManager ID="rsmStrengthTraining" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpStrengthTraining" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbStrengthTraining" runat="server">
            <script type="text/javascript" language="javascript">

                var StrType;
                var clearFilter = "NO";
                var ToleranceCodeMode = "";
                var cbTrackflag = "N";
                var selectAll = "N";
                var alertFlag = "YES";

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
                    $find("<%= rgStrTraining.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgStrTraining.ClientID %>").get_element(), "lnkStrTrainClearFilter").style.display = "none";

                    $find("rgToleranceLevel").get_element().style.display = "none";
                    $find("rgToleranceCode").get_element().style.display = "none";
                    BindStrTraining();
                    // Added By Muthukaalai G on 09-23-2019 - Sport based workout
                    $find("<%= rgTrainingSport.ClientID %>").get_masterTableView().hideFilterItem();
                    $telerik.findElement($find("<%= rgTrainingSport.ClientID %>").get_element(), "lnkTrainSportClearFilter").style.display = "none";
                    $telerik.findElement($find("<%= rgTrainingSport.ClientID %>").get_element(), "lnkTrainSportShowFilter").innerHTML = "Show Filter";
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

                function StrengthTraining_OnGridCreated(sender) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    //Added by Jone Selas N on 16-May-2018
                    if ($telerik.findElement($find("<%= rgStrTraining.ClientID%>").get_element(), "lnkStrTrainShowFilter").innerHTML == "Show Filter") {
                        decidedHt = browserWinHeight * 0.68;
                    }
                    else {
                        decidedHt = browserWinHeight - 36;
                        decidedHt = decidedHt * 0.69;
                    }
                    if (decidedHt < 50)
                        decidedHt = 50;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID %>");
                    if (sender.get_id() == "rgStrTraining") {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            rgStrTraining.GridHeaderDiv.style.marginRight = "0px";
                            rgStrTraining.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            rgStrTraining.GridHeaderDiv.style.marginRight = "17px";
                            rgStrTraining.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    var rgToleranceLevel = $find("<%= rgToleranceLevel.ClientID %>");
                    if (sender.get_id() == "rgToleranceLevel") {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                            rgToleranceLevel.GridHeaderDiv.style.marginRight = "0px";
                            rgToleranceLevel.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            rgToleranceLevel.GridHeaderDiv.style.marginRight = "17px";
                            rgToleranceLevel.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                    var rgTrainingSport = $find("<%= rgTrainingSport.ClientID %>");
                    if (sender.get_id() == "rgTrainingSport") {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                            rgTrainingSport.GridHeaderDiv.style.marginRight = "0px";
                            rgTrainingSport.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            rgTrainingSport.GridHeaderDiv.style.marginRight = "17px";
                            rgTrainingSport.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function OnGridCreated(sender) {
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
                    decidedHt = browserWinHeight - 36;
                    decidedHt = decidedHt * 0.52;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var rgToleranceCode = $find("<%= rgToleranceCode.ClientID %>");
                    if (sender.get_id() == "rgToleranceCode") {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                            rgToleranceCode.GridHeaderDiv.style.marginRight = "0px";
                            rgToleranceCode.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + 5 + "px";
                            rgToleranceCode.GridHeaderDiv.style.marginRight = "17px";
                            rgToleranceCode.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgStrTraining_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (clearFilter == "NO") {
                        if ((args.get_commandName() == "Filter") || (args.get_commandName() == "Sort") || (args.get_commandName() == "Page") || (args.get_commandName() == "PageSize")) {
                            $find("<%= rgStrTraining.ClientID%>").get_masterTableView().clearSelectedItems();
                            BindStrTraining();
                            if ((args.get_commandName() == "Filter") && ($find("<%= rgStrTraining.ClientID %>").get_masterTableView().get_selectedItems().length > 0)) {
                                BindToleranceLevel();
                                BindToleranceCode();
                            } else {
                                BindEmptyToleranceCode();
                                BindEmptyToleranceLevel();
                            }
                        }
                    }
                    var rtbStrTrainCode = $find("<%= rtbStrTrainCode.ClientID %>");
                    if (args.get_commandName() == "Edit") {
                        StrType = "UPDATE";
                        document.getElementById("<%= hfStrTrain.ClientID %>").value = $find("<%= rgStrTraining.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["str_tra_id"];
                        rtbStrTrainCode.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("str_tra_code"));
                        rtbStrTrainCode._textBoxElement.readOnly = true;
                        rtbStrTrainCode.set_enabled = true;
                        $find("<%= rtbStrTrainDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("description"));
                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("trackable_flag") == "Y") {
                            document.getElementById("<%= cbTrackflag.ClientID %>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbTrackflag.ClientID %>").checked = false;
                        }
                        $find("<%= rwStrTraining.ClientID %>").set_title("Edit Strength Training");
                        $find("<%= rwStrTraining.ClientID %>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        StrType = "DELETE";
                        if (confirm("Are you sure you want to delete the Code - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("str_tra_code") + "?")) {
                            PageMethods.StrTrainingSave(StrType, "", "", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("str_tra_id"), StrTrainingSaveSuccess, StrTrainingSaveFailure);
                        }
                    }
                }

                function rgStrTraining_OnRowDataBound(sender, args) {
                    var cbTrack = args.get_item().findElement("cbTrack");
                    if (args.get_item().get_dataItem().trackable_flag == "Y") {
                        cbTrack.checked = true;
                    }
                    else {
                        cbTrack.checked = false;
                    }
                    if (document.getElementById("<%= hfStrTrain.ClientID %>").value == args.get_item().get_dataItem().str_tra_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function lnkStrTrainShowFilter_OnClientClick(sender) {
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID%>");
                    if (sender.innerHTML == "Show Filter") {
                        rgStrTraining.get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement(rgStrTraining.get_element(), "lnkStrTrainClearFilter").style.display = "";
                    }
                    else {
                        rgStrTraining.get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement(rgStrTraining.get_element(), "lnkStrTrainClearFilter").style.display = "none";
                        ClearStrTrain();
                        BindEmptyToleranceLevel();
                        BindEmptyToleranceCode();
                    }
                    return false;
                }

                function lnkStrTrainClearFilter_OnClientClick(sender) {
                    ClearStrTrain();
                    return false;
                }

                function ClearStrTrain() {
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID%>");
                    var filterRow = $telerik.$(rgStrTraining.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "str_tra_code").value = "";
                    $telerik.findElement(filterRow[0], "description").value = "";

                    //Added by Jone Selas N on 16-May-2018
                    var rcbTrackFlag = $telerik.findControl(filterRow[0], "rcbTrackFlag");
                    if (rcbTrackFlag.get_value() != "All") {
                        clearFilter = "YES";
                        rcbTrackFlag.findItemByText("All").select();
                        clearFilter = "NO";
                    }
                    rgStrTraining.get_masterTableView().get_filterExpressions().clear();
                    BindStrTraining();
                }

                function imgStrTrainRefresh_OnClientClick(sender) {
                    BindStrTraining();
                    return false;
                }

                function BindStrTraining() {
                    $find("<%= ralpStrengthTraining.ClientID  %>").show("<%= tblStrTraining.ClientID %>");
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID %>").get_masterTableView();
                    PageMethods.GetStrTraining(rgStrTraining.get_currentPageIndex(), rgStrTraining.get_pageSize(), rgStrTraining.get_sortExpressions().toString(), rgStrTraining.get_filterExpressions().toList(), GetStrTrainingSuccess, GetStrTrainingFailure);
                    return false;
                }

                function GetStrTrainingSuccess(result) {
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgStrTraining.set_virtualItemCount(result[0].RowCount);
                            rgStrTraining.set_dataSource(result);
                            rgStrTraining.clearSelectedItems();
                            rgStrTraining.dataBind();
                            StrengthTraining_OnGridCreated($find("<%= rgStrTraining.ClientID %>"), '');
                            if (rgStrTraining.get_selectedItems().length == 0)
                                rgStrTraining.selectItem(rgStrTraining.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyStrTraining();
                        $find("<%= ralpStrengthTraining.ClientID  %>").hide("<%= tblStrTraining.ClientID %>");
                        return false;
                    }
                    $find("<%= ralpStrengthTraining.ClientID  %>").hide("<%= tblStrTraining.ClientID %>");
                }

                function GetStrTrainingFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblStrTraining.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyStrTraining() {
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID%>").get_masterTableView();
                    rgStrTraining.clearSelectedItems();
                    rgStrTraining.set_virtualItemCount(0);
                    rgStrTraining.set_dataSource(new Array());
                    rgStrTraining.dataBind();
                    StrengthTraining_OnGridCreated($find("<%= rgStrTraining.ClientID%>"), '');
                }

                function rwStrTraining_OnClientClose(sender) {
                    StrType = "";
                    $find("<%= rtbStrTrainCode.ClientID %>").set_value("");
                    $find("<%= rtbStrTrainDesc.ClientID %>").set_value("");
                    document.getElementById("<%= cbTrackflag.ClientID %>").checked = false;
                }

                function StrTrainAddNewRecordButton_OnClientClick(sender) {
                    var rtbStrTrainCode = $find("<%= rtbStrTrainCode.ClientID %>");
                    StrType = "INSERT";
                    document.getElementById("<%= hfStrTrain.ClientID %>").value = "";
                    $find("<%= rwStrTraining.ClientID %>").set_title("Add Training");
                    $find("<%= rwStrTraining.ClientID %>").show();
                    rtbStrTrainCode._textBoxElement.readOnly = false;
                    rtbStrTrainCode.set_enabled = false;
                    rtbStrTrainCode.focus();
                    document.getElementById("<%= cbTrackflag.ClientID %>").checked = false;
                    return false;
                }

                function rbStrTrainSave_OnClientClicked() {
                    if (!Page_ClientValidate("vgStrTraining")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpStrengthTraining.ClientID %>").show("<%= tblStrTrain.ClientID %>");
                        cbTrackflag = "N";
                        if (document.getElementById("<%= cbTrackflag.ClientID %>").checked == true)
                            cbTrackflag = "Y";
                        PageMethods.StrTrainingSave(StrType, $find("<%= rtbStrTrainCode.ClientID %>").get_value(), $find("<%= rtbStrTrainDesc.ClientID %>").get_value(), cbTrackflag, document.getElementById("<%= hfStrTrain.ClientID %>").value, StrTrainingSaveSuccess, StrTrainingSaveFailure);
                    }
                }

                function StrTrainingSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwStrTraining.ClientID %>").close();
                        document.getElementById("<%= hfStrTrain.ClientID %>").value = result.split("|")[1];
                        BindStrTraining();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblStrTrain.ClientID %>");
                }

                function StrTrainingSaveFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTrain.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rbStrTrainCancel_OnClientClicked(sender) {
                    $find("<%= rwStrTraining.ClientID %>").close();
                }

                function rgStrTraining_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfStrTrain.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("str_tra_id");
                    if (sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("trackable_flag") == "Y") {
                        $find("<%= rgToleranceLevel.ClientID%>").get_element().style.display = "";
                        $find("<%= rgToleranceCode.ClientID%>").get_element().style.display = "";
                        BindToleranceLevel();
                    }
                    else {
                        $find("<%= rgToleranceLevel.ClientID%>").get_element().style.display = "none";
                        $find("<%= rgToleranceCode.ClientID%>").get_element().style.display = "none";
                    }
                }
                /////////// Strength Tolerance Level Grid - Starts ////////////////

                function rgStrToleranceLevel_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfToleranceLevelID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("str_tol_lev_id");
                    BindToleranceCode();
                }

                function rgStrToleranceLevel_OnCommand(args) {
                    args.set_cancel(true);
                }

                function BindToleranceLevel() {
                    $find("<%= ralpStrengthTraining.ClientID%>").show("<%= tblStrTraining.ClientID %>");
                    PageMethods.GetStrengthToleranceLevel($find("<%= rgToleranceLevel.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                        GetToleranceLevelSuccess, GetToleranceLevelFailure);
                    return false;
                }

                function GetToleranceLevelSuccess(result) {
                    var rgToleranceLevel = $find("<%= rgToleranceLevel.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgToleranceLevel.set_virtualItemCount(result[0].ToleranceLevelCount);
                            rgToleranceLevel.set_dataSource(result);
                            rgToleranceLevel.clearSelectedItems();
                            rgToleranceLevel.dataBind();
                            StrengthTraining_OnGridCreated($find("<%= rgToleranceLevel.ClientID %>"), '');
                            if (rgToleranceLevel.get_selectedItems().length == 0)
                                rgToleranceLevel.selectItem(rgToleranceLevel.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTraining.ClientID %>");
                            alert(result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyToleranceLevel();
                    }
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTraining.ClientID %>");
                }

                function GetToleranceLevelFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTraining.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyToleranceLevel() {
                    var rgToleranceLevel = $find("<%= rgToleranceLevel.ClientID %>").get_masterTableView();
                    rgToleranceLevel.clearSelectedItems();
                    rgToleranceLevel.set_virtualItemCount(0);
                    rgToleranceLevel.set_dataSource(new Array());
                    rgToleranceLevel.dataBind();
                    StrengthTraining_OnGridCreated($find("<%= rgToleranceLevel.ClientID %>"), '');
                }
                /////////////// Strength Tolerance Level Grid - Ends ////////////////////

                ////////////// Strength Tolerance Code Grid - Starts ////////////////////

                function rgToleranceCode_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort") {
                        $find("<%= rgToleranceCode.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindToleranceCode();
                    }
                    if (args.get_commandName() == "Edit") {
                        var ToleranceCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("code");
                        var ToleranceValue = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tolerance_value");
                        var SquatType = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("squat_type");

                        ToleranceCodeMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfStrTraTolID.ClientID %>").value = $find("<%= rgToleranceCode.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["str_tra_tol_id"];

                        $find("<%= rcbToleranceCode.ClientID %>").disable();
                        ValidatorEnable(document.getElementById("<%= rfvToleranceCode.ClientID%>"), false);

                        if (ToleranceCode != null) {
                            $find("<%= rcbToleranceCode.ClientID %>").set_text(ToleranceCode);
                        }
                        else {
                            $find("<%= rcbToleranceCode.ClientID %>").set_text("");
                        }

                        if (ToleranceValue != null) {
                            $find("<%= rntbToleranceValue.ClientID %>").set_value(ToleranceValue);
                        }
                        else {
                            $find("<%= rntbToleranceValue.ClientID %>").set_value("");
                        }

                        var rcbSquatType = $find("<%= rcbSquatType.ClientID %>");
                        if ($find("rgStrTraining").get_selectedItems()[0].getDataKeyValue("str_tra_code") == "BBSQ") {
                            rcbSquatType.enable();
                        }
                        else {
                            rcbSquatType.disable();
                        }

                        if (SquatType == "Normal") {
                            rcbSquatType.set_text(SquatType);
                            rcbSquatType.set_value("NORMAL");
                        }
                        else if (SquatType == "Too Close") {
                            rcbSquatType.set_text(SquatType);
                            rcbSquatType.set_value("TOO_CLOSE");
                        }
                        else {
                            rcbSquatType.set_text("");
                            rcbSquatType.set_value("");
                        }
                        $find("<%= rwToleranceCode.ClientID%>").set_title("Edit Tolerance Code");
                        $find("<%= rwToleranceCode.ClientID%>").show();
                    }
                    if (args.get_commandName() == "Delete") {
                        ToleranceCodeMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Tolerance Code - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("code") + "?")) {
                            PageMethods.SaveToleranceCodes(ToleranceCodeMode, "", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("str_tra_tol_id"),
                                "", "", "", SaveToleranceCodeSuccess, SaveToleranceCodeFailure);
                        }
                    }
                }

                function BindToleranceCode() {
                    $find("<%= ralpStrengthTraining.ClientID%>").show("<%= tblStrTraining.ClientID %>");
                    PageMethods.GetStrengthToleranceCode(document.getElementById("<%= hfStrTrain.ClientID%>").value,
                        document.getElementById("<%= hfToleranceLevelID.ClientID%>").value,
                        $find("<%= rgToleranceCode.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetToleranceCodeSuccess, GetToleranceCodeFailure);
                    return false;
                }

                function GetToleranceCodeSuccess(result) {
                    var rgToleranceCode = $find("<%= rgToleranceCode.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgToleranceCode.set_virtualItemCount(result[0].ToleranceCodeCount);
                            rgToleranceCode.set_dataSource(result);
                            rgToleranceCode.clearSelectedItems();
                            rgToleranceCode.dataBind();
                            OnGridCreated($find("<%= rgToleranceCode.ClientID %>"), '');
                            if (rgToleranceCode.get_selectedItems().length == 0)
                                rgToleranceCode.selectItem(rgToleranceCode.get_dataItems()[0].get_element());
                        }
                        else {
                            $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTraining.ClientID %>");
                            alert(result[0].ErrMsg);
                            return false;
                        }
                    }
                    else {
                        BindEmptyToleranceCode();
                    }
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTraining.ClientID %>");
                }

                function GetToleranceCodeFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblStrTraining.ClientID %>");
                    alert(result.get_message());
                }

                function BindEmptyToleranceCode() {
                    var rgToleranceCode = $find("<%= rgToleranceCode.ClientID %>").get_masterTableView();
                    rgToleranceCode.clearSelectedItems();
                    rgToleranceCode.set_virtualItemCount(0);
                    rgToleranceCode.set_dataSource(new Array());
                    rgToleranceCode.dataBind();
                    OnGridCreated($find("<%= rgToleranceCode.ClientID %>"), '');
                }

                function ibToleranceCodeAddButton_OnClientClick(sender) {
                    ToleranceCodeMode = "INSERT";
                    document.getElementById("<%= hfStrTraTolID.ClientID %>").value = "";

                    var rcbToleranceCode = $find("<%= rcbToleranceCode.ClientID%>");
                    var rcbSquatType = $find("<%= rcbSquatType.ClientID%>");

                    rcbToleranceCode.enable();
                    ValidatorEnable(document.getElementById("<%= rfvToleranceCode.ClientID%>"), true);

                    rcbToleranceCode.set_text("");
                    rcbToleranceCode.set_value("");
                    rcbToleranceCode.clearSelection();
                    rcbToleranceCode.clearItems();

                    $find("<%= rntbToleranceValue.ClientID%>").set_value("");
                    if ($find("rgStrTraining").get_selectedItems()[0].getDataKeyValue("str_tra_code") == "BBSQ") {
                        rcbSquatType.enable();
                    }
                    else {
                        rcbSquatType.disable();
                    }
                    rcbSquatType.set_text("");
                    rcbSquatType.set_value("");

                    $find("<%= rwToleranceCode.ClientID %>").set_title("Add Tolerance Code");
                    $find("<%= rwToleranceCode.ClientID %>").show();
                    rcbToleranceCode.focus;
                    return false;
                }

                function rcbToleranceCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfToleranceCodeID.ClientID%>").value = $find("<%= rcbToleranceCode.ClientID%>").get_value();
                        sender.set_text(sender.get_selectedItem().get_text());
                        sender.set_value(sender.get_selectedItem().get_value());
                        sender.commitChanges();
                    }
                }

                function rcbToleranceCode_OnClientDropDownClosed(sender, args) {
                    Page_ClientValidate("vgToleranceCode");
                }

                function rbCancelToleranceCode_OnClientClicked(sender) {
                    $find("<%= rwToleranceCode.ClientID %>").close();
                }

                function rbSaveToleranceCode_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgToleranceCode")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpStrengthTraining.ClientID%>").show("<%= tblToleranceCodeWindow.ClientID %>");
                        PageMethods.SaveToleranceCodes(ToleranceCodeMode, document.getElementById("<%= hfStrTrain.ClientID%>").value,
                            document.getElementById("<%= hfToleranceLevelID.ClientID%>").value,
                            document.getElementById("<%= hfStrTraTolID.ClientID %>").value,
                            document.getElementById("<%= hfToleranceCodeID.ClientID %>").value, $find("<%= rntbToleranceValue.ClientID%>").get_value(),
                            $find("<%= rcbSquatType.ClientID%>").get_value(),
                            SaveToleranceCodeSuccess, SaveToleranceCodeFailure);
                        return false;
                    }
                }

                function SaveToleranceCodeSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwToleranceCode.ClientID %>").close();
                        BindToleranceCode();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblToleranceCodeWindow.ClientID %>");
                }

                function SaveToleranceCodeFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID%>").hide("<%= tblToleranceCodeWindow.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function rgToleranceCode_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfToleranceCodeID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("str_tol_cod_id");
                }

                function rcbToleranceCode_OnClientItemsRequesting(sender, args) {
                    args.get_context()["str_tra_id"] = document.getElementById("<%= hfStrTrain.ClientID%>").value;
                    args.get_context()["str_tra_code"] = $find("rgStrTraining").get_selectedItems()[0].getDataKeyValue("str_tra_code");
                    args.get_context()["str_tol_lev_id"] = document.getElementById("<%= hfToleranceLevelID.ClientID%>").value;
                    args.get_context()["squat_type"] = $find("<%= rcbSquatType.ClientID%>").get_value();
                }

                function rcbSquatType_OnClientSelectedIndexChanged() {
                    $find("<%= rcbToleranceCode.ClientID %>").requestItems();
                }

                function imgToleranceCodeRefresh_OnClientClick() {
                    BindToleranceCode();
                    return false;
                }

                function rwToleranceCode_OnClientClose() {
                    ToleranceCodeMode = "";
                    var rcbToleranceCode = $find("<%= rcbToleranceCode.ClientID%>");
                    var rcbSquatType = $find("<%= rcbSquatType.ClientID%>");

                    rcbToleranceCode.set_text("");
                    rcbToleranceCode.set_value("");
                    rcbToleranceCode.clearSelection();
                    rcbToleranceCode.clearItems();
                    $find("<%= rntbToleranceValue.ClientID%>").set_value("");
                    rcbSquatType.set_text("");
                    rcbSquatType.set_value("");
                }

                //----------- Strength Tolerance Code Grid - Ends -------------//  

                // ----------- Tab Training Selection - Starts ------------ //

                // Added by Muthukaalai G on 16-Jul-2019 for Sport based workout

                function rtsTraining_OnClientTabSelected(sender, args) {
                    if (sender.get_selectedTab().get_value() == "TRAINING") {
                        BindStrTraining();
                    } else {
                        if ($find("<%= rcbSportList.ClientID %>").get_value() == "") {
                            BindSportTrainingEmptyGrid();
                        } else {
                            BindSportTraining();
                        }
                    }
                }

                function imgSportIcon_OnClientClick(sender, Index) {
                    var rgStrTraining = $find("<%= rgStrTraining.ClientID %>").get_masterTableView();
                    $find("<%= rgStrTraining.ClientID %>").clearSelectedItems();
                    rgStrTraining.selectItem(Index);
                    rgStrTraining.get_dataItems()[Index].set_selected(true);
                    var browserWinHeight = window.innerHeight;
                    var listViewHt = (browserWinHeight - 80) * 0.88;
                    $find("<%= rwSportList.ClientID %>").set_height(listViewHt + "px");
                    PageMethods.GetSports($find("<%= rgStrTraining.ClientID %>").get_masterTableView().get_dataItems()[Index].getDataKeyValue("str_tra_id"), GetSportsSuccess, GetSportsFailure);
                    return false;
                }

                function GetSportsSuccess(sportsList) {
                    var selAllSportsFlag = "Y";
                    if (sportsList.length > 0) {
                        if (sportsList[0].ErrMsg == "SUCCESS") {
                            var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                            rlvSportList.set_dataSource(sportsList);
                            rlvSportList.dataBind();
                            var rblitems = document.getElementById("chkSportList").parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                            for (var item = 0; item < rlvSportList.get_dataSource().length; item++) {
                                if (rlvSportList.get_dataSource()[item].selSport == "True") {
                                    rblitems[item].checked = true;
                                }
                                else {
                                    selAllSportsFlag = "N";
                                }
                            }
                            if (selAllSportsFlag == "N") {
                                document.getElementById("<%= chkSelectAll.ClientID %>").checked = false;
                            }
                            else {
                                document.getElementById("<%= chkSelectAll.ClientID %>").checked = true;
                            }

                            $find("<%= rwSportList.ClientID %>").set_title("Sports");
                            $find("<%= rwSportList.ClientID %>").show();
                            return false;
                        }
                        else {
                            alert(sportsList[0].ErrMsg);
                        }
                    }
                }

                function GetSportsFailure(result) {
                    alert(result.get_message());
                }

                function chkSportList_onclick(sender) {
                    var allitemscheck = "true";
                    var chkSelectAll = document.getElementById("<%= chkSelectAll.ClientID%>");
                    if (!(sender.checked)) {
                        if ((chkSelectAll.checked)) {
                            chkSelectAll.checked = false;
                        }
                    }
                    else {
                        var rblitems = sender.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                        for (var item = 0; item < rblitems.length; item++) {
                            if (rblitems[item].type == "checkbox") {
                                if (!(rblitems[item].checked)) {
                                    allitemscheck = "false";
                                    break;
                                }
                            }
                        }
                        if (allitemscheck == "true") {
                            chkSelectAll.checked = true;
                        }
                    }
                }

                // When Select all is selected

                function chkSelectAll_onclick(sender) {
                    var rblitems = $find(sender.id.replace("chkSelectAll", "rlvSportList")).get_element().parentNode.getElementsByTagName("input");
                    for (var item = 0; item < rblitems.length; item++) {
                        if (rblitems[item].type == "checkbox") {
                            rblitems[item].checked = sender.checked;
                        }
                    }
                }

                function imgSportListBtnSave_OnClientClick() {
                    $find("<%=ralpStrengthTraining.ClientID %>").show("<%= tblTrainingSport.ClientID %>");
                    var l_Sportlist = "";
                    var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                    var strTrainID = $find("<%= rgStrTraining.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("str_tra_id");
                    var rblitems = document.getElementById("chkSportList").parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                    for (var item = 0; item < rlvSportList.get_dataSource().length; item++) {
                        if (rblitems[item].checked == true) {
                            if (l_Sportlist == "") {
                                l_Sportlist = rlvSportList.get_dataSource()[item].sport_id;
                            }
                            else {
                                l_Sportlist = l_Sportlist + "|" + rlvSportList.get_dataSource()[item].sport_id;
                            }
                        }
                    }
                    PageMethods.ModifySports(strTrainID, l_Sportlist, ModifySportsSuccess, ModifySportsFailure);
                    return false;
                }

                function ModifySportsSuccess(result) {
                    $find("<%=ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSport.ClientID %>");
                    if (result == "SUCCESS") {
                        $find("<%= rwSportList.ClientID %>").close();
                    } else {
                        alert(result);
                    }
                }

                function ModifySportsFailure(result) {
                    $find("<%=ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSport.ClientID %>");
                    alert(result.get_message());
                }

                function imgSportListBtnCancel_OnClientClick() {
                    $find("<%= rwSportList.ClientID %>").close();
                    return false;
                }
                // ----------  Tab Training Selection - Ends --------- //

                // --------- Tab Sport Selection - Starts --------- //

                function rcbSportsList_OnClientItemsRequested(sender, args) {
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

                function rcbSportList_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rgTrainingSport.ClientID%>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgTrainingSport.ClientID%>").get_element(), "lnkTrainSportShowFilter").innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTrainingSport.ClientID%>").get_element(), "lnkTrainSportClearFilter").style.display = "none";
                        ClearSportTrainFilter();
                        BindSportTrainingEmptyGrid();
                    }
                    else {
                        BindSportTraining();
                    }
                }

                function rgTrainingSport_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rgTrainingSport.ClientID %>").get_masterTableView().get_dataItems().length != "0") {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize")
                            BindSportTraining();
                    }
                }

                function lnkTrainSportShowFilter_OnClientClick(sender, args) {
                    if ($find("<%= rcbSportList.ClientID %>").get_value() != "") {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgTrainingSport.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgTrainingSport.ClientID%>").get_element(), "lnkTrainSportClearFilter").style.display = "";
                            StrengthTraining_OnGridCreated($find("<%= rgTrainingSport.ClientID%>"), '');
                        }
                        else {
                            $find("<%= rgTrainingSport.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgTrainingSport.ClientID%>").get_element(), "lnkTrainSportClearFilter").style.display = "none";
                            ClearSportTrainFilter();
                        }
                    }
                    else {
                        BindSportTrainingEmptyGrid();
                    }
                    return false;
                }

                function lnkTrainSportClearFilter_OnClientClick() {
                    ClearSportTrainFilter();
                    return false;
                }

                function ClearSportTrainFilter() {
                    var rgSportTrain = $find("<%= rgTrainingSport.ClientID %>");
                    var filterRow = $telerik.$(rgSportTrain.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "code").value = "";
                    $telerik.findElement(filterRow[0], "training_description").value = "";
                    var rcbTrackableFlag = $telerik.findControl(filterRow[0], "rcbTrackableFlag");
                    if (rcbTrackableFlag.get_value() != "All") {
                        clearFilter = "YES";
                        rcbTrackableFlag.findItemByText("All").select();
                        clearFilter = "NO";
                    }
                    rgSportTrain.get_masterTableView().get_filterExpressions().clear();
                    if ($find("<%= rcbSportList.ClientID %>").get_value() == "") {
                        BindSportTrainingEmptyGrid();
                    }
                    else {
                        BindSportTraining();
                    }
                }

                function imgTrainSportRefreshBtn_OnClientClick() {
                    if ($find("<%= rcbSportList.ClientID %>").get_value() == "") {
                        BindSportTrainingEmptyGrid();
                    } else {
                        BindSportTraining();
                    }
                    return false;
                }

                function BindSportTraining() {
                    $find("<%= ralpStrengthTraining.ClientID %>").show("<%= tblTrainingSport.ClientID %>");
                    var masterTableView = $find("<%= rgTrainingSport.ClientID %>").get_masterTableView();
                    var sortExpression = masterTableView.get_sortExpressions().toString();
                    var filterExpression = masterTableView.get_filterExpressions().toList();
                    var pageIndex = masterTableView.get_currentPageIndex();
                    var pageSize = masterTableView.get_pageSize();
                    PageMethods.GetSportTraining($find("<%= rcbSportList.ClientID %>").get_value(), pageIndex, pageSize, sortExpression, filterExpression, GetSportTrainingSuccess, GetSportTrainingFailure);
                }

                function GetSportTrainingSuccess(retList) {
                    var masterTableView = $find("<%= rgTrainingSport.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg = "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                            masterTableView.clearSelectedItems();
                            if (masterTableView.get_selectedItems().length == 0) {
                                masterTableView.selectItem(masterTableView.get_dataItems()[0].get_element());
                            }
                        } else {
                            $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSport.ClientID %>");
                            alert(retList[0].ErrMsg);
                            return false;
                        }
                    } else {
                        BindSportTrainingEmptyGrid();
                    }
                    StrengthTraining_OnGridCreated($find("<%= rgTrainingSport.ClientID %>"), '');
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSport.ClientID %>");
                }

                function GetSportTrainingFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSport.ClientID %>");
                    alert(result.get_message());
                }

                function imgTrainSportAddNewRecordButton_OnClientClick(sender) {
                    if ($find("<%= rcbSportList.ClientID %>").get_value() == "") {
                        alert("Please select a sport");
                    } else {
                        $find("<%= rwTrainingSport.ClientID %>").show();
                        BindTrainingForSport();
                    }
                    return false;
                }

                function rgTrainingSport_OnRowDataBound(sender, args) {
                    var chkTrackacbleFlag = args.get_item().findElement("chkTrack");

                    if (chkTrackacbleFlag != null) {
                        if (args.get_dataItem()["trackable_flag"] == "N")
                            chkTrackacbleFlag.checked = false;
                        else
                            chkTrackacbleFlag.checked = true;
                    }
                }

                function BindSportTrainingEmptyGrid() {
                    var masterTableView = $find("<%= rgTrainingSport.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    StrengthTraining_OnGridCreated($find("<%= rgTrainingSport.ClientID %>"), '');
                }

                function rwTrainingSport_OnClientClose(sender, args) {
                    $find("<%= rwTrainingSport.ClientID %>").close();
                }

                function rgTrainingForSport_OnCommand(sender, args) {
                    args.set_cancel(true);
                }

                function rgTrainingForSport_OnRowDataBound(sender, args) {
                    var chkTrackFlag = document.createElement("input");
                    chkTrackFlag.type = "checkbox";
                    chkTrackFlag.style.height = "13px";
                    chkTrackFlag.style.width = "13px";
                    chkTrackFlag.disabled = true;

                    if (args.get_item().get_cell("trackable_flag").children.length >= 1) {
                        args.get_item().get_cell("trackable_flag").removeChild(args.get_item().get_cell("trackable_flag").childNodes[1]);
                    }
                    args.get_item().get_cell("trackable_flag").appendChild(chkTrackFlag);

                    if (chkTrackFlag != null) {
                        if (args.get_dataItem()["trackable_flag"] == "N")
                            chkTrackFlag.checked = false;
                        else
                            chkTrackFlag.checked = true;
                    }

                    var currentRow = args.get_item().get_itemIndexHierarchical();
                    if (args.get_dataItem().sort_order == "1") {
                        sender.get_masterTableView().get_dataItems()[currentRow].set_selected(true);
                        selectAll = "Y";
                    } else {
                        selectAll = "N";
                    }

                    var row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                    sender.get_masterTableView().getCellByColumnUniqueName(row, "SelectColumn").style.textAlign = "center";
                    sender.get_masterTableView().getCellByColumnUniqueName(row, "Code").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(row, "description").style.verticalAlign = "top";
                    sender.get_masterTableView().getCellByColumnUniqueName(row, "trackable_flag").style.verticalAlign = "top";
                    if (selectAll == "N") {
                        $telerik.findElement($find("<%= rgTrainingForSport.ClientID %>").get_element(), "SelectColumnSelectCheckBox").checked = false;
                    } else {
                        $telerik.findElement($find("<%= rgTrainingForSport.ClientID %>").get_element(), "SelectColumnSelectCheckBox").checked = true;
                    }
                }

                function imgTrainingListBtnSave_OnClientClick() {
                    $find("<%= ralpStrengthTraining.ClientID %>").show("<%= tblTrainingSportRadWindow.ClientID %>");
                    var l_TrainingList = "";
                    var selectedTrainings = $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView().get_selectedItems();
                    for (var Item = 0; Item < selectedTrainings.length; Item++) {
                        var strTraID = $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("str_tra_id");
                        if (l_TrainingList == "") {
                            l_TrainingList = strTraID;
                        }
                        else {
                            l_TrainingList = l_TrainingList + "|" + strTraID;
                        }
                    }
                    PageMethods.ModifyTrainings(l_TrainingList, $find("<%= rcbSportList.ClientID %>").get_value(), ModifyTrainingsSuccess, ModifyTrainingsFailure);
                    return false;
                }

                function ModifyTrainingsSuccess(result) {
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSportRadWindow.ClientID %>");
                    if (result == "SUCCESS") {
                        $find("<%= rwTrainingSport.ClientID %>").close();
                        BindSportTraining();
                    }
                    else {
                        alert(result);
                    }
                }

                function ModifyTrainingsFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingSportRadWindow.ClientID %>");
                    alert(result.get_message());
                }

                function imgTrainingListBtnCancel_OnClientClick() {
                    $find("<%= rwTrainingSport.ClientID %>").close();
                    return false;
                }

                function BindTrainingForSportEmptyGrid() {
                    var masterTableView = $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                }

                function BindTrainingForSport() {
                    $find("<%= ralpStrengthTraining.ClientID %>").show("<%= tblTrainingForSport.ClientID %>");
                    $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView().clearSelectedItems();
                    PageMethods.GetTrainingForSport($find("<%= rcbSportList.ClientID %>").get_value(), $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView().get_sortExpressions().toString(), $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView().get_sortExpressions().toString(), GetTrainingForSportSuccess, GetTrainingForSportFailure);
                }

                function GetTrainingForSportSuccess(retList) {
                    var masterTableView = $find("<%= rgTrainingForSport.ClientID %>").get_masterTableView();
                    if (retList.length > 0) {
                        if (retList[0].ErrMsg == "SUCCESS") {
                            masterTableView.set_virtualItemCount(retList[0].RowCount);
                            masterTableView.set_dataSource(retList);
                            masterTableView.dataBind();
                        }
                        else {
                            alert(retList[0].ErrMsg);
                        }
                    } else {
                        BindTrainingForSportEmptyGrid();
                    }
                    var sportName = $find("<%= rcbSportList.ClientID %>").get_text();
                    if (sportName != "") {
                        $find("<%= rwTrainingSport.ClientID %>").set_title("Add / Delete Training For: " + sportName);
                    }
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingForSport.ClientID %>");
                    return false;
                }

                function GetTrainingForSportFailure(result) {
                    $find("<%= ralpStrengthTraining.ClientID %>").hide("<%= tblTrainingForSport.ClientID %>");
                    alert(result.get_message());
                }

                 // --------  Tab Sport Selection - Ends  ---------- //

            </script>
        </telerik:RadScriptBlock>
        <div>
            <telerik:RadTabStrip ID="rtsTraining" runat="server" MultiPageID="rmpTraining" OnClientTabSelected="rtsTraining_OnClientTabSelected">
                <Tabs>
                    <telerik:RadTab Text="Training" Selected="true" PageViewID="rpvTraining" Value="TRAINING"></telerik:RadTab>
                    <telerik:RadTab Text="Sport" PageViewID="rpvSports" Value="SPORT"></telerik:RadTab>
                </Tabs>
            </telerik:RadTabStrip>
            <telerik:RadMultiPage ID="rmpTraining" runat="server" Width="100%" SelectedIndex="0">
                <telerik:RadPageView ID="rpvTraining" runat="server" Width="100%">
                    <table id="tblStrengthTraining" runat="server" width="90%" style="table-layout: fixed">
                        <tr>
                            <td style="width: 100%">
                                <table id="tblStrTraining" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 50%" valign="top">
                                            <table width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td valign="top">
                                                        <telerik:RadGrid ID="rgStrTraining" runat="server" GridLines="None" Width="100%"
                                                            AllowFilteringByColumn="true" AllowSorting="true" AutoGenerateColumns="false"
                                                            AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true">
                                                            <ValidationSettings ValidationGroup="vgStrTraining" />
                                                            <ClientSettings>
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <Selecting AllowRowSelect="true" />
                                                                <ClientEvents OnGridCreated="StrengthTraining_OnGridCreated" OnCommand="rgStrTraining_OnCommand"
                                                                    OnRowDataBound="rgStrTraining_OnRowDataBound" OnRowSelected="rgStrTraining_OnRowSelected" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                ClientDataKeyNames="str_tra_code,description,str_tra_id,trackable_flag, sport_id">
                                                                <CommandItemTemplate>
                                                                    <table id="tblStrTrainingCmdTemplate" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px">
                                                                                <asp:ImageButton ID="StrTrainAddNewRecordButton" runat="server" ToolTip="Add Training"
                                                                                    CommandName="AddRecord" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return StrTrainAddNewRecordButton_OnClientClick(this);" />
                                                                            </td>
                                                                            <td style="white-space: nowrap">
                                                                                <asp:LinkButton ID="lnkStrTrainAddNewRecordButton" runat="server" Text="Add Training"
                                                                                    CommandName="AddRecord" ToolTip="Add Training" OnClientClick="return StrTrainAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px">
                                                                                <asp:LinkButton ID="lnkStrTrainClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                    OnClientClick="return lnkStrTrainClearFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px">
                                                                                <asp:LinkButton ID="lnkStrTrainShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                                    OnClientClick="return lnkStrTrainShowFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap">
                                                                                <asp:ImageButton ID="imgStrTrainRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                                    OnClientClick="return imgStrTrainRefresh_OnClientClick (this);" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <Columns>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                        CancelText="Cancel" UniqueName="AdrEditCmdClmn">
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="8%" />
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="8%" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="SportIcon" HeaderText="" UniqueName="SportIcon"
                                                                        AllowFiltering="false">
                                                                        <ItemTemplate>
                                                                            <asp:ImageButton ID="imgSportIcon" runat="server" ImageUrl="~/Picture/SportIcon.png"
                                                                                Width="20px" Height="20px" ToolTip="Sport" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="6%"
                                                                            Wrap="false" />
                                                                        <ItemStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn DataField="str_tra_code" HeaderText="Code"
                                                                        SortExpression="str_tra_code" UniqueName="str_tra_code" FilterControlAltText="Filter str_tra_code column"
                                                                        FilterControlWidth="75%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Width="16%" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                        <ItemStyle Width="16%" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn DataField="description" HeaderText="Description"
                                                                        SortExpression="description" UniqueName="description" FilterControlWidth="90%"
                                                                        FilterControlAltText="Filter description column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                                        <HeaderStyle Width="49%" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                        <ItemStyle Width="49%" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="trackable_flag" FilterControlAltText="Filter trackable_flag column"
                                                                        HeaderText="Trackable?" SortExpression="trackable_flag" UniqueName="trackable_flag"
                                                                        AutoPostBackOnFilter="true">
                                                                        <ItemTemplate>
                                                                            <asp:CheckBox ID="cbTrack" runat="server" Enabled="false" />
                                                                        </ItemTemplate>
                                                                        <FilterTemplate>
                                                                            <telerik:RadComboBox ID="rcbTrackFlag" runat="server" Width="95%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("trackable_flag").CurrentFilterValue %>'
                                                                                OnClientSelectedIndexChanged="rcbTrackFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                                                OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                                    <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <telerik:RadScriptBlock ID="rsbTrackflag" runat="server">
                                                                                <script type="text/javascript">
                                                                                    function rcbTrackFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                        if (args.get_item().get_value() == "All")
                                                                                            tableView.filter("trackable_flag", args.get_item().get_value(), "NoFilter");
                                                                                        else
                                                                                            tableView.filter("trackable_flag", args.get_item().get_value(), "EqualTo");
                                                                                    }
                                                                                </script>
                                                                            </telerik:RadScriptBlock>
                                                                        </FilterTemplate>
                                                                        <HeaderStyle Width="12%" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                        <ItemStyle Width="12%" HorizontalAlign="center" VerticalAlign="top" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                        UniqueName="DeleteStrTrain">
                                                                        <HeaderStyle Width="8%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="8%" Wrap="false" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                        <td style="width: 40%" valign="top">
                                            <table width="100%">
                                                <tr>
                                                    <td valign="top">
                                                        <table id="tblToleranceLevel" runat="server" width="100%" style="table-layout: fixed">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadGrid ID="rgToleranceLevel" runat="server" Width="100%" GridLines="None" AllowFilteringByColumn="false"
                                                                        AllowSorting="false" AutoGenerateColumns="false">
                                                                        <ClientSettings>
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                            <Selecting AllowRowSelect="true" />
                                                                            <ClientEvents OnCommand="rgStrToleranceLevel_OnCommand" OnGridCreated="StrengthTraining_OnGridCreated"
                                                                                OnRowSelected="rgStrToleranceLevel_OnRowSelected" />
                                                                        </ClientSettings>
                                                                        <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                                            ClientDataKeyNames="str_tol_lev_id, tolerance_level">
                                                                            <CommandItemTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td>
                                                                                            <asp:Label ID="lblTitle" runat="server" Text="Tolerance Level" SkinID="UnBold"></asp:Label>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </CommandItemTemplate>
                                                                            <Columns>
                                                                                <telerik:GridBoundColumn DataField="tolerance_level" HeaderText="Level" SortExpression="tolerance_level"
                                                                                    UniqueName="tolerance_level">
                                                                                    <HeaderStyle Width="50%" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                    <ItemStyle Width="50%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top">
                                                        <table id="tblToleranceCode" runat="server" width="100%" style="table-layout: fixed">
                                                            <tr>
                                                                <td valign="top" style="width: 100%">
                                                                    <telerik:RadGrid ID="rgToleranceCode" runat="server" Width="100%" AllowFilteringByColumn="false" AllowSorting="true"
                                                                        AutoGenerateColumns="false">
                                                                        <ClientSettings>
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                            <Selecting AllowRowSelect="true" />
                                                                            <ClientEvents OnCommand="rgToleranceCode_OnCommand" OnGridCreated="OnGridCreated"
                                                                                OnRowSelected="rgToleranceCode_OnRowSelected" />
                                                                        </ClientSettings>
                                                                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                            ClientDataKeyNames="str_tra_tol_id, code, tolerance_value, str_tol_cod_id, squat_type">
                                                                            <CommandItemTemplate>
                                                                                <table id="tblToleranceCodeCmdTemplate" runat="server" width="100%">
                                                                                    <tr>
                                                                                        <td style="width: 20px">
                                                                                            <asp:ImageButton ID="ibToleranceCodeAddButton" runat="server" ToolTip="Add Tolerance Code"
                                                                                                CommandName="Add Record" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                OnClientClick="return ibToleranceCodeAddButton_OnClientClick(this);" />
                                                                                        </td>
                                                                                        <td style="white-space: nowrap">
                                                                                            <asp:LinkButton ID="lnkToleranceCodeAddButton" runat="server" ToolTip="Add Tolerance Code"
                                                                                                CommandName="Add Record" Text="Add Tolerance Code"
                                                                                                OnClientClick="return ibToleranceCodeAddButton_OnClientClick(this);"></asp:LinkButton>
                                                                                        </td>
                                                                                        <td align="right" width="20px" style="white-space: nowrap">
                                                                                            <asp:ImageButton ID="imgToleranceCodeRefresh" runat="server" ToolTip="Refresh"
                                                                                                ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgToleranceCodeRefresh_OnClientClick(this);" />
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </CommandItemTemplate>
                                                                            <Columns>
                                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                                    CancelText="Cancel" UniqueName="ToleranceCodeEditCmdClmn">
                                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="7%" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="7%" />
                                                                                </telerik:GridEditCommandColumn>
                                                                                <telerik:GridBoundColumn DataField="code" UniqueName="code" SortExpression="code" HeaderText="Code">
                                                                                    <HeaderStyle Width="60%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                                                    <ItemStyle Width="60%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="tolerance_value" UniqueName="tolerance_value" SortExpression="tolerance_value"
                                                                                    HeaderText="Value">
                                                                                    <HeaderStyle Width="12%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                                                    <ItemStyle Width="12%" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridBoundColumn DataField="squat_type" UniqueName="squat_type" SortExpression="squat_type" HeaderText="Squat Type">
                                                                                    <HeaderStyle Width="15%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Font-Bold="true" />
                                                                                    <ItemStyle Width="15%" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                                                                </telerik:GridBoundColumn>
                                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteToleranceCode">
                                                                                    <HeaderStyle Width="7%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                                    <ItemStyle Width="7%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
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
                            </td>
                        </tr>
                    </table>
                    <telerik:RadWindow ID="rwStrTraining" runat="server" Modal="true" VisibleStatusbar="false"
                        CenterIfModal="true" Behaviors="Resize,move,Close" Width="580px" Height="170px"
                        KeepInScreenBounds="true" OnClientClose="rwStrTraining_OnClientClose">
                        <ContentTemplate>
                            <table id="tblStrTrain" runat="server" width="560px" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblspecCode" runat="server" Text="Code:"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbStrTrainCode" runat="server" Width="80px" Style="text-transform: uppercase"
                                                        TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="20">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblProCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br></br>
                                                    <asp:RequiredFieldValidator ID="rfvStrTrainCode" runat="server" Display="Dynamic"
                                                        ControlToValidate="rtbStrTrainCode" ErrorMessage="Please enter Code" ForeColor="Red"
                                                        ValidationGroup="vgStrTraining"></asp:RequiredFieldValidator>
                                                </td>
                                                <td valign="top">
                                                    <asp:Label ID="lblProvDesc" runat="server" Text="Description:"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbStrTrainDesc" runat="server" Width="250px" TabIndex="12"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblStrTrainDescMandatory" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br></br>
                                                    <asp:RequiredFieldValidator ID="rfvStrTrainDesc" runat="server" Display="Dynamic"
                                                        ControlToValidate="rtbStrTrainDesc" ErrorMessage="Please enter Description" ForeColor="Red"
                                                        ValidationGroup="vgStrTraining"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td valign="top">
                                                    <asp:Label ID="lblTrackflag" runat="server" Text="Trackable?:"></asp:Label>
                                                </td>
                                                <td>
                                                    <asp:CheckBox ID="cbTrackflag" runat="server" TabIndex="13" />
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td width="200px"></td>
                                                <td valign="top">
                                                    <telerik:RadButton ID="rbStrTrainSave" runat="server" Text="Save" ValidationGroup="vgStrTraining"
                                                        AutoPostBack="false" OnClientClicked="rbStrTrainSave_OnClientClicked" TabIndex="14" ToolTip="Save">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbStrTrainCancel" runat="server" Text="Cancel" OnClientClicked="rbStrTrainCancel_OnClientClicked"
                                                        AutoPostBack="false" CausesValidation="false" TabIndex="15" ToolTip="Cancel">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                    <telerik:RadWindow ID="rwToleranceCode" runat="server" Modal="true" CenterIfModal="true" Behaviors="Move,Close" Width="420px" Height="170px"
                        VisibleStatusbar="false" OnClientClose="rwToleranceCode_OnClientClose">
                        <ContentTemplate>
                            <table id="tblToleranceCodeWindow" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <table>
                                            <tr align="center">
                                                <td align="left" valign="top" style="width: 50px">
                                                    <asp:Label ID="lblTolCode" runat="server" Width="50px" Text="Code: "></asp:Label>
                                                </td>
                                                <td id="tdToleranceCodeComboBox" runat="server" align="left" valign="top" colspan="3" style="width: 310px">
                                                    <telerik:RadComboBox ID="rcbToleranceCode" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true" TabIndex="1"
                                                        Width="300px" AutoPostBack="false" DropDownWidth="300px" HighlightTemplatedItems="true"
                                                        EnableLoadOnDemand="true" DataTextField="code" DataValueField="str_tol_cod_id" RenderMode="Classic"
                                                        ValidationGroup="vgToleranceCode" OnClientSelectedIndexChanged="rcbToleranceCode_OnClientSelectedIndexChanged"
                                                        OnClientDropDownClosed="rcbToleranceCode_OnClientDropDownClosed" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientItemsRequesting="rcbToleranceCode_OnClientItemsRequesting">
                                                        <WebServiceSettings Path="SetUpStrengthTraining.aspx" Method="GetToleranceCodes"></WebServiceSettings>
                                                        <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                           <td align="left" style="width:300px; vertical-align:top">
                                                                #= Text #
                                                            </td>                                                        
                                                        </tr>
                                                    </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblToleranceCodeMandatory" runat="server" ForeColor="Red" Text="*" SkinID="clserror"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvToleranceCode" runat="server" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbToleranceCode"
                                                        ErrorMessage="Please select code" ValidationGroup="vgToleranceCode"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr></tr>
                                            <tr align="center">
                                                <td align="left" valign="top" style="width: 50px">
                                                    <asp:Label ID="lblToleranceValue" runat="server" Width="50px" Text="Value: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 110px">
                                                    <telerik:RadNumericTextBox ID="rntbToleranceValue" runat="server" Width="90px" NumberFormat-DecimalDigits="4" TabIndex="2"
                                                        Style="text-align: right" MaxLength="7" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblTolValueMandatory" runat="server" ForeColor="Red" Text="*" SkinID="clserror"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvToleranceValue" runat="server" ForeColor="Red" Display="Dynamic" ControlToValidate="rntbToleranceValue"
                                                        ErrorMessage="Please enter value" ValidationGroup="vgToleranceCode"></asp:RequiredFieldValidator>
                                                </td>
                                                <td align="left" valign="top" style="width: 70px">
                                                    <asp:Label ID="lblSquatType" runat="server" Width="70px" Text="Squat Type: "></asp:Label>
                                                </td>
                                                <td align="left" valign="top" style="width: 100px">
                                                    <telerik:RadComboBox ID="rcbSquatType" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                                                        Width="100px" DropDownWidth="100px" EmptyMessage="Select" TabIndex="3" OnClientKeyPressing="OnClientKeyPressing"
                                                        OnClientSelectedIndexChanged="rcbSquatType_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="Normal" Value="NORMAL" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Too Close" Value="TOO_CLOSE" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td width="150px"></td>
                                                <td valign="top" align="center">
                                                    <telerik:RadButton ID="rbSaveToleranceCode" runat="server" Text="Save" AutoPostBack="false" TabIndex="4"
                                                        ValidationGroup="vgToleranceCode" ToolTip="Save" OnClientClicked="rbSaveToleranceCode_OnClientClicked">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbCancelToleranceCode" runat="server" Text="Cancel" AutoPostBack="false" TabIndex="5" CausesValidation="false"
                                                        ToolTip="Cancel" OnClientClicked="rbCancelToleranceCode_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                    <telerik:RadWindow ID="rwSportList" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, close" Width="1100px" Height="780px">
                        <ContentTemplate>
                            <fieldset style="border-style: none">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td>
                                            <fieldset style="border-style: none; width: 170px">
                                                <table>
                                                    <tr>
                                                        <td style="padding-left: 7px">
                                                            <asp:CheckBox ID="chkSelectAll" runat="server" TabIndex="16" onclick="return chkSelectAll_onclick(this)"
                                                                AutoPostBack="false" />
                                                        </td>
                                                        <td align="left" style="white-space: nowrap">
                                                            <asp:Label ID="lblSelectSport" runat="server" Text="Select All" SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </fieldset>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadListView ID="rlvSportList" runat="server" ClientDataKeyNames="sport_desc, sport_id, str_tra_id"
                                                ItemPlaceholderID="SportList" AllowMultiItemSelection="true">
                                                <ClientSettings>
                                                    <DataBinding ItemPlaceHolderID="SportList">
                                                        <LayoutTemplate>
                                                            <table>
                                                                <tbody>
                                                                    <tr id="SportList">
                                                                        <td>
                                                                        </td>
                                                                    </tr>
                                                                </tbody>
                                                            </table>
                                                        </LayoutTemplate>
                                                        <ItemTemplate>
                                                            <fieldset style="border-style:none; float:left; width:230px;">
                                                                <table style="float: left;" cellpadding="0" cellspacing="0">
                                                                    <tr >
                                                                        <td align="left" style="white-space: nowrap">
                                                                            <table cellpadding="0" cellspacing="0">
                                                                                <tr >
                                                                                    <td align="left">
                                                                                        <input type="checkbox" name="chkBox" id="chkSportList" onclick="return chkSportList_onclick(this);"></input>
                                                                                    </td>
                                                                                    <td align="left" style="white-space: nowrap">
                                                                                         #= sport_desc #
                                                                                    </td>
                                                                                    <td style="display: none">
                                                                                        #= sport_id #
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </fieldset>
                                                        </ItemTemplate>
                                                    </DataBinding>
                                                </ClientSettings>
                                            </telerik:RadListView>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <table>
                                <tr>
                                    <td valign="top" align="center" style="padding-left: 500px">
                                        <asp:ImageButton ID="imgSportListBtnSave" runat="server" TabIndex="17" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                            OnClientClick="return imgSportListBtnSave_OnClientClick(this);" />
                                        <asp:ImageButton ID="imgSportListBtnCancel" runat="server" TabIndex="18" ToolTip="Cancel"
                                            ImageUrl="~/Picture/Cancel.gif" OnClientClick="return imgSportListBtnCancel_OnClientClick(this);" />
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </telerik:RadPageView>
                <telerik:RadPageView ID="rpvSports" runat="server" Width="100%">
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblSport" runat="server" Text="Sport" Width="40px"></asp:Label>
                            </td>
                            <td align="left" style="width: 20px">
                                <telerik:RadComboBox ID="rcbSportList" runat="server" EmptyMessage="" Width="190px" TabIndex="1"
                                    DropDownWidth="250px" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequested="rcbSportsList_OnClientItemsRequested"
                                    OnClientDropDownClosed="rcbSportList_OnClientDropDownClosed" AutoPostBack="false"
                                    EnableLoadOnDemand="true" Filter="StartsWith" DataTextField="sport_desc" DataValueField="sport_id">
                                    <WebServiceSettings Path="SetUpStrengthTraining.aspx" Method="GetSportsList">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                        </tr>
                    </table>
                    <table id="tblTrainingSport" runat="server" width="100%" style="table-layout: fixed">
                        <tr>
                            <td style="width: 50%" valign="top">
                                <table width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgTrainingSport" runat="server" GridLines="None" Width="80%"
                                                AllowFilteringByColumn="true" AllowSorting="true" AutoGenerateColumns="false"
                                                AllowPaging="true" PageSize="50" PagerStyle-AlwaysVisible="true">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgTrainingSport_OnCommand" OnRowDataBound="rgTrainingSport_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                    ClientDataKeyNames="str_tra_code,description,str_tra_id,trackable_flag">
                                                    <NoRecordsTemplate>
                                                        No records to display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblTrainingSportCmdTemplate" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgTrainSportAddNewRecordButton" runat="server" ToolTip="Add / Delete Training"
                                                                        CommandName="AddRecord" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgTrainSportAddNewRecordButton_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap" width="40px;">
                                                                    <asp:LinkButton ID="lnkTrainSportAddNewRecordButton" runat="server" Text="Add / Delete Training"
                                                                        CommandName="AddRecord" ToolTip="Add / Delete Training" OnClientClick="return imgTrainSportAddNewRecordButton_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" width="84%">
                                                                    <asp:LinkButton ID="lnkTrainSportClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkTrainSportClearFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkTrainSportShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkTrainSportShowFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="1%" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgTrainSportRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgTrainSportRefreshBtn_OnClientClick (this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="code" HeaderText="Code"
                                                            SortExpression="code" UniqueName="code" FilterControlAltText="Filter code column"
                                                            FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Width="20px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                            <ItemStyle Width="20px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="training_description" HeaderText="Description"
                                                            SortExpression="training_description" UniqueName="training_description" FilterControlWidth="60%"
                                                            FilterControlAltText="Filter training_description column" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                            <HeaderStyle Width="80px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                            <ItemStyle Width="80px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="trackable_flag" FilterControlAltText="Filter trackable_flag column"
                                                            HeaderText="Trackable?" SortExpression="trackable_flag" UniqueName="trackable_flag"
                                                            AutoPostBackOnFilter="true">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkTrack" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbTrackableFlag" runat="server" Width="95%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("trackable_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbTrackableFlag_OnClientSelectedIndexChanged" Filter="StartsWith"
                                                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbTrackableflag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbTrackableFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("trackable_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("trackable_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle Width="20px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                            <ItemStyle Width="20px" HorizontalAlign="center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridTemplateColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                                <table id="tblTrainingSportRadWindow" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwTrainingSport" runat="server" Title="Trainings" Modal="true" Width="752px" Height="410px"
                                                VisibleStatusbar="false" Behaviors="Close, Move" KeepInScreenBounds="true" OnClientClose="rwTrainingSport_OnClientClose">
                                                <ContentTemplate>
                                                    <table id="tblTrainingForSport" runat="server">
                                                        <tr>
                                                            <td>
                                                                <telerik:RadGrid ID="rgTrainingForSport" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                                    Width="727px" AllowMultiRowSelection="true" AutoGenerateColumns="false">
                                                                    <ClientSettings>
                                                                        <ClientEvents OnCommand="rgTrainingForSport_OnCommand" OnRowDataBound="rgTrainingForSport_OnRowDataBound" />
                                                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                    </ClientSettings>
                                                                    <MasterTableView AllowMultiColumnSorting="true" ClientDataKeyNames="str_tra_id, sport_id, code, description, trackable_flag, sort_order">
                                                                        <Columns>
                                                                            <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                                                                <HeaderStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                            </telerik:GridClientSelectColumn>
                                                                            <telerik:GridBoundColumn DataField="code" FilterControlAltText="Filter Code column"
                                                                                HeaderText="Code" UniqueName="Code"
                                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                                HeaderText="Description" UniqueName="description"
                                                                                FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                                                AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridTemplateColumn DataField="trackable_flag" FilterControlAltText="Filter trackable_flag column"
                                                                                HeaderText="Trackable?" UniqueName="trackable_flag"
                                                                                AutoPostBackOnFilter="true">
                                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                                            </telerik:GridTemplateColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table>
                                                        <tr>
                                                            <td valign="top" align="center" style="padding-left: 340px">
                                                                <asp:ImageButton ID="imgTrainingListBtnSave" runat="server" TabIndex="2" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                                                    OnClientClick="return imgTrainingListBtnSave_OnClientClick(this);" />
                                                                <asp:ImageButton ID="imgTrainingListBtnCancel" runat="server" TabIndex="3" ToolTip="Cancel"
                                                                    ImageUrl="~/Picture/Cancel.gif" OnClientClick="return imgTrainingListBtnCancel_OnClientClick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>

                                </table>
                            </td>
                        </tr>
                    </table>
                </telerik:RadPageView>
            </telerik:RadMultiPage>

            <asp:HiddenField ID="hfStrTrain" runat="server" />
            <asp:HiddenField ID="hfToleranceLevelID" runat="server" />
            <asp:HiddenField ID="hfToleranceCodeID" runat="server" />
            <asp:HiddenField ID="hfStrTraTolID" runat="server" />
        </div>
    </form>
</body>
</html>
