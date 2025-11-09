<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsAccidents.aspx.vb"
    Inherits="Claims_ClaimsAccidents" %>

<%@ Register Src="~/Tools/ucPartyTypeSearch.ascx" TagName="ucPartyTypeSearch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAccidents" runat="server">
    <telerik:RadScriptManager ID="rsmAccidents" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpAccidents" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbAccidents" runat="server">
        <script type="text/javascript">
            var modeAccidents;
            var modeDiagnosis;
            var alertFlag = "YES";
            
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                BindEmptyAccidents();
                BindEmptyDiagnosis();
                var rgAccidents = $find("<%= rgAccidents.ClientID %>");
                rgAccidents.get_masterTableView().hideFilterItem();
                $telerik.findElement(rgAccidents.get_element(), "lnkClearFilter").style.display = "none";
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID %>");
                rgDiagnosis.get_masterTableView().hideFilterItem();
                $telerik.findElement(rgDiagnosis.get_element(), "lnkClearDiagnosisFilter").style.display = "none";
            }

            // Redirect to WelcomeScreen.aspx

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + refloc + "/WelcomeScreen.aspx";
            }

            function rgAccidents_OnGridCreated(sender, args) {
                var browserWinHeight;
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
                var decidedHt = browserWinHeight * 0.5;
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (scrollArea != null) {
                    if (decidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decidedHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find(sender.get_id()).get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find(sender.get_id()).get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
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

            function rgAccidents_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                    $find("<%= rgAccidents.ClientID%>").get_masterTableView().clearSelectedItems();
                    if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                        BindEmptyAccidents();
                    }
                    else {
                        BindRecordAccidents();
                    }
                }
                if (args.get_commandName() == "Edit") {
                    var rgAccidents = $find("<%= rgAccidents.ClientId %>").get_masterTableView();
                    var editedIndex = args.get_commandArgument();
                    document.getElementById("<%= hfSelect.ClientID %>").value = rgAccidents.get_dataItems()[editedIndex].get_dataItem()["acdt_id"];
                    modeAccidents = "AccidentsEdit";
                    rgAccidents.clearSelectedItems();
                    var acdt_date = $find("<%= rgAccidents.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["acdt_date"];
                    var AccDate = new Date(acdt_date);
                    $find("<%= rdpAccDate.ClientID %>").set_selectedDate(AccDate);
                    $find("<%= rtbAccidentsCode.ClientID %>").set_value(rgAccidents.get_dataItems()[editedIndex].get_dataItem()["acdt_code"]);
                    $find("<%= rtbDesc.ClientID %>").set_value(rgAccidents.get_dataItems()[editedIndex].get_dataItem()["description"]);
                    rgAccidents.get_dataItems()[editedIndex].set_selected(true);
                    $find("<%= rwAccidents.ClientID %>").set_title("Edit Code : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("acdt_code"));
                    document.getElementById("<%= rtbAccidentsCode.ClientID %>").readOnly = true;
                    Page_ClientValidate("vgAccidents");
                    $find("<%= rwAccidents.ClientID%>").show();
                    $find("<%= rdpAccDate.ClientID %>").get_dateInput().focus();
                }
                if (args.get_commandName() == "Delete") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    if (confirm("Are you sure you want to delete the Code - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("acdt_code"))) {
                        PageMethods.AccidentsInsUpDel("DELETE", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("acdt_id"), "", "", AccidentsInsUpDelSuccess, AccidentsInsUpDelFailure);
                    }
                }
            }

            // Binding the records for accidents grid

            function BindRecordAccidents() {
                $find("<%= ralpAccidents.ClientID %>").show("<%= tblClaimAccidents.ClientID %>");
                var masterTableView = $find("<%= rgAccidents.ClientID %>").get_masterTableView();
                if (masterTableView != null) {
                    PageMethods.GetRecordAccidents(document.getElementById("<%= hfSelPtyID.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRecordAccidentsSuccess, GetRecordAccidentsFailure);
                    return false;
                }
            }

            function GetRecordAccidentsSuccess(AccidentsList) {
                var rgAccidents = $find("<%= rgAccidents.ClientID %>").get_masterTableView();
                if (AccidentsList.length > 0) {
                    if (AccidentsList[0].ErrMsg == "SUCCESS") {
                        rgAccidents.set_virtualItemCount(AccidentsList[0].RowCount);
                        rgAccidents.set_dataSource(AccidentsList);
                        rgAccidents.clearSelectedItems();
                        rgAccidents.dataBind();
                        rgAccidents_OnGridCreated($find("<%= rgAccidents.ClientID %>"), '');
                        if (rgAccidents.get_selectedItems().length == 0)
                            rgAccidents.selectItem(rgAccidents.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(AccidentsList[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyAccidents();
                    BindEmptyDiagnosis();
                    $find("<%= ralpAccidents.ClientID %>").hide("<%= tblClaimAccidents.ClientID %>");
                    return false;
                }
                $find("<%= ralpAccidents.ClientID %>").hide("<%= tblClaimAccidents.ClientID %>");
                return false;
            }

            function GetRecordAccidentsFailure(AccidentsList) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= tblClaimAccidents.ClientID %>");
                alert(AccidentsList.get_message());
            }

            function BindEmptyAccidents() {
                var rgAccidents = $find("<%= rgAccidents.ClientID %>").get_masterTableView();
                rgAccidents.clearSelectedItems();
                rgAccidents.set_virtualItemCount(0);
                rgAccidents.set_dataSource(new Array());
                rgAccidents.dataBind();
                rgAccidents_OnGridCreated($find("<%= rgAccidents.ClientID %>"), '');
                return false;
            }

            //--------------End--------------------//

            function rgDiagnosis_OnGridCreated(sender, args) {
                var browserWinHeight;
                if (typeof (window.innerWidth) == 'number') {       //Non-IE
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {       //IE 6+
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {            //IE 4
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }
                var OtherCtrlHT = 100;
                var GridHt = (browserWinHeight - OtherCtrlHT) * 0.2;
                if (sender != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (GridHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = GridHt + "px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                if (GridHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = GridHt + "px";
                    sender.GridHeaderDiv.style.marginRight = "17px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
            }

            function rgDiagnosis_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort") {
                    var Accidents = $find("<%= rgAccidents.ClientID%>").get_masterTableView();
                    if (Accidents.get_selectedItems().length == 0) {
                        BindEmptyDiagnosis();
                    }
                    else {
                        $find("<%= rgDiagnosis.ClientID%>").get_masterTableView().clearSelectedItems();
                        BindDiagnosis();
                    }
                }
                if (args.get_commandName() == "Edit") {
                    var rgDiagnosis = $find("<%= rgDiagnosis.ClientId %>").get_masterTableView();
                    var edited = args.get_commandArgument();
                    document.getElementById("<%= hfDiag.ClientID %>").value = rgDiagnosis.get_dataItems()[edited].get_dataItem()["acc_dx_id"];
                    modeDiagnosis = "DiagnosisEdit";
                    rgDiagnosis.clearSelectedItems();
                    $telerik.findControl(document, "rcbDxCode").clearItems();
                    $telerik.findControl(document, "rcbDxCode").clearSelection();
                    rgDiagnosis.get_dataItems()[edited].set_selected(true);
                    document.getElementById("<%= hfDxID.ClientID %>").value = rgDiagnosis.get_dataItems()[edited].get_dataItem()["dx_id"];
                    document.getElementById("<%= hfIcdType.clientID %>").value = rgDiagnosis.get_dataItems()[edited].get_dataItem()["icd_type"];
                    $find("<%= rtbIcdType.ClientID %>").set_value(rgDiagnosis.get_dataItems()[edited].get_dataItem()["icd_type"]);
                    $find("<%= rtbDescription.ClientID %>").set_value(rgDiagnosis.get_dataItems()[edited].get_dataItem()["description"]);
                    $find("<%= rcbDxCode.ClientID %>").set_text(rgDiagnosis.get_dataItems()[edited].get_dataItem()["dx_code"]);
                    $find("<%= rcbDxCode.ClientID %>").set_value(rgDiagnosis.get_dataItems()[edited].get_dataItem()["dx_id"]);
                    document.getElementById("<%= rcbIcdType.ClientID %>").readOnly = true;
                    document.getElementById("tdIcdTypeComboBox").style.display = "none";
                    document.getElementById("tdIcdType").style.display = "";
                    ValidatorEnable(document.getElementById("<%= rfvIcdType.ClientID %>"), false);
                    document.getElementById("<%= rtbDescription.ClientID %>").readOnly = true;
                    $find("<%= rwDiagnosis.ClientID %>").set_title("Edit Diagnosis Code : " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_code"));
                    Page_ClientValidate("vgDiagnosis");
                    $find("<%= rwDiagnosis.ClientID%>").show();
                    $find("<%= rcbDxCode.ClientID %>").get_inputDomElement().focus();
                }
                if (args.get_commandName() == "Delete") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    if (confirm("Are you sure you want to delete the Code - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("dx_code"))) {
                        PageMethods.DiagnosisInsUpDel("DELETE", "", "", $find("<%=rgDiagnosis.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("acc_dx_id"), DiagnosisInsUpDelSuccess, DiagnosisInsUpDelFailure)
                    }
                }
            }

            // Bind Diagnosis grid

            function BindEmptyDiagnosis() {
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID %>").get_masterTableView();
                rgDiagnosis.clearSelectedItems();
                rgDiagnosis.set_dataSource(new Array());
                rgDiagnosis.dataBind();
                rgDiagnosis_OnGridCreated($find("<%= rgDiagnosis.ClientID %>"), '');
                return false;
            }

            function BindDiagnosis() {
                $find("<%= ralpAccidents.ClientID %>").show("<%= tblClaimAccidents.ClientID %>");
                var masterTableView = $find("<%= rgDiagnosis.ClientID %>").get_masterTableView();
                if ($find("<%= rgAccidents.ClientID %>").get_masterTableView().get_selectedItems().length >= 0) {
                    PageMethods.GetDiagnosis($find("<%= rgAccidents.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("acdt_id"), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetDiagnosisSuccess, GetDiagnosisFailure);
                    return false;
                }
            }

            function GetDiagnosisSuccess(result) {
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID %>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgDiagnosis.set_virtualItemCount(result[0].RowCount);
                        rgDiagnosis.set_dataSource(result);
                        rgDiagnosis.clearSelectedItems();
                        rgDiagnosis.dataBind();
                        rgDiagnosis_OnGridCreated($find("<%= rgDiagnosis.ClientID %>"), '');
                        if (rgDiagnosis.get_selectedItems().length == 0)
                            rgDiagnosis.selectItem(rgDiagnosis.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyDiagnosis();
                    $find("<%= ralpAccidents.ClientID %>").hide("<%= tblClaimAccidents.ClientID %>");
                    return false;
                }
                $find("<%= ralpAccidents.ClientID %>").hide("<%= tblClaimAccidents.ClientID %>");
                return false;
            }

            function GetDiagnosisFailure(result) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= tblClaimAccidents.ClientID %>");
                alert(result.get_message());
            }

            // --------------------End-------------------//

            function OnKeyPress(sender, args) {
                if (args.get_domEvent() != null) {
                    // when the keybord event is Enter key event             
                    if (args._keyCode == 13) {
                        $find("<%= rbtnSearch.ClientID %>").click();
                    }
                }
            }

            function FindButton_OnClientClicked(sender) {
                ucPatientInfo();
                return false;
            }

            function ucPatientInfo() {
                $find("<%= rtbSSN.ClientID %>").set_value("");
                $find("<%= rtbPatientName.ClientID %>").set_value("");
                $find("<%= rtbFirstName.ClientID %>").set_value("");
                $find("<%= rdpAcdtDate.ClientID %>").set_selectedDate(null);
                $find("<%= rwFindAndUpdate.ClientID %>").show();
                EmptyPatientGrid();
            }

            function EmptyPatientGrid() {
                $find("<%= rgFind.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgFind.ClientID %>").get_masterTableView().dataBind();
                rgFind_OnGridCreated($find("<%= rgFind.ClientID %>"), '');
                $find("<%= rwFindAndUpdate.ClientID %>").set_height(document.getElementById("<%= tblPatientInfo.ClientID %>").clientHeight + 50);
                $find("<%= rtbSSN.ClientID %>").focus();

            }

            function rcbPatientSSN_OnClientItemsRequesting(sender, args) {
                if ($find("<%= rcbPatientSSN.ClientID%>").get_text() != "") {
                    if ($find("<%= rcbPatientSSN.ClientID%>").get_text().length < 4) {
                        args.set_cancel(true);
                    }
                   
                }
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["PtyType"] = "INS";
            }

            function Accidents_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                    return false;
                }
            }

            function rgAccidents_OnRowSelected(sender, args) {
                BindDiagnosis();
            }

            function Accidents_OnClientItemsRequested(sender, args) {               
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

            function rcbPatientSSN_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbName.ClientID %>").set_value("");
                    document.getElementById("<%= hfSelPtyID.ClientID %>").value = "";
                    BindEmptyAccidents();
                    BindEmptyDiagnosis();
                }
                else {
                    document.getElementById("<%= hfSelPtyID.ClientID %>").value = sender.get_value();
                    $find("<%= rtbName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("PtyName"));
                    $find("<%= rcbPatientSSN.ClientID %>").set_text(sender.get_highlightedItem().get_attributes().getAttribute("ssn"));
                    $find("<%= rtbMemberId.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("member_id"));
                    BindRecordAccidents();
                    return false;
                }
            }

            // Accident rad window

            function rbtnSearch_OnClientClicked(sender, event) {
                BindFindGrid();
            }

            function imgPartysearch_OnClientClicked(sender) {
                $find("<%= ucPartyTypeSearch.ClientID %>" + "_rwProviderSearch").set_title('Patient');
                ucPartyTypeSearch("Accident");
                return false;
            }

            function BindFindGrid() {
                $find("<%= ralpAccidents.ClientID %>").show("<%= rgFind.ClientID %>");
                var filterCond = "";
                if ($find("<%= rtbPatientName.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND name like '" + $find("<%= rtbPatientName.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbFirstName.ClientID %>").get_value() != "") {
                    filterCond = filterCond + " AND First_Name like '" + $find("<%= rtbFirstName.ClientID %>").get_value() + "%'";
                }

                if ($find("<%= rtbSSN.ClientID %>").get_value() != "") {                   
                var rtbSSNValue = $find("<%= rtbSSN.ClientID %>").get_value().trim();

                if (rtbSSNValue.charAt(0) == "%" || rtbSSNValue.charAt(rtbSSNValue.length - 1) == "%") {
                    //If user enters % as first character, it will list out the records starts with that entered string
                    //If user enters % as last character, it will list out the records ends with that entered string
                    filterCond = filterCond + " AND ( fid_ssn like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "' OR member_id like '" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "')";
                } else {
                    //It will list out the records contains the entered string
                    filterCond = filterCond + " AND ( fid_ssn like '%" + $find("<%= rtbSSN.ClientID %>").get_value().trim() + "%' OR member_id like '%"+$find("<%= rtbSSN.ClientID %>").get_value().trim()+"%')";
                }                 
            }

                if ($find("<%= rdpAcdtDate.ClientID %>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND acdt_date = '" + $find("<%= rdpAcdtDate.ClientID %>").get_selectedDate().format("dd-MMM-yy") + "'";
                }
                wsClaims.GetAccidentList($find("<%= rgFind.ClientID %>").get_masterTableView().get_sortExpressions().toString(), filterCond, GetFindListSuccess, GetFindListFailure);
            }

            function GetFindListSuccess(FindList) {
                var rgFind = $find("<%=  rgFind.ClientID %>").get_masterTableView();
                if (FindList.length > 0) {
                    if (FindList[0].ErrMsg == "SUCCESS") {
                        rgFind.set_virtualItemCount(FindList[0].RowCount);
                        rgFind.set_dataSource(FindList);
                        rgFind.clearSelectedItems();
                        rgFind.dataBind();
                        rgFind_OnGridCreated($find("<%= rgFind.ClientID %>"), '');
                    }
                    else {
                        alert(FindList[0].ErrMsg);
                    }
                }
                else {
                    EmptyPatientGrid();
                }
                rgFind_OnGridCreated($find("<%= rgFind.ClientID %>"), '');
                $find("<%= ralpAccidents.ClientID %>").hide("<%= rgFind.ClientID %>");
                $find("<%= rwFindAndUpdate.ClientID %>").set_height(document.getElementById("<%= tblPatientInfo.ClientID %>").clientHeight + 75 + "px");
                $find("<%= rtbSSN.ClientID %>").focus();
            }

            function GetFindListFailure(result) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= rgFind.ClientID %>");
                alert("Problem in getting party list. Please contact administrator.");
            }

            // Find rad grid

            function rgFind_OnGridCreated(sender, args) {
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
                var decideHeight = 250;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 0 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
                if ($find("<%= rwFindAndUpdate.ClientID %>") != null) {
                    $find("<%= rwFindAndUpdate.ClientID %>").set_height(document.getElementById("<%= tblPatientInfo.ClientID %>").clientHeight + 75 + "px");
                }
            }

            function rgFind_OnCommand(sender, args) {
                BindFindGrid();
                args.set_cancel(true);
            }

            // Patient Rad window

            function rwFindAndUpdate_OnClientClose(sender, args) {
                $find("<%= rgFind.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgFind.ClientID %>").get_masterTableView().dataBind();
            }

            function rgFind_OnRowSelected(sender, args) {
                $find("<%= rwFindAndUpdate.ClientID %>").close();
                $find("<%= rcbPatientSSN.ClientID %>").clearSelection();
                $find("<%= rcbPatientSSN.ClientID %>").clearItems();
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = args.get_item().get_dataItem()["Pty_ID"];
                $find("<%= rcbPatientSSN.ClientID %>").set_value(args.get_item().get_dataItem()["Pty_ID"]);
                $find("<%= rcbPatientSSN.ClientID %>").set_text(args.get_item().get_dataItem()["fid_ssn"]);
                $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_dataItem()["PtyName"]);
                $find("<%= rtbMemberId.ClientID %>").set_value(args.get_item().get_dataItem()["member_id"]);
                BindRecordAccidents();
            }

            function ReturnSelectedParty(selPtyID, fid_ssn, lastName, firstName, MiddleInitial, birth_date, gender, marital_status, name, member_id) {
                document.getElementById("<%= hfSelPtyID.ClientID %>").value = selPtyID;
                $find("<%= rcbPatientSSN.ClientID %>").set_text(fid_ssn);

                if (MiddleInitial != null) {
                    $find("<%= rtbName.ClientID %>").set_value(lastName + ", " + firstName + " " + MiddleInitial);
                }
                else {
                    $find("<%= rtbName.ClientID %>").set_value(lastName + ", " + firstName);
                }
                $find("<%= rtbMemberId.ClientID %>").set_value(member_id);
                BindRecordAccidents();
            }

            // ShowFilter for rgAccidents

            function lnkShowHideFilter_OnClientClick(sender) {
                var rgAccidents = $find("<%= rgAccidents.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                        alert("Please select the Patient");
                        return false;
                    }
                    else {
                        rgAccidents.get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement(rgAccidents.get_element(), "lnkClearFilter").style.display = "";
                    }
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgAccidents.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgAccidents.get_element(), "lnkClearFilter").style.display = "none";
                    ClearFilterAccidents();
                }
                rgAccidents_OnGridCreated($find("<%= rgAccidents.ClientID %>"), '');
                return false;
            }

            function lnkClearFilter_OnClientClick(sender) {
                ClearFilterAccidents();
                return false;
            }

            function ClearFilterAccidents() {
                var rgAccidents = $find("<%= rgAccidents.ClientID %>");
                var filterRow = $telerik.$(rgAccidents.get_element()).find(".rgFilterRow");
                $telerik.findElement(filterRow[0], "acdt_code").value = "";
                $telerik.findElement(filterRow[0], "acdt_date").value = "";
                $telerik.findElement(filterRow[0], "description").value = "";
                rgAccidents.get_masterTableView().get_filterExpressions().clear();
                if (!document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                    BindRecordAccidents();
                }
                else {
                    BindEmptyAccidents();
                }
            }

            //------------------End-----------------//

            // Filter for rgDiagnosis

            function lnkShowDiagnosisFilter_OnClientClick(sender) {
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID %>");
                if (sender.innerHTML == "Show Filter") {
                    if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                        alert("Please select the Patient");
                        return false;
                    }
                    else {
                        sender.innerHTML = "Hide Filter";
                        rgDiagnosis.get_masterTableView().showFilterItem();
                        $telerik.findElement(rgDiagnosis.get_element(), "lnkClearDiagnosisFilter").style.display = "";
                    }
                }
                else {
                    sender.innerHTML = "Show Filter";
                    rgDiagnosis.get_masterTableView().hideFilterItem();
                    $telerik.findElement(rgDiagnosis.get_element(), "lnkClearDiagnosisFilter").style.display = "none";
                    ClearFilterDiagnosis();
                }
                return false;
            }

            function lnkClearDiagnosisFilter_OnClientClick(sender) {
                ClearFilterDiagnosis();
                return false;
            }

            function ClearFilterDiagnosis() {
                var rgDiagnosis = $find("<%= rgDiagnosis.ClientID %>");
                var filterRow = $telerik.$(rgDiagnosis.get_element()).find(".rgFilterRow");
                var icd_type = $telerik.findElement(filterRow[0], "icd_type");
                var dx_code = $telerik.findElement(filterRow[0], "dx_code");
                var description = $telerik.findElement(filterRow[0], "description");
                rgDiagnosis.get_masterTableView().get_filterExpressions().clear();
                if (icd_type.value != "" || dx_code.value != "" || description.value != "") {
                    var rgAccidents = $find("<%= rgAccidents.ClientID %>").get_masterTableView();
                    if (rgAccidents.get_selectedItems().length > 0) {
                        BindDiagnosis();
                    }
                    else {
                        BindEmptyDiagnosis();
                    }
                }
                icd_type.value = "";
                dx_code.value = "";
                description.value = "";
            }

            //----------------End------------------------//

            function imgRefresh_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                    alert("Please select the Patient");
                }
                else {
                    BindRecordAccidents();
                }
                return false;
            }

            function imgRefreshDiagnosis_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                    alert("Please select the Patient");
                }
                else {
                    if ($find("<%= rgAccidents.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        BindEmptyDiagnosis();
                    }
                    else {
                        BindDiagnosis();
                    }
                }
                return false;
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            //----Accidents Add window--------//

            function AddNewAccidents_OnClientClick(sender) {
                if (document.getElementById("<%= hfSelPtyID.ClientID %>").value == "") {
                    alert("Please select Patient details before enter Accident record");
                    return false;
                }
                else {
                    modeAccidents = "AccidentInsert";
                    $find("<%= rdpAccDate.ClientID %>").set_selectedDate(null);
                    $find("<%= rtbAccidentsCode.ClientID %>").set_value("");
                    document.getElementById("<%= rtbAccidentsCode.ClientID %>").readOnly = true;
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                    $find("<%= rwAccidents.ClientID %>").set_title("Add Claim Accident");
                    document.getElementById("<%= hfSelect.ClientID%>").value = "";
                    $find("<%= rwAccidents.ClientID %>").show();
                    $find("<%= rdpAccDate.ClientID %>").get_dateInput().focus();
                    return false;
                }
            }

            function rwAccidents_OnClientClose(sender, args) {
                modeAccidents = "";
                $find("<%= rwAccidents.ClientID %>").close();
            }

            // --------------End-------------//

            function AddNewDiagnosis_OnClientClick(sender) {
                if ($find('<%= rgAccidents.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                    alert("Please select Patient details before enter Diagnosis record");
                    return false;
                }
                else {
                    modeDiagnosis = "DiagnosisInsert";
                    document.getElementById("tdIcdType").style.display = "none";
                    document.getElementById("tdIcdTypeComboBox").style.display = "";
                    document.getElementById("<%= hfDxID.ClientID%>").value = "";
                    $find("<%= rcbIcdType.ClientID %>").clearSelection();
                    $find("<%= rcbDxCode.ClientID %>").clearSelection();
                    $find("<%= rcbDxCode.ClientID %>").clearItems();
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    $find("<%= rwDiagnosis.ClientID %>").set_title("Add Diagnosis Code");
                    document.getElementById("<%= hfDiag.ClientID%>").value = "";
                    $find("<%= rwDiagnosis.ClientID %>").show();
                    $find("<%= rcbIcdType.ClientID %>").get_inputDomElement().focus();
                    $find("<%= rcbIcdType.ClientID %>").findItemByValue("ICD10").select();
                    return false;
                }
            }

            function rwDiagnosis_OnClientClose(sender, args) {
                modeDiagnosis = "";
                var rcbDxCode = $find("<%= rcbDxCode.ClientID %>");
                var rcbIcdType = $find("<%= rcbIcdType.ClientID %>");
                rcbDxCode.clearSelection();
                rcbDxCode.clearItems();
                rcbIcdType.clearSelection();
                $find("<%= rwDiagnosis.ClientID %>").close();
            }

            function rcbDxCode_OnClientItemRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["match"] = sender.get_text();
                args.get_context()["IcdType"] = document.getElementById("<%= hfIcdType.ClientID%>").value;
            }

            function rcbDxCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find(sender.get_id().replace("rcbDxCode", "rtbDescription")).set_value("");
                    $find(sender.get_id().replace("rcbDxCode", "rcbDxCode")).set_value("");
                    $find(sender.get_id().replace("rcbDxCode", "rcbDxCode")).set_text("");
                    document.getElementById("<%= hfDxID.clientID%>").value = "";
                }
            }

            function rcbDxCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    var Desc = $find(sender.get_id().replace("rcbDxCode", "rtbDescription"));
                    document.getElementById("<%= hfDxID.clientID%>").value = args.get_item().get_attributes().getAttribute("dx_id");
                    if (sender.get_text() != "" && sender.get_value() != "") {
                        Desc.set_value(args.get_item().get_attributes().getAttribute("description"));
                    }
                }
            }

            function rcbIcdType_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfIcdType.clientID %>").value = sender.get_value();
                    $find("<%= rcbDxCode.ClientID %>").clearSelection();
                    $find("<%= rcbDxCode.ClientID %>").clearItems();
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                    document.getElementById("<%= hfDxID.clientID%>").value = "";
                }
            }

            function rcbIcdType_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= hfIcdType.clientID %>").value = "";
                }
            }

            function rbSaveAccidents_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgAccidents")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpAccidents.ClientID %>").show("<%= rwAccidents.ClientID %>_C");
                    var AccDate = $find("<%= rdpAccDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    var description = $find("<%= rtbDesc.ClientID %>").get_value();
                    if (modeAccidents == "AccidentsEdit") {
                        PageMethods.AccidentsInsUpDel("UPDATE", document.getElementById("<%= hfSelPtyID.ClientID %>").value, $find("<%= rgAccidents.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("acdt_id"), AccDate, description,
                                                              AccidentsInsUpDelSuccess, AccidentsInsUpDelFailure);
                    }
                    else if (modeAccidents == "AccidentInsert") {
                        PageMethods.AccidentsInsUpDel("INSERT", document.getElementById("<%= hfSelPtyID.ClientID %>").value, "", AccDate, description,
                                                              AccidentsInsUpDelSuccess, AccidentsInsUpDelFailure);
                    }
                    return false;
                }
            }

            function AccidentsInsUpDelSuccess(InsUpDelList) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= rwAccidents.ClientID %>_C");
                if (InsUpDelList.split("|")[0] == "SUCCESS") {
                    $find("<%= rwAccidents.ClientID %>").close();
                    document.getElementById("<%= hfSelect.ClientID %>").value = InsUpDelList.split("|")[1];
                    BindRecordAccidents();
                }
                else {
                    alert(InsUpDelList.split("|")[1]);
                    return false;
                }
            }

            function AccidentsInsUpDelFailure(InsUpDelList) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= rwAccidents.ClientID %>_C");
                alert(InsUpDelList.get_message());
                return false;
            }

            function rgAccidents_OnRowDataBound(sender, args) {
                if (args.get_dataItem()["acdt_id"] == document.getElementById("<%= hfSelect.ClientID %>").value) {
                    var masterTableView = sender.get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.selectItem(args.get_item().get_element());
                    document.getElementById("<%= hfSelect.ClientID %>").value = "";
                }
            }

            function rbCancelAccidents_OnClientClicked(sender, args) {
                modeAccidents = "";
                $find("<%= rwAccidents.ClientID %>").close();
            }

            function rbSaveDiagnosis_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgDiagnosis")) {
                    args.set_cancel(true);
                }
                else {
                    $find("<%= ralpAccidents.ClientID %>").show("<%= rwDiagnosis.ClientID %>_C");
                    if (modeDiagnosis == "DiagnosisEdit") {
                        PageMethods.DiagnosisInsUpDel("UPDATE", $find("<%= rgAccidents.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("acdt_id"), document.getElementById("<%= hfDxID.clientID%>").value, $find("<%=rgDiagnosis.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("acc_dx_id"), DiagnosisInsUpDelSuccess, DiagnosisInsUpDelFailure)
                    }
                    else if (modeDiagnosis == "DiagnosisInsert") {
                        PageMethods.DiagnosisInsUpDel("INSERT", $find("<%= rgAccidents.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("acdt_id"), document.getElementById("<%= hfDxID.clientID%>").value, "", DiagnosisInsUpDelSuccess, DiagnosisInsUpDelFailure)
                    }
                }
            }

            function DiagnosisInsUpDelSuccess(returnList) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= rwDiagnosis.ClientID %>_C");
                if (returnList.split("|")[0] == "SUCCESS") {
                    $find("<%= rwDiagnosis.ClientID %>").close();
                    document.getElementById("<%= hfDiag.ClientID %>").value = returnList.split("|")[1];
                    BindDiagnosis();
                }
                else {
                    alert(returnList.split("|")[1]);
                    return false;
                }
            }

            function DiagnosisInsUpDelFailure(returnList) {
                $find("<%= ralpAccidents.ClientID %>").hide("<%= rwDiagnosis.ClientID %>_C");
                alert(returnList.get_message());
                return false;
            }

            function rgDiagnosis_OnRowDataBound(sender, args) {
                if (args.get_dataItem()["acc_dx_id"] == document.getElementById("<%= hfDiag.ClientID %>").value) {
                    var masterTableView = sender.get_masterTableView();
                    masterTableView.clearSelectedItems();
                    masterTableView.selectItem(args.get_item().get_element());
                    document.getElementById("<%= hfDiag.ClientID %>").value = "";
                }
            }

            function rbCancelDiagnosis_OnClientClicked(sender, args) {
                modeDiagnosis = "";
                var rcbDxCode = $find("<%= rcbDxCode.ClientID %>");
                var rcbIcdType = $find("<%= rcbIcdType.ClientID %>");
                var rtbDescription = $find("<%= rtbDescription.ClientID %>");
                rcbDxCode.clearSelection();
                rcbDxCode.clearItems();
                rcbIcdType.clearSelection();
                $find("<%= rwDiagnosis.ClientID %>").close();
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblClaimAccidents" runat="server" width="100%">
        <tr>
            <td>
                <table runat="server" style="width: 58%">
                    <tr style="white-space: nowrap">
                        <td valign="top">
                            <asp:ImageButton ID="imgFindButton" runat="server" ToolTip="Find" ImageUrl="~/Picture/FindImage.jpg"
                                TabIndex="1" Width="18px" Height="18px" Style="margin-top: 5px" OnClientClick="return FindButton_OnClientClicked(this)" />
                        </td>
                        <td valign="middle">
                            <asp:Label ID="lblPatient" runat="server" Text="Patient"></asp:Label>
                        </td>
                        <td style="width:180px;">
                            <telerik:RadComboBox ID="rcbPatientSSN" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="2" Width="140px" EmptyMessage="" MarkFirstMatch="true"
                                Filter="StartsWith" DropDownWidth="620px" DataTextField="ssn" ChangeTextOnKeyBoardNavigation="true"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPatientSSN_OnClientItemsRequesting"
                                OnClientKeyPressing="Accidents_OnClientKeyPressing" OnClientItemsRequested="Accidents_OnClientItemsRequested"
                                OnClientDropDownClosed="rcbPatientSSN_OnClientDropDownClosed">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td align="left" style="width: 100px;">
                                                <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                </asp:Label>
                                            </td>
                                           <td align="left" style="width: 120px;">
                                                <asp:Label ID="lblMemberId" runat="server" Text="Member ID"></asp:Label>
                                            </td>
                                            <td align="left" style="width: 250px;">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                            <td align="left" style="width: 100px;">
                                                <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                </asp:Label>
                                            </td>
                                            <td align="left" style="width: 80px;">
                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td align="left" style="width: 100px; vertical-align:top">
                                                                               #= Text #
                                                                         </td>
                                                                       <td align="left" style="width: 120px; vertical-align:top">
                                                                               #= Attributes.member_id #
                                                                         </td>
                                                                             <td align="left" style="width: 250px;vertical-align:top">
                                                                                   #= Attributes.PtyName #     
                                                                                  </td>
                                                                                 <td align="left" style="width: 100px;vertical-align:top">
                                                                                    #= Attributes.birth_date #     
                                                                                  </td>
                                                                                    <td align="center" style="width: 80px;vertical-align:top">
                                                                                    #= Attributes.gender #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsClaims.asmx" Method="GetrcbPatientSSN">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <asp:ImageButton ID="ibPartySearch" runat="server" ToolTip="Find" ImageUrl="~/Picture/FindImage.jpg"
                                TabIndex="4" Width="18px" Height="18px" Style="margin-top: 5px" OnClientClick="return imgPartysearch_OnClientClicked(this)" />
                        </td>
                        <td valign="middle">
                            <asp:Label ID="lblPatientName" runat="server" Text="Name"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox ID="rtbName" runat="server" TabIndex="5" ReadOnly="true" Width="350px"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td valign="middle">
                            <asp:Label ID="lblMemberId" runat="server" Text="Member ID"></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox ID="rtbMemberId" runat="server" TabIndex="6" ReadOnly="true" Width="115px"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgAccidents" runat="server" GroupPanelPosition="Top" AllowSorting="True"
                    AllowPaging="true" TabIndex="6" Width="100%" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                    AllowFilteringByColumn="true" PagerStyle-AlwaysVisible="true" PageSize="10">
                    <ValidationSettings ValidationGroup="vgAccidents" />
                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="false">
                        <ClientEvents OnGridCreated="rgAccidents_OnGridCreated" OnCommand="rgAccidents_OnCommand"
                            OnRowSelected="rgAccidents_OnRowSelected" OnRowDataBound="rgAccidents_OnRowDataBound" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="True" Width="100%"
                        CommandItemDisplay="Top" ClientDataKeyNames="acdt_id,acdt_code,acdt_date,description">
                        <CommandItemTemplate>
                            <table id="tblCommandReceipts" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Accident Record" OnClientClick="return AddNewAccidents_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lbAddNewRecordButton" runat="server" Text="Add Accident Record"
                                            SkinID="NoBold" OnClientClick="return AddNewAccidents_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap;" width="70px">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 63px; white-space: nowrap">
                                        <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 25px; white-space: nowrap">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="30px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridBoundColumn DataField="acdt_code" FilterControlAltText="Filter acdt_code column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Code"
                                FilterControlWidth="50%" SortExpression="acdt_code" UniqueName="acdt_code">
                                <HeaderStyle Width="90px" HorizontalAlign="Center" />
                                <ItemStyle Width="90px" HorizontalAlign="Right" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridDateTimeColumn DataField="acdt_date" DataType="System.DateTime" FilterControlAltText="Filter acdt_date column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Accident Date"
                                FilterControlWidth="60%" SortExpression="acdt_date" UniqueName="acdt_date" DataFormatString="{0:MM-dd-yyyy}"
                                PickerType="none" FilterDateFormat="MM-dd-yyyy">
                                <HeaderStyle Width="110px" HorizontalAlign="Center" />
                                <ItemStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridDateTimeColumn>
                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                FilterControlWidth="60%" SortExpression="description" UniqueName="description">
                                <HeaderStyle Width="650px" HorizontalAlign="Center" />
                                <ItemStyle Width="650px" HorizontalAlign="Left" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                UniqueName="DeleteCommandColumn" Text="Delete">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="False" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="False" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfSelect" runat="server" />
                <asp:HiddenField ID="hfDiag" runat="server" />
                <asp:HiddenField ID="hfSelPtyID" runat="server" />
                <asp:HiddenField ID="hfIcdType" runat="server" />
                <asp:HiddenField ID="hfDxID" runat="server" />
                <uc:ucPartyTypeSearch ID="ucPartyTypeSearch" runat="server"></uc:ucPartyTypeSearch>
            </td>
        </tr>
        <tr>
            <td colspan="6">
                <telerik:RadGrid ID="rgDiagnosis" runat="server" AllowSorting="true" AllowFilteringByColumn="true"
                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" HeaderStyle-Font-Bold="true">
                    <ValidationSettings ValidationGroup="vgDiagnosis" />
                    <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                        <ClientEvents OnGridCreated="rgDiagnosis_OnGridCreated" OnCommand="rgDiagnosis_OnCommand"
                            OnRowDataBound="rgDiagnosis_OnRowDataBound" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" Width="100%"
                        AllowMultiColumnSorting="True" ClientDataKeyNames="dx_id,acc_dx_id,icd_type,description,dx_code">
                        <CommandItemTemplate>
                            <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px">
                                        <asp:ImageButton ID="AddNewBtn" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            ToolTip="Add Diagnosis Code" CommandName="InitInsert" OnClientClick="return AddNewDiagnosis_OnClientClick(this);" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Diagnosis Code"
                                            OnClientClick="return AddNewDiagnosis_OnClientClick(this);"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="70px">
                                        <asp:LinkButton ID="lnkClearDiagnosisFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                            OnClientClick="return lnkClearDiagnosisFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 63px">
                                        <asp:LinkButton ID="lnkShowDiagnosisFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                            OnClientClick="return lnkShowDiagnosisFilter_OnClientClick(this);">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="width: 25px; white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefreshDiagnosis" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefreshDiagnosis_OnClientClick(this)" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="20px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="20px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridBoundColumn DataField="icd_type" FilterControlAltText="Filter icd_type column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Icd Type"
                                DataType="System.String" FilterControlWidth="60%" SortExpression="icd_type" UniqueName="icd_type">
                                <HeaderStyle Wrap="False" Font-Bold="True" Width="60px" HorizontalAlign="Center" />
                                <ItemStyle Wrap="False" Width="60px" HorizontalAlign="left" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="dx_code" FilterControlAltText="Filter dx_code column"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Code"
                                FilterControlWidth="60%" SortExpression="dx_code" UniqueName="dx_code">
                                <HeaderStyle Width="130px" HorizontalAlign="Center" VerticalAlign="Top" />
                                <ItemStyle Width="130px" HorizontalAlign="Left" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                HeaderText="Description" AutoPostBackOnFilter="true" SortExpression="description"
                                CurrentFilterFunction="StartsWith" UniqueName="description" AllowSorting="true"
                                FilterControlWidth="60%">
                                <HeaderStyle HorizontalAlign="Center" Width="500px" VerticalAlign="Top" Font-Bold="true" />
                                <ItemStyle HorizontalAlign="Left" Width="500px" VerticalAlign="Top" />
                            </telerik:GridBoundColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                UniqueName="DeleteCommandColumn" Text="Delete">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="False" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" Wrap="False" />
                            </telerik:GridButtonColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
            </td>
        </tr>
    </table>
    <table id="tblAddAcidents" runat="server" width="100%" style="display: none;">
        <tr>
            <td>
                <telerik:RadWindow ID="rwAccidents" runat="server" Behaviors="Move, Close" Width="620px"
                    Height="290px" OnClientClose="rwAccidents_OnClientClose" VisibleStatusbar="false"
                    Modal="true">
                    <ContentTemplate>
                        <table width="100%" style="height:80%;">
                            <tr>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblAccidentscode" runat="server" Text="Code: "></asp:Label>
                                </td>
                                <td align="left" valign="top" style="width: 200px">
                                    <telerik:RadTextBox ID="rtbAccidentsCode" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="80px">
                                    </telerik:RadTextBox>
                                    <td align="left" valign="top">
                                        <asp:Label ID="lblAccData" runat="server" Text="Accident Date: "></asp:Label>
                                    </td>
                                    <td align="left" valign="top" id="tdAccDate" style="height:35px">
                                        <telerik:RadDatePicker ID="rdpAccDate" runat="server" Width="100px">
                                            <DateInput ID="diAccident" TabIndex="1" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblRAccDate" runat="server" Text="*" ForeColor="Red" />
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAccDate" runat="server" ControlToValidate="rdpAccDate"
                                            ValidationGroup="vgAccidents" Display="Dynamic" ErrorMessage="Please enter Accident Date"
                                            ForeColor="Red" Font-Size="Smaller"></asp:RequiredFieldValidator>
                                    </td>
                            </tr>
                            <tr>
                                <td align="left" valign="top" >
                                    <asp:Label ID="lblDesc" runat="server" Text="Description: "></asp:Label>
                                </td>
                                <td align="left" valign="top" colspan="3">
                                    <telerik:RadTextBox ID="rtbDesc" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                         TabIndex="2" TextMode="MultiLine"
                                        Width="485px" Style="text-transform: uppercase;" MaxLength="512" Height="140px">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblRDesc" runat="server" Text="*" ForeColor="Red" />
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                        ValidationGroup="vgAccidents" Display="Dynamic" ErrorMessage="Please enter Description"
                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                        </table>
                        <table align="center">
                            <tr align="center">
                                <td colspan="4" align="center" valign="top">
                                    <telerik:RadButton ID="rbSaveAccidents" runat="server" Text="Save" TabIndex="3" Width="100px"
                                        CausesValidation="true" ValidationGroup="vgAccidents" ToolTip="Save" AutoPostBack="false"
                                        OnClientClicking="rbSaveAccidents_OnClientClicking">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancelAccidents" runat="server" Text="Cancel" ToolTip="Cancel"
                                        Width="100px" AutoPostBack="false" OnClientClicked="rbCancelAccidents_OnClientClicked"
                                        TabIndex="4">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
    <table id="tblDiagnosis" runat="server" width="100%" style="display: none;">
        <tr>
            <td>
                <telerik:RadWindow ID="rwDiagnosis" runat="server" Behaviors="Move, Close" Width="530px"
                    Height="170px" OnClientClose="rwDiagnosis_OnClientClose" VisibleStatusbar="false"
                    Modal="true">
                    <ContentTemplate>
                        <table width="100%">
                            <tr>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblicd" runat="server" Text="Icd Type: "></asp:Label>
                                </td>
                                <td align="left" valign="top" id="tdIcdType">
                                    <telerik:RadTextBox ID="rtbIcdType" runat="server" ReadOnly="true" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);" />
                                </td>
                                <td align="left" valign="top" id="tdIcdTypeComboBox">
                                    <telerik:RadComboBox ID="rcbIcdType" TabIndex="1" runat="server" Width="100px" AutoPostBack="false"
                                        HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbIcdType_OnClientSelectedIndexChanged"
                                        OnClientDropDownClosed="rcbIcdType_OnClientDropDownClosed">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="ICD10" Value="ICD10" Selected="true" />
                                            <telerik:RadComboBoxItem runat="server" Text="ICD09" Value="ICD09" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvIcdType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvIcdType" runat="server" ControlToValidate="rcbIcdType"
                                        Font-Size="Smaller" ErrorMessage="Please select Icd Type" ForeColor="Red" ValidationGroup="vgDiagnosis"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </td>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblcode" runat="server" Text="Code: "></asp:Label>
                                </td>
                                <td align="left" valign="top" id="tbcode">
                                    <telerik:RadComboBox ID="rcbDxCode" runat="server" EnableLoadOnDemand="true" Height="200px"
                                        AutoPostBack="false" MarkFirstMatch="true" DropDownWidth="300px" HighlightTemplatedItems="true"
                                        EmptyMessage="Select" AppendDataBoundItems="true" Filter="StartsWith" TabIndex="2"
                                        DataTextField="dx_code" DataValueField="dx_id" Width="150px" MaxLength="10" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientItemsRequesting="rcbDxCode_OnClientItemRequesting" OnClientItemsRequested="Accidents_OnClientItemsRequested"
                                        OnClientKeyPressing="Accidents_OnClientKeyPressing" OnClientDropDownClosed="rcbDxCode_OnClientDropDownClosed"
                                        OnClientSelectedIndexChanged="rcbDxCode_OnClientSelectedIndexChanged">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px; white-space: nowrap">
                                                        <asp:Label ID="lblCode" runat="server" Text="Code">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 300px; white-space: nowrap">
                                                        <asp:Label ID="lblDes" runat="server" Text="Description">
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
                                                                             <td align="left" style="width: 300px;" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsClaims.asmx" Method="GetDiagnosisForPrecerts">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvDignosiscode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                    <asp:RequiredFieldValidator ID="rfvDiagnosiscode" runat="server" ControlToValidate="rcbDxCode"
                                        Font-Size="Smaller" ErrorMessage="Please select Diagnosis code" ForeColor="Red"
                                        ValidationGroup="vgDiagnosis" Display="Dynamic"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                            <tr>
                                <td align="left" valign="top">
                                    <asp:Label ID="lbldescription" runat="server" Text="Description :"></asp:Label>
                                </td>
                                <td align="left" valign="top" colspan="3">
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);" TextMode="MultiLine" Width="300px" ReadOnly="true"
                                        MaxLength="255" />
                                </td>
                            </tr>
                        </table>
                        <table align="center">
                            <tr align="center">
                                <td colspan="4" align="center" valign="top">
                                    <telerik:RadButton ID="rbSaveDiagnosis" runat="server" Text="Save" Width="100px"
                                        CausesValidation="true" ValidationGroup="vgDiagnosis" ToolTip="Save" AutoPostBack="false"
                                        OnClientClicking="rbSaveDiagnosis_OnClientClicking" TabIndex="3">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbCancelDiagnosis" runat="server" Text="Cancel" ToolTip="Cancel"
                                        Width="100px" AutoPostBack="false" OnClientClicked="rbCancelDiagnosis_OnClientClicked"
                                        TabIndex="4">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
            </td>
        </tr>
    </table>
    <telerik:RadWindow ID="rwFindAndUpdate" runat="server" AutoSize="true" Modal="true"
        OnClientClose="rwFindAndUpdate_OnClientClose" Behaviors="Close,Move" VisibleStatusbar="false"
        Title="Accident" Width="750px">
        <ContentTemplate>
            <table id="tblPatientInfo" runat="server" table-layout="fixed" width="100%">
                <tr>
                    <td>
                        <asp:Label ID="lblSSN" runat="server" Text="SSN/Member ID"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbSSN" runat="server" TabIndex="1" ClientEvents-OnKeyPress="OnKeyPress"
                            Width="145px">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblAcdtDate" runat="server" Text="Accident Date"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadDatePicker ID="rdpAcdtDate" runat="server" Width="100px">
                            <DateInput ID="diAcdtDate" TabIndex="2" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                runat="server" ClientEvents-OnKeyPress="OnKeyPress">
                            </DateInput>
                        </telerik:RadDatePicker>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                    </td>
                    <td style="white-space: nowrap">
                        <telerik:RadTextBox ID="rtbPatientName" runat="server" TabIndex="3" ClientEvents-OnKeyPress="OnKeyPress"
                            Width="145px">
                        </telerik:RadTextBox>
                    </td>
                    <td>
                        <asp:Label ID="lblFirstName" Text="First Name" runat="server"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbFirstName" runat="server" TabIndex="4" ClientEvents-OnKeyPress="OnKeyPress"
                            Width="150px">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td align="center" colspan="4">
                        <telerik:RadButton ID="rbtnSearch" Text="Search" runat="server" AutoPostBack="false"
                            OnClientClicked="rbtnSearch_OnClientClicked" TabIndex="5">
                        </telerik:RadButton>
                        <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td colspan="4">
                        <telerik:RadGrid ID="rgFind" runat="server" AllowSorting="true" Width="800px">
                            <ClientSettings Selecting-AllowRowSelect="true">
                                <ClientEvents OnGridCreated="rgFind_OnGridCreated" OnCommand="rgFind_OnCommand" OnRowSelected="rgFind_OnRowSelected" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            </ClientSettings>
                            <PagerStyle Mode="NumericPages" AlwaysVisible="true" PageSizes="10" />
                            <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                AllowMultiColumnSorting="true">
                                <NoRecordsTemplate>
                                    <center>
                                        No records to display.</center>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                    </telerik:GridClientSelectColumn>
                                    <telerik:GridBoundColumn HeaderText="SSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Member ID" DataField="member_id" SortExpression="member_id" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="95px" ItemStyle-Width="80px"></telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Date" DataField="acdt_date" SortExpression="acdt_date"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" DataFormatString="{0:d}" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="name"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="140px" ItemStyle-Width="140px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="First Name" DataField="First_Name" SortExpression="First_Name"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="140px" ItemStyle-Width="140px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Code" DataField="acdt_code" SortExpression="acdt_code"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-HorizontalAlign="Right" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                        ItemStyle-Width="80px">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Description" DataField="description" SortExpression="description"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-Wrap="false" HeaderStyle-Width="200px" ItemStyle-Width="200px">
                                    </telerik:GridBoundColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
