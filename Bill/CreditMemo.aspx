<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreditMemo.aspx.vb" Inherits="Bill_CreditMemo" %>

<%@ Register Src="~/Tools/ucDebitMemo.ascx" TagName="ucDebitMemo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server"> 
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body >
    <form id="frmCreditMemo" runat="server">
        <telerik:RadScriptManager ID="rsmCreditMemo" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCreditMemo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbCreditMemo" runat="server">
            <script type="text/javascript">
                var MemoDetailXML, AmountAlertFlag = "N", populateAllRec = "N", selectedItem;
                var CurrentUpdatedControl = "";
                function pageLoad() {
                    if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                        $telerik.findElement(document, "imgBtnDel").style.display = "none";
                        $telerik.findControl(document, "rcbBillNum").set_visible(false);
                        $telerik.findControl(document, "rtbDescription").disable();
                        $telerik.findControl(document, "rtbMemo").disable();
                        var rfvDescription = document.getElementById($find("<%=rtbDescription.ClientID%>").get_id().replace("rtbDescription", "rfvDescription"));
                        ValidatorEnable(rfvDescription, false);
                        var rfvMemo = document.getElementById($find("<%=rtbMemo.ClientID%>").get_id().replace("rtbMemo", "rfvMemo"));
                        ValidatorEnable(rfvMemo, false);
                        $telerik.findControl(document, "rtbReason").disable();
                        $telerik.findControl(document, "rdpgldate").set_enabled(false);
                        $telerik.findControl(document, "rdpbilldate").set_enabled(false);
                        $telerik.findElement(document, "imgBtnSave").style.display = "none";
                        $telerik.findElement(document, "imgBtnCancel").style.display = "none";
                        $telerik.findElement(document, "lblTitBillDtl").style.display = "none";
                        $telerik.findElement(document, "lblF4Title").style.display = '';
                        BindEmptyMemoDetails();
                    }
                    if (document.getElementById("<%=hfView.ClientID%>").value == "View") {
                        document.getElementById("<%=imgBtnAdd.ClientID%>").style.display = 'none';
                        $telerik.findElement(document, "AddNewRecordButton").style.display = 'none';
                        $telerik.findElement(document, "InitInsertButton").style.display = 'none';
                        $telerik.findElement(document, "lblTitBillDtl").style.display = '';
                        $telerik.findElement(document, "lblF4Title").style.display = 'none';
                        $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = 'none';
                        $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = 'none';
                        $telerik.findElement(document, "BilldtlCancelChanges").style.display = 'none';
                        $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = 'none';
                        $telerik.findElement(document, "imgHotKeys").style.display = 'none';
                    }
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";


                    if ($telerik.findElement($find("<%= rgMemoDetails.ClientID %>").get_element(), "lnkFilter").innerHTML == "Hide Filter")
                        $telerik.findElement($find("<%= rgMemoDetails.ClientID %>").get_element(), "lnkFilter").click();
                    PageMethods.GetUserName(function UserNameSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%=hfUserName.ClientID %>").value = result.split("|")[1];
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                    }, function UserNameFailure(result) {
                        alert(result.get_message());
                    });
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function imgFind_OnClientClick(sender, args) {
                    PageMethods.Commit_function(function Commit_function_Success(result) {
                        if (result == "SUCCESS") {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                                if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                    alert("Please save or cancel the changes");
                                }
                                else {
                                    ucDebitMemo("Y");
                                }
                            }
                            else {
                                ucDebitMemo("Y");
                            }
                        }
                    }, Commit_function_Failure);

                    return false;
                }
                var filtercond, StatusTyp, billStatID;
                function ucDebitMemoSelectReturn(BillHdrId, Status_id, StatusCode, bil_typ_id, cr_for_bil_hdr_id, rep_loc_id, filterCond, StatusType) {
                    filtercond = filterCond;
                    StatusTyp = StatusType;
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = BillHdrId;
                document.getElementById("<%= hfNewRcdExists.ClientID %>").value = BillHdrId;
                document.getElementById("<%= hfBillStaId.ClientID %>").value = Status_id;
                document.getElementById("<%= hfRepLocId.ClientID %>").value = rep_loc_id;
                $find('<%= rtbbillstatus.ClientID %>').set_value(StatusCode);
                document.getElementById("<%= hfBillTypID.ClientID %>").value = bil_typ_id;
                document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = cr_for_bil_hdr_id;
                if (CurrentUpdatedControl == "") {
                    CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                    $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                }
                PageMethods.GetNextPrevBill("SELECT", filtercond.toList(), StatusTyp, BillHdrId, "", GetNextPrevBillSuccess, GetNextPrevBillFailure);
            }

            function imgBtnAdd_OnClientClick(sender) {
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                            else {
                                EmptyBillHdrs();
                            }
                        }
                        else {
                            EmptyBillHdrs();
                        }
                    }
                }, Commit_function_Failure);
                return false;
            }

            function Commit_function_Failure(result) {
                alert(result.get_message());
            }

            function EmptyBillHdrs() {
                document.getElementById("<%=hfBillHdrId.ClientID %>").value = "";
                document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = "";
                $telerik.findControl(document, "rtbBillNum").set_value("");
                $telerik.findControl(document, "rtbBillNum").set_visible(false);
                $telerik.findControl(document, "rcbBillNum").set_value("");
                $telerik.findControl(document, "rcbBillNum").set_visible(true);
                $telerik.findControl(document, "rcbBillNum").clearSelection();
                var rfvLocation = document.getElementById($find("<%=rcbBillNum.ClientID%>").get_id().replace("rcbBillNum", "rfvBillNum"));
                ValidatorEnable(rfvBillNum, true);
                $telerik.findControl(document, "rcbBillNum").clearItems();
                $telerik.findControl(document, "rtbGrp").set_value("");
                $telerik.findControl(document, "rtbLoc").set_value("");
                $telerik.findControl(document, "rtbCrMemo").set_value("");
                $telerik.findElement(document, "imgBtnDel").style.display = "none";
                $telerik.findControl(document, "rdpgldate").set_enabled(true);
                $telerik.findControl(document, "rdpbilldate").set_enabled(true);
                wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                    $telerik.findControl(document, "rdpgldate").set_selectedDate(retDate);
                }, function GetServerCurrentDateFailure(retVal) {
                    alert(retVal.get_message());
                });
                $telerik.findControl(document, "rdpbilldate").set_selectedDate(null);
                $telerik.findControl(document, "rdpStartDate").set_selectedDate(null);
                $telerik.findControl(document, "rdpEndDate").set_selectedDate(null);
                $telerik.findControl(document, "rtbbillstatus").set_value("NEW");
                billStatID = "";               
                $telerik.findControl(document, "rtbDescription").enable();
                var rfvDescription = document.getElementById($find("<%=rtbDescription.ClientID%>").get_id().replace("rtbDescription", "rfvDescription"));
                ValidatorEnable(rfvDescription, true);
                $telerik.findControl(document, "rtbMemo").enable();
                var rfvMemo = document.getElementById($find("<%=rtbMemo.ClientID%>").get_id().replace("rtbMemo", "rfvMemo"));
                ValidatorEnable(rfvMemo, true);
                $telerik.findControl(document, "rtbReason").enable();
                $telerik.findControl(document, "rtbDescription").set_value("");
                $telerik.findControl(document, "rtbMemo").set_value("");
                $telerik.findControl(document, "rtbReason").set_value("");
                $telerik.findElement(document, "imgBtnSave").style.display = "";
                $telerik.findElement(document, "imgBtnCancel").style.display = "";
                $telerik.findElement(document, "lblTitBillDtl").style.display = "none";
                $telerik.findElement(document, "AddNewRecordButton").style.display = "";
                $telerik.findElement(document, "InitInsertButton").style.display = "";
                $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = "";
                $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = "";
                $telerik.findElement(document, "BilldtlCancelChanges").style.display = "";
                $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = "";
                $telerik.findElement(document, "imgPrevRec").style.display = "none";
                $telerik.findElement(document, "imgNextRec").style.display = "none";
                var table = $find("<%=rgMemoDetails.ClientID%>").get_masterTableView();
                var DeleteColumn = table.getColumnByUniqueName("DeleteMemoDet");
                table.showColumn(DeleteColumn.get_element().cellIndex);
                BindEmptyMemoDetails();
                return false;
            }

            function BindBillHdrs() {
                if (document.getElementById("<%=hfBillHdrId.ClientID %>").value != "") {
                    if (CurrentUpdatedControl == "") {
                        CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                        $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                    }
                    PageMethods.BindBillHdrs(document.getElementById("<%= hfBillHdrId.ClientID %>").value, BindBillHdrsSuccess, FailureEvent);
                }
                else {
                    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    EmptyBillHdrs();
                }
                return false;
            }

            function BindBillHdrsSuccess(result) {                
                if (result.split("|")[0] == "SUCCESS") {
                    $telerik.findControl(document, "rcbBillNum").set_visible(false);
                    $telerik.findControl(document, "rcbBillNum").clearSelection();
                    $telerik.findControl(document, "rcbBillNum").clearItems();
                    var rfvLocation = document.getElementById($find("<%=rcbBillNum.ClientID%>").get_id().replace("rcbBillNum", "rfvBillNum"));
                    ValidatorEnable(rfvBillNum, false);
                    $telerik.findControl(document, "rtbBillNum").set_visible(true);
                    $telerik.findControl(document, "rtbBillNum").set_value(result.split("|")[4]);
                    document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = result.split("|")[4];
                    $telerik.findControl(document, "rtbGrp").set_value(result.split("|")[2]);
                    $telerik.findControl(document, "rtbLoc").set_value(result.split("|")[3]);
                    $telerik.findControl(document, "rtbCrMemo").set_value(result.split("|")[1]);
                    if (result.split("|")[5] != "") {
                        $telerik.findControl(document, "rdpgldate").set_selectedDate(new Date(result.split("|")[5]));
                    }
                    else {
                        $telerik.findControl(document, "rdpgldate").set_selectedDate(null);
                    }
                    if (result.split("|")[6] != "") {
                        $telerik.findControl(document, "rdpbilldate").set_selectedDate(new Date(result.split("|")[6]));
                    }
                    else {
                        $telerik.findControl(document, "rdpbilldate").set_selectedDate(null);
                    }
                    if (result.split("|")[7] != "") {
                        $telerik.findControl(document, "rdpStartDate").set_selectedDate(new Date(result.split("|")[7]));
                    }
                    else {
                        $telerik.findControl(document, "rdpStartDate").set_selectedDate(null);
                    }
                    if (result.split("|")[8] != "") {
                        $telerik.findControl(document, "rdpEndDate").set_selectedDate(new Date(result.split("|")[8]));
                    }
                    else {
                        $telerik.findControl(document, "rdpEndDate").set_selectedDate(null);
                    }
                    $telerik.findControl(document, "rtbbillstatus").set_value(result.split("|")[9]);
                    $telerik.findControl(document, "rtbDescription").set_value(result.split("|")[10]);
                    $telerik.findControl(document, "rtbMemo").set_value(result.split("|")[11]);
                    $telerik.findControl(document, "rtbReason").set_value(result.split("|")[12]);
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[13];
                    billStatID = result.split("|")[14];
                    var table = $find("<%=rgMemoDetails.ClientID%>").get_masterTableView();
                    var DeleteColumn = table.getColumnByUniqueName("DeleteMemoDet");

                    if (result.split("|")[9] != "NEW" || document.getElementById("<%=hfView.ClientID%>").value == "View") {
                        $telerik.findControl(document, "rtbDescription").disable();
                        $telerik.findControl(document, "rtbMemo").disable();
                        var rfvDescription = document.getElementById($find("<%=rtbDescription.ClientID%>").get_id().replace("rtbDescription", "rfvDescription"));
                        ValidatorEnable(rfvDescription, false);
                        var rfvMemo = document.getElementById($find("<%=rtbMemo.ClientID%>").get_id().replace("rtbMemo", "rfvMemo"));
                        ValidatorEnable(rfvMemo, false);
                        $telerik.findControl(document, "rtbReason").disable();
                        $telerik.findControl(document, "rdpgldate").set_enabled(false);
                        $telerik.findControl(document, "rdpbilldate").set_enabled(false);
                        $telerik.findElement(document, "imgBtnSave").style.display = "none";
                        $telerik.findElement(document, "imgBtnCancel").style.display = "none";
                        $telerik.findElement(document, "imgBtnDel").style.display = "none";
                        $telerik.findElement(document, "lblTitBillDtl").style.display = "";
                        $telerik.findElement(document, "AddNewRecordButton").style.display = "none";
                        $telerik.findElement(document, "InitInsertButton").style.display = "none";
                        $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = "none";
                        $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = "none";
                        $telerik.findElement(document, "BilldtlCancelChanges").style.display = "none";
                        $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = "none";
                        $telerik.findElement(document, "imgHotKeys").style.display = 'none';
                        table.hideColumn(DeleteColumn.get_element().cellIndex);
                    }
                    else {
                        $telerik.findControl(document, "rtbDescription").enable();
                        $telerik.findControl(document, "rtbMemo").enable();
                        $telerik.findControl(document, "rtbReason").enable();
                        var rfvDescription = document.getElementById($find("<%=rtbDescription.ClientID%>").get_id().replace("rtbDescription", "rfvDescription"));
                        ValidatorEnable(rfvDescription, true);
                        var rfvMemo = document.getElementById($find("<%=rtbMemo.ClientID%>").get_id().replace("rtbMemo", "rfvMemo"));
                        ValidatorEnable(rfvMemo, true);
                        if (document.getElementById("<%=hfUserName.ClientID%>").value = "TRUE") {
                            $telerik.findControl(document, "rdpgldate").set_enabled(true);
                            $telerik.findControl(document, "rdpbilldate").set_enabled(true);
                        }
                        else {
                            $telerik.findControl(document, "rdpgldate").set_enabled(false);
                            $telerik.findControl(document, "rdpbilldate").set_enabled(false);
                        }
                        $telerik.findElement(document, "imgBtnSave").style.display = "";
                        $telerik.findElement(document, "imgBtnCancel").style.display = "";
                        $telerik.findElement(document, "imgBtnDel").style.display = "";
                        $telerik.findElement(document, "lblTitBillDtl").style.display = "none";
                        $telerik.findElement(document, "AddNewRecordButton").style.display = "";
                        $telerik.findElement(document, "InitInsertButton").style.display = "";
                        $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = "";
                        $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = "";
                        $telerik.findElement(document, "BilldtlCancelChanges").style.display = "";
                        $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = "";
                        $telerik.findElement(document, "imgHotKeys").style.display = "";
                        table.showColumn(DeleteColumn.get_element().cellIndex);
                    }

                }
                else {
                    alert(result.split("|")[1]);
                }
                BindMemoDetails();
                return false;
            }

            function FailureEvent(result) {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                alert(result.get_message());
            }

            function GetNextPrevBillSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfNewRcdExists.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfSortOrder.ClientID %>").value = result.split("|")[2];
                    document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[3];
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = result.split("|")[4];
                    document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = result.split("|")[5];
                    $telerik.findElement(document, "imgPrevRec").style.display = "";
                    $telerik.findElement(document, "imgNextRec").style.display = "";
                }
                else if (result.split("|")[0] == "SINGLE_RECORD") {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfNewRcdExists.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[2];
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = result.split("|")[3];
                    document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = result.split("|")[4];
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                }
                else if (result.split("|")[0] == "LAST_RECORD") {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfNewRcdExists.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfSortOrder.ClientID %>").value = result.split("|")[2];
                    document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[3];
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = result.split("|")[4];
                    document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = result.split("|")[5];
                    $telerik.findElement(document, "imgPrevRec").style.display = "";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                }
                else if (result.split("|")[0] == "FIRST_RECORD") {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfNewRcdExists.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfSortOrder.ClientID %>").value = result.split("|")[2];
                    document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[3];
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = result.split("|")[4];
                    document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = result.split("|")[5];
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "";
                }
                else if (result.split("|")[0] == "ERROR") {
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                    alert(result.split("|")[1]);
                    return false;
                }
    BindBillHdrs();
    $find('<%= rtbGrp.ClientID %>').focus();
}

