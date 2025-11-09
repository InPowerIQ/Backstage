<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintChecksAndEOBs.aspx.vb"
    Inherits="MailRoom_PrintChecksAndEOBs" %>

<%@ Register Src="~/Tools/ucSearchCheckBatch.ascx" TagName="SearchCheckBatch" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="GroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPrintChkEOB" runat="server">
        <telerik:RadScriptManager ID="rsmPrintChkEOBs" runat="server" EnablePageMethods="true"  AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCheckBatch" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbPrintEOBs" runat="server">
            <script type="text/javascript">            
                var alertFlag = "YES";

                function RefreshPrintChkandEOB(ChkBatId) {
                    document.getElementById("<%= hfChkBatchid.ClientID %>").value = ChkBatId;
                document.getElementById("<%= btnChkBatch.ClientID %>").click();
                }

                function imgChkBatFnd_OnClientClick(sender) {
                    ucSearchCheckBatch();
                    return false;
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    var batTypeCode = $telerik.findControl(document, "rtbBatType").get_value();
                    if (batTypeCode == 'CREDITCARD') {
                        $telerik.findControl(document, "rbPrntChk").set_visible(false);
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

                function rbInverseAll_OnClientClicked(sender, args) {
                    var row = $find("<%= rgEOB.ClientID %>").get_masterTableView().get_dataItems();
                    if (row.length > 0) {
                        for (var item = 0; item < row.length; item++) {
                            if (row[item].get_selected()) {
                                row[item].set_selected(false);
                            }
                            else
                                row[item].set_selected(true);
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["ChkBatId"] = document.getElementById("<%= hfChkBatchid.ClientID %>").value;
                }

                function rcb_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                // item.select();
                            }
                            sender.commitChanges();
                        }
                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    sender.get_items().clear();
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rbPrntAllEOB_OnClientClicking(sender, args) {                     
                    var rntbEOBCnt = document.getElementById("rntbEOBCnt").value;
                    if (rntbEOBCnt == 0) {
                        alert("There is NO printable EOB's");
                    }
                    else {
                        // Called isDepositChk function to check whether this check is deposited or not.
                        PageMethods.IsDepositChk(document.getElementById("<%= hfChkBatchid.ClientID %>").value, function IsDepositChkSuccess(result) {
                        if (result == "FALSE") {
                            //Added by Nandhinidevi (17-Nov-2016)
                            $find('<%= ralpCheckBatch.ClientID %>').show('<%= tblCheckBatch.ClientID %>');
                            var reportName = "";
                            var rdfCheckBatDtls = $telerik.findControl(document, "rtbPrntMthd").get_value();
                            if ($telerik.findControl(document, "rtbPrntMthd").get_value() != null) {
                                 if (document.getElementById("<%= chkMaskSSN.ClientID %>").checked == true) {
                                    chkMaskSSN = "Y";
                                 }
                                else {
                                    chkMaskSSN = "N";
                                 }
                                reportname = "eob_med";                                
                                var paramlist = "+p_chk_bat_id=" + document.getElementById("<%=hfChkBatchid.ClientID%>").value + "+p_sel_ins_batch_id=" + "+p_send_eob_for_all_inel_code=N+p_send_eob_for_all_assignment=N" + "+P_MASK_SSN=" + chkMaskSSN ;
                                var trdxReportName = "EobMed"
                                var trdxFormat = "PDF"
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunPrintChecksAndEOBs(paramlist, trdxReportName, trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    }
                                    else {
                                        PageMethods.RunPrintChecksAndEOBs(paramlist, trdxReportName, trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    }
                                }
                            }
                        }
                        else if (result != "TRUE") {
                            alert(result);
                            $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                        }
                    }, function IsDepositChkFailure(result) {
                        alert(result.get_message());
                        $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                            });
                    }
                }

                function rbPrntChk_OnClientClicking(sender, args) {
                    args.set_cancel(true);
                    // Called isDepositChk function to check whether this check is deposited or not.
                    PageMethods.IsDepositChk(document.getElementById("<%= hfChkBatchid.ClientID %>").value, PrintChkSuccess, PrintChkFailure);

                }

                function PrintChkSuccess(Result) {
                    var SelectCount = $find("<%= rgChkBatDtls.ClientID %>").get_masterTableView().get_selectedItems().length
                var rtbBatType = $telerik.findControl(document, "rtbBatType");
                document.getElementById("<%= hfChkBatType.ClientID %>").value = rtbBatType.get_value();
                document.getElementById("<%= hfAction.ClientID %>").value = "check";
                var PrintCheckvalue = "";
                var l_ChkRegId = "";
                    if (Result == "FALSE") {
                        if (rtbBatType.get_value() == "CC_PAY") {
                            alert("\t** NOTE ** : This is Credit Card Batch Payment.. \nPlease save this Check file into ''LETTERS - INBOX'' Directory for Pitney Bowes");//                      
                            $find("<%=btnPrintCCBatch.ClientID %>").click();
                        }
                        else {
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            // To call new trdx report via webservice call
                                            document.getElementById("<%=btnTrdxPrint.ClientID %>").click();
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            // To Call  rdf report
                                            document.getElementById("<%= btnPrintChk.ClientID %>").click();
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    // To Call  rdf report
                                    document.getElementById("<%= btnPrintChk.ClientID %>").click();
                                }
                                else {
                                    //To call new trdx report via webservice call
                                    document.getElementById("<%=btnTrdxPrint.ClientID %>").click(); 
                                }
                            }

                        }
                    }
                    else if (Result != "TRUE") {
                        alert(Result);
                    }
                }

                function PrintChkFailure(Result) {
                    alert(Result.get_message());
                }

                function rbRePrntChk_OnClientClicking(sender, args) {
                    var SelectReCount = $find("<%= rgChkBatDtls.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (SelectReCount == 0) {
                        alert("No batch items has been selected.. ");
                        args.set_cancel(true);
                    }
                    else {
                        args.set_cancel(true);
                        var rtbBatType = $telerik.findControl(document, "rtbBatType");
                        document.getElementById("<%= hfChkBatType.ClientID %>").value = rtbBatType.get_value();
                        document.getElementById("<%= hfAction.ClientID %>").value = "reprint";
                        var RePrintCheckvalue = "";
                        var l_ChkRegId = "";

                        if (rtbBatType.get_value() == "CREDITCARD") {
                            alert("No Print Or Reprint for FLEX - Credit Card Payments.. ");
                            args.set_cancel(true);
                        }
                        else {
                            if (rtbBatType.get_value() == "CC_PAY") {
                                alert("\t** NOTE ** : This is Credit Card Batch Payment.. \nPlease save this Check file into ''LETTERS - INBOX'' Directory for Pitney Bowes");
                                for (var Item = 0; Item < SelectReCount; Item++) {
                                    l_ChkRegId = $find("<%= rgChkBatDtls.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("chk_reg_id")
                                    if ((RePrintCheckvalue != null) && (RePrintCheckvalue != "")) {
                                        RePrintCheckvalue += ",";
                                    }
                                    RePrintCheckvalue += l_ChkRegId;
                                }
                                document.getElementById("<%= hfChkRegId.ClientID %>").value = RePrintCheckvalue;
                                $find("<%=btnPrintCCBatch.ClientID %>").click();
                            }

                            else {
                                for (var Item = 0; Item < SelectReCount; Item++) {
                                    l_ChkRegId = $find("<%= rgChkBatDtls.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("chk_reg_id")
                                    if ((RePrintCheckvalue != null) && (RePrintCheckvalue != "")) {
                                        RePrintCheckvalue += ",";
                                    }
                                    RePrintCheckvalue += l_ChkRegId;
                                }
                                document.getElementById("<%= hfChkRegId.ClientID %>").value = RePrintCheckvalue;
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                // To call new trdx report via webservice call
                                                document.getElementById("<%=btnTrdxPrint.ClientID %>").click();
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                // To Call  rdf report
                                                document.getElementById("<%= btnPrintChk.ClientID %>").click();
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        // To Call  rdf report
                                        document.getElementById("<%= btnPrintChk.ClientID %>").click();
                                    }
                                    else {
                                        // To call new trdx report via webservice call
                                        document.getElementById("<%=btnTrdxPrint.ClientID %>").click();   
                                    }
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

                function OnRequestStart(sender, args) {               
                    if ((args.get_eventTarget().indexOf("rbPntChkReq") >= 0) || (args.get_eventTarget().indexOf("rbFile") >= 0) || (args.get_eventTarget().indexOf("rbPrintEOB") >= 0) || (args.get_eventTarget().indexOf("rbPrntAllEOB") >= 0) || (args.get_eventTarget().indexOf("rbShowDtl") >= 0) || (args.get_eventTarget().indexOf("rbPrntChk") >= 0) || (args.get_eventTarget().indexOf("rbRePrntChk") >= 0) || (args.get_eventTarget().indexOf("rbPostvePay") >= 0))
                        args.set_enableAjax(false);
                    isAjax = true;
                }


                function rtsCheckBatch_OnClientTabSelected(sender, args) {
                    if ($find("<%= rtsCheckBatch.ClientID %>").get_selectedIndex() == 0) {
                    OnGridCreated($find("<%= rgChkBatDtls.ClientID %>"), '');
                }
                else if ($find("<%= rtsCheckBatch.ClientID %>").get_selectedIndex() == 1) {
                    OnGridCreated($find("<%= rgEOB.ClientID %>"), '');
                }
                else if ($find("<%= rtsCheckBatch.ClientID %>").get_selectedIndex() == 2) {
                    OnGridCreated($find("<%= rgBatchEDIBrkUp.ClientID %>"), '');
                    }
                }

                function rbChkDetail_OnClientClicked(sender, args) {
                    var selcount = $find("<%= rgChkBatDtls.ClientID %>").get_masterTableView().get_selectedItems().length;
                if (selcount == 0) {
                    alert("Please select Recipient");
                }
                else if (selcount > 1) {
                    alert("Please select only one Recipient");
                    $find("<%= rgChkBatDtls.ClientID %>").clearSelectedItems();
                }
                else {
                    document.body.style.cursor = 'wait';
                    var chk_reg_id = $find("<%= rgChkBatDtls.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("chk_reg_id");
                        //To show claim details based on the Check Register id 
                        PageMethods.getClaimDetails(chk_reg_id, getClaimSuccess, getClaimFailure);
                    }
                }

                function getClaimSuccess(result) {
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            var rgClaimDtls = $find("<%= rgClaimDtls.ClientID %>").get_masterTableView();
                        rgClaimDtls.set_dataSource(result);
                        rgClaimDtls.dataBind();
                        document.body.style.cursor = 'default';
                        $find("<%=rwClaimDetails.ClientID %>").show();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                }

                function getClaimFailure(result) {
                    document.body.style.cursor = 'default';
                    alert(result.get_message());
                }

                function ucSearchChkBatch(ChkBatId, Status) {
                    document.getElementById("<%= hfChkBatchid.ClientID %>").value = ChkBatId;
                document.getElementById("<%= btnChkBatch.ClientID %>").click();
                }

                function rbPrintEOB_OnClientClicking(sender, args) {                    
                    var SelectCount = $find("<%= rgEOB.ClientID %>").get_masterTableView().get_selectedItems().length;
                    var chk_bat_id = document.getElementById("<%= hfChkBatchid.ClientID %>").value;                    
                if (SelectCount == 0) {
                    alert("Please select atleast one EOB");
                    args.set_cancel(true);
                }
                else {
                    document.body.style.cursor = 'wait';
                    // Called isDepositChk function to check whether this check is deposited or not.
                    $find('<%= ralpCheckBatch.ClientID %>').show('<%= tblCheckBatch.ClientID %>');
                        PageMethods.IsDepositChk(document.getElementById("<%= hfChkBatchid.ClientID %>").value, PrintDepChkSuccess, PrintDepChkFailure);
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

                function PrintDepChkSuccess(Result) {
                    var l_InsuredPtyId = "";
                    var insured_pty_id = "";
                    var SelectCount = $find("<%= rgEOB.ClientID %>").get_masterTableView().get_selectedItems().length;
                var chk_bat_id = document.getElementById("<%= hfChkBatchid.ClientID %>").value;
                if (Result == "FALSE") {
                    for (var Item = 0; Item < SelectCount; Item++) {
                        insured_pty_id = $find("<%= rgEOB.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("insured_pty_id")
                        if ((insured_pty_id != null) && (l_InsuredPtyId != "")) {
                            l_InsuredPtyId += ",";
                        }
                        l_InsuredPtyId += insured_pty_id;
                    }
                    //call InsertchkBatchPrint method to insert pty_id,prnt_bat_id in check register table
                    PageMethods.insertChkBatchPrint(l_InsuredPtyId, PrintEOBSuccess, PrintEOBFailure);
                }
                else {
                    if (Result != "TRUE")
                        alert(Result);
                    $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                    }
                }

                function PrintDepChkFailure(Result) {
                    $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                    alert(Result.get_message());
                }

                function PrintEOBSuccess(resultValue) {                    
                    document.body.style.cursor = 'default';
                    document.getElementById("<%= hfPrntBatId.ClientID %>").value = resultValue;
                     if (document.getElementById("<%= chkMaskSSN.ClientID %>").checked == true) {
                        chkMaskSSN = "Y";
                    }
                    else {
                        chkMaskSSN = "N";
                    }
                //Added by Nandhinidevi (17-Nov-2016)                
                    var reportname = "";
                    reportname = "eob_med";
                    var paramlist = "+P_CHK_BAT_ID=" + document.getElementById("<%= hfChkBatchid.ClientID%>").value + "+P_SEL_INS_BATCH_ID=" + document.getElementById("<%= hfPrntBatId.ClientID%>").value + "+P_SEND_EOB_FOR_ALL_INEL_CODE=N+P_SEND_EOB_FOR_ALL_ASSIGNMENT=N" + "+P_MASK_SSN=" + chkMaskSSN;
                    var trdxReportName = "EobMed"
                    var trdxFormat = "PDF"
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPrintChecksAndEOBs(paramlist, trdxReportName, trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName(reportname, "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunPrintChecksAndEOBs(paramlist, trdxReportName, trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }

                }

                function PrintEOBFailure(resultValue) {
                    document.body.style.cursor = 'default';
                    $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                    alert(resultValue.get_message());
                }

                function rgClaimDtls_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var rwClaimDetails = $find("<%=rwClaimDetails.ClientID%>");
                var gridMaxHt = 150;

                if (sender.get_masterTableView() != null) {
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                }
                if (scrollArea != null) {
                    if (gridMaxHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = gridMaxHt + "px";
                    }
                }
                if (sender.get_masterTableView().get_dataItems().length > 0) {
                    sender.get_masterTableView().clearSelectedItems();
                    sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                }
                if (rwClaimDetails != null) {
                    rwClaimDetails.set_height(document.getElementById("<%= tblClaimDtls.ClientID %>").clientHeight + 70 + "px");
                    }
                }

                function OnGridCreated(sender, args) {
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
                    var decideHt;
                    decideHt = browserWinHeight - 350;

                    if (sender.get_id().indexOf("rgBatchEDIBrkUp").toString() != -1) {
                        if (sender.get_masterTableView().get_dataItems().length > 0) {
                            sender.get_masterTableView().clearSelectedItems();
                            sender.get_masterTableView().get_dataItems()[0].set_selected(true);
                        }
                    }
                    else if (sender.get_id().indexOf("rgChkBatDtls").toString() != -1) {
                        decideHt = browserWinHeight - 390;
                    }

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }

                function rwClaimDetails_OnClientShow(sender, args) {
                    rgClaimDtls_OnGridCreated($find("rwClaimDetails" + "_C_rgClaimDtls"), '');
                }

                function rwClaimDetails_OnClientClose(sender, args) {
                    var rtsCheckBatch = $find("<%= rtsCheckBatch.ClientID %>");
                    rtsCheckBatch.get_tabs().getTab("2").click();
                }

                //Added by Nandhinidevi (16-Nov-2016)
                function rbPntChkReq_OnClientClicking(sender, args) {
                    $find('<%= ralpCheckBatch.ClientID %>').show('<%= tblCheckBatch.ClientID %>');
                var hfChkBatchid = document.getElementById("<%= hfChkBatchid.ClientID %>").value;
                var rcbGroup = $find("<%=rcbGroup.ClientID %>").get_value();
                if (document.getElementById("<%= chkMaskSSN.ClientID %>").checked == true) {
                        chkMaskSSN = "Y";
                    }
                    else {
                        chkMaskSSN = "N";
                    }

                    var paramlist = "+p_chk_bat_id=" + hfChkBatchid + "+p_grp_id=" + rcbGroup + "+P_MASK_SSN=" + chkMaskSSN;
                   var trdxParamList = "+P_CHK_BAT_ID=" + hfChkBatchid + "+P_GRP_ID=" + rcbGroup + "+P_MASK_SSN=" + chkMaskSSN + "+P_FOR_EXCEL=N";
                    var trdxReportName = "ChkReg"
                    var trdxFormat = "PDF"
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunPrintChecksAndEOBs(trdxParamList,trdxReportName,trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                                // To call new trdx report via webservice call
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                // To Call  rdf report
                                               wsBackStage.GetReportFileName("chk_reg", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        // To Call  rdf report
                                       wsBackStage.GetReportFileName("chk_reg", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    }
                                    else {
                                        PageMethods.RunPrintChecksAndEOBs(trdxParamList,trdxReportName,trdxFormat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        // To call new trdx report via webservice call
                                    }
                                }
                }

                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                }

                function GetReportFileNameFailure(retval) {
                    $find('<%= ralpCheckBatch.ClientID %>').hide('<%= tblCheckBatch.ClientID %>');
                    alert(retval.get_message());
                }

                function rbShowDtl_OnClientClicking(sender, args) {
                    $find('<%= ralpCheckBatch.ClientID %>').show('<%= tblCheckBatch.ClientID %>');
                    var ClaimType = "";
                    if ($find("<% =rgBatchEDIBrkUp.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        ClaimType = $find("<% =rgBatchEDIBrkUp.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("claim_type");
                    }
                    var hfChkBatchid = document.getElementById("<%= hfChkBatchid.ClientID %>").value;
                    if (document.getElementById("<%= chkMaskSSN.ClientID %>").checked == true) {
                        chkMaskSSN = "Y";
                    }
                    else {
                        chkMaskSSN = "N";
                    }
                    var paramlist = "+P_CHK_BAT_ID=" + hfChkBatchid + "+P_CLAIM_TYPE=" + ClaimType + "+P_MASK_SSN=" + chkMaskSSN;
                      var trdxReportName = "EdiPaymentBreakup";
                    var trdxformat = "xlsx"
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPrintChecksAndEOBs(paramlist,trdxReportName,trdxformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report

                                    wsBackStage.GetReportFileName("edi_payment_breakup", "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsBackStage.GetReportFileName("edi_payment_breakup", "DELIMITEDDATA", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunPrintChecksAndEOBs(paramlist,trdxReportName,trdxformat, GetReportFileNameSuccess, GetReportFileNameFailure);
                            // To call new trdx report via webservice call
                        }
                    }
                }

                //Added by Karthik on 12-30-2016
                function ShowGeneratedReport() {
                    $find("<%= rbFile.ClientID %>").click();
                }

                //Added by Saranya.A on 03-27-2017
                function rcbCombo_onClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                function rcbPayBatType_OnClientSelectedIndexChanging(sender, args) {
                    if (confirm("This operation is not reversible. Are you sure you want to continue?") == false)
                        args.set_cancel(true);
                }
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintChkEOB" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPrintChkEOB" runat="server">
            <ClientEvents OnRequestStart="OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCheckBatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCheckBatch" LoadingPanelID="ralpPrintChkEOB" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <div id="divPrintChk" runat="server">
            <table id="tblCheckBatch" runat="server" cellpadding="0" cellspacing="0" border="0"
                width="100%" style="table-layout: fixed">
                <tr>
                    <td width="100%">
                        <uc:SearchCheckBatch ID="ucSearchCheckBatch" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tblCheckBatHdr" width="100%" runat="server" cellpadding="0" cellspacing="0"
                            border="0" style="table-layout: fixed">
                            <tr>
                                <td align="center" width="2%">
                                    <asp:ImageButton ID="imgChkBatFnd" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                        Height="22px" Width="22px" OnLoad="OnLoad_focus" OnClientClick="return imgChkBatFnd_OnClientClick(this);"
                                        ToolTip="Find" />
                                </td>
                                <td width="98%" style="padding-left: 1%">
                                    <table id="tblChkBatHdrDtls" runat="server" style="table-layout: fixed; white-space: nowrap">
                                        <tr>
                                            <td>
                                                <table id="tblEditChkBat" runat="server" style="table-layout: fixed" width="100%">
                                                    <tr>
                                                        <td align="center">
                                                            <table id="tblChkBat" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 10%">
                                                                        <asp:Label ID="lblChkBatch" runat="server" Text="Batch"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 30%">
                                                                        <asp:Label ID="lblChkBatName" runat="server" Text="Batch Name"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%">
                                                                        <asp:Label ID="lblBatchDate" runat="server" Text="Date"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 16%">
                                                                        <asp:Label ID="lblBatType" runat="server" Text="Batch Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 19%">
                                                                        <asp:Label ID="lblRecpType" runat="server" Text="Recipient Type"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td style="width: 10%">
                                                                        <telerik:RadNumericTextBox ID="rtbEditBatch" runat="server" NumberFormat-DecimalDigits="0"
                                                                            Width="85%" ReadOnly="true" NumberFormat-GroupSeparator=""
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadNumericTextBox>
                                                                    </td>
                                                                    <td style="width: 30%;">
                                                                        <telerik:RadTextBox ID="rtbEditBatName" runat="server" ReadOnly="true" Width="90%"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td style="width: 10%">
                                                                        <telerik:RadTextBox ID="rdpBatDate" runat="server" ReadOnly="true" Width="100px"
                                                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                            EnabledStyle-HorizontalAlign="Center">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td style="width: 16%">
                                                                        <telerik:RadTextBox ID="rtbBatType" runat="server" ReadOnly="true" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td style="width: 19%">
                                                                        <telerik:RadTextBox ID="rtbRecpType" runat="server" ReadOnly="true" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td>
                                                            <table id="tblChkBatDtl" runat="server" width="100%">
                                                                <tr>
                                                                    <td style="width: 10%">
                                                                        <asp:Label ID="lblChkBatStatus" runat="server" Text="Status"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 10%;">
                                                                        <asp:Label ID="lblProcesThruDate" runat="server" Text="Process Thru Dt"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 30%;">
                                                                        <asp:Label ID="lblTempHdr" runat="server" Text="Template"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 16%">
                                                                        <asp:Label ID="lblPrntMthd" runat="server" Text="Print Method"></asp:Label>
                                                                    </td>
                                                                    <td></td>
                                                                </tr>
                                                                <tr>
                                                                    <td style="width: 10%">
                                                                        <telerik:RadComboBox ID="rcbPayBatType" runat="server" MarkFirstMatch="True" AppendDataBoundItems="True" OnClientSelectedIndexChanging="rcbPayBatType_OnClientSelectedIndexChanging"
                                                                            DataSourceID="sdsCheckBatchStatus" Enabled="false" OnClientKeyPressing="rcbCombo_onClientKeyPressing" Width="85%" Filter="StartsWith"
                                                                            EmptyMessage="Select" DataTextField="chk_bat_status" DataValueField="chk_bat_status_id"
                                                                            ResolvedRenderMode="Classic" TabIndex="31">
                                                                        </telerik:RadComboBox>
                                                                    </td>
                                                                    <td style="width: 10%;">
                                                                        <telerik:RadTextBox ID="rtbProcThrDate" runat="server" ReadOnly="true" Width="100px"
                                                                            EnabledStyle-HorizontalAlign="Center" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>

                                                                    </td>
                                                                    <td style="width: 30%;">
                                                                        <telerik:RadTextBox ID="rtbEditTemp" ReadOnly="true" runat="server" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td style="width: 16%">
                                                                        <telerik:RadTextBox ID="rtbPrntMthd" ReadOnly="true" runat="server" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                                                        </telerik:RadTextBox>
                                                                    </td>
                                                                    <td style="width: 19%">
                                                                        <asp:CheckBox ID="chkEditMail" runat="server" Text="Mail?" Enabled="false" />
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </td>
                                                    </tr>
                                                    <tr>
                                                        <td align="center">
                                                            <asp:ImageButton ID="imgbtnSave" CommandName="PerformInsert" ToolTip="Update" ImageUrl="~/Picture/Update.gif"
                                                                runat="server" ValidationGroup="vgCheckBatDtls" Visible="false" TabIndex="32" />
                                                            <asp:ImageButton ID="imgbtnCancel" CommandName="Cancel" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"
                                                                runat="server" Visible="false" TabIndex="33" />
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
                <tr>
                    <td style="padding-top: 5px; padding-left: 54px"  align="center" >
                        <table id="tblChkBatDtls" runat="server" style="white-space: nowrap" cellpadding="0"
                            cellspacing="0">
                            <tr>
                                <td style="width: 9.5%">
                                    <asp:Label ID="lblViewOnly" runat="server" Text="View Only"></asp:Label>
                                </td>
                                <td style="width: 12%">
                                    <asp:Label ID="lblEOB" runat="server" Text="EOB Count"></asp:Label>
                                </td>
                                <td style="width: 12%">
                                    <asp:Label ID="lblChkCnt" runat="server" Text="Check Count"></asp:Label>
                                </td>
                                <td style="width: 13%">
                                    <asp:Label ID="lblBatTot" runat="server" Text="Batch Total"></asp:Label>
                                </td>
                                <td style="width: 15%">
                                    <asp:Label ID="lblGrpHdr" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td style="width: 18%"></td>
                            </tr>
                            <tr>
                                <td style="width: 9.5%">
                                    <telerik:RadComboBox ID="rcbViewOnly" runat="server" Width="83%" TabIndex="41" Filter="StartsWith"
                                        HighlightTemplatedItems="true" MarkFirstMatch="true" AutoPostBack="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                        <Items>
                                            <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                            <telerik:RadComboBoxItem Text="New Checks" Value="NEW" />
                                            <telerik:RadComboBoxItem Text="Re-Issue Checks" Value="RE-ISSUE" />
                                            <telerik:RadComboBoxItem Text="Printed Checks" Value="PRINTED" />
                                            <telerik:RadComboBoxItem Text="Void Checks" Value="VOID" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="width: 12%">
                                    <telerik:RadNumericTextBox ID="rntbEOBCnt" runat="server" NumberFormat-DecimalDigits="0"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Style="text-align: right" Width="100px" ReadOnly="true" NumberFormat-GroupSeparator="">
                                    </telerik:RadNumericTextBox>
                                </td>
                                <td style="width: 12%">
                                    <telerik:RadNumericTextBox ID="rntbCheckCnt" runat="server" NumberFormat-DecimalDigits="0"
                                        ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Style="text-align: right" NumberFormat-GroupSeparator="" Width="100px">
                                    </telerik:RadNumericTextBox>
                                </td>
                                <td style="width: 13%">
                                    <telerik:RadNumericTextBox ID="rntbBatTotal" runat="server" NumberFormat-GroupSeparator=","
                                        ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        Width="78%" Style="text-align: right">
                                    </telerik:RadNumericTextBox>
                                </td>
                                <td style="width: 15%;">
                                    <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                        Width="80%" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                        DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                        OnClientKeyPressing="rcb_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblName" runat="server" Text="Name">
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
                                                <td align="left" >
                                                    #= Attributes.name #     
                                                </td>                                               
                                             </tr>
                                         </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="PrintChecksAndEOBs.aspx" Method="GetClaimGroups">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="width: 18%" align="left">
                                    <asp:CheckBox ID="chkMaskSSN" runat="server" Text="Mask SSN?" Checked="true" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px">
                        <table id="tblPrint" width="100%" runat="server" cellpadding="0">
                            <tr>
                                <td style="width: 12%;">
                                    <telerik:RadButton ID="rbPntChkReq" runat="server" Text="Print Check Reg." ToolTip="Enter value for Print Check Reg."
                                        OnClientClicking="rbPntChkReq_OnClientClicking" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 12%">
                                    <telerik:RadButton ID="rbPrntAllEOB" runat="server" Text="Print All EOBs" OnClientClicking="rbPrntAllEOB_OnClientClicking"
                                        AutoPostBack="false" ToolTip="Enter value for Print All EOBs">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 12%">
                                    <telerik:RadButton ID="rbPrntChk" runat="server" Text="Print All Checks" OnClientClicking="rbPrntChk_OnClientClicking"
                                        ToolTip="Enter value for Print Checks">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 13%">
                                    <telerik:RadButton ID="rbRePrntChk" runat="server" Text="Reprint Checks" OnClientClicking="rbRePrntChk_OnClientClicking"
                                        ToolTip="Enter value for Reprint Checks">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 15%;">
                                    <telerik:RadButton ID="rbPostvePay" runat="server" Text="Positive Pay" Enabled="false"
                                        ToolTip="Enter value for Positive Pay">
                                    </telerik:RadButton>
                                </td>
                                <td style="width: 18%" align="left">
                                    <asp:CheckBox ID="chkStub" runat="server" Text="Stub?" Checked="true" />
                                    <telerik:RadButton ID="btnPrintChk" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="btnTrdxPrint" runat="server" style="display:none">
                                    </telerik:RadButton> 
                                    <telerik:RadButton ID="btnPrintCCBatch" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 5px">
                        <table id="tblTabControls" runat="server" width="100%" cellpadding="0" cellspacing="0">
                            <tr>
                                <td>
                                    <telerik:RadTabStrip ID="rtsCheckBatch" runat="server" MultiPageID="rmpCheckBatch"
                                        OnClientTabSelected="rtsCheckBatch_OnClientTabSelected" SelectedIndex="0" AutoPostBack="false">
                                        <Tabs>
                                            <telerik:RadTab Text="Checks" runat="server" PageViewID="rpvChecks" Value="CHECKS"
                                                SelectedIndex="0" Selected="true">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="EOB's" runat="server" PageViewID="rpvEOBs" Value="EOBS" SelectedIndex="1">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="EDI Breakup" runat="server" PageViewID="rpvEDIBreakup" Value="EDIBREAKUP"
                                                SelectedIndex="2" Visible="false">
                                            </telerik:RadTab>
                                        </Tabs>
                                    </telerik:RadTabStrip>
                                    <telerik:RadMultiPage ID="rmpCheckBatch" runat="server" SelectedIndex="0">
                                        <telerik:RadPageView ID="rpvChecks" runat="server" Selected="true">
                                            <table id="tblChkBatchDetails" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgChkBatDtls" runat="server" AutoGenerateColumns="false" Width="100%"
                                                            AllowSorting="true" AllowPaging="true" PagerStyle-AlwaysVisible="true" ItemStyle-VerticalAlign="Top"
                                                            PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageSizeLabelText="Page Size: "
                                                            PagerStyle-PageSizes="5,10,25,50,100" DataSourceID="sdsChkBatchDetails"
                                                            AllowAutomaticUpdates="true" AllowMultiRowSelection="true">
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" SaveScrollPosition="true"
                                                                    FrozenColumnsCount="6" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" />
                                                            </ClientSettings>
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <MasterTableView DataSourceID="sdsChkBatchDetails" Width="100%" DataKeyNames="chk_reg_id,chk_status,fid_ssn,amount_chk,pty_id,chk_number"
                                                                ClientDataKeyNames="chk_reg_id,chk_status,fid_ssn,amount_chk,pty_id" EditMode="InPlace"
                                                                AllowPaging="true" AllowMultiColumnSorting="true">
                                                                <PagerStyle Mode="NextPrevNumericAndAdvanced" AlwaysVisible="true" />
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn UniqueName="Sel">
                                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditChkDet">
                                                                        <HeaderStyle Width="60px" />
                                                                        <ItemStyle Width="60px" HorizontalAlign="Center" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="fid_ssn" HeaderText="TIN/SSN" SortExpression="fid_ssn"
                                                                        UniqueName="fid_ssn">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblSSN" runat="server" Text='<%# Eval("fid_ssn") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="member_id" HeaderText="Member ID" SortExpression="member_id"
                                                                        UniqueName="member_id">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblMemberID" runat="server" Text='<%# Eval("member_id") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="120px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="RecipientName" HeaderText="Recipient Name"
                                                                        SortExpression="RecipientName" UniqueName="RecipientName">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblName" runat="server" Text='<%# Eval("RecipientName") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="450px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="450px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="chk_number" HeaderText="Check No" SortExpression="chk_number"
                                                                        DataType="System.Int32" UniqueName="chk_number">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblChk" runat="server" Text='<%# Eval("chk_number") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="chk_date" HeaderText="Date" SortExpression="chk_date"
                                                                        UniqueName="chk_date">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblChkDate" runat="server" Text='<%# Eval("chk_date", "{0:MM-dd-yyyy}") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="amount_chk" HeaderText="Check Amount" SortExpression="amount_chk"
                                                                        DataType="System.Decimal" UniqueName="amount_chk">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblAmnt" runat="server" Text='<%#string.Format("{0:n2}", Eval("amount_chk")) %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="GroupNum" HeaderText="Group" SortExpression="GroupNum"
                                                                        UniqueName="GroupNum">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblGrpName" runat="server" Text='<%# Eval("GroupNum") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="120px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="chk_status" HeaderText="Status" SortExpression="chk_status"
                                                                        UniqueName="chk_status">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblStatus" runat="server" Text='<%# Eval("chk_status") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="ReprintCount" HeaderText="Reprints" SortExpression="ReprintCount"
                                                                        UniqueName="ReprintCount">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblReprint" runat="server" Text='<%# Eval("ReprintCount") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="amount_dep" HeaderText="Deposit Amount" SortExpression="amount_dep"
                                                                        UniqueName="amount_dep">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblDepAmnt" runat="server" Text='<%#string.Format("{0:n2}", Eval("amount_dep")) %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="amount_void" HeaderText="Amount Voided" SortExpression="amount_void"
                                                                        UniqueName="amount_void">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblAmntVoid" runat="server" Text='<%#string.Format("{0:n2}", Eval("amount_void")) %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="memo" HeaderText="Memo" SortExpression="memo"
                                                                        UniqueName="memo">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbMemo" Text='<%# Bind("memo") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Style="text-transform: uppercase;"
                                                                                Width="90%" MaxLength="80" TabIndex="100">
                                                                            </telerik:RadTextBox>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblMemo" runat="server" Text='<%# Eval("memo") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" Wrap="true" />
                                                                    </telerik:GridTemplateColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="right">
                                                        <telerik:RadButton ID="rbChkDetail" runat="server" Text="Details" AutoPostBack="false"
                                                            ToolTip="View Claim" OnClientClicked="rbChkDetail_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvEOBs" runat="server">
                                            <table id="tblBatchEOB" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgEOB" runat="server" AutoGenerateColumns="false" Width="100%"
                                                            AllowSorting="true" AllowMultiRowSelection="true" DataSourceID="sdsEOBBatchList"
                                                            EnableLinqExpressions="false" AllowFilteringByColumn="False">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" SaveScrollPosition="true" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" />
                                                            </ClientSettings>
                                                            <GroupingSettings CaseSensitive="false" />
                                                            <MasterTableView ClientDataKeyNames="insured_pty_id,chk_bat_id" DataKeyNames="insured_pty_id,chk_bat_id"
                                                                DataSourceID="sdsEOBBatchList" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                <PagerStyle Mode="NextPrevNumericAndAdvanced" AlwaysVisible="true" />
                                                                <CommandItemSettings AddNewRecordText="" />
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td>
                                                                                <asp:Label ID="lblServices" runat="server" Text="EOB's"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                    CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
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
                                                                    <telerik:GridClientSelectColumn UniqueName="Sel" HeaderText="">
                                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridBoundColumn UniqueName="PtySSN" DataField="fid_ssn" SortExpression="fid_ssn"
                                                                        HeaderText="Fid Ssn" FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="MemberID" DataField="member_id" SortExpression="member_id"
                                                                        HeaderText="Member ID" FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="PtyName" DataField="name" SortExpression="name"
                                                                        HeaderText="Name" FilterControlWidth="80%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="PtyFirstName" DataField="first_name" SortExpression="first_name"
                                                                        HeaderText="First Name" FilterControlWidth="80%" AutoPostBackOnFilter="True"
                                                                        CurrentFilterFunction="StartsWith">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="right">
                                                        <telerik:RadButton ID="rbInverseAll" runat="server" Text="Inverse All" AutoPostBack="false"
                                                            OnClientClicked="rbInverseAll_OnClientClicked">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbPrintEOB" runat="server" AutoPostBack="false" Text="Print Selected EOBs"
                                                            OnClientClicking="rbPrintEOB_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvEDIBreakup" runat="server">
                                            <table id="tblEDIBreakUp" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgBatchEDIBrkUp" runat="server" AutoGenerateColumns="false"
                                                            ShowFooter="true" Width="100%" DataSourceID="sdsEDIBrkUp">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView ClientDataKeyNames="partner_id,chk_bat_id,claim_type" DataKeyNames="partner_id,chk_bat_id,claim_type"
                                                                DataSourceID="sdsEDIBrkUp">
                                                                <Columns>
                                                                    <telerik:GridBoundColumn UniqueName="ParterId" DataField="partner_id" SortExpression="partner_id"
                                                                        HeaderText="Partner Id">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="PartnerName" DataField="partner_name" SortExpression="partner_name"
                                                                        HeaderText="Partner Name">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="250px" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="ClaimType" DataField="claim_type" SortExpression="claim_type"
                                                                        HeaderText="Claim Type">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="150px" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="CheckAmount" DataField="check_amount" SortExpression="check_amount"
                                                                        DataFormatString="{0:n}" Aggregate="Sum" FooterAggregateFormatString="{0:n2}"
                                                                        HeaderText="Check Amount">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="150px" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                        <FooterStyle HorizontalAlign="Right" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="CheckCount" DataField="check_count" SortExpression="check_count"
                                                                        HeaderText="Check Count" Aggregate="Sum" FooterAggregateFormatString="{0}">
                                                                        <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="150px" />
                                                                        <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                                        <FooterStyle HorizontalAlign="Right" />
                                                                    </telerik:GridBoundColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="right">
                                                        <telerik:RadButton ID="rbShowDtl" runat="server" Text="Show Details"
                                                            OnClientClicking="rbShowDtl_OnClientClicking" AutoPostBack="false">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                    </telerik:RadMultiPage>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfChkBatchid" runat="server" Value="0" />
                        <asp:HiddenField ID="hfChkBatType" runat="server" Value="0" />
                        <asp:HiddenField ID="hfPrntBatId" runat="server" Value="0" />
                        <asp:HiddenField ID="hfChkRegId" runat="server" />
                        <asp:HiddenField ID="hfAction" runat="server" />
                        <asp:HiddenField ID="hfChkParam" runat="server" />
                        <asp:HiddenField ID="hfRepName" runat="server" />
                        <asp:HiddenField ID="hfPrintAllChecks" runat="server" Value="0" />
                        <asp:HiddenField ID="hfPrintAllEOB" runat="server" />
                        <asp:HiddenField ID="hfPrintEOB" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" Value="" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        <asp:HiddenField ID="hfLogoPath" runat="server" />
                        <asp:Button ID="btnChkBatch" runat="server" Style="display: none" />
                        <telerik:RadButton ID="btnSelAll" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <telerik:RadButton ID="btnSelEOB" runat="server" Style="display: none;">
                        </telerik:RadButton>
                        <telerik:RadButton ID="btnSelAllEOB" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgPositivePay" runat="server" Style="display: none">
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
            <table>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwClaimDetails" runat="server" Modal="true" Title="Details"
                            OnClientShow="rwClaimDetails_OnClientShow" Behaviors="Move,Close" AutoSize="true"
                            OnClientClose="rwClaimDetails_OnClientClose">
                            <ContentTemplate>
                                <table id="tblClaimDtls" runat="server" cellpadding="0" cellspacing="0" width="100%"
                                    style="table-layout: fixed">
                                    <tr>
                                        <td align="center">
                                            <telerik:RadGrid ID="rgClaimDtls" runat="server" Width="750px">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="1" />
                                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="true" />
                                                    <ClientEvents OnCommand="function(){}" OnGridCreated="rgClaimDtls_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView Width="100%" DataKeyNames="ChkRegId" ClientDataKeyNames="ChkRegId">
                                                    <Columns>
                                                        <telerik:GridBoundColumn UniqueName="ClaimRef" DataField="ClaimRef" SortExpression="ClaimRef"
                                                            HeaderText="Claim Ref">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn UniqueName="AmountPaid" DataField="AmountPaid" SortExpression="AmountPaid"
                                                            DataFormatString="{0:n}" HeaderText="Amount Paid">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Right" Width="100px" />
                                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn UniqueName="FidSSN" DataField="FidSSN" SortExpression="FidSSN"
                                                            HeaderText="SSN">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn UniqueName="MemberID" DataField="MemberID" SortExpression="MemberID"
                                                            HeaderText="Member ID">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="100px" />
                                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn UniqueName="Name" DataField="Name" SortExpression="Name"
                                                            HeaderText="Name">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="200px" />
                                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn UniqueName="FirstName" DataField="FirstName" SortExpression="FirstName"
                                                            HeaderText="First Name">
                                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Left" Width="200px" />
                                                            <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
            </table>
            <%--<asp:SqlDataSource ID="sdsChkBatc" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT
                                chk_bat_id
                                , batch_name
                                , TO_CHAR(batch_date,'MM-DD-YYYY')              batch_date
                                , TO_CHAR(process_through_date,'MM-DD-YYYY')    process_through_date
                                , recipient_type
                                , chk_bat_typ_code
                                , creation_date
                                , created_by
                                , chk_bat_status
                                , mailed_flag
                                , CASE 
                                    WHEN INSTR (Description, ',') = 0 THEN
                                                description
                                    ELSE
                                            NULL
                                END                  description
                                , CASE 
                                    WHEN INSTR(print_method, ',') = 0 THEN
                                                print_method
                                    ELSE
                                                NULL
                                END          print_method
                        FROM
                            (SELECT
                                    cb.chk_bat_id
                                    , cb.batch_name
                                    , cb.batch_date
                                    , cb.process_through_date
                                    , cb.recipient_type
                                    , cbs.chk_bat_status
                                    , cbt.chk_bat_typ_code
                                    , cb.creation_date
                                    , cb.created_by
                                    , cb.mailed_flag
                                    , (
                                        SELECT 
                                            LISTAGG (pay_bat_tmp_code || ' - ' || pay_bat_tmp_desc, ',') WITHIN GROUP (ORDER BY pay_bat_id) pay_desc
                                        FROM 
                                            check_payment_batch_view 
                                        WHERE
                                            chk_bat_id = cb.chk_bat_id
                                    )   Description 
                                    , (
                                        SELECT 
                                            LISTAGG (print_method , ', ') WITHIN GROUP (ORDER BY pay_bat_id) print_med
                                        FROM 
                                            check_payment_batch_view 
                                        WHERE 
                                            chk_bat_id = cb.chk_bat_id
                                    )   print_method
                        FROM
                                check_batches cb
                                JOIN check_batch_status cbs ON (cbs.chk_bat_status_id=cb.chk_bat_status_id )
                                JOIN check_batch_types cbt  ON (cbt.chk_bat_typ_id=cb.chk_bat_typ_id )
                        WHERE 
                                cb.chk_bat_id = :P_CHK_BAT_ID
                        )">
            <SelectParameters>
                <asp:ControlParameter ControlID="hfChkBatchid" Name="P_CHK_BAT_ID" DefaultValue="0" />
            </SelectParameters>
        </asp:SqlDataSource>--%>
            <asp:SqlDataSource ID="sdsChkBatchDetails" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsCheckBatchStatus" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                chk_bat_status_id
	                            ,chk_bat_status                              
                            FROM
	                           check_batch_status"></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsEOBBatchList" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	                            belv.chk_bat_id
                                , belv.insured_pty_id
	                            , belv.name
	                            , belv.first_name
	                            , belv.fid_ssn
                                , belv.member_id
                            FROM
	                            batch_eob_list_view belv
                            WHERE 
                                belv.chk_bat_id =:P_CHK_BAT_ID
                            ORDER BY
                                belv.name,belv.first_name, belv.fid_ssn">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfChkBatchid" Name="P_CHK_BAT_ID" DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsEDIBrkUp" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	                            chk_bat_id
		                        , partner_id
		                        , partner_name
		                        , claim_type
		                        , check_amount
		                        , check_count
                                , SUM(check_amount) over() TotalAmount
                                , SUM(check_count) over() TotalChkCount
                            FROM
	                            vw_chk_reg_trd_part_breakup
                            WHERE 
                                chk_bat_id =:P_CHK_BAT_ID">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfChkBatchid" Name="P_CHK_BAT_ID" DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
