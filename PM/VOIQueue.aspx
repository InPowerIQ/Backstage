<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VOIQueue.aspx.vb" Inherits="PM_VOIQueueNew" %>

<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceInfo" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        fieldset
        {
            border: 1px solid lightgray !important;
        }
    </style>
</head>
<body>
    <form id="fmVOIQueue" runat="server">
    <telerik:RadScriptManager ID="rsmVOIQueue" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpVOIQueue" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramVOIQueue" runat="server" ClientEvents-OnRequestStart="ramVOIQueue_OnRequestStart">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divInsurance">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divInsurance" LoadingPanelID="ralpVOIQueue" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbVOIQueue" runat="server">
        <script type="text/javascript">

            var alertFlag = "YES";
            var showEDIResponseStatus = "N";
            var closeRebindFlag = "N";
            var currPageIndex = "";
            var clearSelRecord = true;           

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

            function pageLoad() {
                if ((!$find("<%= rwInsurance.ClientID%>").isVisible()) && ($find("<%= rcbUsers.ClientID%>").get_value() == "")) {
                    BindVOIQueueEmptyGrid();
                    $find("<%= ralpVOIQueue.ClientID%>").show("<%= tblVOIQueue.ClientID%>");
                    $find("<%= rcbUsers.ClientID%>").requestItems();
                }
                else {
                    $find('<%= ralpVOIQueue.ClientID %>').hide('<%= divInsurance.ClientID %>');
                    $find("<%= ucInsuranceInfo.ClientID%>_rwImageDetails").set_title("Insurance -" + $find("<%= rgVOIQueue.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("student_name") + "(" + $find("<%= rgVOIQueue.ClientID%>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("name") + ")");
                }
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
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcbUsers_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["username"] = '<%= Session("Username")%>';
            }

            function rcbUsers_OnClientItemsRequested(sender, args) {
                if (sender.get_items().get_count() != 0) {
                    sender.trackChanges();
                    if (sender.findItemByValue('<%= Session("org_usr_id")%>') != null) {
                        sender.clearSelection();
                        sender.findItemByValue('<%= Session("org_usr_id")%>').select();
                    }
                    var comboItem = new Telerik.Web.UI.RadComboBoxItem();
                    comboItem.set_text("ALL USERS");
                    comboItem.set_value("0");
                    sender.get_items().insert(0, comboItem);
                    sender.commitChanges();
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
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                    }
                }
            }

            function rcbUsers_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= ralpVOIQueue.ClientID%>").hide("<%= tblVOIQueue.ClientID%>");
                    clearSelRecord = true;
                    BindrgVOIQueue();
                }
            }

            function tblVOIQueue_onkeydown(sender, e) {                
                if (e.keyCode == 119) {                    
                    document.activeElement.blur();
                    setTimeout(function () { rbGetRecords.click(); }, 50);
                    return false;
                }
            }

            function rbGetRecords_OnClientClicking(sender, args) {
                args.set_cancel(true);
                clearSelRecord = true;
                BindrgVOIQueue();                
            }

            function rbClearFilters_OnClientClicking(sender, args) {
                var rgVOIQueue = $find("<%= rgVOIQueue.ClientID%>");
                var filterRow = $telerik.$(rgVOIQueue.get_element()).find(".rgFilterRow");
                var ReqForDate = $telerik.findElement(filterRow[0], "ReqForDate");
                var owner = $telerik.findElement(filterRow[0], "owner");
                var source = $telerik.findElement(filterRow[0], "source");
                var name = $telerik.findElement(filterRow[0], "name");
                var student_name = $telerik.findElement(filterRow[0], "student_name");
                var vivature_payer_desc = $telerik.findElement(filterRow[0], "vivature_payer_desc");
                var status = $telerik.findElement(filterRow[0], "status");
                rgVOIQueue.get_masterTableView().get_filterExpressions().clear();
                ReqForDate.value = "";
                owner.value = "";
                source.value = "";
                name.value = "";
                student_name.value = "";
                vivature_payer_desc.value = "";
                status.value = "";
                clearSelRecord = true;
                BindrgVOIQueue();
            }

            function BindrgVOIQueue() {
                $find("<%= ralpVOIQueue.ClientID%>").show("<%= tblVOIQueue.ClientID%>");                
                PageMethods.GetVOIQueue($find("<%= rcbUsers.ClientID%>").get_value(), $find("<%= rgVOIQueue.ClientID %>").get_masterTableView().get_currentPageIndex(),
                                            $find("<%= rgVOIQueue.ClientID %>").get_masterTableView().get_pageSize(),
                                            $find("<%= rgVOIQueue.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                            $find("<%= rgVOIQueue.ClientID %>").get_masterTableView().get_filterExpressions().toList(), GetVOIQueueSuccess, GetVOIQueueFailure);
                return false;
            }

            function GetVOIQueueSuccess(VOIresult) {
                var rgVOIQueue = $find("<%= rgVOIQueue.ClientID %>").get_masterTableView();
                if (currPageIndex != "" && VOIresult.length == 0) {
                    $find("<%= rgVOIQueue.ClientID%>").get_masterTableView().CurrentPageIndex = currPageIndex - 1;
                    currPageIndex = "";
                    $find("<%= ralpVOIQueue.ClientID%>").hide("<%= tblVOIQueue.ClientID%>");
                    clearSelRecord = true;
                    BindrgVOIQueue();
                    return false;
                }
                if (VOIresult.length > 0) {
                    if (VOIresult[0].ErrMsg == "SUCCESS") {                       
                        rgVOIQueue.set_virtualItemCount(VOIresult[0].RowCount);
                        rgVOIQueue.set_dataSource(VOIresult);
                        if (clearSelRecord)                     
                            rgVOIQueue.clearSelectedItems();                        
                        rgVOIQueue.dataBind();  
                        rgVOIQueue_OnGridCreated($find("<%= rgVOIQueue.ClientID%>"), '');
                        if (rgVOIQueue.get_selectedItems().length == 0)
                            rgVOIQueue.selectItem(rgVOIQueue.get_dataItems()[0].get_element());
                        else {
                            if (rgVOIQueue.get_dataItems()[rgVOIQueue.get_selectedItems()[0].get_itemIndexHierarchical()] == undefined) {
                                rgVOIQueue.clearSelectedItems();
                                rgVOIQueue.selectItem(rgVOIQueue.get_dataItems()[0].get_element());
                            }
                        }
                    }
                    else {
                        alert(VOIresult[0].ErrMsg);
                    }
                }
                else {
                    BindVOIQueueEmptyGrid();
                }
                $find("<%= ralpVOIQueue.ClientID%>").hide("<%= tblVOIQueue.ClientID%>");
                return false;
            }

            function GetVOIQueueFailure(result) {
                alert(result.get_message());
                $find("<%= ralpVOIQueue.ClientID%>").hide("<%= tblVOIQueue.ClientID%>");
            }

            function BindVOIQueueEmptyGrid() {
                var rgVOIQueue = $find("<%= rgVOIQueue.ClientID %>").get_masterTableView();
                rgVOIQueue.clearSelectedItems();
                rgVOIQueue.set_virtualItemCount(0);
                rgVOIQueue.set_dataSource(new Array());
                rgVOIQueue.dataBind();
                rgVOIQueue_OnGridCreated($find("<%= rgVOIQueue.ClientID%>"), '');
            }

            function rgVOIQueue_OnCommand(sender, args) {
                args.set_cancel(true);
                if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Page") || args.get_commandName() == "PageSize") {                           
                    if (currPageIndex != "") {
                        $find("<%= rgVOIQueue.ClientID%>").get_masterTableView().CurrentPageIndex = currPageIndex;
                        currPageIndex = "";                        
                    }
                    else {
                        $find("<%= rgVOIQueue.ClientID%>").clearSelectedItems();
                    }
                    BindrgVOIQueue();
                }
            }

            function rgVOIQueue_OnGridCreated(sender, args) {                
                var browserWinHeight,browserWinWidth;
                if (typeof (window.innerWidth) == 'number') {
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                }
                else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                }
                else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }
                if ($find("<%= rgVOIQueue.ClientID%>") != null) {
                    var decidedHt = browserWinHeight - 150;
                    decidedHt = decidedHt * 0.91;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgVOIQueue.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgVOIQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgVOIQueue.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgVOIQueue.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                if ($find("<%= rwInsurance.ClientID%>") != null) {
                    $find("<%= rwInsurance.ClientID%>").set_width(browserWinWidth - 95);
                    $find("<%= rwInsurance.ClientID%>").set_height(browserWinHeight - 60);
                }                
            }

            function rgVOIQueue_OnRowDataBound(sender, args) {
                if ($find("<%= rcbUsers.ClientID%>").get_value() == '<%= Session("org_usr_id")%>') {
                    args.get_item().findElement("imgAssignToMe").style.display = "none";
                }
                else {
                    args.get_item().findElement("imgAssignToMe").style.display = "";
                }
                var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
            }

            function imgVOI_OnClientClick(sender) {
                var RowIndex = sender.parentElement.parentElement.rowIndex - 1;
                document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("stu_ins_info_id");
                document.getElementById("<%= hfEDIWorkQueID.ClientID %>").value = $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("edi_voi_work_que_id");
                document.getElementById("<%= hfStudentID.ClientID %>").value = $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("stu_id");
                document.getElementById("<%= hfGroupID.ClientID %>").value = $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("grp_id");
                document.getElementById("<%= hfStutentName.ClientID %>").value = $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("student_name");
                document.getElementById("<%= hfName.ClientID %>").value = $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("name");
                $find("rgVOIQueue").get_masterTableView().clearSelectedItems();
                $find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].set_selected(true);
                closeRebindFlag = "N";
                $find("<%=ralpVOIQueue.ClientID %>").show("<%=tblVOIQueue.ClientID %>");
                PageMethods.GetVOIWindow($find("rgVOIQueue").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("edi_voi_work_que_id"), GetVOIWindowSuccess, GetVOIWindowFailure);
                return false;
            }

            function GetVOIWindowSuccess(result) {
                if (result["OutPut"] == "SUCCESS") {

                    $find("<%= rcbRequestType.ClientID %>").enable();
                    $find("<%= rcbRespType.ClientID %>").enable();

                    if (result["Source"] == "NO_INS_MAPPING")
                        $find("<%= rbSave.ClientID %>").set_enabled(false);
                    else
                        $find("<%= rbSave.ClientID %>").set_enabled(true);

                    $find("<%= rbClear.ClientID %>").set_enabled(true);
                    document.getElementById("<%= chkComplete.ClientID %>").disabled = false;
                    $find("<%= rtbRespComments.ClientID %>").get_element().style.display = "";
                    document.getElementById("<%= lblRespCommentsValue.ClientID %>").style.display = "none";

                    if (showEDIResponseStatus == "Y") {
                        document.getElementById("<%= lblEDIRespStatus.ClientID %>").style.display = "";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").style.display = "";
                        showEDIResponseStatus = "N";
                    } else {
                        document.getElementById("<%= lblEDIRespStatus.ClientID %>").style.display = "none";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").style.display = "none";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").innerHTML = ""
                    }
                    $find("<%= rcbRespType.ClientID %>").findItemByValue("PENDING").disable();

                    $find("<%= rtbBenefitPh.ClientID %>").set_value(result["BenPhone"]);

                    if (result["EligPayerID"] == "")
                        document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = result["CarrierName"];
                    else
                        document.getElementById("<%= lblCarNameDisp.ClientID %>").innerHTML = result["CarrierName"] + "[" + result["EligPayerID"] + "]";

                    document.getElementById("<%= lblSclNameDisp.ClientID %>").innerHTML = result["GrpName"];
                    document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML = result["HCNPI"];
                    document.getElementById("<%= lblDispGrpTaxID.ClientID %>").innerHTML = result["GrptaxID"];
                    document.getElementById("<%= lblProvNameDisp.ClientID %>").innerHTML = result["ProvName"];
                    document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML = result["ProvNPI"];
                    document.getElementById("<%= lblGrpNumDisp.ClientID %>").innerHTML = result["GrpNum"];
                    document.getElementById("<%= lblNetWorkDisp.ClientID %>").innerHTML = result["ProvNet"];

                    if (result["Status"] == "")
                        $find("<%= rcbRespType.ClientID %>").findItemByValue("Select").select();
                    else {
                        if (result["Status"] == "PENDING") {
                            //  $find("<%= rcbRespType.ClientID %>").findItemByValue("PENDING").select();                            
                            $find("<%= rcbRespType.ClientID %>").set_text(result["Status"]);
                        }
                        else
                            $find("<%= rcbRespType.ClientID %>").findItemByValue(result["Status"]).select();
                    }

                    if ($find("<%= rcbRespType.ClientID %>").get_value() == "Select") {
                        document.getElementById("<%= tdCompleteFlag.ClientID %>").style.display = "none";
                        document.getElementById("<%= tdDummy.ClientID %>").style.display = "";
                    } else {
                        document.getElementById("<%= tdCompleteFlag.ClientID %>").style.display = "";
                        document.getElementById("<%= tdDummy.ClientID %>").style.display = "none";
                        document.getElementById("<%= chkComplete.ClientID  %>").checked = false;
                    }

                    if (result["ReqType"] == "")
                        $find("<%= rcbRequestType.ClientID %>").findItemByValue("Select").select();
                    else
                        $find("<%= rcbRequestType.ClientID %>").findItemByValue(result["ReqType"]).select();

                    if (result["ReqType"] == "EDI")
                        document.getElementById("<%= ImgRealTimeReq.ClientID %>").style.display = "";
                    else
                        document.getElementById("<%= ImgRealTimeReq.ClientID %>").style.display = "none";

                    if (result["Source"] == "") {
                        document.getElementById("<%= lblSource.ClientID %>").style.display = "none";
                        $find("<%= rtbSourceValue.ClientID %>").get_element().style.display = "none";
                    } else {
                        document.getElementById("<%= lblSource.ClientID %>").style.display = "";
                        $find("<%= rtbSourceValue.ClientID %>").get_element().style.display = "";
                        $find("<%= rtbSourceValue.ClientID %>").set_value(result["Source"]);
                    }

                    $find("<%= rtbRespComments.ClientID %>").set_value(result["RespMemo"]);
                    document.getElementById("<%= lblRespCommentsValue.ClientID %>").innerHTML = result["RespMemo"];

                    document.getElementById("<%=  hfGrpID.ClientID %>").value = result["GrpID"];
                    document.getElementById("<%=  hfStuID.ClientID %>").value = result["StuID"];

                    if (result["Source"] == "EDI_REJECTED")
                        document.getElementById("<%= imgEDIRejRea.ClientID %>").style.display = "";
                    else
                        document.getElementById("<%= imgEDIRejRea.ClientID %>").style.display = "none";

                    if ((result["Source"] == "EDI_NOT_AVAILABLE") || (result["Source"] == "NO_INS_MAPPING")) {
                        $find("<%= rcbRequestType.ClientID %>").findItemByValue("EDI").disable();
                    }

                    document.getElementById("<%= lblReqDateValue.ClientID %>").innerHTML = result["ReqForDate"];

                    if (result["LocalCarName"] == "") {
                        document.getElementById("<%= trLocCar.ClientID %>").style.display = "none";
                        document.getElementById("<%= lbllocCarNameValue.ClientID %>").innerHTML = result["LocalCarName"];
                    }
                    else {
                        document.getElementById("<%= trLocCar.ClientID %>").style.display = "";
                        if (result["LocalEligPayerID"] == "")
                            document.getElementById("<%= lbllocCarNameValue.ClientID %>").innerHTML = result["LocalCarName"];
                        else
                            document.getElementById("<%= lbllocCarNameValue.ClientID %>").innerHTML = result["LocalCarName"] + "[" + result["LocalEligPayerID"] + "]";
                    }


                    $find("<%= rtbPatNameValue.ClientID %>").set_value(result["PatFirstName"]);
                    $find("<%= rtbPatMIValue.ClientID %>").set_value(result["PatMI"]);
                    $find("<%= rtbPatLastNameValue.ClientID %>").set_value(result["PatLastName"]);

                    if (result["PatDOB"] == "")
                        $find("<%= rdpPatDOB.ClientID %>").set_selectedDate(null);
                    else
                        $find("<%= rdpPatDOB.ClientID %>").set_selectedDate(new Date(result["PatDOB"]));

                    if (result["PatGender"] == "")
                        $find("<%= rcbPatGender.ClientID %>").get_items().getItem(0).select();
                    else
                        $find("<%= rcbPatGender.ClientID %>").findItemByValue(result["PatGender"]).select();

                    if (result["PatSuffix"] == "")
                        $find("<%= rcbPatSuffix.ClientID %>").get_items().getItem(0).select();
                    else
                        $find("<%= rcbPatSuffix.ClientID %>").findItemByValue(result["PatSuffix"]).select();

                    $find("<%= rtbSubFirstNameValue.ClientID %>").set_value(result["SubFirstName"]);
                    $find("<%= rtbSubLastNameValue.ClientID %>").set_value(result["SubLastName"]);

                    if (result["SubDOB"] == "")
                        $find("<%= rdpSubDOBValue.ClientID %>").set_selectedDate(null);
                    else
                        $find("<%= rdpSubDOBValue.ClientID %>").set_selectedDate(new Date(result["SubDOB"]));

                    if (result["SubGender"] == "")
                        $find("<%= rcbSubGender.ClientID %>").get_items().getItem(0).select();
                    else
                        $find("<%= rcbSubGender.ClientID %>").findItemByValue(result["SubGender"]).select();

                    $find("<%= rtbPolicy.ClientID %>").set_value(result["PolicyNum"]);

                    if (result["SubPatRel"] == "")
                        $find("<%= rcbRelation.ClientID %>").get_items().getItem(0).select();
                    else
                        $find("<%= rcbRelation.ClientID %>").findItemByValue(result["SubPatRel"]).select();

                    if (result["IDFront"] == "") {
                        document.getElementById("<%= lnkInsCardFrontImg.ClientID %>").style.display = "none";
                        document.getElementById("<%= hfFrontInsCardAttID.ClientID %>").value = "";
                    }
                    else {
                        document.getElementById("<%= lnkInsCardFrontImg.ClientID %>").style.display = "";
                        document.getElementById("<%= hfFrontInsCardAttID.ClientID %>").value = result["IDFront"];
                    }

                    if (result["IDBack"] == "") {
                        document.getElementById("<%= lnkInsCardBackImg.ClientID %>").style.display = "none";
                        document.getElementById("<%= hfBackInsCardAttID.ClientID %>").value = "";
                    }
                    else {
                        document.getElementById("<%= lnkInsCardBackImg.ClientID %>").style.display = "";
                        document.getElementById("<%= hfBackInsCardAttID.ClientID %>").value = result["IDBack"];
                    }

                    document.getElementById("<%= hfHcID.ClientID %>").value = result["HCID"];
                    document.getElementById("<%= hfPMInsCarID.ClientID %>").value = result["PMInsCarID"];
                    document.getElementById("<%= hfBillingPMInsCarID.ClientID %>").value = result["BillingPMInsCarID"];
                    document.getElementById("<%= lblHCName.ClientID %>").innerHTML = result["HCName"];
                    document.getElementById("<%= chkProvNPI.ClientID %>").checked = true;
                    document.getElementById("<%= chkHCNPI.ClientID %>").checked = false;
                    document.getElementById("<%= hfEligPayerID.ClientID %>").value = result["EligPayerID"];
                    document.getElementById("<%= hfReqForDate.ClientID %>").value = result["ReqForDate"];
                    document.getElementById("<%= chkHomeCar.ClientID %>").checked = true;
                    document.getElementById("<%= chkLocalCar.ClientID %>").checked = false;
                    document.getElementById("<%= hfLocBenPhone.ClientID %>").value = result["LocalBenPhone"];
                    document.getElementById("<%= hfHomeBenPhone.ClientID %>").value = result["BenPhone"];
                    document.getElementById("<%= hfBCBSMappingFlag.ClientID %>").value = result["BCBSMappingFlag"];

                    document.getElementById("<%= lblEDIReqTo.ClientID %>").style.display = "none";
                    $find("<%= rcbEDIReqTo.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= hfPayerType.ClientID %>").value = result["PayerType"];

                    $find("<%= rwVOI.ClientID %>").show();
                    $find("<%= rtbPatNameValue.ClientID %>").focus();
                }
                else {
                    alert(result["OutPut"]);
                }
                $find("<%=ralpVOIQueue.ClientID %>").hide("<%=tblVOIQueue.ClientID %>");
                $find("<%=ralpVOIQueue.ClientID %>").hide("<%=tblVOI.ClientID %>");
            }

            function GetVOIWindowFailure(result) {
                alert(result.get_message());
            }

            function imgDistribute_OnClientClick(sender) {
                if (!confirm("Are you sure you want to distribute?"))
                    return false;
                else
                    PageMethods.DistributeTo($find("<%= rcbUsers.ClientID%>").get_value(), AssignForwardToSuccess, AssignForwardToFailure);
                return false;
            }

            function imgAssignForwardTo_OnClientClick(sender, IDName) {
                var rgVOIQueue = $find("<%= rgVOIQueue.ClientID %>").get_masterTableView();
                var rowIndex = sender.parentElement.parentElement.rowIndex - 1;
                rgVOIQueue.clearSelectedItems();
                rgVOIQueue.get_dataItems()[rowIndex].set_selected(true);
                var EDIWorkQueID = $find("rgVOIQueue").get_masterTableView().get_dataItems()[rowIndex].getDataKeyValue("edi_voi_work_que_id");
                if (IDName == "imgAssignToMe") {
                    if (!confirm("Are you sure you want to assign this transaction to you (" + ('<%= Session("Username") %>') + ")?"))
                        return false;
                    else
                        PageMethods.AssignForwardTo(EDIWorkQueID, '<%= Session("org_usr_id") %>', "ASSIGN_TO", AssignForwardToSuccess, AssignForwardToFailure);
                }
                else {
                    if (!confirm("Are you sure you want to forward to Account Manager?"))
                        return false;
                    else
                        PageMethods.AssignForwardTo(EDIWorkQueID, "", "FORWARD_TO", AssignForwardToSuccess, AssignForwardToFailure);
                }
                return false;
            }

            function AssignForwardToSuccess(result) {
                if (result.split("|")[0] != "SUCCESS")
                    alert(result.split("|")[1]);
                clearSelRecord = true;
                BindrgVOIQueue();
            }

            function AssignForwardToFailure(result) {
                alert(result.get_message());
            }

            function ramVOIQueue_OnRequestStart(sender, args) {
                if ((args.get_eventTarget().indexOf("lnkInsCardFrontImg") >= 0) || (args.get_eventTarget().indexOf("lnkInsCardBackImg") >= 0) || (args.get_eventTarget().indexOf("lnkFrontImg") >= 0) || (args.get_eventTarget().indexOf("lnkBackImg") >= 0) || (args.get_eventTarget().indexOf("lnkViewImage") >= 0) || (args.get_eventTarget().indexOf("imgEDIRejRea") >= 0) || (args.get_eventTarget().indexOf("imgEDIReport") >= 0))
                    args.set_enableAjax(false);
            }

            function rwVOI_OnClientClose(sender, args) {
                document.getElementById("<%= hfEligPayerID.ClientId %>").value = "";
                document.getElementById("<%= hfReqForDate.ClientID %>").value = "";
                document.getElementById("<%= hfLocBenPhone.ClientID %>").value = "";
                document.getElementById("<%= hfHomeBenPhone.ClientID %>").value = "";
                document.getElementById("<%= hfPMInsCarID.ClientID %>").value = "";
                document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                $find("<%= rcbEDIReqTo.ClientID %>").get_items().clear();
            }

            // Carrier URL - Begin
            function imgWebsite_OnClientClick(sender) {
                BindUrl();
                return false;
            }

            function BindUrl() {
                var rgUrlWebsite = $find("<%= rgUrlWebsite.ClientID %>").get_masterTableView();
                wsPreAuthQueue.GetCarrierWebsite(document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, GetCarrierWebsiteSuccess, GetCarrierWebsiteFailure);
            }

            function GetCarrierWebsiteSuccess(UrlList) {
                var rgUrlWebsite = $find("<%= rgUrlWebsite.ClientID %>").get_masterTableView();
                if (UrlList.length > 0) {
                    if (UrlList[0].ErrMsg == "SUCCESS") {
                        rgUrlWebsite.set_virtualItemCount(UrlList[0].RowCount);
                        rgUrlWebsite.set_dataSource(UrlList);
                        rgUrlWebsite.dataBind();
                        $find("<%= rwWebSiteAddress.ClientID  %>").show();
                    }
                    else {
                        alert(UrlList[0].ErrMsg);
                    }
                }
                else {
                    EmptyGridCarrierWebsite();
                }
            }

            function GetCarrierWebsiteFailure(result) {
                alert(result.get_message());
            }

            function rgUrlWebsite_OnRowDataBound(sender, args) {
                // manually set the hyperlink's title
                var item = args.get_item();
                var dataItem = args.get_dataItem();
                var link = item.get_cell("urldescription").getElementsByTagName("a")[0];
                link.innerHTML = dataItem.URL;
                link.href = dataItem.URL;
                link.title = dataItem.URL;
            }

            function rgUrlWebsite_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (100 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = dataHeight + "px";
                    }
                }
            }

            function EmptyGridCarrierWebsite() {
                $find("<%=rgUrlWebsite.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgUrlWebsite.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwWebSiteAddress.ClientID  %>").show();
                return false;
            }

            function rwWebSiteAddress_OnClientShow(sender, args) {
                rgUrlWebsite_GridCreated($find("<%= rgUrlWebsite.ClientID %>"), '')
            }
            // Carrier URL - End

            function lnkVOICarrierInfo(sender) {
                $find("<%= rtbVOICInsInsurance.ClientID %>").set_value("");
                $find("<%= rtbVOICInsAddress1.ClientID %>").set_value("");
                $find("<%= rtbVOICInsAddress2.ClientID %>").set_value("");
                $find("<%= rtbVOICInsCity.ClientID %>").set_value("");
                $find("<%= rtbVOICInsState.ClientID %>").set_value("");
                $find("<%= rtbVOICInsZip.ClientID %>").set_value("");

                $find("<%= rtbSMC.ClientID %>").set_value("");
                $find("<%= rtbSMCAddress.ClientID %>").set_value("");
                $find("<%= rtbSMCAddress2.ClientID %>").set_value("");
                $find("<%= rtbSMCCity.ClientID %>").set_value("");
                $find("<%= rtbSMCState.ClientID %>").set_value("");
                $find("<%= rtbSMCZip.ClientID %>").set_value("");

                $find("<%= rtbLocalCar.ClientID %>").set_value("");
                $find("<%= rtbLocCarAdd1.ClientID %>").set_value("");
                $find("<%= rtbLocCarAdd2.ClientID %>").set_value("");
                $find("<%= rtbLocCarCity.ClientID %>").set_value("");
                $find("<%= rtbLocCarState.ClientID %>").set_value("");
                $find("<%= rtbLocCarZip.ClientID %>").set_value("");

                wsPMSystem.GetCarrierInsuranceInfo(document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, GetCarrierInsuranceInfoSuccess, GetCarrierInsuranceInfoFailure);
                return false;
            }

            function GetCarrierInsuranceInfoSuccess(result) {
                if (result["OutPut"] == "SUCCESS") {
                    $find("<%= rtbVOICInsInsurance.ClientID %>").set_value(result["InsCarrier"]);
                    $find("<%= rtbVOICInsAddress1.ClientID %>").set_value(result["Address1"]);
                    $find("<%= rtbVOICInsAddress2.ClientID %>").set_value(result["Address2"]);
                    $find("<%= rtbVOICInsCity.ClientID %>").set_value(result["City"]);
                    $find("<%= rtbVOICInsState.ClientID %>").set_value(result["State"]);
                    $find("<%= rtbVOICInsZip.ClientID %>").set_value(result["Zip"]);

                    $find("<%= rtbSMC.ClientID %>").set_value(result["SoftcareCarrier"]);
                    $find("<%= rtbSMCAddress.ClientID %>").set_value(result["SoftcareAddress1"]);
                    $find("<%= rtbSMCAddress2.ClientID %>").set_value(result["SoftcareAddress2"]);
                    $find("<%= rtbSMCCity.ClientID %>").set_value(result["SoftcareCity"]);
                    $find("<%= rtbSMCState.ClientID %>").set_value(result["SoftcareState"]);
                    $find("<%= rtbSMCZip.ClientID %>").set_value(result["SoftcareZip"]);
                    if (result["SoftcareCarrier"] == "")
                        document.getElementById("<%= lblNoInsMap.ClientID %>").innerHTML = "NO INSURANCE MAPPING";
                    else
                        document.getElementById("<%= lblNoInsMap.ClientID %>").innerHTML = "";

                    $find("<%= rtbLocalCar.ClientID %>").set_value(result["LocalCarrier"]);
                    $find("<%= rtbLocCarAdd1.ClientID %>").set_value(result["LocalAddress1"]);
                    $find("<%= rtbLocCarAdd2.ClientID %>").set_value(result["LocalAddress2"]);
                    $find("<%= rtbLocCarCity.ClientID %>").set_value(result["LocalCity"]);
                    $find("<%= rtbLocCarState.ClientID %>").set_value(result["LocalState"]);
                    $find("<%= rtbLocCarZip.ClientID %>").set_value(result["LocalZip"]);

                    $find("<%= rwVOICarrierInfo.ClientID %>").set_title("Carrier Info - " + result["PrimaryInsLastName"] + " , " + result["PrimartyInsFirstName"]);
                    $find("<%= rwVOICarrierInfo.ClientID %>").show();
                } else {
                    alert(result["OutPut"]);
                }
            }

            function GetCarrierInsuranceInfoFailure(result) {
                alert(result.get_message());
            }

            function chkHomeCar_onclick(sender) {
                if (sender.checked) {
                    $find("<%= rtbBenefitPh.ClientID %>").set_value(document.getElementById("<%= hfHomeBenPhone.ClientID %>").value);
                    document.getElementById("<%= chkLocalCar.ClientID %>").checked = false;
                }
                else {
                    if (document.getElementById("<%= chkLocalCar.ClientID %>").checked == false)
                        return false;
                }
            }

            function chkLocalCar_onclick(sender) {
                if (sender.checked) {
                    $find("<%= rtbBenefitPh.ClientID %>").set_value(document.getElementById("<%= hfLocBenPhone.ClientID  %>").value);
                    document.getElementById("<%= chkHomeCar.ClientID %>").checked = false;
                }
                else {
                    if (document.getElementById("<%= chkHomeCar.ClientID %>").checked == false)
                        return false;
                }
            }

            function chkHCNPI_onclick(sender) {
                if (sender.checked) {
                    document.getElementById("<%= chkProvNPI.ClientID %>").checked = false;
                } else {
                    if (document.getElementById("<%= chkProvNPI.ClientID %>").checked == false)
                        return false;
                }
            }

            function chkProvNPI_onclick(sender) {
                if (sender.checked) {
                    document.getElementById("<%= chkHCNPI.ClientID %>").checked = false;
                }
                else {
                    if (document.getElementById("<%= chkHCNPI.ClientID %>").checked == false)
                        return false;
                }
            }

            function rcbRequestType_OnClientSelectedIndexChanged(sender, args) {
                if (document.getElementById("<%= hfBCBSMappingFlag.ClientID %>").value == "Y" && sender.get_value() == "EDI") {
                    document.getElementById("<%= lblEDIReqTo.ClientID %>").style.display = "";
                    $find("<%= rcbEDIReqTo.ClientID %>").get_element().style.display = "";
                    $find("<%= rcbEDIReqTo.ClientID %>").enable();
                    $find("<%= rcbEDIReqTo.ClientID %>").clearSelection();
                }
                else {
                    document.getElementById("<%= lblEDIReqTo.ClientID %>").style.display = "none";
                    $find("<%= rcbEDIReqTo.ClientID %>").get_element().style.display = "none";
                }

                if (sender.get_value() == "EDI" && ($find("<%= rtbSourceValue.ClientID %>").get_value() != "EDI_NOT_AVAILABLE")) {
                    document.getElementById("<%= ImgRealTimeReq.ClientID %>").style.display = "";
                }
                else {
                    document.getElementById("<%= ImgRealTimeReq.ClientID %>").style.display = "none";
                }
            }

            function rcbEDIReqTo_OnClientItemsRequesting(sender, args) {
                args.get_context()["PM_INS_CAR_ID"] = document.getElementById("<%= hfPMInsCarID.ClientID %>").value;
                args.get_context()["GRP_ID"] = document.getElementById("<%=  hfGrpID.ClientID %>").value;
            }

            function rcbEDIReqTo_OnClientItemsRequested(sender, args) {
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
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                sender.hideDropDown();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbRespType_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() == "Select") {
                    document.getElementById("<%= tdCompleteFlag.ClientID %>").style.display = "none";
                    document.getElementById("<%= tdDummy.ClientID %>").style.display = "";
                } else {
                    document.getElementById("<%= tdCompleteFlag.ClientID %>").style.display = "";
                    document.getElementById("<%= tdDummy.ClientID %>").style.display = "none";

                    if (sender.get_value() == "ACTIVE") {
                        document.getElementById("<%= chkComplete.ClientID %>").checked = true;
                    }
                    else {
                        document.getElementById("<%= chkComplete.ClientID %>").checked = false;
                    }
                }
            }

            function chkComplete_onclick(sender) {
                if (($find("<%= rcbRespType.ClientID %>").get_value() == "ACTIVE") && (sender.checked == false)) {
                    return false;
                } else {
                    if (sender.checked == true) {
                        if (!confirm("Are you sure you want to complete this transaction?")) {
                            return false;
                        }
                    }
                }
            }

            // History - Begin
            function imgRespHist_OnClientClick(sender) {
                BindVOIHistory();
                return false;
            }

            function BindEDIRejReaHistorySuccess(EDIRejReaHistoryList) {
                var rgEDIRejReaHistory = $find("<%= rgEDIRejReaHistory.ClientID %>").get_masterTableView();
                if (EDIRejReaHistoryList.length > 0) {
                    if (EDIRejReaHistoryList[0].ErrMsg == "SUCCESS") {
                        rgEDIRejReaHistory.set_dataSource(EDIRejReaHistoryList);
                        rgEDIRejReaHistory.dataBind();
                        $find("<%= rwVOIHistory.ClientID  %>").show();
                    }
                    else {
                        alert(EDIRejReaHistoryList[0].ErrMsg);
                    }
                }
                else {
                    EmptyEDIRejReaHistoryGrid();
                }
                $find("<%= ralpVOIQueue.ClientID %>").hide("<%= tblVOIHistory.ClientID %>");
            }

            function BindEDIRejReasonsFailure(result) {
                alert(result.get_message());
            }

            function EmptyEDIRejReaHistoryGrid() {
                $find("<%=rgEDIRejReaHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgEDIRejReaHistory.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwVOIHistory.ClientID  %>").show();
                return false;
            }

            function rwVOIHistory_OnClientShow(sender, args) {
                rgVOIHistory_GridCreated($find("<%= rgVOIHistory.ClientID %>"), '');
                rgEDIRejReasons_GridCreated($find("<%= rgEDIRejReaHistory.ClientID %>"), '');
            }

            function rgVOIHistory_OnCommand(sender, args) {
                BindVOIHistory();
                args.set_cancel(true);
            }

            function rgVOIHistory_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "0px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = 160 + "px";
                        $find(sender.get_id()).GridHeaderDiv.style.marginRight = "17px";
                        $find(sender.get_id()).GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgVOIHistory_OnRowSelected(sender, args) {
                $find("<%= ralpVOIQueue.ClientID %>").show("<%= tblVOIHistory.ClientID %>");
                PageMethods.BindEDIRejReasons(args.getDataKeyValue("EDIVOIWorkQueID"), args.getDataKeyValue("EDI270OutDetID"), BindEDIRejReaHistorySuccess, BindEDIRejReasonsFailure);
                return false;
            }

            function BindVOIHistory() {
                var rgVOIHistory = $find("<%= rgVOIHistory.ClientID %>").get_masterTableView();
                $find("<%= ralpVOIQueue.ClientID %>").show("<%= tblVOIHistory.ClientID %>");
                PageMethods.GetVOIHistory(document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, rgVOIHistory.get_currentPageIndex(), GetVOIHistorySuccess, GetVOIHistoryFailure);
            }

            function GetVOIHistorySuccess(VOIHistoryList) {
                var rgVOIHistory = $find("<%= rgVOIHistory.ClientID %>").get_masterTableView();
                if (VOIHistoryList.length > 0) {
                    if (VOIHistoryList[0].ErrMsg == "SUCCESS") {
                        rgVOIHistory.set_virtualItemCount(VOIHistoryList[0].RowCount);
                        rgVOIHistory.set_dataSource(VOIHistoryList);
                        rgVOIHistory.dataBind();
                        rgVOIHistory.selectItem(rgVOIHistory.get_dataItems()[0].get_element());
                    }
                    else {
                        alert(VOIHistoryList[0].ErrMsg.split("|")[1]);
                    }
                }
                else {
                    EmptyVOIHistoryGrid();
                    EmptyEDIRejReaHistoryGrid();
                }
                $find("<%= ralpVOIQueue.ClientID %>").hide("<%= tblVOIHistory.ClientID %>");
            }

            function GetVOIHistoryFailure(result) {
                $find("<%= ralpVOIQueue.ClientID %>").hide("<%= tblVOIHistory.ClientID %>");
                alert(result.get_message());
            }

            function EmptyVOIHistoryGrid() {
                $find("<%=rgVOIHistory.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%=rgVOIHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%=rgVOIHistory.ClientID %>").get_masterTableView().dataBind();
                return false;
            }

            function rgEDIRejReasons_GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (scrollArea != null) {
                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 250 + "px";
                    }
                }
            }

            function rgVOIHistory_OnRowDataBound(sender, args) {
                var imgEDIReport = args.get_item().findElement("imgEDIReport");
                imgEDIReport.setAttribute("rgVOIHistoryRowIndex", args.get_item().get_itemIndexHierarchical());

                if (args.get_item().get_dataItem().requestType == "EDI" || args.get_item().get_dataItem().requestType == "EDI_REALTIME")
                    imgEDIReport.style.display = "";
                else
                    imgEDIReport.style.display = "none";
            }

            // History - End    

            // Real Time Request - Begin

            function ImgRealTimeReq_OnClientClick(sender) {

                if (document.getElementById("<%= hfBCBSMappingFlag.ClientID %>").value == "Y") {
                    if ($find("<%= rcbEDIReqTo.ClientID %>").get_text() == "EDI Request To") {
                        alert("Please select any one of the carrier to send EDI request");
                        return false;
                    }

                    if ($find("<%= rcbEDIReqTo.ClientID %>").get_selectedItem() != null) {
                        if ($find("<%= rcbEDIReqTo.ClientID %>").get_selectedItem().get_attributes().getAttribute("EligPayerID") == "") {
                            alert("Eligibility Payer ID Missing");
                            return false;
                        }
                    }

                } else {
                    if ((document.getElementById("<%= hfEligPayerID.ClientId %>").value == "") || (document.getElementById("<%= hfEligPayerID.ClientId %>").value == undefined)) {
                        alert("Eligibility Payer ID Missing");
                        return false;
                    }
                }


                if ($find("<%= rtbPolicy.ClientID %>").get_value() != "") {
                    if ($find("<%= rtbPolicy.ClientID %>").get_value().length < 5) {
                        alert("Subscriber ID must be atleast 5 characters long.");
                        return false;
                    }
                }

                if (document.getElementById("<%= chkHCNPI.ClientID %>").checked == true) {
                    if (document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML != "") {
                        if (document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML.length != 10) {
                            alert("Group NPI must be 10 characters long.")
                            return false;
                        }
                        if (!(/^\d+$/.test(document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML))) {
                            alert("Group NPI must be all digits.")
                            return false;
                        }
                    } else {
                        alert("Group NPI must be 10 characters long.")
                        return false;
                    }
                }
                else if (document.getElementById("<%= chkProvNPI.ClientID %>").checked == true) {
                    if (document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML != "") {
                        if (document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML.length != 10) {
                            alert("Provider NPI must be 10 characters long.")
                            return false;
                        }
                        if (!(/^\d+$/.test(document.getElementById("<%= lblProvNPIDisp.ClientID %>").innerHTML))) {
                            alert("Provider NPI must be all digits.")
                            return false;
                        }
                    } else {
                        alert("Provider NPI must be 10 characters long.")
                        return false;
                    }
                }

                var EDIRequest = "Y";
                if (document.getElementById("<%= hfPayerType.ClientID %>").value == "BC BS") {

                    if ($find("<%= rtbPolicy.ClientID %>").get_value() != "") {
                        var substr = $find("rwVOI_C_rtbPolicy").get_value().substring(0, 3);
                        for (var j = 0; j < 3; j++) {
                            if (substr[j].match(/[a-z]/i)) {
                                //check first character is R for Federal Employee Program (FEP)
                                if (j == 0) {
                                    if (substr[j].toUpperCase() == "R") {
                                        EDIRequest = "Y";
                                        break;
                                    } else {
                                        EDIRequest = "Y";
                                    }
                                }
                                else {
                                    EDIRequest = "Y";
                                }
                            } else {
                                EDIRequest = "N";
                                break;
                            }
                        }
                    }
                }

                if (EDIRequest == "Y") {

                    $find("<%=ralpVOIQueue.ClientID %>").show("<%=tblVOI.ClientID %>");

                    var compFlag, subDOB, patDOB, NPIType, NPI, NPIName, reqForDate, insCarID, eligPayerID, eligPayerName;

                    if (document.getElementById("<%= chkComplete.ClientID  %>").checked)
                        compFlag = "Y"
                    else
                        compFlag = "N";

                    if ($find("<%= rdpSubDOBValue.ClientID %>").get_selectedDate() != null)
                        subDOB = $find("<%= rdpSubDOBValue.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    else
                        subDOB = "";

                    if ($find("<%= rdpPatDOB.ClientID %>").get_selectedDate() != null)
                        patDOB = $find("<%= rdpPatDOB.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    else
                        patDOB = "";

                    if (document.getElementById("<%= chkHCNPI.ClientID %>").checked == true)
                        NPIType = "GROUP";
                    else if (document.getElementById("<%= chkProvNPI.ClientID %>").checked == true)
                        NPIType = "INDIVIDUAL";

                    if (NPIType == "GROUP") {
                        if (document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML != "")
                            NPI = document.getElementById("<%= lblNPIdisp.ClientID %>").innerHTML;
                        else
                            NPI = "";
                        NPIName = document.getElementById("<%= lblHCName.ClientID %>").innerHTML;
                    } else {
                        NPI = "";
                        NPIName = "";
                    }

                    if (document.getElementById("<%= hfReqForDate.ClientID %>").value == "")
                        reqForDate = "";
                    else
                        reqForDate = document.getElementById("<%= hfReqForDate.ClientID %>").value;

                    insCarID = document.getElementById("<%= hfPMInsCarID.ClientID %>").value;

                    if (document.getElementById("<%= hfBCBSMappingFlag.ClientID %>").value == "Y") {
                        eligPayerID = $find("<%= rcbEDIReqTo.ClientID %>").get_selectedItem().get_attributes().getAttribute("EligPayerID");
                        eligPayerName = $find("<%= rcbEDIReqTo.ClientID %>").get_selectedItem().get_attributes().getAttribute("EligPayerName");
                    } else {
                        eligPayerID = "";
                        eligPayerName = "";
                    }

                    PageMethods.getEDIRealtimeResponse(document.getElementById("<%= hfGrpID.ClientID %>").value, document.getElementById("<%= hfHcID.ClientID %>").value, document.getElementById("<%= hfStuInsInfoId.ClientID %>").value, insCarID, document.getElementById("<%= hfEDIWorkQueID.ClientID %>").value, $find("<%= rcbRequestType.ClientID %>").get_value(), $find("<%= rtbRespComments.ClientID %>").get_value(), compFlag, $find("<%= rtbSubFirstNameValue.ClientID %>").get_value(), $find("<%= rtbSubLastNameValue.ClientID %>").get_value(), $find("<%= rcbSubGender.ClientID %>").get_value(), subDOB, $find("<%= rtbPatNameValue.ClientID %>").get_value(), $find("<%= rtbPatLastNameValue.ClientID %>").get_value(), $find("<%= rtbPatMIValue.ClientID %>").get_value(), $find("<%= rcbPatSuffix.ClientID %>").get_value(), $find("<%= rcbPatGender.ClientID %>").get_value(), patDOB, $find("<%= rtbPolicy.ClientID %>").get_value(), $find("<%= rcbRelation.ClientID %>").get_value(), NPIType, NPI, NPIName, new Date(reqForDate).format("MM-dd-yyyy"), eligPayerID, eligPayerName, getEDIRealtimeResponseSuccess, getEDIRealtimeResponseFailure);
                } else {
                    alert("BCBS Subscriber ID should start with 3 ALPHA characters or 'R' for Federal Plans. \nPlease check Subscriber ID or make a call or check online.");
                }
                return false;
            }

            function getEDIRealtimeResponseSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[2] == "N") {
                        $find("<%= rcbRequestType.ClientID %>").disable();

                        $find("<%= rcbRespType.ClientID %>").findItemByValue(result.split("|")[3]).select();
                        $find("<%= rcbRespType.ClientID %>").disable();

                        $find("<%= rbSave.ClientID %>").set_enabled(false);
                        $find("<%= rbClear.ClientID %>").set_enabled(false);

                        document.getElementById("<%= chkComplete.ClientID %>").checked = true;
                        document.getElementById("<%= chkComplete.ClientID %>").disabled = true;

                        $find("<%= rtbRespComments.ClientID %>").get_element().style.display = "none";
                        document.getElementById("<%= lblRespCommentsValue.ClientID %>").style.display = "";

                        document.getElementById("<%= lblEDIRespStatus.ClientID %>").style.display = "";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").style.display = "";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").innerHTML = result.split("|")[3];
                        $find("<%= rcbEDIReqTo.ClientID %>").disable();
                        document.getElementById("<%= ImgRealTimeReq.ClientID %>").style.display = "none";
                        closeRebindFlag = "Y";
                        currPageIndex = $find("<%=rgVOIQueue.ClientID %>").get_masterTableView().get_currentPageIndex();

                        $find("<%=ralpVOIQueue.ClientID %>").hide("<%=tblVOI.ClientID %>");

                    } else if (result.split("|")[2] == "Y") {
                        closeRebindFlag = "Y";
                        document.getElementById("<%= lblEDIRespStatus.ClientID %>").style.display = "";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").style.display = "";
                        document.getElementById("<%= lblEDIRespStatusValue.ClientID %>").innerHTML = result.split("|")[3];
                        showEDIResponseStatus = "Y";
                        document.getElementById("<%= hfEDIWorkQueID.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfLocBenPhone.ClientID %>").value = "";
                        document.getElementById("<%= hfHomeBenPhone.ClientID %>").value = "";
                        PageMethods.GetVOIWindow(result.split("|")[1], GetVOIWindowSuccess, GetVOIWindowFailure);
                        return false;
                    }
                } else {
                    alert(result.split("|")[1]);
                    $find("<%=ralpVOIQueue.ClientID %>").hide("<%=tblVOI.ClientID %>");
                }
            }

            function getEDIRealtimeResponseFailure(result) {
                $find("<%=ralpVOIQueue.ClientID %>").hide("<%=tblVOI.ClientID %>");
                alert(result.get_message());
            }

            // Real Time Request  - End

            function rbSave_OnClientClicking(sender, args) {
                var rcbRespType = $find("<%= rcbRespType.ClientID %>");
                var rtbRespComments = $find("<%= rtbRespComments.ClientID %>");
                var rcbRequestType = $find("<%= rcbRequestType.ClientID %>");
                var alertTxt = "";

                if (rcbRequestType.get_value() == "Select") {
                    if (alertTxt == "")
                        alertTxt = "Please select Request Type";
                    else
                        alertTxt = alertTxt + "\n Please select Request Type";
                }

                if (rcbRespType.get_value() == "Select") {
                    if (alertTxt == "")
                        alertTxt = "Please select Response Type";
                    else
                        alertTxt = alertTxt + "\n Please select Response Type";
                }

                if (rcbRespType.get_text() == "PENDING") {
                    if (alertTxt == "")
                        alertTxt = "Please select Valid Response Type";
                    else
                        alertTxt = alertTxt + "\n Please select Valid Response Type";
                }


                if (rtbRespComments.get_value() == "") {
                    if (alertTxt == "")
                        alertTxt = "Please enter Caller Notes";
                    else
                        alertTxt = alertTxt + "\n Please enter Caller Notes";
                }

                if (alertTxt != "") {
                    alert(alertTxt);
                    alertTxt = "";
                    args.set_cancel(true);
                }
            }

            function rbSave_OnClientClicked(sender, args) {
                var compFlag = "", subDOB = "", patDOB = "", PMInsCarID = "";
                if (document.getElementById("<%= chkComplete.ClientID %>").checked == true)
                    compFlag = "Y";
                else
                    compFlag = "N";

                $find("<%=ralpVOIQueue.ClientID %>").show("<%=tblVOI.ClientID %>");

                if ($find("<%= rdpSubDOBValue.ClientID %>").get_selectedDate() != null)
                    subDOB = $find("<%= rdpSubDOBValue.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                else
                    subDOB = "";

                if ($find("<%= rdpPatDOB.ClientID %>").get_selectedDate() != null)
                    patDOB = $find("<%= rdpPatDOB.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                else
                    patDOB = "";

                if (document.getElementById("<%= chkHomeCar.ClientID %>").checked) {
                    PMInsCarID = document.getElementById("<%= hfPMInsCarID.ClientID %>").value;
                    document.getElementById("<%= hfHomeBenPhone.ClientID %>").value = $find("<%= rtbBenefitPh.ClientID %>").get_value();
                }
                else if (document.getElementById("<%= chkLocalCar.ClientID  %>").checked) {
                    PMInsCarID = document.getElementById("<%= hfBillingPMInsCarID.ClientID %>").value;
                    document.getElementById("<%= hfLocBenPhone.ClientID %>").value = $find("<%= rtbBenefitPh.ClientID %>").get_value();
                }

                PageMethods.EDIUpdVOIQueue(document.getElementById("<%= hfEDIWorkQueID.ClientID %>").value, $find("<%= rcbRequestType.ClientID %>").get_value(), $find("<%= rtbSourceValue.ClientID %>").get_value(), $find("<%= rcbRespType.ClientID %>").get_value(), $find("<%= rtbRespComments.ClientID %>").get_value(), compFlag, $find("<%= rtbSubFirstNameValue.ClientID %>").get_value(), $find("<%= rtbSubLastNameValue.ClientID %>").get_value(), $find("<%= rcbSubGender.ClientID %>").get_value(), subDOB, $find("<%= rtbPatNameValue.ClientID %>").get_value(), $find("<%= rtbPatLastNameValue.ClientID %>").get_value(), $find("<%= rtbPatMIValue.ClientID %>").get_value(), $find("<%= rcbPatSuffix.ClientID %>").get_value(), $find("<%= rcbPatGender.ClientID %>").get_value(), patDOB, $find("<%= rtbPolicy.ClientID %>").get_value(), $find("<%= rcbRelation.ClientID %>").get_value(), $find("<%= rtbBenefitPh.ClientID %>").get_value(), PMInsCarID, EDIUpdVOIQueueSuccess, EDIUpdVOIQueueFailure);
                return false;
            }

            function EDIUpdVOIQueueSuccess(result) {
                $find("<%=ralpVOIQueue.ClientID %>").hide("<%=tblVOI.ClientID %>");
                if (result != "SUCCESS") {
                    alert(result);
                } else {                    
                    if (document.getElementById("<%= chkComplete.ClientID %>").checked == true) {
                        $find("<%= rwVOI.ClientID %>").close();
                        if ($find("<%=rgVOIQueue.ClientID %>").get_masterTableView().get_currentPageIndex() != 0)
                            currPageIndex = $find("<%=rgVOIQueue.ClientID %>").get_masterTableView().get_currentPageIndex();
                        clearSelRecord = false;                       
                        BindrgVOIQueue();
                    } else {
                        closeRebindFlag = "Y";
                    }                    
                }
            }

            function EDIUpdVOIQueueFailure(result) {
                alert(result.get_message());
            }

            function rbClear_OnClientClicked(sender, args) {
                closeRebindFlag = "N";
                $find("<%=ralpVOIQueue.ClientID %>").show("<%=tblVOI.ClientID %>");
                PageMethods.GetVOIWindow(document.getElementById("<%= hfEDIWorkQueID.ClientID %>").value, GetVOIWindowSuccess, GetVOIWindowFailure);
                return false;
            }

            function rbClose_OnClientClicked(sender, args) {
                document.getElementById("<%= hfStuInsInfoId.ClientID %>").value = "";
                $find("<%= rwVOI.ClientID %>").close();
                if (closeRebindFlag == "Y") {
                    clearSelRecord = false;
                    BindrgVOIQueue();
                }
            }
             //pagemethod calling for report when imgEDIReport button was clicked
            function imgEDIReport_OnClientClick(sender) {
                var rgVOIHistory = $find("<%= rgVOIHistory.ClientID %>");
                rgVOIHistory.get_masterTableView().clearSelectedItems();
                var rgVOIHistoryRowIndex = sender.getAttribute("rgVOIHistoryRowIndex");
                rgVOIHistory.get_masterTableView().get_dataItems()[rgVOIHistoryRowIndex].set_selected(true);
                document.getElementById("<%= hfHisEDIWorkQueID.ClientID %>").value = rgVOIHistory.get_masterTableView().get_dataItems()[rgVOIHistoryRowIndex].getDataKeyValue("EDIVOIWorkQueID");
                var ParamList = "+P_EDI_VOI_WORK_QUE_ID= " + document.getElementById("<%= hfHisEDIWorkQueID.ClientID %>").value;
                PageMethods.RunVOIQueueReport(ParamList, RunReportSuccess, RunReportFailure);
                return false;
            }

            window.onresize = function () {
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function imgbtnInsurance_OnClientClick() {
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfStudentid").value = document.getElementById("<%= hfStudentID.ClientID %>").value;
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfSelectedGrpID").value = document.getElementById("<%= hfGroupID.ClientID %>").value ;
                document.getElementById("<%= ucInsuranceInfo.ClientID%>_hfAddInsurance").value = "Yes";
                $find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance").get_masterTableView().rebind();
                $find("<%= rwInsurance.ClientID%>").set_title("Insurance -" + document.getElementById("<%= hfStutentName.ClientID %>").value + "(" + document.getElementById("<%= hfName.ClientID %>").value + ")");
                $find("<%= rwInsurance.ClientID%>").show();
                clearSelRecord = true;
                return false;
            }

            function rwInsurance_OnClientShow(sender, args) {
                $find('<%= ralpVOIQueue.ClientID %>').show('<%= divInsurance.ClientID %>');
                rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceInfo.ClientID %>" + "_rgInsurance"), '');
            }

            function rwInsurance_OnClientClose(sender, args) {
                document.getElementById("<%= ucInsuranceInfo.ClientID %>" + "_hfStudentid").value = "";
            }
            //pagemethod calling for report when imgEDIRejRea button was clicked
            function imgEDIRejRea_OnClientClick(sender, args) {
               $find("<%= ralpVOIQueue.ClientID %>").show("<%= tblVOIQueue.ClientID %>");               
               var ParamList = "+P_EDI_VOI_WORK_QUE_ID= " +document.getElementById("<%= hfEDIWorkQueID.ClientID %>").value;
                PageMethods.RunVOIQueueReport(ParamList, RunReportSuccess, RunReportFailure);
                return false;
            }
            function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                    }
                    $find("<%= ralpVOIQueue.ClientID %>").hide("<%= tblVOIQueue.ClientID %>");
                }

                function RunReportFailure() {
                    $find("<%= ralpVOIQueue.ClientID %>").hide("<%= tblVOIQueue.ClientID %>");
                    alert(retval.get_message());
                }


        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblVOIQueue" runat="server" style="table-layout: fixed" onkeydown="return tblVOIQueue_onkeydown(this,event);">
            <tr>
                <td align="right">
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbGetRecords" runat="server" Text="Get VOI Queue - F8" AutoPostBack="true"
                                    OnClientClicking="rbGetRecords_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbClearFilters" runat="server" Text="Clear Filter" AutoPostBack="false"
                                    OnClientClicking="rbClearFilters_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <asp:Label ID="lblUser" runat="server" Text="User:"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbUsers" runat="server" DataValueField="org_usr_id" OnClientItemsRequesting="rcbUsers_OnClientItemsRequesting"
                                    DataTextField="username" Width="300px" AutoPostBack="false" AppendDataBoundItems="true"
                                    OnClientItemsRequested="rcbUsers_OnClientItemsRequested" MarkFirstMatch="true"
                                    OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbUsers_OnClientSelectedIndexChanged">
                                    <WebServiceSettings Path="VOIQueue.aspx" Method="GetUsers">
                                    </WebServiceSettings>
                                    <ClientItemTemplate>
                                        #= Text #                                        
                                    </ClientItemTemplate>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <asp:ImageButton ID="imgDistribute" runat="server" ImageUrl="~/Picture/distribute.jpg"
                                    OnClientClick="return imgDistribute_OnClientClick(this);" ToolTip="Distribute"
                                    Width="32px" Height="25px" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblVOIQueueGrid" runat="server" style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgVOIQueue" runat="server" AllowFilteringByColumn="true" AllowSorting="true" PageSize="100"
                                    AllowPaging="true" PagerStyle-AlwaysVisible="true">                                    
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnCommand="rgVOIQueue_OnCommand" OnGridCreated="rgVOIQueue_OnGridCreated"
                                            OnRowDataBound="rgVOIQueue_OnRowDataBound" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" ClientDataKeyNames="edi_voi_work_que_id,stu_ins_info_id,stu_id,grp_id,student_name,name">
                                        <NoRecordsTemplate>
                                            No Records to Display.
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgVOI" runat="server" ImageUrl="~/Picture/telphone.png" Width="18px"
                                                        Height="18px" OnClientClick="return imgVOI_OnClientClick(this);" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Request Month" DataField="ReqForDate" AutoPostBackOnFilter="true"
                                                SortExpression="ReqForDate" AllowFiltering="true" FilterControlAltText="Filter ReqForDate column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="ReqForDate">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Owner" DataField="owner" AutoPostBackOnFilter="true"
                                                SortExpression="owner" AllowFiltering="true" FilterControlAltText="Filter owner column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="60%" UniqueName="owner">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Source" DataField="source" AutoPostBackOnFilter="true"
                                                SortExpression="source" AllowFiltering="true" FilterControlAltText="Filter source column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="source">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="200px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="School Name" DataField="name" AutoPostBackOnFilter="true"
                                                SortExpression="name" AllowFiltering="true" FilterControlAltText="Filter name column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="name">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="200px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Student Name" DataField="student_name" AutoPostBackOnFilter="true"
                                                SortExpression="student_name" AllowFiltering="true" FilterControlAltText="Filter student_name column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="student_name">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="150px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Carrier Name" DataField="vivature_payer_desc"
                                                AutoPostBackOnFilter="true" SortExpression="vivature_payer_desc" AllowFiltering="true"
                                                FilterControlAltText="Filter vivature_payer_desc column" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="70%" UniqueName="vivature_payer_desc">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="250px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Status" DataField="status" AutoPostBackOnFilter="true"
                                                SortExpression="status" AllowFiltering="true" FilterControlAltText="Filter status column"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="70%" UniqueName="status">
                                                <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="100px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Font-Bold="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgForwardTo" runat="server" ImageUrl="~/Picture/forwardto.png"
                                                        ToolTip="Forward to Account Manager" Width="17px" Height="17px" OnClientClick="return imgAssignForwardTo_OnClientClick(this,'imgForwardTo');" />
                                                </ItemTemplate>
                                                <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgAssignToMe" runat="server" ToolTip="Assign To Me" ImageUrl="~/Picture/Assign.png"
                                                        Width="20px" Height="20px" OnClientClick="return imgAssignForwardTo_OnClientClick(this,'imgAssignToMe');" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center"></HeaderStyle>
                                                <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" />
                                            </telerik:GridTemplateColumn>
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
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfPMInsCarID" runat="server" />
                    <asp:HiddenField ID="hfStuID" runat="server" />
                    <asp:HiddenField ID="hfHcID" runat="server" />
                    <asp:HiddenField ID="hfBillingPMInsCarID" runat="server" />
                </td>
            </tr>
            <tr>
                <td style="width: 100%;">
                    <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" KeepInScreenBounds="true"
                        Behaviors="Close, Move" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
                        OnClientClose="rwInsurance_OnClientClose">
                        <ContentTemplate>
                            <div id="divInsurance" runat="server">
                                <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />
                            </div>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
        <telerik:RadWindow EnableShadow="true" Skin="Web20" Behaviors="Move" KeepInScreenBounds="true"
            ID="rwVOI" Title="VOI" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
            Width="1100px" Height="500px" runat="server" Modal="true" OnClientClose="rwVOI_OnClientClose">
            <ContentTemplate>
                <asp:HiddenField ID="hfStuInsInfoId" runat="server" />
                <asp:HiddenField ID="hfStudentID" runat="server" />
                <asp:HiddenField ID="hfGroupID" runat="server" />
                <asp:HiddenField ID="hfStutentName" runat="server" />
                <asp:HiddenField ID="hfName" runat="server" />
                <asp:HiddenField ID="hfEDIWorkQueID" runat="server" />
                <asp:HiddenField ID="hfHomeBenPhone" runat="server" />
                <asp:HiddenField ID="hfLocBenPhone" runat="server" />
                <asp:HiddenField ID="hfBCBSMappingFlag" runat="server" />
                <asp:HiddenField ID="hfPayerType" runat="server" />
                <table id="tblVOI" runat="server" width="98%">
                    <tr>
                        <td style="padding-top: 0px; padding-bottom: 0px;">
                            <table width="100%" style="padding-top: 3px; padding-bottom: 3px; border-bottom-style: solid;
                                border-bottom-width: 1px; border-bottom-color: #808080;">
                                <tr>
                                    <td valign="top" style="width: 24%;">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td style="white-space: nowrap;">
                                                                <asp:Label ID="lblBenefitNo" Text="Benefit" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:ImageButton ID="imgPhone" runat="server" ImageUrl="~/Picture/telphone.png" Width="15px"
                                                                    OnClientClick="javascript:return false;" Height="15px" Style="cursor: default" />
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbBenefitPh" runat="server" MaxLength="80" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:ImageButton ID="imgWebsite" runat="server" ImageUrl="~/Picture/website.jpg"
                                                                    OnClientClick="return imgWebsite_OnClientClick(this);" ToolTip="Carrier Website Address"
                                                                    Width="18px" Height="18px" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td valign="top" style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkVOICarrierInfo" runat="server" OnClientClick="return lnkVOICarrierInfo(this)"
                                                                    Font-Bold="true" Text="Carrier Info"></asp:LinkButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                             <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td valign="top" style="white-space: nowrap;cursor:pointer">
                                                            <asp:ImageButton ID="imgbtnInsurance" runat="server" ImageUrl="~/Picture/InsuranceIcon.png" title="Insurance"
                                                            Width="20px" Height="20px" OnClientClick="return imgbtnInsurance_OnClientClick(this)" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="width: 27%">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td valign="top">
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:CheckBox ID="chkHomeCar" runat="server" onclick="return chkHomeCar_onclick(this);" />
                                                            </td>
                                                            <td valign="top" style="white-space: nowrap;">
                                                                <asp:Label ID="lblCarrierName" Text="Home Carrier: " runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td style="white-space: normal;">
                                                                <asp:Label ID="lblCarNameDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr id="trLocCar" runat="server" style="display: none;">
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:CheckBox ID="chkLocalCar" runat="server" onclick="return chkLocalCar_onclick(this);" />
                                                            </td>
                                                            <td valign="top" style="white-space: nowrap;">
                                                                <asp:Label ID="lbllocCarName" Text="Local Carrier:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lbllocCarNameValue" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="width: 24%">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td valign="top">
                                                                <asp:Label ID="lblSclName" Text="School:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblSclNameDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblGrpNum" Text="Group #:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblGrpNumDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblNPI" Text="NPI:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblNPIdisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                                <asp:Label ID="lblHCName" runat="server" SkinID="custom" Style="display: none;"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:CheckBox ID="chkHCNPI" runat="server" onclick="return chkHCNPI_onclick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblGrpTaxID" Text="Tax ID:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblDispGrpTaxID" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td valign="top" style="width: 24%">
                                        <table cellpadding="0" cellspacing="0">
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblProvName" Text="Provider:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblProvNameDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblProvNPI" Text="NPI:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblProvNPIDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:CheckBox ID="chkProvNPI" runat="server" onclick="return chkProvNPI_onclick(this);" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <table cellpadding="1" cellspacing="1">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblNetWork" Text="Network: " runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblNetWorkDisp" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                            <fieldset style="padding-bottom: 0px; padding-top: 0px;">
                                <legend>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblStuDetails" runat="server" Text="Student Information:"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </legend>
                                <table width="100%" style="padding-top: 3px; padding-bottom: 3px;">
                                    <tr>
                                        <td style="width: 60px;">
                                            <asp:Label ID="lblPatName" runat="server" Text="First Name:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 250px;">
                                            <telerik:RadTextBox ID="rtbPatNameValue" runat="server" Width="250px" TabIndex="1"
                                                Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 20px;">
                                            <asp:Label ID="lbPatMI" runat="server" Text="MI:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 30px;">
                                            <telerik:RadTextBox ID="rtbPatMIValue" MaxLength="2" runat="server" Width="30px"
                                                TabIndex="2" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 58px;">
                                            <asp:Label ID="lblPatLastName" runat="server" Text="Last Name:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 230px;">
                                            <telerik:RadTextBox ID="rtbPatLastNameValue" runat="server" TabIndex="3" Style="text-transform: uppercase"
                                                Width="230px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 20px;">
                                            <asp:Label ID="lblPatSuffix" runat="server" Text="Suffix:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadComboBox ID="rcbPatSuffix" runat="server" Width="50px" MarkFirstMatch="true"
                                                TabIndex="4" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith">
                                                <Items>
                                                    <telerik:RadComboBoxItem Selected="true" Value="" />
                                                    <telerik:RadComboBoxItem Text="II" Value="II" />
                                                    <telerik:RadComboBoxItem Text="III" Value="III" />
                                                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td style="width: 25px;">
                                            <asp:Label ID="lblPatDOB" runat="server" Text="DOB:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadDatePicker ID="rdpPatDOB" runat="server" Width="100px" MinDate="01-01-1900"
                                                TabIndex="5" DateInput-DateFormat="MM-dd-yyyy">
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 40px;">
                                            <asp:Label ID="lblPatGender" runat="server" Text="Gender:"></asp:Label>
                                        </td>
                                        <td style="width: 70px;">
                                            <telerik:RadComboBox ID="rcbPatGender" runat="server" Width="70px" TabIndex="6">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="" Value="" />
                                                    <telerik:RadComboBoxItem Text="MALE" Value="M" />
                                                    <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <fieldset style="padding-bottom: 0px; padding-top: 0px;">
                                <legend>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblSubDetails" runat="server" Text="Subscriber Information:"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 60px;">
                                            <asp:Label ID="lblSubFirstName" runat="server" Text="First Name:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 295px;">
                                            <telerik:RadTextBox ID="rtbSubFirstNameValue" runat="server" Width="295px" TabIndex="7"
                                                Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 58px;">
                                            <asp:Label ID="lblSubLastName" runat="server" Text="Last Name:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSubLastNameValue" runat="server" TabIndex="8" Style="text-transform: uppercase"
                                                Width="325px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 25px;">
                                            <asp:Label ID="lblSubDOB" runat="server" Text="DOB:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 100px;">
                                            <telerik:RadDatePicker ID="rdpSubDOBValue" runat="server" Width="100px" TabIndex="9"
                                                MinDate="01-01-1900" DateInput-DateFormat="MM-dd-yyyy">
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 40px;">
                                            <asp:Label ID="lblSubGender" runat="server" Text="Gender:"></asp:Label>
                                        </td>
                                        <td style="width: 70px;">
                                            <telerik:RadComboBox ID="rcbSubGender" runat="server" Width="70px" TabIndex="10">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="" Value="" />
                                                    <telerik:RadComboBoxItem Text="MALE" Value="M" />
                                                    <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                </Items>
                                            </telerik:RadComboBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 60px;">
                                            <asp:Label ID="lblPolicy" runat="server" Text="Policy #:"></asp:Label>
                                        </td>
                                        <td style="width: 295px;">
                                            <telerik:RadTextBox ID="rtbPolicy" Style="text-transform: uppercase;" runat="server"
                                                TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="30" Width="295px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 58px;">
                                            <asp:Label ID="lblRelation" runat="server" Text="Relation:"></asp:Label>
                                        </td>
                                        <td colspan="5" style="width: 270px;">
                                            <telerik:RadComboBox ID="rcbRelation" runat="server" SkinID="NoBold" OnClientKeyPressing="OnClientKeyPressing"
                                                Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                                Width="100px" TabIndex="12">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="" Value="" />
                                                    <telerik:RadComboBoxItem Text="SELF" Value="SELF" />
                                                    <telerik:RadComboBoxItem Text="SPOUSE" Value="SPOUSE" />
                                                    <telerik:RadComboBoxItem Text="CHILD" Value="CHILD" />
                                                    <telerik:RadComboBoxItem Text="OTHER" Value="OTHER" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            &nbsp;
                                            <asp:LinkButton ID="lnkInsCardFrontImg" runat="server" Text="ID Front" ForeColor="Blue"
                                                CommandArgument="Front" OnClick="lnkInsCardFrontImg_OnClick"></asp:LinkButton>
                                            <asp:HiddenField ID="hfFrontInsCardAttID" runat="server" />
                                            &nbsp;
                                            <asp:LinkButton ID="lnkInsCardBackImg" runat="server" Text="ID Back" ForeColor="Blue"
                                                CommandArgument="Back" OnClick="lnkInsCardBackImg_OnClick"></asp:LinkButton>
                                            <asp:HiddenField ID="hfBackInsCardAttID" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <table>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblReqDate" runat="server" Text="Request For Date:" SkinID="clsPreauthlblFont"
                                            Width="100px"></asp:Label>
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:Label ID="lblRequestType" Text="Request Type:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:Label ID="lblSource" runat="server" SkinID="clsPreauthlblFont" Text="Source:"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                    <td id="tdEDIReqTo" runat="server">
                                        <asp:Label ID="lblEDIReqTo" runat="server" SkinID="clsPreauthlblFont" Text="EDI Request To:"
                                            Style="display: none;"></asp:Label>
                                    </td>
                                    <td>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblEDIRespStatus" runat="server" SkinID="clsPreauthlblFont" Text="EDI Response: "></asp:Label>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblReqDateValue" runat="server" SkinID="NoBold" Width="100px"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbRequestType" runat="server" Width="100px" AppendDataBoundItems="true"
                                            Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                            OnClientSelectedIndexChanged="rcbRequestType_OnClientSelectedIndexChanged" TabIndex="13">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                                                <telerik:RadComboBoxItem Text="CALL" Value="CALL" />
                                                <telerik:RadComboBoxItem Text="EDI" Value="EDI" />
                                                <telerik:RadComboBoxItem Text="WEB " Value="WEB" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblReqMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbSourceValue" runat="server" ReadOnly="true" Width="180px" onkeydown="PreventBackSpaceTemp(this,event);">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td>
                                        <asp:ImageButton ID="imgEDIRejRea" Width="23px" Height="23px" runat="server" ImageUrl="~/Picture/ViewIcon.png"
                                            ToolTip="EDI Report" Style="display: none;" OnClientClick=" return imgEDIRejRea_OnClientClick(this)" />
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbEDIReqTo" runat="server" EmptyMessage="EDI Request To"
                                            EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                            OnClientItemsRequesting="rcbEDIReqTo_OnClientItemsRequesting" OnClientItemsRequested="rcbEDIReqTo_OnClientItemsRequested"
                                            AppendDataBoundItems="true" Filter="StartsWith" Width="350px" DropDownWidth="350px"
                                            Style="display: none;">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 60px;">
                                                            <asp:Label ID="lblEligPayerID" runat="server" Text="Payer ID"></asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblPayerName" runat="server" Text="Payer Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                        <table>
                                        <tr>
                                        <td align="left" style="width: 60px;">
                                        #= Attributes.EligPayerID #
                                        </td>
                                        <td>
                                       #= Text #
                                        </td>
                                        </tr>
                                        </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="VOIQueue.aspx" Method="GetEDIReqTo">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td>
                                        <asp:ImageButton ID="ImgRealTimeReq" Width="30px" Height="30px" runat="server" ImageUrl="~/Picture/EDIElig.jpg"
                                            OnClientClick="return ImgRealTimeReq_OnClientClick(this);" ToolTip="EDI Eligibility Request" />
                                    </td>
                                    <td>
                                        <asp:Label ID="lblEDIRespStatusValue" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                            <fieldset style="padding-bottom: 0px; padding-top: 0px">
                                <legend>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblRespInfo" runat="server" Text="Response Info: "></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </legend>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 90px;">
                                            <asp:Label ID="lblRespType" Text="Response Type:" runat="server" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td style="width: 240px;">
                                            <telerik:RadComboBox ID="rcbRespType" runat="server" Width="230px" AppendDataBoundItems="true"
                                                Filter="StartsWith" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientSelectedIndexChanged="rcbRespType_OnClientSelectedIndexChanged" TabIndex="14">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="Select" Value="Select" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="ACTIVE" Value="ACTIVE" />
                                                    <telerik:RadComboBoxItem Text="INACTIVE" Value="INACTIVE" />
                                                    <telerik:RadComboBoxItem Text="REJECTED" Value="REJECTED" />
                                                    <telerik:RadComboBoxItem Text="PENDING" Value="PENDING" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRespStatusMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                        <td id="tdCompleteFlag" runat="server" style="width: 550px;">
                                            <asp:CheckBox ID="chkComplete" runat="server" Text="Complete" TabIndex="15" onclick="return chkComplete_onclick(this)" />
                                        </td>
                                        <td id="tdDummy" runat="server" valign="top" style="width: 550px;">
                                        </td>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgRespHist" Width="30px" Height="30px" runat="server" TabIndex="16"
                                                ImageUrl="~/Picture/History.jpg" OnClientClick="return imgRespHist_OnClientClick(this);"
                                                ToolTip="Response History" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblRespComments" runat="server" Text="Caller Notes:" SkinID="clsPreauthlblFont"></asp:Label>
                                        </td>
                                        <td colspan="2">
                                            <telerik:RadTextBox ID="rtbRespComments" runat="server" TextMode="MultiLine" Height="50px"
                                                SkinID="clsPreAuthrtbFont" TabIndex="17" Width="98%">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblRespCommentsValue" runat="server" SkinID="clsPreAuthrtbFont"></asp:Label>
                                            <asp:Label ID="lblRespCommentMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                            <table width="100%" cellpadding="0" cellspacing="0">
                                <tr>
                                    <td align="center" style="padding: 0px">
                                        <telerik:RadButton ID="rbSave" runat="server" TabIndex="18" ToolTip="Save" Text="Save"
                                            OnClientClicked="rbSave_OnClientClicked" OnClientClicking="rbSave_OnClientClicking"
                                            AutoPostBack="false" Width="80px">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbClear" runat="server" TabIndex="19" ToolTip="Clear all"
                                            Text="Clear all" OnClientClicked="rbClear_OnClientClicked" AutoPostBack="false"
                                            Width="80px">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbClose" runat="server" TabIndex="20" ToolTip="Close" Text="Close"
                                            AutoPostBack="false" OnClientClicked="rbClose_OnClientClicked" Width="80px">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <telerik:RadWindow ID="rwWebSiteAddress" runat="server" Behaviors="Close, Move" KeepInScreenBounds="true"
                                Title="Carrier Website Address" Opacity="100" VisibleStatusbar="false" DestroyOnClose="true"
                                Width="600px" Height="200px" Modal="true" OnClientShow="rwWebSiteAddress_OnClientShow">
                                <ContentTemplate>
                                    <telerik:RadGrid ID="rgUrlWebsite" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                        Width="580px">
                                        <ClientSettings>
                                            <Scrolling AllowScroll="true" />
                                            <ClientEvents OnCommand="function(){}" OnRowDataBound="rgUrlWebsite_OnRowDataBound"
                                                OnGridCreated="rgUrlWebsite_GridCreated" />
                                        </ClientSettings>
                                        <MasterTableView HeaderStyle-HorizontalAlign="Center">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    There are no records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <Columns>
                                                <telerik:GridHyperLinkColumn UniqueName="urldescription" HeaderText="Carrier Webiste"
                                                    DataTextField="URL" DataNavigateUrlFields="URL" Target="_blank" ItemStyle-Font-Bold="false"
                                                    ItemStyle-ForeColor="Blue">
                                                    <HeaderStyle Font-Bold="true" />
                                                </telerik:GridHyperLinkColumn>
                                                <telerik:GridBoundColumn HeaderText="User ID" UniqueName="UserID" DataField="UserID"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn HeaderText="Password" UniqueName="Password" DataField="Password"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px">
                                                </telerik:GridBoundColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid></ContentTemplate>
                            </telerik:RadWindow>
                            <asp:HiddenField ID="hfEligPayerID" runat="server" />
                            <asp:HiddenField ID="hfReqForDate" runat="server" />
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwVOIHistory" Title="View History" runat="server" Width="1100px"
            Height="405px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
            EnableShadow="true" Opacity="100" KeepInScreenBounds="true" OnClientShow="rwVOIHistory_OnClientShow">
            <ContentTemplate>
                <table id="tblVOIHistory" runat="server" width="100%" style="table-layout: fixed">
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfHisEDIWorkQueID" runat="server" />
                            <telerik:RadGrid ID="rgVOIHistory" runat="server" AutoGenerateColumns="false" AllowSorting="false"
                                Width="100%" PageSize="10" AllowPaging="true" PagerStyle-AlwaysVisible="true"
                                PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="rgVOIHistory_OnCommand" OnRowDataBound="rgVOIHistory_OnRowDataBound"
                                        OnGridCreated="rgVOIHistory_GridCreated" OnRowSelected="rgVOIHistory_OnRowSelected" />
                                    <Selecting AllowRowSelect="true" />
                                </ClientSettings>
                                <MasterTableView HeaderStyle-HorizontalAlign="Center" Width="100%" ClientDataKeyNames="EDIVOIWorkQueID,EDI270OutDetID">
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn HeaderText="User" UniqueName="userName" DataField="userName"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                            HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Req Type" UniqueName="requestType" DataField="requestType"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                            HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Req Date" UniqueName="requestDate" DataField="requestDate"
                                            DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="80px" HeaderStyle-VerticalAlign="Top">
                                            <ItemStyle HorizontalAlign="Center" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Req For Date" UniqueName="requestForDate" DataField="requestForDate"
                                            DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="100px" HeaderStyle-VerticalAlign="Top">
                                            <ItemStyle HorizontalAlign="Center" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Payer ID" UniqueName="BCBSEligPayerID" DataField="BCBSEligPayerID"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="60px"
                                            HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Status" UniqueName="status" DataField="status"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                            HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn UniqueName="EDIReport" DataField="EDIReport" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-Font-Bold="true" HeaderStyle-Width="30px" HeaderStyle-VerticalAlign="Top"
                                            ItemStyle-HorizontalAlign="Center">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgEDIReport" runat="server" Width="18px" Height="18px" OnClientClick="return imgEDIReport_OnClientClick(this)"
                                                     ImageUrl="~/Picture/ViewIcon.png" ToolTip="EDI Report" />
                                            </ItemTemplate>
                                            <ClientItemTemplate>
                                            </ClientItemTemplate>
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn HeaderText="Response Date" UniqueName="responseDate" DataField="responseDate"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px"
                                            HeaderStyle-VerticalAlign="Top">
                                            <ItemStyle HorizontalAlign="Center" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Caller Notes" UniqueName="memo" DataField="memo"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="200px"
                                            HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridCheckBoxColumn DataField="completeFlag" DataType="System.Boolean" HeaderText="Complete?"
                                            UniqueName="completeFlag">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px"
                                                Wrap="false" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" Wrap="false" />
                                        </telerik:GridCheckBoxColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblEDIReaHistory" runat="server" Text="EDI Rejected Reasons:"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgEDIRejReaHistory" runat="server" AutoGenerateColumns="false"
                                AllowSorting="false" Width="100%">
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                    <ClientEvents OnCommand="function(){}" OnGridCreated="rgEDIRejReasons_GridCreated" />
                                </ClientSettings>
                                <MasterTableView Width="100%">
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridBoundColumn HeaderText="Segment" UniqueName="rejectFrom" DataField="rejectFrom"
                                            HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="150px"
                                            ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Reject Reason Desc" UniqueName="rejectReasonDesc"
                                            DataField="rejectReasonDesc" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="200px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Followup Action Desc" UniqueName="followupActionDesc"
                                            DataField="followupActionDesc" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="200px" ItemStyle-VerticalAlign="Top" HeaderStyle-VerticalAlign="Top">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
        <telerik:RadWindow ID="rwVOICarrierInfo" runat="server" KeepInScreenBounds="true"
            Width="910px" Title="Carrier Info" Modal="true" Height="320px" Behaviors="Close, Move"
            VisibleStatusbar="false" DestroyOnClose="true">
            <ContentTemplate>
                <table width="100%">
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblVOICarrierInfo" Text="[ Carrier Info - BlueOcean ]" runat="server"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblVOICInsCarrier" runat="server" Text="Carrier"></asp:Label>
                                        </td>
                                        <td colspan="5" style="width: 250px">
                                            <telerik:RadTextBox ID="rtbVOICInsInsurance" Style="text-transform: uppercase;" TabIndex="600"
                                                MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblVOIInstAddress1" runat="server" Text="Address1"></asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbVOICInsAddress1" Style="text-transform: uppercase;" MaxLength="60"
                                                ReadOnly="true" Width="200px" TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Enabled="true" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblVOICInsAddress2" onKeyDown="preventBackspace();" runat="server"
                                                Text="Address2"></asp:Label>
                                        </td>
                                        <td style="width: 205px">
                                            <telerik:RadTextBox ID="rtbVOICInsAddress2" Style="text-transform: uppercase;" MaxLength="40"
                                                Enabled="true" TabIndex="602" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                                ReadOnly="true" Width="195px" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblVOICInsCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbVOICInsCity" Style="text-transform: uppercase;" runat="server"
                                                TabIndex="603" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true"
                                                Width="190px" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblVOICInsState" runat="server" Text="State"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbVOICInsState" Style="text-transform: uppercase;" MaxLength="2"
                                                TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true"
                                                Width="60px" Text="" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblVOIInsZip" runat="server" Text="Zip"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbVOICInsZip" Style="text-transform: uppercase;" MaxLength="10"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="200px"
                                                TabIndex="605" runat="server" Text="" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblSMCHead" Text="[ Softcare Mapped Carrier ]" runat="server"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblSMC" runat="server" Text="Carrier"></asp:Label>
                                        </td>
                                        <td colspan="5" style="width: 250px">
                                            <telerik:RadTextBox ID="rtbSMC" Style="text-transform: uppercase;" TabIndex="600"
                                                MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblSMCAddress" runat="server" Text="Address1"></asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbSMCAddress" Style="text-transform: uppercase;" MaxLength="60"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="200px" ReadOnly="true"
                                                TabIndex="601" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="true" runat="server">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblSMCAddress2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                        </td>
                                        <td style="width: 205px">
                                            <telerik:RadTextBox ID="rtbSMCAddress2" Style="text-transform: uppercase;" MaxLength="40"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Enabled="true" TabIndex="602"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true" Width="195px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblSMCCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbSMCCity" Style="text-transform: uppercase;" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="603" MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Width="190px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblSMCState" runat="server" Text="State"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSMCState" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="60px" Text="">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblSMCZip" runat="server" Text="Zip"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbSMCZip" Style="text-transform: uppercase;" MaxLength="10"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="200px"
                                                TabIndex="605" runat="server" Text="" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="6" align="center">
                                            <asp:Label ID="lblNoInsMap" runat="server" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <fieldset>
                                <legend>
                                    <asp:Label ID="lblLocalCarHead" Text="[ Local Carrier ]" runat="server"></asp:Label>
                                </legend>
                                <table>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblLocalCar" runat="server" Text="Carrier"></asp:Label>
                                        </td>
                                        <td colspan="5" style="width: 250px">
                                            <telerik:RadTextBox ID="rtbLocalCar" Style="text-transform: uppercase;" TabIndex="600"
                                                MaxLength="60" Width="530px" runat="server" ReadOnly="true" Enabled="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </telerik:RadTextBox>
                                        </td>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblLocCarAdd1" runat="server" Text="Address1"></asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbLocCarAdd1" Style="text-transform: uppercase;" MaxLength="60"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" TabIndex="601"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="true" runat="server" Width="200px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 100px">
                                            <asp:Label ID="lblLocCarAdd2" onKeyDown="preventBackspace();" runat="server" Text="Address2"></asp:Label>
                                        </td>
                                        <td style="width: 205px">
                                            <telerik:RadTextBox ID="rtbLocCarAdd2" Style="text-transform: uppercase;" MaxLength="40"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Enabled="true" TabIndex="602"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" runat="server" ReadOnly="true" Width="195px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblLocCarCity" onKeyDown="preventBackspace();" runat="server" Text="City"> </asp:Label>
                                        </td>
                                        <td style="width: 200px">
                                            <telerik:RadTextBox ID="rtbLocCarCity" Style="text-transform: uppercase;" runat="server"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="603" MaxLength="40"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Width="190px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblLocCarState" runat="server" Text="State"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbLocCarState" Style="text-transform: uppercase;" MaxLength="2"
                                                onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="604" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                runat="server" ReadOnly="true" Width="60px" Text="">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblLocCarZip" runat="server" Text="Zip"> </asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbLocCarZip" Style="text-transform: uppercase;" MaxLength="10"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="200px"
                                                TabIndex="605" runat="server" Text="" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                             <asp:HiddenField ID="hfParam" runat="server" />
                                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </fieldset>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