function GetNextPrevBillFailure(result) {
    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
    CurrentUpdatedControl = "";
    alert(result.get_message());
}

function rcb_OnClientKeyPressing(sender, args) {
    if (sender.get_highlightedItem() != null) {
        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
            sender.set_value(sender.get_highlightedItem().get_value());
        }
    }
}

function rcbBillNum_OnClientItemsRequesting(sender, args) {
    args.get_context()["matchStr"] = sender.get_text();
}

function rcb_OnClientItemsRequested(sender, args) {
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


function rcbBillNum_OnClientSelectedIndexChanged(sender, args) {
    if (sender.get_selectedItem() != null) {
        $find(sender.get_id().replace("rcbBillNum", "rtbGrp")).set_value(sender.get_selectedItem().get_attributes().getAttribute("grp_num"));
        $find(sender.get_id().replace("rcbBillNum", "rtbLoc")).set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
        var billStrtDate = sender.get_selectedItem().get_attributes().getAttribute("bil_period_start_date");
        $find(sender.get_id().replace("rcbBillNum", "rdpStartDate")).set_selectedDate(new Date(billStrtDate));
        var billEndDate = sender.get_selectedItem().get_attributes().getAttribute("bil_period_end_date");
        if (billEndDate != "") {
            $find(sender.get_id().replace("rcbBillNum", "rdpEndDate")).set_selectedDate(new Date(billEndDate));
        }

        var rdpStartDate = $find("<%= rdpStartDate.ClientID %>");
        var rdpEndDate = $find(sender.get_id().replace("rcbBillNum", "rdpEndDate"));
        // get_stmt_date named routine

        if (rdpStartDate.get_selectedDate() != null) {
            if (rdpEndDate.get_selectedDate() == null) {
                var newDate = rdpStartDate.get_selectedDate();
                if (newDate.getDate() == 1) {
                    var lastDay = new Date(newDate.getFullYear(), newDate.getMonth() + 1, 0);
                    $find(sender.get_id().replace("rcbBillNum", "rdpEndDate")).set_selectedDate(new Date(lastDay));
                }
                else {
                    var NewEndDate = new Date(newDate.getFullYear(), newDate.getMonth() + 1, newDate.getDate() - 1);
                    $find(sender.get_id().replace("rcbBillNum", "rdpEndDate")).set_selectedDate(new Date(NewEndDate));
                }
            }
        }
        document.getElementById("<%= hfBillTypID.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("bil_typ_id");
        document.getElementById("<%= hfBillStaId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("bil_sta_id");
        document.getElementById("<%= hfRepLocId.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("rep_loc_id");
        document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = sender.get_value();
        if ($find('<%= rtbbillstatus.ClientID %>').get_value() == "NEW") {
            PageMethods.GetBillDate(document.getElementById("<%= hfRepLocId.ClientID %>").value, function getBillDateSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    var StatementDate = result.split("|")[1];
                    if (StatementDate != "") {
                        $find(sender.get_id().replace("rcbBillNum", "rdpbilldate")).set_selectedDate(new Date(StatementDate));
                    }
                }
                else {
                    alert(result.split("|")[1]);
                    return false;
                }
            }, getBillDateFailure);
        }
    }
}

function rcbBillNum_OnClientDropDownClosed(sender, args) {
    if (sender.get_text() == "") {
        $find(sender.get_id().replace("rcbBillNum", "rtbGrp")).set_value("");
        $find(sender.get_id().replace("rcbBillNum", "rtbLoc")).set_value("");
        $find(sender.get_id().replace("rcbBillNum", "rdpStartDate")).set_selectedDate("");
        $find(sender.get_id().replace("rcbBillNum", "rdpEndDate")).set_selectedDate("");
        $find(sender.get_id().replace("rcbBillNum", "rdpbilldate")).set_selectedDate("");
        document.getElementById("<%= hfBillTypID.ClientID %>").value = "";
        document.getElementById("<%= hfBillStaId.ClientID %>").value = "";
        document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
        document.getElementById("<%= hfcrBillHdrId.ClientID %>").value = "";
    }
}

// get_stmt_date named routine
function rdpStartDate_OnValueChanged(sender, args) {
    var StartDate = sender.get_selectedDate()
    var rdpEndDate = $find(sender.get_id().replace("rdpStartDate", "rdpEndDate"))
    var billEndDate = rdpEndDate.get_selectedDate();
    // get_stmt_date named routine
    if (StartDate != null) {
        if (billEndDate == null) {
            if (StartDate.getDate() == 1) {
                var lastDay = new Date(StartDate.getFullYear(), StartDate.getMonth() + 1, 0);
                $find(sender.get_id().replace("rdpStartDate", "rdpEndDate")).set_selectedDate(new Date(lastDay));
            }
            else {
                var NewDate = new Date(StartDate.getFullYear(), StartDate.getMonth() + 1, StartDate.getDate() - 1)
                $find(sender.get_id().replace("rdpStartDate", "rdpEndDate")).set_selectedDate(NewDate);
            }
        }
    }
}

function getBillDateFailure(result) {
    alert(result.get_message());
}

function imgBtnSave_OnClientClick(sender, btnName) {
    PageMethods.Commit_function(function Commit_function_Success(result) {
        if (result == "SUCCESS") {
            if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }
            if (!Page_ClientValidate("valCrMemo")) {
                Page_BlockSubmit = false;
            }
            else {
                if (CurrentUpdatedControl == "") {
                    CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                    $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                }
                var bill_num, mode;
                var start_date = new Date($telerik.findControl(document, "rdpStartDate").get_selectedDate()).format("dd-MMM-yy");
                var end_date = new Date($telerik.findControl(document, "rdpEndDate").get_selectedDate()).format("dd-MMM-yy");
                var gl_date = new Date($telerik.findControl(document, "rdpgldate").get_selectedDate()).format("dd-MMM-yy");
                var bill_date = new Date($telerik.findControl(document, "rdpbilldate").get_selectedDate()).format("dd-MMM-yy");
                var description = $telerik.findControl(document, "rtbDescription").get_value();
                var void_reason = $telerik.findControl(document, "rtbReason").get_value();
                var memo = $telerik.findControl(document, "rtbMemo").get_value();
                var rep_loc_id = document.getElementById("<%= hfRepLocId.ClientID %>").value;
                if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                    bill_num = $telerik.findControl(document, "rcbBillNum").get_text();
                    PageMethods.Manage_Bill_hdrs("INSERT", bill_num, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, "", Manage_Bill_hdrs_Success, Manage_Bill_hdrs_Failure);
                }
                else {
                    if (btnName == "Delete") {
                        mode = "DELETE";
                    }
                    else if (btnName == "Save" || btnName == "CANCEL") {
                        mode = "UPDATE";
                    }

                    bill_num = $telerik.findControl(document, "rtbBillNum").get_value();
                    if (btnName == "CANCEL") {
                        PageMethods.Manage_Bill_hdrs(mode, bill_num, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, document.getElementById("<%= hfBillHdrId.ClientID %>").value, Bill_hdrs_Cancel_Success, Manage_Bill_hdrs_Failure);
                    }
                    else {
                        PageMethods.Manage_Bill_hdrs(mode, bill_num, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, document.getElementById("<%= hfBillHdrId.ClientID %>").value, Manage_Bill_hdrs_Success, Manage_Bill_hdrs_Failure);
                    }
                }
            }
        }
    }, Commit_function_Failure);
                return false;
            }

            function Manage_Bill_hdrs_Success(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
                    document.getElementById("<%= hfNewRcdExists.ClientID %>").value = result.split("|")[1];
                    if (result.split("|")[3] == "DELETE") {
                        EmptyBillHdrs();
                    }
                    else {
                        BindBillHdrs();
                    }
                }
                else {
                    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.split("|")[1]);
                }
            }

            function Manage_Bill_hdrs_Failure(result) {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                alert(result.get_message());
            }

            function rbCopyBill_OnClientClicking(sender, args) {
                if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }
                if (document.getElementById("<%= hfNewRcdExists.ClientID %>").value == "") {
                    alert("No previous record to copy value from");
                    return false;
                }
                else {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = "";
                    if (CurrentUpdatedControl == "") {
                        CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                        $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                    }
                    PageMethods.BindBillHdrs(document.getElementById("<%= hfNewRcdExists.ClientID %>").value, BindBillHdrsCopySuccess, FailureEvent);
                }
                return false;
            }

            function BindBillHdrsCopySuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $telerik.findControl(document, "rcbBillNum").set_visible(true);
                    $telerik.findControl(document, "rcbBillNum").clearSelection();
                    $telerik.findControl(document, "rcbBillNum").clearItems();
                    $telerik.findControl(document, "rcbBillNum").set_value(result.split("|")[4]);
                    $telerik.findControl(document, "rcbBillNum").set_text(result.split("|")[4]);
                    var rfvLocation = document.getElementById($find("<%=rcbBillNum.ClientID%>").get_id().replace("rcbBillNum", "rfvBillNum"));
                    ValidatorEnable(rfvBillNum, true);
                    $telerik.findControl(document, "rtbBillNum").set_visible(false);
                    $telerik.findControl(document, "rtbGrp").set_value(result.split("|")[2]);
                    $telerik.findControl(document, "rtbLoc").set_value(result.split("|")[3]);
                    $telerik.findControl(document, "rtbCrMemo").set_value(result.split("|")[1]);
                    if (result.split("|")[5] != "") {
                        $telerik.findControl(document, "rdpgldate").set_selectedDate(new Date(result.split("|")[5]));
                    }
                    else {
                        $telerik.findControl(document, "rdpgldate").set_selectedDate(null);
                    }
                    if (result.split("|")[6] != "") {
                        $telerik.findControl(document, "rdpbilldate").set_selectedDate(new Date(result.split("|")[6]));
                    }
                    else {
                        $telerik.findControl(document, "rdpbilldate").set_selectedDate(null);
                    }
                    if (result.split("|")[7] != "") {
                        $telerik.findControl(document, "rdpStartDate").set_selectedDate(new Date(result.split("|")[7]));
                    }
                    else {
                        $telerik.findControl(document, "rdpStartDate").set_selectedDate(null);
                    }
                    if (result.split("|")[8] != "") {
                        $telerik.findControl(document, "rdpEndDate").set_selectedDate(new Date(result.split("|")[8]));
                    }
                    else {
                        $telerik.findControl(document, "rdpEndDate").set_selectedDate(null);
                    }
                    $telerik.findControl(document, "rtbbillstatus").set_value(result.split("|")[9]);
                    $telerik.findControl(document, "rtbDescription").set_value(result.split("|")[10]);
                    $telerik.findControl(document, "rtbMemo").set_value(result.split("|")[11]);
                    $telerik.findControl(document, "rtbReason").set_value(result.split("|")[12]);
                    $telerik.findElement(document, "imgBtnDel").style.display = "none";
                    $telerik.findControl(document, "rtbDescription").enable();
                    $telerik.findControl(document, "rtbMemo").enable();
                    var rfvDescription = document.getElementById($find("<%=rtbDescription.ClientID%>").get_id().replace("rtbDescription", "rfvDescription"));
                    ValidatorEnable(rfvDescription, true);
                    var rfvMemo = document.getElementById($find("<%=rtbMemo.ClientID%>").get_id().replace("rtbMemo", "rfvMemo"));
                    ValidatorEnable(rfvMemo, true);
                    $telerik.findControl(document, "rtbReason").enable();
                    $telerik.findControl(document, "rdpgldate").set_enabled(true);
                    $telerik.findControl(document, "rdpbilldate").set_enabled(true);
                    $telerik.findElement(document, "imgBtnSave").style.display = "";
                    $telerik.findElement(document, "imgBtnCancel").style.display = "";
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = "";
                    BindEmptyMemoDetails();
                }
                else {
                    alert(result.split("|")[1]);
                }
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                return false;
            }

            function imgBtnCancel_OnClientClick(sender) {
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value != "") {
                            BindBillHdrs();
                        }
                    }
                }, Commit_function_Failure);
                return false;
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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

            function imgNextPrevRec_OnClientClick(sender, imgName) {
                var sortOrder = document.getElementById("<%= hfSortOrder.ClientID%>").value;                
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            return false;
                        }
                        else {
                            if (CurrentUpdatedControl == "") {
                                CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                                $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                            }
                            if (imgName == "NEXT" && billStatID != StatusTyp) {
                                sortOrder = parseInt(sortOrder) - 1;
                            } 
                            PageMethods.GetNextPrevBill(imgName, filtercond.toList(), StatusTyp, document.getElementById("<%= hfBillHdrId.ClientID %>").value, sortOrder, GetNextPrevBillSuccess, GetNextPrevBillFailure);
                        }
                    }
                }, Commit_function_Failure);
                return false;
            }

            function rcbBillNum_OnClientItemsRequested(sender, args) {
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            // Memo Details-- Start
            function rgMemoDetails_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (180 > dataHeight) {
                    scrollArea.style.height = dataHeight + 0 + "px";
                }
                else {
                    scrollArea.style.height = "180px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function rgMemoDetails_OnRowDataBound(sender, args) {
                var lblTotalAmt = $telerik.findElement(document, "lblTotalAmt");
                if (lblTotalAmt != null) {
                    lblTotalAmt.innerHTML = args.get_dataItem()["total_amount"];
                }
                if (args.get_item().findElement("DeleteMemoDet") != null) {
                    args.get_item().findElement("DeleteMemoDet").setAttribute("max_cr_amt", args.get_dataItem()["max_cr_amt"]);
                    args.get_item().findElement("DeleteMemoDet").setAttribute("bil_dtl_id", args.get_dataItem()["bil_dtl_id"]);
                    args.get_item().findElement("DeleteMemoDet").setAttribute("onclick", "javascript:return DeleteMemoDetails(this);");
                }
            }

            function rgMemoDet_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            BindMemoDetails();
                        }
                    }
                    else {
                        BindMemoDetails();
                    }
                }
            }

            function imgRefresh_OnClientClick(sender) {
                if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        BindMemoDetails();
                    }
                }
                else {
                    BindMemoDetails();
                }
                return false;
            }

            function lnkFilter_OnClientClick(sender) {
                if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                }
                if (sender.innerHTML == "Show Filter") {
                    $find("<%= rgMemoDetails.ClientID %>").get_masterTableView().showFilterItem();
                    sender.innerHTML = "Hide Filter";
                    $telerik.findElement($find("<%= rgMemoDetails.ClientID %>").get_element(), "lnkClearFilter").style.display = "";
                }
                else {
                    $find("<%= rgMemoDetails.ClientID %>").get_masterTableView().hideFilterItem();
                    sender.innerHTML = "Show Filter";
                    $telerik.findElement($find("<%= rgMemoDetails.ClientID %>").get_element(), "lnkClearFilter").style.display = "none";
                    clearFilter();
                }
                return false;
            }

            function lnkClearFilter_OnClientClick(sender) {
                if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        clearFilter();
                    }
                }
                else {
                    clearFilter();
                }
                return false;
            }

            function clearFilter() {
                var rgMemoDetails = $find("<%= rgMemoDetails.ClientID %>");
                var filterRow = $telerik.$(rgMemoDetails.get_element()).find(".rgFilterRow");
                var max_cr_amt = $telerik.findElement(filterRow[0], "max_cr_amt");
                var bill_amt = $telerik.findElement(filterRow[0], "bill_amt");
                var ssn = $telerik.findElement(filterRow[0], "ssn");
                var member_id = $telerik.findElement(filterRow[0], "member_id");
                var fee_type = $telerik.findElement(filterRow[0], "fee_type");
                var cvg_code = $telerik.findElement(filterRow[0], "cvg_code");
                var plan_num = $telerik.findElement(filterRow[0], "plan_num");
                var pty_name = $telerik.findElement(filterRow[0], "pty_name");

                rgMemoDetails.get_masterTableView().get_filterExpressions().clear();

                if (max_cr_amt.value != "" || bill_amt.value != "" || ssn.value != "" || member_id.value != "" || fee_type.value != "" || cvg_code.value != "" || plan_num.value != "" || pty_name.value != "") {
                    BindMemoDetails();
                }

                max_cr_amt.value = "";
                bill_amt.value = "";
                ssn.value = "";
                member_id.value = "";
                fee_type.value = "";
                cvg_code.value = "";
                plan_num.value = "";
                pty_name.value = "";
            }

            function rgMemoDetails_OnBatchEditOpening(sender, args) {
                if ($telerik.findControl(document, "rtbbillstatus").get_value() != "NEW" || args.get_row().id.split("__")[1] >= 0) {
                    args.set_cancel(true);
                }
            }

            function rgMemoDetails_OnBatchEditOpened(sender, args) {
                if (args.get_columnUniqueName() == "max_cr_amt") {
                    if (ISAddDetailFlag == "Y") {
                        $telerik.findControl(args.get_cell(), "rcbMacCrAmt").clearItems();
                        $telerik.findControl(args.get_cell(), "rcbMacCrAmt").clearSelection();
                        ISAddDetailFlag = "N";
                    }
                }
                if (populateAllRec == "Y") {
                    var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                    var masterTableview = sender.get_masterTableView();

                    if (args.get_columnUniqueName() == "max_cr_amt") {
                        var prt_cvg_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "prt_cvg_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rcbMacCrAmt").set_text(rem_bil_amt);
                        $telerik.findControl(args.get_cell(), "rcbMacCrAmt").set_value(prt_cvg_id);
                    }

                    if (args.get_columnUniqueName() == "prt_cvg_id") {
                        var prt_cvg_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "prt_cvg_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbPrtCvgId").set_value(prt_cvg_id);
                    }

                    if (args.get_columnUniqueName() == "fee_typ_id") {
                        var fee_typ_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbFeeTypId").set_value(fee_typ_id);
                    }

                    if (args.get_columnUniqueName() == "pln_id") {
                        var pln_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "pln_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbPlnId").set_value(pln_id);
                    }

                    if (args.get_columnUniqueName() == "prt_loc_id") {
                        var prt_loc_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "prt_loc_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbPrtLocId").set_value(prt_loc_id);
                    }

                    if (args.get_columnUniqueName() == "cr_bil_dtl_id") {
                        var cr_bil_dtl_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "cr_bil_dtl_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbCrDtlId").set_value(cr_bil_dtl_id);
                    }

                    if (args.get_columnUniqueName() == "bil_receivable_flag") {
                        var bil_receivable_flag = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "bil_receivable_flag").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbRecFlag").set_value(bil_receivable_flag);
                    }

                    if (args.get_columnUniqueName() == "collect_clm_rsv_flag") {
                        var collect_clm_rsv_flag = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "collect_clm_rsv_flag").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbCollClmRsvFlag").set_value(collect_clm_rsv_flag);
                    }

                    if (args.get_columnUniqueName() == "claim_reserve_flag") {
                        var claim_reserve_flag = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "claim_reserve_flag").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbClmRsvFlag").set_value(claim_reserve_flag);
                    }

                    if (args.get_columnUniqueName() == "bill_amt") {
                        $telerik.findControl(args.get_cell(), "rtbBillAmt").set_value(rem_bil_amt);
                    }

                    if (args.get_columnUniqueName() == "ssn") {
                        var ssn = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "ssn").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbSSN").set_value(ssn);
                    }

                     if (args.get_columnUniqueName() == "member_id") {
                        var member_id = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "member_id").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbMemberID").set_value(member_id);
                    }

                    if (args.get_columnUniqueName() == "fee_type") {
                        var fee_type = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "fee_type").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbFeeType").set_value(fee_type);
                    }

                    if (args.get_columnUniqueName() == "cvg_code") {
                        var cvg_code = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "cvg_code").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbCoverage").set_value(cvg_code);
                    }

                    if (args.get_columnUniqueName() == "plan_num") {
                        var plan_num = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "plan_num").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbPlanNum").set_value(plan_num);
                    }

                    if (args.get_columnUniqueName() == "pty_name") {
                        var pty_name = masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "pty_name").children[0].innerHTML.trim();
                        $telerik.findControl(args.get_cell(), "rtbPtyName").set_value(pty_name);
                    }
                    rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                }
            }

            var CurrEditRow;
            function rgMemoDetails_OnBatchEditClosed(sender, args) {
                if (args.get_columnUniqueName() == "max_cr_amt") {
                    if ($telerik.findControl(args.get_cell(), "rcbMacCrAmt") != null)
                        CurrEditRow = $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                }
                if (args.get_columnUniqueName() == "bill_amt") {
                    if ($telerik.findElement(args.get_cell(), "rtbBillAmt") != null) {
                        if (AmountAlertFlag == "N") {
                            if ($telerik.findControl(args.get_cell(), "rtbBillAmt").get_value() > 0) {
                                AmountAlertFlag = "Y";
                                alert("Amount Should Be In Negative");
                                setTimeout(function () {
                                    $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().openRowForEdit(CurrEditRow);
                                }, 300);
                            return false;
                        }
                    }
                    if (AmountAlertFlag == "Y") {
                        setTimeout(function () {
                            $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().openRowForEdit(CurrEditRow);
                        }, 300);
                        return false;
                    }
                }
            }
        }

        function BindEmptyMemoDetails(sender, args) {
            $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
            var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
            rgMemoDetails.clearSelectedItems();
            rgMemoDetails.set_virtualItemCount(0);
            rgMemoDetails.set_dataSource(new Array());
            rgMemoDetails.dataBind();
            rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
        }

        function BindMemoDetails() {
            var MemoDetails_HasChanges = $find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView());
            if (MemoDetails_HasChanges == true) {
                ClearBatchEditingChanges($find("<%=rgMemoDetails.ClientID%>"));
                DeleteNegativeIndexItem($find("<%=rgMemoDetails.ClientID %>"));
            }
            if (document.getElementById("<%= hfBillHdrId.ClientID %>").value != "") {
                if (CurrentUpdatedControl == "") {
                    CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                    $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                }
                PageMethods.BindMemoDetails(document.getElementById("<%= hfBillHdrId.ClientID %>").value,
                                                  $find("<%= rgMemoDetails.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                                                  $find("<%= rgMemoDetails.ClientID%>").get_masterTableView().get_filterExpressions().toList()
                                                  , BindMemoDetailsSuccess, FailureEvent);
            }
            else {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                BindEmptyMemoDetails();
            }
            return false;
        }

        function BindMemoDetailsSuccess(BillMemoDetails) {
            var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
            if (BillMemoDetails.length > 0) {
                if (BillMemoDetails[0].ErrMsg == "SUCCESS") {
                    rgMemoDetails.set_virtualItemCount(BillMemoDetails[0].rows_count);
                    rgMemoDetails.set_dataSource(BillMemoDetails);
                    rgMemoDetails.dataBind();
                    rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                        rgMemoDetails.selectItem(rgMemoDetails.get_dataItems()[0].get_element());

                    }
                    else {
                        alert(BillMemoDetails[0].ErrMsg);
                    }
                }
                else {
                    BindEmptyMemoDetails();
                }
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
            CurrentUpdatedControl = "";
            return false;
        }

        function DeleteNegativeIndexItem(sender) {
            var masterTableView = sender.get_masterTableView();
            var itemCount = masterTableView.get_dataItems().length;
            if (itemCount > 0) {
                for (var itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                    if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                    }
                    else
                        break;
                }
            }
        }

        function ClearBatchEditingChanges(sender) {
            sender.get_batchEditingManager()._changes = {};
            $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
            sender.repaint();
            return false;
        }

        var ISAddDetailFlag = "N";
        function MemoDetails_Insert(sender) {
            PageMethods.Commit_function(function Commit_function_Success(result) {
                if (result == "SUCCESS") {
                    var lnkFilter = $telerik.findElement($find("<%= rgMemoDetails.ClientID %>").get_element(), "lnkFilter");
                        if (lnkFilter.innerHTML == "Hide Filter") {
                            alert("Please Hide Filter");
                            return false;
                        }
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please save or select the Bill");
                        }
                        else if (AmountAlertFlag == "Y") {
                            return false;
                        }
                        else {
                            var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                            ISAddDetailFlag = "Y";
                            rgMemoDetails.get_batchEditingManager().addNewRecord(rgMemoDetails.get_masterTableView());
                        }
                    rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID%>"), '');
                    }
                }, Commit_function_Failure);
                return false;
            }

            function numberFormat(currency) {
                var curr = currency.toString().split(".");
                var number = curr[0].replace(/[^0-9]/g, '');
                if (curr[0].indexOf("-") != -1)
                    number = "-" + number;
                if (curr[1] != undefined)
                    return number + "." + curr[1];
                else
                    return number;
            }

            function rcbMacCrAmt_OnClientItemsRequesting(sender, args) {
                var bil_amt, bil_dtl_id, matchItem, p_string, itemValue = "", finalAmt = "0.0";
                var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                var rlbMemoDetails = $find("<%= rlbMemoDetails.ClientID %>");
                rlbMemoDetails.get_items().clear();
                var GridHasChanges = rgMemoDetails.get_batchEditingManager().hasChanges(rgMemoDetails.get_masterTableView());
                if (GridHasChanges == true) {
                    var dataItemLength = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (var Index = 0; Index < dataItemLength; Index++) {
                        var dataItem = rgMemoDetails.get_masterTableView().get_dataItems()[Index];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            if (rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bill_amt")) != "") {
                                bil_amt = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bill_amt"));
                                bil_dtl_id = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("cr_bil_dtl_id"));
                                matchItem = rlbMemoDetails.findItemByValue(bil_dtl_id);
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                if (matchItem == null) {
                                    item.set_text(bil_amt);
                                    item.set_value(bil_dtl_id);
                                    rlbMemoDetails.trackChanges();
                                    rlbMemoDetails.get_items().add(item);
                                    rlbMemoDetails.commitChanges();
                                }
                                else {
                                    var calcAmt = rlbMemoDetails.findItemByValue(bil_dtl_id).get_text();
                                    finalAmt = parseFloat(numberFormat(calcAmt)) + parseFloat(numberFormat(bil_amt));
                                    matchItem.set_text(finalAmt.toFixed(2));
                                }
                            }
                        }
                        else
                            break;
                    }
                }
                var listItemCount = rlbMemoDetails.get_items().get_count();
                if (listItemCount > 0) {
                    for (var listIndex = 0; listIndex < listItemCount; listIndex++) {
                        if (itemValue == "") {
                            itemValue = rlbMemoDetails.getItem(listIndex).get_value() + "^" + rlbMemoDetails.getItem(listIndex).get_text();
                        }
                        else {
                            itemValue = itemValue + "," + rlbMemoDetails.getItem(listIndex).get_value() + "^" + rlbMemoDetails.getItem(listIndex).get_text();
                        }
                    }
                }
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["bill_hdr_id"] = document.getElementById("<%= hfcrBillHdrId.ClientID%>").value;
                args.get_context()["p_string"] = itemValue;
            }

            function rcbMacCrAmt_OnClientDropDownClosed(sender, args) {
                if (sender.get_text() == "" || sender.get_highlightedItem() == null) {
                    sender.set_text("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "fee_type_rtbFeeType")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "plan_num_rtbPlanNum")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "pty_name_rtbPtyName")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "cvg_code_rtbCoverage")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "ssn_rtbSSN")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "member_id_rtbMemberID")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "bill_amt_rtbBillAmt")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "prt_cvg_id_rtbPrtCvgId")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "fee_typ_id_rtbFeeTypId")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "pln_id_rtbPlnId")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "prt_loc_id_rtbPrtLocId")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "cr_bil_dtl_id_rtbCrDtlId")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "bil_receivable_flag_rtbRecFlag")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "collect_clm_rsv_flag_rtbCollClmRsvFlag")).set_value("");
                    $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "claim_reserve_flag_rtbClmRsvFlag")).set_value("");
                }
                else {
                    if (sender.get_highlightedItem() != null) {
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "fee_type_rtbFeeType")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("fee_type"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "plan_num_rtbPlanNum")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("plan_num"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "pty_name_rtbPtyName")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("pty_name"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "cvg_code_rtbCoverage")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("cvg_code"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "ssn_rtbSSN")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("SSN"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "member_id_rtbMemberID")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("member_id"));
                        var lblBillAmt = sender.get_highlightedItem().get_attributes().getAttribute("max_cr_amt");
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "bill_amt_rtbBillAmt")).set_value(lblBillAmt);
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "prt_cvg_id_rtbPrtCvgId")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("prt_cvg_id"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "fee_typ_id_rtbFeeTypId")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("fee_typ_id"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "pln_id_rtbPlnId")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("pln_id"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "prt_loc_id_rtbPrtLocId")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("prt_loc_id"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "cr_bil_dtl_id_rtbCrDtlId")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("bil_dtl_id"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "bil_receivable_flag_rtbRecFlag")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("bil_receivable_flag"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "collect_clm_rsv_flag_rtbCollClmRsvFlag")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("collect_clm_rsv_flag"));
                        $find(sender.get_id().replace("max_cr_amt_rcbMacCrAmt", "claim_reserve_flag_rtbClmRsvFlag")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("claim_reserve_flag"));
                        sender.set_text(parseFloat(lblBillAmt).toFixed(2));

                    }
                }
            }

            function rcbrwMacCrAmt_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["bill_hdr_id"] = document.getElementById("<%= hfcrBillHdrId.ClientID%>").value;
                args.get_context()["p_string"] = "";
            }

            function rcbrwMacCrAmt_OnClientDropDownClosed(sender, args) {
                $telerik.findElement(document, "lblAlert").innerHTML = "N";
                if (sender.get_text() == "" || sender.get_highlightedItem() == null) {
                    sender.set_text("");
                    $telerik.findControl(document, "rtbrwFeeType").set_value("");
                    $telerik.findControl(document, "rtbrwPlanNum").set_value("");
                    $telerik.findControl(document, "rtbrwPtyName").set_value("");
                    $telerik.findControl(document, "rtbrwCoverage").set_value("");
                    $telerik.findControl(document, "rtbrwSSN").set_value("");
                    $telerik.findControl(document, "rtbrwMemberID").set_value("");
                    $telerik.findControl(document, "rntbrwAmount").set_value("");
                    $telerik.findControl(document, "rtbrwPrtCvgId").set_value("");
                    $telerik.findControl(document, "rtbrwFeeTypId").set_value("");
                    $telerik.findControl(document, "rtbrwPlnId").set_value("");
                    $telerik.findControl(document, "rtbrwPrtLocId").set_value("");
                    $telerik.findControl(document, "rtbrwCrDtlId").set_value("");
                    $telerik.findControl(document, "rtbrwRecFlag").set_value("");
                    $telerik.findControl(document, "rtbrwCollClmRsvFlag").set_value("");
                    $telerik.findControl(document, "rtbrwClmRsvFlag").set_value("");
                }
                else {
                    if (sender.get_highlightedItem() != null) {
                        $telerik.findControl(document, "rtbrwFeeType").set_value(sender.get_highlightedItem().get_attributes().getAttribute("fee_type"));
                        $telerik.findControl(document, "rtbrwPlanNum").set_value(sender.get_highlightedItem().get_attributes().getAttribute("plan_num"));
                        $telerik.findControl(document, "rtbrwPtyName").set_value(sender.get_highlightedItem().get_attributes().getAttribute("pty_name"));
                        $telerik.findControl(document, "rtbrwCoverage").set_value(sender.get_highlightedItem().get_attributes().getAttribute("cvg_code"));
                        $telerik.findControl(document, "rtbrwSSN").set_value(sender.get_highlightedItem().get_attributes().getAttribute("SSN"));
                        $telerik.findControl(document, "rtbrwMemberID").set_value(sender.get_highlightedItem().get_attributes().getAttribute("member_id"));
                        var lblBillAmt = sender.get_highlightedItem().get_attributes().getAttribute("max_cr_amt");
                        $telerik.findControl(document, "rntbrwAmount").set_value(lblBillAmt);
                        $telerik.findControl(document, "rtbrwPrtCvgId").set_value(sender.get_highlightedItem().get_attributes().getAttribute("prt_cvg_id"));
                        $telerik.findControl(document, "rtbrwFeeTypId").set_value(sender.get_highlightedItem().get_attributes().getAttribute("fee_typ_id"));
                        $telerik.findControl(document, "rtbrwPlnId").set_value(sender.get_highlightedItem().get_attributes().getAttribute("pln_id"));
                        $telerik.findControl(document, "rtbrwPrtLocId").set_value(sender.get_highlightedItem().get_attributes().getAttribute("prt_loc_id"));
                        $telerik.findControl(document, "rtbrwCrDtlId").set_value(sender.get_highlightedItem().get_attributes().getAttribute("bil_dtl_id"));
                        $telerik.findControl(document, "rtbrwRecFlag").set_value(sender.get_highlightedItem().get_attributes().getAttribute("bil_receivable_flag"));
                        $telerik.findControl(document, "rtbrwCollClmRsvFlag").set_value(sender.get_highlightedItem().get_attributes().getAttribute("collect_clm_rsv_flag"));
                        $telerik.findControl(document, "rtbrwClmRsvFlag").set_value(sender.get_highlightedItem().get_attributes().getAttribute("claim_reserve_flag"));
                        sender.set_text(parseFloat(lblBillAmt).toFixed(2));
                    }
                }
            }

            function GetSelectedItem() {
                var masterTableView = $find("<%= rgMemoDetails.ClientID %>").get_masterTableView();
                var currentRecIndex = $find("<%= rgMemoDetails.ClientID %>").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1];

                if (currentRecIndex < 0) {
                    if (masterTableView.get_selectedItems().length == 0) {
                        alert("Please select a record");
                        return false;
                    }
                    selectedItem = masterTableView.get_selectedItems()[0];
                    if (currentRecIndex == selectedItem.get_itemIndexHierarchical())
                        return false;
                }
                else if (currentRecIndex == 0) {
                    alert("No record to copy.");
                    return false;
                }
                else {
                    selectedItem = masterTableView.get_dataItems()[parseInt(currentRecIndex) + GetAddedRecordCount() - 1];
                }
            }


            function GetAddedRecordCount() {
                var count = 0;
                var totItemCount = $find("<%= rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length;
                for (itemIndex = 0; itemIndex < totItemCount; itemIndex++) {
                    if ($find("<%= rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].get_itemIndexHierarchical() < 0)
                        count++;
                    else
                        break;
                }
                return count;
            }

            function rcbMacCrAmt_onkeyDown(sender, eve) {
                if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                    var masterTableView = $find("<%= rgMemoDetails.ClientID%>").get_masterTableView();
                    if (GetSelectedItem() == false) {
                        return false;
                    }
                    sender.control.clearSelection();
                    sender.control.get_items().clear();
                    var cr_bil_dtl_id;
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cr_bil_dtl_id") != null) {
                        cr_bil_dtl_id = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cr_bil_dtl_id");
                    }
                    else {
                        cr_bil_dtl_id = $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbCrDtlId").get_value();
                    }
                    if (cr_bil_dtl_id != "") {
                        sender.control.hideDropDown();
                        PageMethods.BilAmtCalculation(cr_bil_dtl_id, "F3", BilAmtCalculationSuccess, BilAmtCalculationFailure);
                    }
                    return false;
                    eve.preventDefault();
                }
            }

            var cm_bill_typ_id;
            function rtbBillAmt_OnBlur(sender, args) {
                var max_cr_neg_amt = $find(sender.get_id().replace("bill_amt_rtbBillAmt", "max_cr_amt_rcbMacCrAmt")).get_text();
                if (max_cr_neg_amt != "") {
                    if (sender.get_value() >= 0) {
                        AmountAlertFlag = "Y";
                        alert("Amount Should Be In Negative");
                        return false;
                    }
                    else if (max_cr_neg_amt != "") {
                        if (sender.get_value() < max_cr_neg_amt) {
                            AmountAlertFlag = "Y";
                            alert("Amount Should Not Be Less than " + max_cr_neg_amt);
                            return false;
                        }
                        else {
                            AmountAlertFlag = "N";
                        }
                    }
                    else {
                        AmountAlertFlag = "N";
                    }
                }
                else {
                    alert("Please select Max Cr Amt");
                    AmountAlertFlag = "Y";
                }
                return false;
            }

            function DeleteMemoDetails(sender, args) {
                var max_cr_amt = sender.getAttribute("max_cr_amt");
                var bil_dtl_id = sender.getAttribute("bil_dtl_id");
                rgMemoDetails = $find("<%= rgMemoDetails.ClientID%>");
                if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                        alert("Please save or cancel the changes");
                    }
                    else {
                        if (confirm("Are you sure you want to delete the Memo Detail - " + max_cr_amt + "?")) {
                            if (rgMemoDetails.get_batchEditingManager().hasChanges(rgMemoDetails.get_masterTableView()) == false) {
                                MemoDetailXML = "";
                                MemoDetail_XMLForm("DELETE", bil_dtl_id, '', '', '', '', '', '', '', '', '', '');
                                if (CurrentUpdatedControl == "") {
                                    CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                                    $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                                }
                                PageMethods.ManageMemoDetailXML("<BillDetails>" + MemoDetailXML + "</BillDetails>", ManageMemoDetailXMLSuccesss, ManageMemoDetailXMLFailure);
                            }
                            else {
                                alert("Please save or cancel the changes");
                            }
                        }
                    }
                }
                return false;
            }

            function lbBilldtlSaveChanges_OnClientClick(sender) {
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        MemoDetailXML = "";
                        var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                        var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                        var result;
                        if (!Page_ClientValidate("vgMemoDtl")) {
                            Page_BlockSubmit = false;
                            return false;
                        }
                        else if (AmountAlertFlag == "Y") {
                            return false;
                        }
                        else {
                            if (CurrentUpdatedControl == "") {
                                CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                                $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                            }
                            var GridHasChanges = rgMemoDetails.get_batchEditingManager().hasChanges(masterTableView);
                            if (GridHasChanges == true ) {
                                result = FormMemoDetailXML();
                                if (MemoDetailXML != "") {
                                    PageMethods.ManageMemoDetailXML("<BillDetails>" + MemoDetailXML + "</BillDetails>", ManageMemoDetailXMLSuccesss, ManageMemoDetailXMLFailure);
                                }
                                else {
                                    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                                    CurrentUpdatedControl = "";
                                }
                            }
                            else {
                                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                                CurrentUpdatedControl = "";
                                alert("No changes to save");
                            }
                        }
                    return false;
                }
                }, Commit_function_Failure);
            return false;
        }

        function ManageMemoDetailXMLSuccesss(result) {
            MemoDetailXML = "";
            if (result.split("|")[0] == "ERROR") {
                alert(result.split("|")[1]);
            }
            BindMemoDetails();
        }

        function ManageMemoDetailXMLFailure(result) {
            $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
            CurrentUpdatedControl = "";
            alert(result.get_message());
        }

        function FormMemoDetailXML() {
            var BilDtlId, BilAmt, PrtCvgId, FeeTypId, BilHdrId, PlnId, PrtLocId, CrBilDtlId, BillRecFlag, ClmResFlag, CollClmRsvFlag;
            var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
            var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
            var bil_hdr_id = document.getElementById("<%= hfBillHdrId.ClientID %>").value;
            var dataItemLength = masterTableView.get_dataItems().length;
            for (var Index = 0; Index < dataItemLength; Index++) {
                var dataItem = masterTableView.get_dataItems()[Index];
                if (dataItem.get_itemIndexHierarchical() < 0 ) {
                    bil_amt = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bill_amt"));
                    PrtCvgId = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("prt_cvg_id"));
                    FeeTypId = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("fee_typ_id"));
                    PlnId = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("pln_id"));
                    PrtLocId = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("prt_loc_id"));
                    CrBilDtlId = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("cr_bil_dtl_id"));
                    BillRecFlag = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bil_receivable_flag"));
                    ClmResFlag = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("claim_reserve_flag"));
                    CollClmRsvFlag = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("collect_clm_rsv_flag"));
                    MemoDetail_XMLForm("INSERT", "", bil_amt, PrtCvgId, FeeTypId, bil_hdr_id, PlnId, PrtLocId, CrBilDtlId, BillRecFlag, CollClmRsvFlag, ClmResFlag);
                }
            }
        }

        function MemoDetail_XMLForm(Mode, BilDtlId, BilAmt, PrtCvgId, FeeTypId, BilHdrId, PlnId, PrtLocId, CrBilDtlId, BillRecFlag, CollClmRsvFlag, ClmResFlag) {
            var bil_amt = BilAmt.replace(/,/g, "");
            MemoDetailXML = MemoDetailXML + "<Details><Mode>" + Mode + "</Mode>";
            MemoDetailXML = MemoDetailXML + "<BilDtlId>" + BilDtlId + "</BilDtlId>";
            MemoDetailXML = MemoDetailXML + "<BilAmt>" + bil_amt + "</BilAmt>";
            MemoDetailXML = MemoDetailXML + "<PrtCvgId>" + PrtCvgId + "</PrtCvgId>";
            MemoDetailXML = MemoDetailXML + "<FeeTypId>" + FeeTypId + "</FeeTypId>";
            MemoDetailXML = MemoDetailXML + "<BilHdrId>" + BilHdrId + "</BilHdrId>";
            MemoDetailXML = MemoDetailXML + "<PlnId>" + PlnId + "</PlnId>";
            MemoDetailXML = MemoDetailXML + "<PrtLocId>" + PrtLocId + "</PrtLocId>";
            MemoDetailXML = MemoDetailXML + "<CrBilDtlId>" + CrBilDtlId + "</CrBilDtlId>";
            MemoDetailXML = MemoDetailXML + "<BillRecFlag>" + BillRecFlag + "</BillRecFlag>";
            MemoDetailXML = MemoDetailXML + "<CollClmRsvFlag>" + CollClmRsvFlag + "</CollClmRsvFlag>";
            MemoDetailXML = MemoDetailXML + "<ClmResFlag>" + ClmResFlag + "</ClmResFlag></Details>";
        }

        function lbBilldtlCancelChanges_OnClientClick(sender) {
            PageMethods.Commit_function(function Commit_function_Success(result) {
                if (result == "SUCCESS") {
                    var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                        var GridHasChanges = rgMemoDetails.get_batchEditingManager().hasChanges(rgMemoDetails.get_masterTableView());
                        if (GridHasChanges == true) {
                            if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                                return false;
                            }
                            else {
                                BindMemoDetails();
                                return false;
                            }
                        }
                        else {
                            DeleteNegativeIndexItem(rgMemoDetails);
                            BindMemoDetails();
                            return false;
                        }
                    }
            }, Commit_function_Failure);
                return false;
            }

            function rgMemoDetails_onkeyDown(sender, eve) {
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        //F10 option
                        if (eve.keyCode == 121) {
                            $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);                            
                            lbBilldtlSaveChanges_OnClientClick();
                            return false;
                        }
                        //F6 Option
                        if (document.getElementById("<%= hfView.ClientID%>").value != "View") {
                                if ($telerik.findControl(document, "rtbbillstatus").get_value() == "NEW") {
                                    if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill.")
                            return false;
                        }
                        if (eve.keyCode == '<%=Resources.ShortCutKeys.AddNewRecord %>') {
                            eve.preventDefault();
                            $find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().addNewRecord($find("<%=rgMemoDetails.ClientID %>").get_masterTableView());
                            rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID%>"), '');
                            eve.preventDefault();
                        }
                        //F4 Option
                        if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                            var rgMemoDetails = $find("<%= rgMemoDetails.ClientID %>");
                            if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                                alert("Please select a record to copy");
                                return false;
                            }
                            else if (rgMemoDetails.get_masterTableView().get_dataItems().length == 0) {
                                alert("No record to copy");
                                return false;
                            }
                            else if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                                    if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                        alert("Please save or cancel the changes");
                                        return false;
                                    }
                                    else {
                                        var cr_bil_dtl_id;
                                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cr_bil_dtl_id") != null) {
                                            cr_bil_dtl_id = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("cr_bil_dtl_id");
                                        }
                                        else {
                                            cr_bil_dtl_id = $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbCrDtlId").get_value();
                                        }
                                        if (cr_bil_dtl_id != "") {
                                            PageMethods.BilAmtCalculation(cr_bil_dtl_id, "F4", BilAmtCalculationSuccess, BilAmtCalculationFailure);
                                        }
                                        return false;
                                    }
                                    eve.preventDefault();
                                }
                    }

                }
            }
        }
                    }, Commit_function_Failure);
}

