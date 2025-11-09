<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CardPrint.aspx.vb" Inherits="Cards_CardPrint" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucCardPrint.ascx" TagName="ucCardPrint" TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .SmallCheckbox input
        {
            width: 18px;
            height: 10px;
        }
    </style>
</head>
<body>
    <form id="frmCardPrint" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCardPrint" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCardPrint" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCardPrint" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCardPrint">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCardPrint" LoadingPanelID="ralpCardPrint" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCardPrint" runat="server">
            <script type="text/javascript" language="javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    if (document.getElementById("<%= hfCrdBatId.ClientID %>").value == "") {
                        ucCardPrint();
                    }
                    if ($telerik.findElement($find("<%= rgCardTxns.ClientID%>").get_element(), "lnkShowHideFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgCardTxns.ClientID%>").get_element(), "lnkShowHideFilter").click();
                        BindrgEmptyTxns();
                    }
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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

                function imgFindCards_OnClientClick(sender) {
                    ucCardPrint();
                    return false;
                }

                function ucCardPrintReturn(CRD_BAT_ID) {
                    document.getElementById("<%= hfCrdBatId.ClientID %>").value = CRD_BAT_ID;
                    $find("<%= ralpCardPrint.ClientID%>").show("<%= tblCardPrint.ClientID%>");
                    PageMethods.CardsPrint(document.getElementById("<%= hfCrdBatId.ClientID %>").value, CardsPrintSuccess, CardsPrintFailure);
                    return false;
                }

                function CardsPrintSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%= rtbBatch.ClientID%>").set_value(result[0].crd_bat_id);
                            $find("<%= rtbDescription.ClientID%>").set_value(result[0].description);
                            $find("<%= rtbStatus.ClientID%>").set_value(result[0].status);
                            $find("<%= rtbCreatedBy.ClientID%>").set_value(result[0].created_by);
                            $find("<%= rtbLastUpdatedBy.ClientID%>").set_value(result[0].last_updated_by);
                            $find("<%= rtbLastActionTime.ClientID%>").set_value(result[0].action_time);
                            if ($find("<%= rtbStatus.ClientID%>").get_value() == "Processed") {
                                $find("<%= rgCardTxns.ClientID%>").get_masterTableView().hideColumn(0);
                                $find("<%= rgCardTxns.ClientID%>").get_masterTableView().hideColumn(17);
                            }
                            else {
                                $find("<%= rgCardTxns.ClientID%>").get_masterTableView().showColumn(0);
                                $find("<%= rgCardTxns.ClientID%>").get_masterTableView().showColumn(17);
                            }
                            BindrgTxns();
                        }
                        else {
                            alert(result[0].ErrMsg);
                            Clear();
                            $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                        }
                    }
                    else {
                        Clear();
                        alert("No data exists for the row or column");
                        $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                    }
                }

                function CardsPrintFailure(result) {
                    alert(result.get_message());
                    Clear();
                    $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                }

                function rgCardTxns_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    }
                    else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    }
                    else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = decidedHt * 0.69;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgCardTxns.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgCardTxns.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgCardTxns.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgCardTxns.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindrgEmptyTxns() {
                    var rgCardTxns = $find("<%= rgCardTxns.ClientID%>").get_masterTableView();
                    rgCardTxns.clearSelectedItems();
                    rgCardTxns.set_virtualItemCount(0);
                    rgCardTxns.set_dataSource(new Array());
                    rgCardTxns.dataBind();
                    rgCardTxns_OnGridCreated($find("<%= rgCardTxns.ClientID%>"), '');
                }

                function rgCardTxns_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page") {
                        $find("<%= ralpCardPrint.ClientID%>").show("<%= tblCardPrint.ClientID%>");
                        $find("<%= rgCardTxns.ClientID%>").get_masterTableView().clearSelectedItems();
                        if (document.getElementById("<%=rtbBatch.ClientID%>").value != "")
                            BindrgTxns();
                        else
                            alert("Please select card batch Id");
                             $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfCrdTxnId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("crd_txn_id");                     

                        var rcbGrpEmploy = $find("<%= rcbGrpEmploy.ClientID%>");
                        var grp_emp_address = rcbGrpEmploy.findItemByValue(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_emp_address"));
                        grp_emp_address.select();
                        rcbGrpEmploy.commitChanges();

                        $find("<%= rwCards.ClientID %>").show();
                        $find("<%= rwCards.ClientID %>").set_title("Edit Card Txns: " + $find("<%=rgCardTxns.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("grp_num"));                        
                    }
                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Card Txns - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_num") + "?")) {                            
                            PageMethods.EditCards(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("crd_txn_id"), "", "DELETE", EditCardsSuccess, EditCardsFailure);
                        }
                    }
                }

                function rgCardTxns_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfCrdTxnId.ClientID%>").value == args.get_item().get_dataItem().crd_txn_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfCrdTxnId.ClientID%>").value = "";
                    }
                    var has_comments = args.get_dataItem()["has_comments"];
                    var cbHasComments = args.get_item().findElement("cbHasComments");
                    if (cbHasComments != null) {
                        if (has_comments == "Y")
                            cbHasComments.checked = true;
                        else
                            cbHasComments.checked = false;
                    }
                    var lblLocation = args.get_item().findElement("lblLocation");
                    if (args.get_dataItem()["ReportingLocation"] != null) {
                        lblLocation.innerHTML = args.get_dataItem()["ReportingLocation"];
                    }
                    else {
                        lblLocation.innerHTML = "";
                    }                    
                }
               
                function BindrgTxns() {
                    PageMethods.GetTxns(document.getElementById("<%= hfCrdBatId.ClientID %>").value, $find("<%= rgCardTxns.ClientID%>").get_masterTableView().get_currentPageIndex(),
                                        $find("<%= rgCardTxns.ClientID %>").get_masterTableView().get_pageSize(), $find("<%= rgCardTxns.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                        $find("<%= rgCardTxns.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetTxnsSuccess, GetTxnsFailure);
                }

                function GetTxnsSuccess(Txnres) {
                    var rgCardTxns = $find("<%= rgCardTxns.ClientID%>").get_masterTableView();
                    if (Txnres.length > 0) {
                        if (Txnres[0].ErrMsg == "SUCCESS") {
                            rgCardTxns.set_virtualItemCount(Txnres[0].RowCount);
                            rgCardTxns.set_dataSource(Txnres);
                            rgCardTxns.clearSelectedItems();
                            rgCardTxns.dataBind();
                            rgCardTxns_OnGridCreated($find("<%= rgCardTxns.ClientID%>"), '');
                            if (rgCardTxns.get_selectedItems().length == 0)
                                rgCardTxns.selectItem(rgCardTxns.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(Txnres[0].ErrMsg);
                        }
                    }
                    else {
                        BindrgEmptyTxns();
                        $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                        return false;
                    }
                    $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                }

                function GetTxnsFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                }

                function lnkShowHideFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgCardTxns.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgCardTxns.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        rgCardTxns_OnGridCreated($find("<%= rgCardTxns.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgCardTxns.CLientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCardTxns.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        rgCardTxns_OnGridCreated($find("<%= rgCardTxns.ClientID%>"), '');
                        ClearFilter();
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender, args) {
                    ClearFilter();
                    $find("<%= ralpCardPrint.ClientID%>").show("<%= tblCardPrint.ClientID%>");
                    return false;
                }

                function ClearFilter() {
                    var rgCardTxns = $find("<%= rgCardTxns.ClientID%>");
                    var filterRow = $telerik.$(rgCardTxns.get_element()).find(".rgFilterRow");
                    var grp_num = $telerik.findElement(filterRow[0], "grp_num");
                    var pln_num = $telerik.findElement(filterRow[0], "pln_num");
                    var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var member_id = $telerik.findElement(filterRow[0], "member_id");
                    var dep_id = $telerik.findElement(filterRow[0], "dep_id");
                    var name = $telerik.findElement(filterRow[0], "name");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");                    
                    var pty_num = $telerik.findElement(filterRow[0], "pty_num");
                    var card_eff_date = $telerik.findElement(filterRow[0], "card_eff_date");
                    var rcbGrpEmp = $telerik.findControl(filterRow[0], "rcbGrpEmp");
                    var last_name = $telerik.findElement(filterRow[0], "last_name");
                    var fname = $telerik.findElement(filterRow[0], "fname");
                    var rcbTxnSource = $telerik.findControl(filterRow[0], "rcbTxnSource");
                    var comments = $telerik.findElement(filterRow[0], "comments");

                    rgCardTxns.get_masterTableView().get_filterExpressions().clear();

                    if (grp_num.value != "" || pln_num.value != "" || fid_ssn.value != "" || member_id.value != "" || dep_id.value != "" || name.value != "" || first_name.value != "" ||
                         pty_num.value != "" || card_eff_date.value != "" || rcbGrpEmp.get_value() != "All" || last_name.value != "" ||
                        fname.value != "" || rcbTxnSource.get_value() != "All" || comments.value != "") {
                        BindrgTxns();
                    }
                    grp_num.value = "";
                    pln_num.value = "";
                    fid_ssn.value = "";
                    member_id.value = "";
                    dep_id.value = "";
                    name.value = "";
                    first_name.value = "";                    
                    pty_num.value = "";
                    card_eff_date.value = "";
                    if (rcbGrpEmp.get_value() != "All") {
                        rcbGrpEmp.findItemByText("All").select();
                    }
                    last_name.value = "";
                    fname.value = "";
                    if (rcbTxnSource.get_value() != "All") {
                        rcbTxnSource.findItemByText("All").select();
                    }
                    comments.value = "";
                    $find("<%= ralpCardPrint.ClientID%>").hide("<%= tblCardPrint.ClientID%>");
                }

                function imgRefresh_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCrdBatId.ClientID %>").value != "") {
                        $find("<%= ralpCardPrint.ClientID%>").show("<%= tblCardPrint.ClientID%>");
                        BindrgTxns();
                        return false;
                    }
                }

                function rcbGrpEmp_OnClientKeyPress(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rbCardSave_OnClientClicked(sender, args) {                  
                    var rcbGrpEmploy = $find("<%= rcbGrpEmploy.ClientID%>").get_value();
                    PageMethods.EditCards(document.getElementById("<%= hfCrdTxnId.ClientID%>").value, rcbGrpEmploy, "UPDATE", EditCardsSuccess, EditCardsFailure);                    
                }

                function EditCardsSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwCards.ClientID %>").close();
                        document.getElementById("<%= hfCrdTxnId.ClientID%>").value = result.split("|")[0];
                        $find("<%= ralpCardPrint.ClientID%>").show("<%= tblCardPrint.ClientID%>");
                        BindrgTxns();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function EditCardsFailure(result) {
                    alert(result.get_message());
                }

                function rbCardCancel_OnClientClicked(sender, args) {
                    $find("<%= rwCards.ClientID%>").close();
                }

                function rbPrintCards_OnClientClicking(sender, args) {
                    var Status = $find("rtbStatus").get_value();
                    if ($find("<%= rgCardTxns.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Atleast One Card Txn is needed to Print/Preview");
                        args.set_cancel(true);
                    }

                    if (Status == "Processed") {
                        alert("Card Batch Is Already Printed.")
                        sender.set_autoPostBack(false);
                        Clear();
                    }                   
                }

                function Clear() {
                    document.getElementById("<%= hfCrdBatId.ClientID %>").value = "";
                    $find("<%= rtbBatch.ClientID%>").set_value("");
                    $find("<%= rtbDescription.ClientID%>").set_value("");
                    $find("<%= rtbCreatedBy.ClientID%>").set_value("");
                    $find("<%= rtbLastActionTime.ClientID%>").set_value("");
                    $find("<%= rtbLastUpdatedBy.ClientID%>").set_value("");
                    $find("<%= rtbStatus.ClientID%>").set_value("New");
                    BindrgEmptyTxns();
                    if (document.getElementById("<%= hfCrdBatId.ClientID %>").value == "") {
                        ucCardPrint();
                    }
                }

                function rbPreviewCards_OnClientClicking(sender, args) {                   
                    if ($find("<%= rgCardTxns.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Atleast One Card Txn is needed to Print/Preview");
                        args.set_cancel(true);
                    }
                }

                // Added by M.Ushanandhini on (11-15-2016) To generate the Report --Begin
                var count, index, btnid;
                function rbPrintCards_OnClientClicked(sender, args) {
                    var CrdTxnID = "";
                    var CardTxns = $find("<%= rgCardTxns.ClientID %>").get_masterTableView();
                    count = CardTxns.get_dataItems().length;
                    btnid = sender.get_id();
                    if ($find("rtbStatus").get_value() == "New") {
                        if (count > 0) {
                            $find("<%=ralpCardPrint .ClientID %>").show("<%= tblCardPrint.ClientID %>");
                            for (index = 0; index < count; index++) {
                                if (CrdTxnID == "")
                                    CrdTxnID = CardTxns.get_dataItems()[index].getDataKeyValue("crd_txn_id");
                                else
                                    CrdTxnID = CrdTxnID + "," + CardTxns.get_dataItems()[index].getDataKeyValue("crd_txn_id");
                            }
                            PageMethods.pop_rep_loc_code(CrdTxnID, pop_rep_loc_code_Success, pop_rep_loc_code_Failure);
                        }
                    }

                    else {
                        if (btnid == "rbPreviewCards") {
                            $find("<%=ralpCardPrint .ClientID %>").show("<%= tblCardPrint.ClientID %>");
                            CallReport("Y");
                        }
                    }
                    return false;
                }

                function pop_rep_loc_code_Success(repmsg) {
                    if (repmsg.split("|")[0] == "ERROR") {
                        $find('<%= ralpCardPrint.ClientID %>').hide('<%= tblCardPrint.ClientID %>');
                        alert(repmsg.split("|")[1]);
                        Clear();
                        return false;
                    }
                    else if (repmsg.split("|")[0] == "SUCCESS") {
                        PageMethods.pop_card_template(repmsg.split("|")[1], pop_card_template_Success, pop_rep_loc_code_Failure);
                    }
                    return false;
                }

                function pop_card_template_Success(repmsg) {
                    if (repmsg.split("|")[0] == "ERROR") {
                        $find('<%= ralpCardPrint.ClientID %>').hide('<%= tblCardPrint.ClientID %>');
                        alert(repmsg.split("|")[1]);
                        Clear();
                        return false;
                    }
                    else if (repmsg.split("|")[0] == "SUCCESS") {
                        if (btnid == "rbPrintCards") {
                            PageMethods.UpdateStatus(document.getElementById("hfCrdBatId").value, UpdateStatusSuccess, pop_rep_loc_code_Failure);
                        }
                        else if (btnid == "rbPreviewCards") {
                            CallReport("Y");
                        }
                    }
                }

                function pop_rep_loc_code_Failure(repmsg) {
                    $find("<%= ralpCardPrint.ClientID %>").hide("<%= tblCardPrint.ClientID %>");
                    alert(repmsg.get_message());
                }

                function UpdateStatusSuccess(repmsg) {
                    if (repmsg.split("|")[0] == "ERROR") {
                        $find('<%= ralpCardPrint.ClientID %>').hide('<%= tblCardPrint.ClientID %>');
                        alert(repmsg.split("|")[1]);
                        Clear();
                    }
                    else {
                        CallReport("N");
                    }
                }

                function CallReport(prevflag) {
                    var ParamList = "+P_CRD_BAT_ID=" + document.getElementById("hfCrdBatId").value + "+P_PREVIEW_FLAG=" + prevflag;
                    var trdxparam = ParamList + "+P_LOGO_PATH=" + document.getElementById("<%= hfLogoPath.ClientID %>").value + "+P_EMP_PTY_ID=" + "+P_GRP_ID=" + "+P_PLN_ID=";              
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCardPrintReport(trdxparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("card_print", "PDF", ParamList,  RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("card_print", "PDF", ParamList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                            PageMethods.RunCardPrintReport(trdxparam, RunReportSuccess, RunReportFailure);
                            }

                        }
                    }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpCardPrint.ClientID %>").hide("<%= tblCardPrint.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCardPrint.ClientID %>").hide("<%= tblCardPrint.ClientID %>");
                    alert(retval.get_message());
                }

                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }

                //End
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCardPrint" runat="server" width="100%">
            <tr>
                <td>
                    <uc:ucCardPrint ID="ucCardPrint" runat="server" />
                    <asp:HiddenField ID="hfCrdBatId" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <fieldset>
                        <table width="95%">
                            <tr>
                                <td style="width: 22px;">
                                    <asp:ImageButton ID="imgFindCards" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                        Width="18px" ToolTip="Find" OnClientClick=" return imgFindCards_OnClientClick(this);" />&nbsp;
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblBatch" runat="server" Text="Batch"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbBatch" runat="server" Width="150px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Right">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="190px" ReadOnly="true">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbStatus" runat="server" Width="180px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        Text="New" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                </td>
                                <td valign="top" width="70px">
                                    <asp:Label ID="lblCreatedBy" runat="server" Text="Created By"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbCreatedBy" runat="server" Width="150px" ReadOnly="true"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top" style="width: 100px;">
                                    <asp:Label ID="lblLastUpdatedby" runat="server" Text="Last Updated By"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbLastUpdatedBy" runat="server" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td valign="top" style="width: 100px;">
                                    <asp:Label ID="lblLastActionTime" runat="server" Text="Last Action Time"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbLastActionTime" runat="server" Width="180px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Center">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </fieldset>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="100%" style="table-layout: fixed">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgCardTxns" runat="server" GridLines="None" AllowSorting="true"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%" AllowFilteringByColumn="true"
                                    AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="50" PagerStyle-Mode="NumericPages">
                                    <ValidationSettings ValidationGroup="valTransactions" />
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="6"></Scrolling>
                                        <ClientEvents OnGridCreated="rgCardTxns_OnGridCreated" OnCommand="rgCardTxns_OnCommand"
                                            OnRowDataBound="rgCardTxns_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" AllowMultiColumnSorting="true" ClientDataKeyNames="crd_txn_id,no_of_cards,grp_emp_address,grp_num, member_id"
                                        CommandItemDisplay="Top">
                                        <CommandItemSettings RefreshText="" />
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkCard" runat="server" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="70px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="63px" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkShowHideFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ServiceEdit">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn HeaderText="Com?" AllowFiltering="false" UniqueName="has_comments">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbHasComments" runat="server" Enabled="false" CssClass="SmallCheckbox" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Font-Bold="true"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                                FilterControlWidth="70%" HeaderText="Group" SortExpression="grp_num" UniqueName="grp_num">
                                                <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Font-Bold="true" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="Location" AllowFiltering="false" DataField="ReportingLocation">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblLocation" runat="server" SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle Width="100px" HorizontalAlign="left" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="pln_num" FilterControlAltText="Filter pln_num column"
                                                FilterControlWidth="70%" HeaderText="Plan Num" SortExpression="pln_num" UniqueName="pln_num">
                                                <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Font-Bold="true" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                FilterControlWidth="70%" HeaderText="SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" Wrap="false" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                             <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="member_id" FilterControlAltText="Filter member_id column"
                                                FilterControlWidth="70%" HeaderText="Member ID" SortExpression="member_id" UniqueName="member_id">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" Wrap="false" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="dep_id" FilterControlAltText="Filter dep_id column"
                                                FilterControlWidth="50%" HeaderText="Dep" SortExpression="dep_id" UniqueName="dep_id">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Font-Bold="True" Wrap="false" />
                                                <ItemStyle Width="60px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="name" FilterControlAltText="Filter name column"
                                                FilterControlWidth="85%" HeaderText="Name" SortExpression="name" UniqueName="name">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="first_name" FilterControlAltText="Filter first_name column"
                                                FilterControlWidth="85%" HeaderText="First Name" SortExpression="first_name"
                                                UniqueName="first_name">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>                                       
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                FilterControlWidth="70%" HeaderText="Network" SortExpression="pty_num" UniqueName="pty_num">
                                                <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Font-Bold="true" />
                                                <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridDateTimeColumn DataField="card_eff_date" HeaderText="Card Eff Date" ReadOnly="true"
                                                DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="80%" DataType="System.DateTime"
                                                FilterControlAltText="Filter card_eff_date column" PickerType="None" SortExpression="card_eff_date"
                                                AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy" UniqueName="card_eff_date"
                                                CurrentFilterFunction="EqualTo">
                                                <HeaderStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Font-Bold="true" />
                                                <ItemStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridDateTimeColumn>
                                            <telerik:GridTemplateColumn DataField="grp_emp_address" FilterControlAltText="Filter grp_emp_address column"
                                                AutoPostBackOnFilter="true" HeaderText="Grp/Emp" SortExpression="grp_emp_address"
                                                UniqueName="grp_emp_address" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbGrpEmp" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("grp_emp_address").CurrentFilterValue %>'
                                                        Width="95%" OnClientSelectedIndexChanged="TitleIndexChanged_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Group" Value="G" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Employee" Value="E" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbEmp" runat="server">
                                                        <script type="text/javascript">
                                                            function TitleIndexChanged_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("grp_emp_address", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("grp_emp_address", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ClientItemTemplate>
                                                    #= grp_emp_address #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="last_name" FilterControlAltText="Filter last_name column"
                                                FilterControlWidth="85%" HeaderText="Emp Name" SortExpression="last_name" UniqueName="last_name">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="fname" FilterControlAltText="Filter fname column"
                                                FilterControlWidth="85%" HeaderText="Emp First Name" SortExpression="fname" UniqueName="fname">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="200px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="Txn_From" FilterControlAltText="Filter Txn_From column"
                                                AutoPostBackOnFilter="true" HeaderText="Txn Source" SortExpression="Txn_From"
                                                UniqueName="Txn_From" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbTxnSource" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("Txn_From").CurrentFilterValue %>'
                                                        Width="90%" OnClientSelectedIndexChanged="rcbTxnSource_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Enroll" Value="E" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Portal" Value="P" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Manual" Value="M" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Reprint" Value="R" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbTxnSource" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbTxnSource_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() != "All")
                                                                    tableView.filter("Txn_From", args.get_item().get_value(), "EqualTo");
                                                                else
                                                                    tableView.filter("Txn_From", args.get_item().get_value(), "NoFilter");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ClientItemTemplate>
                                                    #= Txn_From #
                                                </ClientItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                    Width="90px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                AndCurrentFilterFunction="StartsWith" DataField="comments" FilterControlAltText="Filter comments column"
                                                FilterControlWidth="70%" HeaderText="Comments" SortExpression="comments" UniqueName="comments">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="300px" Font-Bold="True"
                                                    Wrap="false" />
                                                <ItemStyle Width="300px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="DeleteCommandColumn"
                                                CommandName="Delete">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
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
                            <td align="center" width="11%">
                                <telerik:RadButton ID="rbPrintCards" runat="server" Text="Print Cards" OnClientClicking="rbPrintCards_OnClientClicking"
                                    AutoPostBack="false" OnClientClicked="rbPrintCards_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbPreviewCards" runat="server" Text="Preview Cards" OnClientClicking="rbPreviewCards_OnClientClicking"
                                    AutoPostBack="false" OnClientClicked="rbPrintCards_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwCards" runat="server" Height="150px" Behaviors="Resize,move,close"
                        Modal="true" CenterIfModal="true" Width="240px" KeepInScreenBounds="true" VisibleStatusbar="false">
                        <ContentTemplate>
                            <table id="tblCards" runat="server">
                                <tr>
                                    <td>
                                        <table style="table-layout: fixed">
                                            <tr>                                             
                                                <td valign="top" width="75px">
                                                    <asp:Label ID="lblgrpemp" runat="server" Text="Grp/Emp:"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbGrpEmploy" runat="server" MarkFirstMatch="true" Width="90px"
                                                        TabIndex="2" OnClientKeyPress="rcbGrpEmp_OnClientKeyPress">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="Group" Value="Group" />
                                                            <telerik:RadComboBoxItem Text="Employee" Value="Employee" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td width="40px"></td>
                                                            <td align="center">
                                                                <telerik:RadButton ID="rbCardSave" runat="server" Text="Save" AutoPostBack="false"
                                                                    TabIndex="10" OnClientClicked="rbCardSave_OnClientClicked" Width="60px" >
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbCardCancel" runat="server" Text="Cancel" Width="60px" AutoPostBack="false"
                                                                    TabIndex="11" OnClientClicked="rbCardCancel_OnClientClicked">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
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
        <asp:HiddenField ID="hfCrdTxnId" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:HiddenField ID="hfLogoPath" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none" />
    </div>
    </form>
</body>
</html>