var rem_bil_amt = "0.0";
function BilAmtCalculationSuccess(result) {
    if (result.split("|")[0] == "SUCCESS") {
        var bill_dtl_id = result.split("|")[1];
        var bill_amt = result.split("|")[2];
        var so_far_amt = result.split("|")[3];
        if (bill_amt == so_far_amt) {
            if (result.split("|")[4] == "F4") {
                $telerik.findElement(document, "lblAlert").innerHTML = "Y";
                BindF4Details("");
                return false;
            }
            else {
                alert("Total Amount already applied");
                return false;
            }
        }
        else {
            var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                    var GridHasChanges = rgMemoDetails.get_batchEditingManager().hasChanges(rgMemoDetails.get_masterTableView());
                    if (GridHasChanges == true) {
                        var bil_amt = "0.0";
                        var dataItemLength = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length;
                    for (var Index = 0; Index < dataItemLength; Index++) {
                        var dataItem = rgMemoDetails.get_masterTableView().get_dataItems()[Index];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            if (rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("cr_bil_dtl_id")) == bill_dtl_id) {
                                if (bil_amt == "0.0") {
                                    bil_amt = parseFloat(numberFormat(rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bill_amt"))));
                                }
                                else {
                                    bil_amt = parseFloat(numberFormat(bil_amt)) + parseFloat(numberFormat(rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bill_amt"))));
                                }
                            }
                        }
                        else
                            break;
                    }
                    var calcAmt = "0.0";
                    calcAmt = ((-1 * parseFloat(numberFormat(bil_amt))) + parseFloat(numberFormat(so_far_amt))).toFixed(2);
                    if (calcAmt == bill_amt) {
                        alert("Total Amount already applied");
                        return false;
                    }
                    else {
                        rem_bil_amt = (-1 * (parseFloat(numberFormat(bill_amt)) - parseFloat(numberFormat(calcAmt)))).toFixed(2);
                        if (rem_bil_amt == "0.0") {
                            alert("Total Amount already applied");
                            return false;
                        }
                        else {
                            BindF3Details();
                            return false;
                        }
                    }
                }
                else {
                    rem_bil_amt = (-1 * (parseFloat(numberFormat(bill_amt)) - parseFloat(numberFormat(so_far_amt)))).toFixed(2);
                    if (result.split("|")[4] == "F4") {
                        $telerik.findElement(document, "lblAlert").innerHTML = "N";
                        BindF4Details(rem_bil_amt);
                        return false;
                    }
                    else if (result.split("|")[4] == "F3") {
                        BindF3Details();
                        return false;
                    }
                }
            }
        }
        else {
            alert(result.split("|")[1]);
            return false;
        }
    }

    function BindF3Details() {
        var rowItem = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems()[0];
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbCrDtlId").set_value(rowItem.getDataKeyValue("cr_bil_dtl_id"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rcbMacCrAmt").set_text(rem_bil_amt);
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbBillAmt").set_value(rem_bil_amt);
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbFeeType").set_value(rowItem.getDataKeyValue("fee_type"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbPlanNum").set_value(rowItem.getDataKeyValue("plan_num"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbPtyName").set_value(rowItem.getDataKeyValue("pty_name"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbCoverage").set_value(rowItem.getDataKeyValue("cvg_code"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbSSN").set_value(rowItem.getDataKeyValue("ssn"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbMemberID").set_value(rowItem.getDataKeyValue("member_id"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbPrtCvgId").set_value(rowItem.getDataKeyValue("prt_cvg_id"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbFeeTypId").set_value(rowItem.getDataKeyValue("fee_typ_id"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbPlnId").set_value(rowItem.getDataKeyValue("pln_id"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbPrtLocId").set_value(rowItem.getDataKeyValue("prt_loc_id"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbRecFlag").set_value(rowItem.getDataKeyValue("bil_receivable_flag"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbCollClmRsvFlag").set_value(rowItem.getDataKeyValue("collect_clm_rsv_flag"));
        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rtbClmRsvFlag").set_value(rowItem.getDataKeyValue("claim_reserve_flag"));
        return false;
    }

    function BindF4Details(balance_amt) {
        var selectedItemToCopy = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_selectedItems()[0];
        var masterTableview = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
        $telerik.findControl(document, "rtbrwPrtCvgId").set_value(selectedItemToCopy.getDataKeyValue("prt_cvg_id"));
        $telerik.findControl(document, "rtbrwFeeTypId").set_value(selectedItemToCopy.getDataKeyValue("fee_typ_id"));
        $telerik.findControl(document, "rtbrwPlnId").set_value(selectedItemToCopy.getDataKeyValue("pln_id"));
        $telerik.findControl(document, "rtbrwPrtLocId").set_value(selectedItemToCopy.getDataKeyValue("prt_loc_id"));
        $telerik.findControl(document, "rtbrwCrDtlId").set_value(selectedItemToCopy.getDataKeyValue("cr_bil_dtl_id"));
        $telerik.findControl(document, "rtbrwRecFlag").set_value(selectedItemToCopy.getDataKeyValue("bil_receivable_flag"));
        $telerik.findControl(document, "rtbrwCollClmRsvFlag").set_value(selectedItemToCopy.getDataKeyValue("collect_clm_rsv_flag"));
        $telerik.findControl(document, "rtbrwClmRsvFlag").set_value(selectedItemToCopy.getDataKeyValue("claim_reserve_flag"));
        $telerik.findControl(document, "rtbrwSSN").set_value(selectedItemToCopy.getDataKeyValue("ssn"));
        $telerik.findControl(document, "rtbrwMemberID").set_value(selectedItemToCopy.getDataKeyValue("member_id"));
        $telerik.findControl(document, "rtbrwFeeType").set_value(selectedItemToCopy.getDataKeyValue("fee_type"));
        $telerik.findControl(document, "rtbrwCoverage").set_value(selectedItemToCopy.getDataKeyValue("cvg_code"));
        $telerik.findControl(document, "rtbrwPlanNum").set_value(selectedItemToCopy.getDataKeyValue("plan_num"));
        $telerik.findControl(document, "rtbrwPtyName").set_value(selectedItemToCopy.getDataKeyValue("pty_name"));
        $telerik.findControl(document, "rcbrwMacCrAmt").clearItems();
        $telerik.findControl(document, "rcbrwMacCrAmt").clearSelection();
        if (balance_amt == "") {
            $telerik.findControl(document, "rcbrwMacCrAmt").set_text(masterTableview.getCellByColumnUniqueName(selectedItemToCopy, "max_cr_amt").children[0].innerHTML.trim());
            $telerik.findControl(document, "rcbrwMacCrAmt").set_value(selectedItemToCopy.getDataKeyValue("prt_cvg_id"));
            $telerik.findControl(document, "rntbrwAmount").set_value(selectedItemToCopy.getDataKeyValue("bill_amt"));
        }
        else {
            $telerik.findControl(document, "rcbrwMacCrAmt").set_text(balance_amt);
            $telerik.findControl(document, "rcbrwMacCrAmt").set_value(selectedItemToCopy.getDataKeyValue("prt_cvg_id"));
            $telerik.findControl(document, "rntbrwAmount").set_value(balance_amt);
        }
        $find("<%=rwMemoDetail.ClientID %>").show();
        return false;
    }

    function rbrwSave_OnClientClicked(sender, args) {
        if (!Page_ClientValidate("vgrwMemoDtl")) {
            Page_BlockSubmit = false;
            return false;
        }
        else if ($telerik.findControl(document, "rntbrwAmount").get_value() >= 0) {
            alert("Amount Should Be In Negative");
            return false;
        }
        else if ($telerik.findControl(document, "rntbrwAmount").get_value() < $telerik.findControl(document, "rcbrwMacCrAmt").get_text()) {
            alert("Amount Should Not Be Less than " + $telerik.findControl(document, "rcbrwMacCrAmt").get_text());
            return false;
        }
        else if ($telerik.findElement(document, "lblAlert").innerHTML == "Y") {
            alert("Total Amount already applied");
            return false;
        }
        else {
            if (CurrentUpdatedControl == "") {
                CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
            }
            MemoDetailXML = "";
            bil_amt = parseFloat(numberFormat($telerik.findControl(document, "rntbrwAmount").get_value())).toFixed(2);
            PrtCvgId = $telerik.findControl(document, "rtbrwPrtCvgId").get_value();
            FeeTypId = $telerik.findControl(document, "rtbrwFeeTypId").get_value();
            PlnId = $telerik.findControl(document, "rtbrwPlnId").get_value();
            PrtLocId = $telerik.findControl(document, "rtbrwPrtLocId").get_value();
            CrBilDtlId = $telerik.findControl(document, "rtbrwCrDtlId").get_value();
            BillRecFlag = $telerik.findControl(document, "rtbrwRecFlag").get_value();
            ClmResFlag = $telerik.findControl(document, "rtbrwClmRsvFlag").get_value();
            CollClmRsvFlag = $telerik.findControl(document, "rtbrwCollClmRsvFlag").get_value();
            MemoDetail_XMLForm("INSERT", "", bil_amt, PrtCvgId, FeeTypId, document.getElementById("<%= hfBillHdrId.ClientID %>").value, PlnId, PrtLocId, CrBilDtlId, BillRecFlag, CollClmRsvFlag, ClmResFlag);
            PageMethods.ManageMemoDetailXML("<BillDetails>" + MemoDetailXML + "</BillDetails>", ManageMemoDetailXMLSuccesss, ManageMemoDetailXMLFailure);
            $find("<%=rwMemoDetail.ClientID %>").close();
                }
}

function rbrwCancel_OnClientClicked(sender, args) {
    $find("<%=rwMemoDetail.ClientID %>").close();
    return false;
}

function BilAmtCalculationFailure(result) {
    alert(result.get_message());
}

function rbCopyAllLines_OnClientClicked(sender, args) {
    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
            alert("Please save or cancel the changes");
            return false;
        }
    }
    if (document.getElementById("<%= hfcrBillHdrId.ClientID %>").value == "") {
        alert("Please select Bill");
        return false;
    }
    else if ($telerik.findControl(document, "rtbbillstatus").get_value() != "NEW") {
        return false;
    }
    else {
        if (!Page_ClientValidate("valCrMemo")) {
            Page_BlockSubmit = false;
        }
        else {
            if (CurrentUpdatedControl == "") {
                CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
            }
            var start_date = new Date($telerik.findControl(document, "rdpStartDate").get_selectedDate()).format("dd-MMM-yy");
            var end_date = new Date($telerik.findControl(document, "rdpEndDate").get_selectedDate()).format("dd-MMM-yy");
            var gl_date = new Date($telerik.findControl(document, "rdpgldate").get_selectedDate()).format("dd-MMM-yy");
            var bill_date = new Date($telerik.findControl(document, "rdpbilldate").get_selectedDate()).format("dd-MMM-yy");
            var description = $telerik.findControl(document, "rtbDescription").get_value();
            var void_reason = $telerik.findControl(document, "rtbReason").get_value();
            var memo = $telerik.findControl(document, "rtbMemo").get_value();
            var rep_loc_id = document.getElementById("<%= hfRepLocId.ClientID %>").value;
            var bill_num = document.getElementById("<%= hfcrBillHdrId.ClientID %>").value;
            var status = $telerik.findControl(document, "rtbbillstatus").get_value();
            if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                PageMethods.Copy_Bill_Lines(bill_num, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, "", status, Copy_Bill_Lines_Success, Manage_Bill_hdrs_Failure);
            }
            else {
                PageMethods.Copy_Bill_Lines(bill_num, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, document.getElementById("<%= hfBillHdrId.ClientID %>").value, status, Copy_Bill_Lines_Update_Success, Manage_Bill_hdrs_Failure);
            }
        }
    }
    return false;
}

function Copy_Bill_Lines_Success(result) {
    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
    CurrentUpdatedControl = "";
    if (result.split("|")[0] == "SUCCESS") {
        document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
        $telerik.findControl(document, "rtbCrMemo").set_value(result.split("|")[1]);
        BindMemoDetails();
    }
    else {
        alert(result.split("|")[1]);
    }
}

function Copy_Bill_Lines_Update_Success(result) {
    if (result.split("|")[0] == "SUCCESS") {
        document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
        PageMethods.Commit_function(function Commit_function_Success(result) {
            if (result == "SUCCESS") {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        BindBillHdrs();
                    }
                }, Commit_function_Failure);
            }
            else {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
        CurrentUpdatedControl = "";
        alert(result.split("|")[1]);
    }
}

//Button Events
function imgHotKeys_OnMouseOver(sender, args) {
    var grid = sender.id.split("_")[0];
    var radToolTip = $find("<%=ucHotKeys.ClientID %>" + "_rtHotKey");
            radToolTip.show();
            $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
            if (grid == "rgMemoDetails") {
                ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'Y');
            }
        }

        function rbApprove_OnClientClicking(sender, args) {
            PageMethods.Commit_function(function Commit_function_Success(result) {
                if (result == "SUCCESS") {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                        alert("Please select Bill");
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        var BillHdrId = document.getElementById("<%= hfBillHdrId.ClientID %>").value;
                        PageMethods.ApproveBill(BillHdrId, ApproveBillSuccess, FailureEvent);
                    }
                }
            }, Commit_function_Failure);
            return false;
        }

        function ApproveBillSuccess(result) {
            if (result.split("|")[0] == "SUCCESS") {
                if (result.split("|")[1] == "FALSE") {
                    alert("Memo Can Not Be Authorised");
                    return false;
                }
                else {
                    if (!confirm("Are you sure want to Approve this Memo?")) {
                        return false;
                    }
                    else {
                        var p_bil_hdr_id = document.getElementById("<%= hfBillHdrId.ClientID %>").value;
                            if (CurrentUpdatedControl == "") {
                                CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                                $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                            }
                            PageMethods.BillStatusinsert(p_bil_hdr_id, StatusSuccess, FailureEvent);
                        }
                    }
                }
                else {
                    alert(result.split("|")[1]);
                }
            }


            function StatusSuccess(result) {
                var rgMemoDetails = $find("<%= rgMemoDetails.ClientID%>").get_masterTableView();
                if (result.split("|")[0] == "SUCCESS") {
                    alert("CR Memo approved");
                    BindBillHdrs();
                }
                else {
                    alert(result.split("|")[1]);
                }
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                return false;
            }

            function rbPrint_OnClientClicking(sender, args) {
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            args.set_cancel(true);
                        }
                        else {
                            if (confirm("Are you sure want to Print this Memo?")) {
                                if (CurrentUpdatedControl == "") {
                                    CurrentUpdatedControl = "<%= tblCreditMemo.ClientID %>";
                                    $find("<%= ralpCreditMemo.ClientID %>").show(CurrentUpdatedControl);
                                }
                                PageMethods.getClaimType(PrintSuccess, PrintFailure);
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }
                    }
                }, Commit_function_Failure);
                return false;
            }

                function PrintSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (document.getElementById("<%= hfBillTypID.ClientID %>").value == result.split("|")[1]) {
                            var BillHdrId = $find('<%= rtbCrMemo.ClientID %>').get_value();
                            var paramlist = "+P_BIL_HDR_ID=" + BillHdrId + "+P_SHOW_RATE_BREAKUP=N+P_CR_DB=CR"
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunCreditMemoReport(paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("cr_db_memo", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("cr_db_memo", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunCreditMemoReport(paramlist, RunReportSuccess, RunReportFailure);
                                }
                            }

                        }

                    }
                    else {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                            $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                            CurrentUpdatedControl = "";
                        }
                    }
                }

            function PrintFailure(result) {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                alert(result.get_message());
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
            }

            function RunReportFailure(retval) {
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
                alert(retval.get_message());
            }

            function rbCancel_OnClientClicking(sender, args) {
                PageMethods.Commit_function(function Commit_function_Success(result) {
                    if (result == "SUCCESS") {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            args.set_cancel(true);
                        }
                        else {
                            var BillHdrId = document.getElementById("<%= hfBillHdrId.ClientID %>").value;
                            PageMethods.chkBillCancel(BillHdrId, BillCancelSuccess, FailureEvent);
                            function BillCancelSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] == "FALSE") {
                                        alert("Memo Can Not Be Cancelled/Voided");
                                        args.set_cancel(true);
                                        return false;
                                    }
                                    else {
                                        if ($find('<%= rtbReason.ClientID %>').get_value() == "") {
                                            alert("Cancel/Void Reason Should Be Entered");
                                            $telerik.findControl(document, "rtbReason").focus();
                                            return false;
                                        }
                                        else {
                                            if (confirm("Are you sure want to cancel this Memo?")) {
                                                imgBtnSave_OnClientClick("imgBtnSave", "CANCEL");
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }, Commit_function_Failure);
                return false;
            }

            function Bill_hdrs_Cancel_Success(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = result.split("|")[1];
                    PageMethods.BillStatusCancel(document.getElementById("<%= hfBillHdrId.ClientID %>").value, BillStatusCancelSuccess, FailureEvent);
                }
                else {
                    alert(result.split("|")[1]);
                }
                $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                CurrentUpdatedControl = "";
            }

            function BillStatusCancelSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= ralpCreditMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert("CR Memo Cancelled successfully");
                    BindBillHdrs();
                }
                else {
                    alert(result.split("|")[1]);
                }
                return false;
            }


                function bill_onkeydown(eve) {
                    if (eve.keyCode == 121) {
                        $telerik.findElement(document, "imgBtnSave").focus();
                        imgBtnSave_OnClientClick('', "Save");
                    }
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
        <table id="tblCreditMemo" runat="server" width="100%" cellpadding="0" cellspacing="0" >
            <tr>
                <td>
                    <table onkeydown="bill_onkeydown(event);">
                        <tr>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td valign="top" width="25px">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClick(this);" />
                                        </td>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgBtnAdd" runat="server" ToolTip="Add" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick="return imgBtnAdd_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                    </tr>
                                    <tr>
                                        <td valign="top" width="35px">
                                            <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PreviousRecord.png"
                                                Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Previous Record"
                                                OnClientClick="return imgNextPrevRec_OnClientClick(this,'PREV');" />
                                            <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRecord.png"
                                                Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Next Record"
                                                OnClientClick="return imgNextPrevRec_OnClientClick(this,'NEXT');" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td width="75px" valign="top">&nbsp;<asp:Label ID="lblBillNum" runat="server" Text="Bill Num"></asp:Label>
                                        </td>
                                        <td width="120px" valign="top">
                                            <telerik:RadComboBox ID="rcbBillNum" runat="server" EnableLoadOnDemand="true" DropDownWidth="850px"
                                                OnClientItemsRequesting="rcbBillNum_OnClientItemsRequesting" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbBillNum_OnClientSelectedIndexChanged"
                                                Width="100px" MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith"
                                                OnClientDropDownClosed="rcbBillNum_OnClientDropDownClosed" TabIndex="1" ChangeTextOnKeyBoardNavigation="true"
                                                EmptyMessage="">
                                                <WebServiceSettings Path="CreditMemo.aspx" Method="GetBillNum">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblHdrBillNum" runat="server" Text="Bill Num"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblHdrGrpNum" runat="server" Text="Group Num"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblLoc" runat="server" Text="Location"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblTyp" runat="server" Text="Type"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblBillDate" runat="server" Text="Bill Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblStrtDate" runat="server" Text="Start Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblEndDt" runat="server" Text="End Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;" align="center">
                                                                <asp:Label ID="lblGlDt" runat="server" Text="Gl Date"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                       <table>
                                                          <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    #= Text #
                                                                </td>
                                                                <td align="left" style="width: 100px;">
                                                                    #= Attributes.grp_num # 
                                                                </td>
                                                                <td align="left" style="width: 100px;">
                                                                    #= Attributes.rep_loc_code # 
                                                                </td>  
                                                                    <td align="left" style="width: 100px;">
                                                                    #= Attributes.bil_typ_code # 
                                                                </td> 
                                                                    <td align="left" style="width: 100px;">
                                                                    #= Attributes.bill_date # 
                                                                </td> 
                                                                    <td align="center" style="width: 100px;">
                                                                    #= Attributes.bil_period_start_date_format # 
                                                                </td> 
                                                                    <td align="center" style="width: 100px;">
                                                                    #= Attributes.bil_period_end_date_format # 
                                                                </td> 
                                                                    <td align="center" style="width: 100px;">
                                                                    #= Attributes.gl_date # 
                                                                </td>                                                                                      
                                                             </tr>
                                                         </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <telerik:RadTextBox ID="rtbBillNum" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                Width="100px">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrcbBillNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvBillNum" runat="server" ControlToValidate="rcbBillNum"
                                                ErrorMessage="Please select Bill Num" Display="Dynamic" ForeColor="Red" ValidationGroup="valCrMemo"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" width="60px" align="right">
                                            <asp:Label ID="lblGrp" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td valign="top" width="120px" align="right">
                                            <telerik:RadTextBox ID="rtbGrp" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ReadOnly="true" runat="server" TabIndex="2" Width="110px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" width="85px" align="right">
                                            <asp:Label ID="lblLoc" runat="server" Text="Location"></asp:Label>
                                        </td>
                                        <td valign="top" width="110px" align="right">
                                            <telerik:RadTextBox ID="rtbLoc" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ReadOnly="true" runat="server" Width="90px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="80px" valign="top" align="right">
                                            <asp:Label ID="lblCrMemo" runat="server" Text="CR Memo"></asp:Label>
                                        </td>
                                        <td width="120px" valign="top" align="right">
                                            <telerik:RadTextBox ID="rtbCrMemo" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ReadOnly="true" runat="server" Width="100px">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" width="120px" align="right">
                                            <telerik:RadButton ID="rbCopyAllLines" ToolTip="Enter value for Copy All Lines" runat="server"
                                                AutoPostBack="false" Text="Copy All Lines" TabIndex="3" ValidationGroup="valCrMemo"
                                                OnClientClicked="rbCopyAllLines_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td valign="top" height="25px" width="25px">
                                            <asp:ImageButton ID="imgBtnDel" runat="server" CommandName="Delete" ToolTip="Delete"
                                                ImageUrl="~/Picture/Delete.gif" OnClientClick="return imgBtnSave_OnClientClick(this,'Delete');" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top">
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top" width="71px">
                                                        <asp:Label ID="lblGLDate" runat="server" Text="GL Date"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="120px" align="left" style="white-space: nowrap;">
                                                        <telerik:RadDatePicker ID="rdpgldate" runat="server" SkinID="NoBold" Width="100px">
                                                            <DateInput ID="diGlDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="4">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblGlDtImp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvGlDate" runat="server" ControlToValidate="rdpgldate"
                                                            ErrorMessage="Please enter GL Date" Display="Dynamic" ForeColor="Red" ValidationGroup="valCrMemo"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" width="60px">
                                                        <asp:Label ID="lblStmntDate" runat="server" Text="Stmt Date"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="120px">
                                                        <telerik:RadDatePicker ID="rdpbilldate" runat="server" SkinID="NoBold" Width="100px">
                                                            <DateInput ID="dibilldate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" DisplayDateFormat="MM-dd-yyyy"
                                                                TabIndex="5">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblBilDtImp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvBilDate" runat="server" ControlToValidate="rdpbilldate"
                                                            ErrorMessage="Please enter Bill Date" Display="Dynamic" ForeColor="Red" ValidationGroup="valCrMemo"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" width="85px">
                                                        <asp:Label ID="lblStartDate" runat="server" Text="CR Start Date"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="100px">
                                                        <telerik:RadDatePicker ID="rdpStartDate" runat="server" SkinID="NoBold" Enabled="false"
                                                            Width="100px">
                                                            <DateInput ID="diStartDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                onkeydown="PreventBackSpaceTemp(this, event);" DisplayDateFormat="MM-dd-yyyy"
                                                                ClientEvents-OnValueChanged="rdpStartDate_OnValueChanged">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top" width="80px">
                                                        <asp:Label ID="lblCrEndDate" runat="server" Text="CR End Date"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="100px">
                                                        <telerik:RadDatePicker ID="rdpEndDate" runat="server" SkinID="NoBold" Enabled="false"
                                                            Width="100px">
                                                            <DateInput ID="diEndDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                Width="100px" onkeydown="PreventBackSpaceTemp(this, event);" DateFormat="MM-dd-yyyy"
                                                                DisplayDateFormat="MM-dd-yyyy">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                    <td valign="top" width="40px">
                                                        <asp:Label ID="lblStatus" runat="server" Text="Status"></asp:Label>
                                                    </td>
                                                    <td valign="top" width="60px">
                                                        <telerik:RadTextBox ID="rtbbillstatus" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            MaxLength="10" onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true"
                                                            Width="80px" runat="server">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td width="71px">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                    <td>
                                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="255" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;" TextMode="MultiLine" Width="680px" SkinID="NoBold"
                                                            TabIndex="6">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrtbDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                            ErrorMessage="Please enter Description" Display="Dynamic" ForeColor="Red" ValidationGroup="valCrMemo"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td align="center">
                                                        <telerik:RadButton ID="rbCopyBill" runat="server" Text="Copy Bill" ToolTip="Copy Bill"
                                                            AutoPostBack="false" Width="90px" Style="text-align: center;" OnClientClicking="rbCopyBill_OnClientClicking">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td width="71px">
                                                        <asp:Label ID="lblMemo" runat="server" Text="Memo"></asp:Label>
                                                    </td>
                                                    <td colspan="5">
                                                        <telerik:RadTextBox ID="rtbMemo" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                            Style="text-transform: uppercase;" TextMode="MultiLine" Width="680px" MaxLength="255"
                                                            SkinID="NoBold" TabIndex="7">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrtbMemo" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        <asp:RequiredFieldValidator ID="rfvMemo" runat="server" ControlToValidate="rtbMemo"
                                                            ErrorMessage="Please enter Memo" Display="Dynamic" ForeColor="Red" ValidationGroup="valCrMemo"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td width="71px" align="left">
                                                        <asp:Label ID="lblVoidReason" runat="server" Text="Void Reason"></asp:Label>
                                                    </td>
                                                    <td colspan="5">
                                                        <telerik:RadTextBox ID="rtbReason" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            runat="server" Style="text-transform: uppercase;" TextMode="MultiLine" Width="680px"
                                                            MaxLength="255" SkinID="NoBold" TabIndex="8">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                    <td valign="middle" style="padding-left: 6px;" align="center">
                                                        <asp:ImageButton ID="imgBtnSave" runat="server" CommandName="PerformInsert" ToolTip="Save the Changes"
                                                            TabIndex="9" ImageUrl="~/Picture/Update.gif" ValidationGroup="valCrMemo" OnClientClick="return imgBtnSave_OnClientClick(this,'Save');" />
                                                        <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                            OnClientClick="return imgBtnCancel_OnClientClick(this);" ImageUrl="~/Picture/Cancel.gif"
                                                            TabIndex="10" />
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
                <td>
                    <telerik:RadGrid ID="rgMemoDetails" runat="server" AllowFilteringByColumn="true"
                        AllowSorting="true" Width="100%" ShowFooter="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        onkeyDown="return rgMemoDetails_onkeyDown(this,event);">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgMemoDetails_OnGridCreated" OnCommand="rgMemoDet_OnCommand"
                                OnRowDataBound="rgMemoDetails_OnRowDataBound" OnBatchEditOpening="rgMemoDetails_OnBatchEditOpening"
                                OnBatchEditClosed="rgMemoDetails_OnBatchEditClosed" OnBatchEditOpened="rgMemoDetails_OnBatchEditOpened" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                        </ClientSettings>
                        <ValidationSettings EnableValidation="true" ValidationGroup="vgMemoDtl" />
                        <GroupingSettings CaseSensitive="false" />
                        <MasterTableView AutoGenerateColumns="False" Width="100%" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top" EditMode="Batch" ClientDataKeyNames="cr_bil_dtl_id,bil_dtl_id,fee_type,plan_num,pty_name,cvg_code,ssn,prt_cvg_id,fee_typ_id,pln_id,prt_loc_id,bil_receivable_flag,collect_clm_rsv_flag,claim_reserve_flag,bill_amt,member_id">
                            <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                            <CommandItemSettings AddNewRecordText="Memo Details" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Memo Detail" CommandName="InitInsert" OnClientClick="return MemoDetails_Insert(this);" />
                                        </td>
                                        <td style="width: 57px; white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Memo Details"
                                                SkinID="NoBold" OnClientClick="return MemoDetails_Insert(this);"></asp:LinkButton>
                                            <asp:Label ID="lblTitBillDtl" runat="server" Text="Memo Details" SkinID="NoBold"
                                                Style="display: none"></asp:Label>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="ibBilldtlSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                ToolTip="Save Changes" OnClientClick="return lbBilldtlSaveChanges_OnClientClick(this);" />
                                        </td>
                                        <td style="width: 75px; white-space: nowrap">
                                            <asp:LinkButton ID="lbBilldtlSaveChanges" runat="server" Text="Save Changes" OnClientClick="return lbBilldtlSaveChanges_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="BilldtlCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                ToolTip="Cancel changes" OnClientClick="return lbBilldtlCancelChanges_OnClientClick(this);" />
                                        </td>
                                        <td align="left" style="white-space: nowrap">
                                            <asp:LinkButton ID="lbBilldtlCancelChanges" runat="server" Text="Cancel Changes"
                                                OnClientClick="return lbBilldtlCancelChanges_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td style="padding-left: 100px">
                                            <asp:Label ID="lblF4Title" runat="server" Text="Please click on the record & press F4 to copy"
                                                SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                OnClientClick="return lnkFilter_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 25px">
                                            <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" ImageUrl="~/Picture/HotKeys.png"
                                                Height="18px" Width="18px" OnMouseOver="return imgHotKeys_OnMouseOver(this);" />
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="max_cr_amt" DataType="System.Decimal" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter max_cr_amt column" HeaderText="Max Cr Amt" SortExpression="max_cr_amt"
                                    CurrentFilterFunction="EqualTo" UniqueName="max_cr_amt" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbMacCrAmt" runat="server" EnableLoadOnDemand="true" DropDownWidth="850px"
                                            Width="95px" DataTextField="max_cr_amt" DataValueField="prt_cvg_id" MarkFirstMatch="true"
                                            OnClientItemsRequested="rcbBillNum_OnClientItemsRequested" OnClientItemsRequesting="rcbMacCrAmt_OnClientItemsRequesting"
                                            TabIndex="11" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                            OnClientDropDownClosed="rcbMacCrAmt_OnClientDropDownClosed" 
                                            ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" AppendDataBoundItems="true"
                                            AutoPostBack="false" onkeyDown="return rcbMacCrAmt_onkeyDown(this,event);">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrFeeType" runat="server" Text="Fee Type"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrMemberId" runat="server" Text="Member ID"></asp:Label>
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrCvgCode" runat="server" Text="Cvg Code"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px;" align="right">
                                                            <asp:Label ID="lblHdrSoFarAmt" runat="server" Text="Sofar Cr Amt"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px;" align="right">
                                                            <asp:Label ID="lblHdrBillAmt" runat="server" Text="Bill Amt"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.fee_type #
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.plan_num #
                                                        </td>
                                                         <td style="width: 100px;" align="left">
                                                            #= Attributes.SSN #
                                                        </td>
                                                         <td style="width: 100px;" align="left">
                                                            #= Attributes.member_id #
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            #= Attributes.pty_name #
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.cvg_code #
                                                        </td>                                                       
                                                        <td style="width: 100px;" align="right">
                                                          #= Attributes.so_far_amt #   
                                                        </td>
                                                        <td style="width: 100px;" align="right">
                                                            #= Attributes.bill_amt #
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="CreditMemo.aspx" Method="GetMaxCrAmt">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMaxImp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCrMaxAmt" runat="server" ErrorMessage="Please select Bill Detail Line"
                                            ValidationGroup="vgMemoDtl" ControlToValidate="rcbMacCrAmt" Display="Dynamic"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=max_cr_amt#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" Width="120px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="prt_cvg_id" FilterControlAltText="Filter prt_cvg_id column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="cvg_code" UniqueName="prt_cvg_id" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPrtCvgId" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=prt_cvg_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fee_typ_id" FilterControlAltText="Filter fee_typ_id column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="fee_typ_id" UniqueName="fee_typ_id" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFeeTypId" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=fee_typ_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="pln_id" FilterControlAltText="Filter pln_id column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="pln_id" UniqueName="pln_id" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlnId" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=pln_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="prt_loc_id" FilterControlAltText="Filter prt_loc_id column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="prt_loc_id" UniqueName="prt_loc_id" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPrtLocId" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=prt_loc_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cr_bil_dtl_id" FilterControlAltText="Filter cr_bil_dtl_id column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="cr_bil_dtl_id"
                                    SortExpression="cr_bil_dtl_id" UniqueName="cr_bil_dtl_id" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCrDtlId" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=cr_bil_dtl_id#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bil_receivable_flag" FilterControlAltText="Filter bil_receivable_flag column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="bil_receivable_flag" UniqueName="bil_receivable_flag" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRecFlag" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=bil_receivable_flag#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="collect_clm_rsv_flag" FilterControlAltText="Filter collect_clm_rsv_flag column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="collect_clm_rsv_flag" UniqueName="collect_clm_rsv_flag" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCollClmRsvFlag" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=collect_clm_rsv_flag#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="claim_reserve_flag" FilterControlAltText="Filter claim_reserve_flag column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText=""
                                    SortExpression="claim_reserve_flag" UniqueName="claim_reserve_flag" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbClmRsvFlag" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=claim_reserve_flag#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="0px" />
                                    <ItemStyle HorizontalAlign="Left" Width="0px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="bill_amt" DataType="System.Decimal" FilterControlAltText="Filter bill_amt column"
                                    HeaderText="Amount" SortExpression="bill_amt" UniqueName="bill_amt" Aggregate="Sum"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="80%"
                                    FooterAggregateFormatString="{0:n2}">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbBillAmt" runat="server" Width="89%" Style="text-align: right;"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="9" ClientEvents-OnBlur="rtbBillAmt_OnBlur"
                                            onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="2"
                                            AutoPostBack="false" TabIndex="12">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvAddtnlAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvrtbBillAmt" runat="server" ErrorMessage="Please enter Bill Amount"
                                            ValidationGroup="vgMemoDtl" ControlToValidate="rtbBillAmt" Display="Dynamic"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=bill_amt#
                                    </ClientItemTemplate>
                                    <FooterTemplate>
                                        <asp:Label ID="lblTotalAmt" runat="server"></asp:Label>
                                    </FooterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                    <FooterStyle HorizontalAlign="Right" Width="100px" Font-Bold="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ssn" FilterControlAltText="Filter ssn column"
                                    AutoPostBackOnFilter="true" HeaderText="SSN" SortExpression="ssn" UniqueName="ssn"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSSN" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=ssn#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                 <telerik:GridTemplateColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                 SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith"
                                AutoPostBackOnFilter="true" HeaderText="Member ID" FilterControlWidth="80px">
                                <EditItemTemplate>
                                     <telerik:RadTextBox ID="rtbMemberID" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                </EditItemTemplate>
                                <ClientItemTemplate>
                                #=member_id#
                                </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                    Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="fee_type" FilterControlAltText="Filter fee_type column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Fee"
                                    SortExpression="fee_type" UniqueName="fee_type" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFeeType" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=fee_type#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="cvg_code" FilterControlAltText="Filter cvg_code column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Coverage"
                                    SortExpression="cvg_code" UniqueName="cvg_code" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCoverage" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=cvg_code#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="plan_num" FilterControlAltText="Filter plan_num column"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Plan Num"
                                    SortExpression="plan_num" UniqueName="plan_num" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlanNum" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=plan_num#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    DataField="pty_name" HeaderText="Employee Name" SortExpression="pty_name" UniqueName="pty_name"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPtyName" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            runat="server" Width="80%" ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ClientItemTemplate>
                                    #=pty_name#
                                    </ClientItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" Width="200px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteMemoDet"
                                    ConfirmTextFormatString="Are you sure you want to delete the Memo Detail - {0} ?"
                                    ConfirmTextFields="max_cr_amt">
                                    <HeaderStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="30px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td colspan="2" align="center">
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbApprove" runat="server" Text="Approve" ToolTip="Enter value for Approve"
                                    Width="90px" Style="text-align: center;" OnClientClicking="rbApprove_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" Width="90px" Style="text-align: center;"
                                    ToolTip="Enter value for Print" AutoPostBack="false" OnClientClicking="rbPrint_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="90px" Style="text-align: center;"
                                    ToolTip="Enter value for Cancel" AutoPostBack="false" OnClientClicking="rbCancel_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <uc:ucDebitMemo ID="DebitMemo" runat="server" />
                    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnhidden" runat="server" Style="display: none;" />
                    <asp:Button ID="rbBillInsert" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfSortOrder" runat="server" />
                    <asp:HiddenField ID="hfBillHdrId" runat="server" />
                    <asp:HiddenField ID="hfBillStaId" runat="server" />
                    <asp:HiddenField ID="hfBillTypID" runat="server" />
                    <asp:HiddenField ID="hfRepLocId" runat="server" />
                    <asp:HiddenField ID="hfcrBillHdrId" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfNewRcdExists" runat="server" />
                    <asp:HiddenField ID="hfUserName" runat="server" />
                    <asp:HiddenField ID="hfView" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <telerik:RadListBox ID="rlbMemoDetails" runat="server" Style="display: none;">
                    </telerik:RadListBox>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <telerik:RadWindow ID="rwMemoDetail" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move,Close" Title="Add Memo Detail" Width="600px" Height="250px">
                        <ContentTemplate>
                            <table id="tblrwMemoDetail" runat="server" width="100%">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td width="80px" valign="top">
                                                    <asp:Label ID="lblMaxCrAmt" runat="server" Text="Max Cr Amt"></asp:Label>
                                                </td>
                                                <td width="140px" valign="top">
                                                    <telerik:RadComboBox ID="rcbrwMacCrAmt" runat="server" EnableLoadOnDemand="true"
                                                        DropDownWidth="850px" Width="120px" DataTextField="max_cr_amt" DataValueField="prt_cvg_id"
                                                        MarkFirstMatch="true" TabIndex="11" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                        ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" AppendDataBoundItems="true"
                                                        AutoPostBack="false" OnClientItemsRequesting="rcbrwMacCrAmt_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbBillNum_OnClientItemsRequested" OnClientDropDownClosed="rcbrwMacCrAmt_OnClientDropDownClosed">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrFeeType" runat="server" Text="Fee Type"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                     <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrMemberId" runat="server" Text="Member ID"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 200px;" align="left">
                                                                        <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="left">
                                                                        <asp:Label ID="lblHdrCvgCode" runat="server" Text="Cvg Code"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="right">
                                                                        <asp:Label ID="lblHdrSoFarAmt" runat="server" Text="Sofar Cr Amt"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px;" align="right">
                                                                        <asp:Label ID="lblHdrBillAmt" runat="server" Text="Bill Amt"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.fee_type #
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.plan_num #
                                                        </td>
                                                          <td style="width: 100px;" align="left">
                                                            #= Attributes.SSN #
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.member_id #
                                                        </td>
                                                        <td style="width: 200px;" align="left">
                                                            #= Attributes.pty_name #
                                                        </td>
                                                        <td style="width: 100px;" align="left">
                                                            #= Attributes.cvg_code #
                                                        </td>                                                      
                                                        <td style="width: 100px;" align="right">
                                                          #= Attributes.so_far_amt #   
                                                        </td>
                                                        <td style="width: 100px;" align="right">
                                                            #= Attributes.bill_amt #
                                                        </td>
                                                    </tr>
                                                </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="CreditMemo.aspx" Method="GetMaxCrAmt">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblMaxrwImp" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvrwCrMaxAmt" runat="server" ErrorMessage="Please select Bill Detail Line"
                                                        ValidationGroup="vgrwMemoDtl" ControlToValidate="rcbrwMacCrAmt" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                                <td width="95px" valign="top">
                                                    <asp:Label ID="lblrwAmount" runat="server" Text="Amount"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadNumericTextBox ID="rntbrwAmount" runat="server" Style="text-align: right;"
                                                        Width="120px" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="9" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        NumberFormat-DecimalDigits="2" AutoPostBack="false" TabIndex="12">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrwAmountErr" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvrwBillAmt" runat="server" ErrorMessage="Please enter Bill Amount"
                                                        ValidationGroup="vgrwMemoDtl" ControlToValidate="rntbrwAmount" Display="Dynamic"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td width="80px" valign="top">
                                                    <asp:Label ID="lblrwSSN" runat="server" Text="SSN"></asp:Label>
                                                </td>
                                                <td width="140px" valign="top">
                                                    <telerik:RadTextBox ID="rtbrwSSN" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        runat="server" Width="120px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                    <td width="95px" valign="top">
                                                    <asp:Label ID="lblrwMemberID" runat="server" Text="Member ID"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbrwMemberID" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                        Width="120px">
                                                    </telerik:RadTextBox>
                                                </td>                                                
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td width="80px" valign="top">
                                                    <asp:Label ID="lblrwFee" runat="server" Text="Fee"></asp:Label>
                                                </td>
                                                <td valign="top" width="140px">
                                                    <telerik:RadTextBox ID="rtbrwFeeType" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                        Width="120px">
                                                    </telerik:RadTextBox>
                                                </td>

                                                <td width="95px" valign="top">
                                                    <asp:Label ID="lblrwCoverage" runat="server" Text="Coverage"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadTextBox ID="rtbrwCoverage" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                        Width="120px">
                                                    </telerik:RadTextBox>
                                                </td>                                                
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td width="80px" valign="top">
                                                    <asp:Label ID="lblrwPlnNum" runat="server" Text="Plan Num"></asp:Label>
                                                </td>
                                                <td valign="top" width="140px">
                                                    <telerik:RadTextBox ID="rtbrwPlanNum" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                        Width="120px">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td width="95px" valign="top">
                                                    <asp:Label ID="lblEmpName" runat="server" Text="Employee Name"></asp:Label>
                                                </td>
                                                <td width="240px" valign="top">
                                                    <telerik:RadTextBox ID="rtbrwPtyName" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);" runat="server"
                                                        Width="240px">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td style="display: none">
                                                    <telerik:RadTextBox ID="rtbrwPrtCvgId" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwFeeTypId" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwPlnId" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwPrtLocId" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwCrDtlId" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwRecFlag" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwCollClmRsvFlag" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <telerik:RadTextBox ID="rtbrwClmRsvFlag" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="0px" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblAlert" runat="server" Text="N" Style="display: none"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                        <table>
                                            <tr>
                                                <td width="200px"></td>
                                                <td>
                                                    <telerik:RadButton ID="rbrwSave" runat="server" Text="Save" AutoPostBack="false"
                                                        ValidationGroup="vgrwMemoDtl" OnClientClicked="rbrwSave_OnClientClicked">
                                                    </telerik:RadButton>
                                                    <telerik:RadButton ID="rbrwCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                        OnClientClicked="rbrwCancel_OnClientClicked">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                             <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
        </table>
    </form>
</body>
</html>
