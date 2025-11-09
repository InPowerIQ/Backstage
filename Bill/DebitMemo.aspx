<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DebitMemo.aspx.vb" Inherits="Bill_DebitMemo" %>

<%@ Register Src="~/Tools/ucDebitMemo.ascx" TagName="ucDebitMemo" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" /> 
</head>
<body>
    <form id="frmDBMemo" runat="server">
    <telerik:RadScriptManager ID="rsmSetupBilling" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxManager ID="ramDebitMemo" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblDebitMemo">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblDebitMemo" LoadingPanelID="ralpDebitMemo" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDebitMemo" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbDebitMemo" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES", CvgXml = "", AmtChgFlag = "N", BindCvgGridFlag = "Y";
                var CurrentUpdatedControl = "";
                var populateAllRec = "N";
                var selectedItem;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                        $telerik.findElement(document, "lblTitBillDtl").style.display = 'none';
                        $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                        $telerik.findElement(document, "lblmdtotalamt").innerHTML = "0.00";
                        var rgMemoDetails = $find("<%= rgMemoDetails.ClientID %>").get_masterTableView();
                        rgMemoDetails.set_virtualItemCount(0);
                        rgMemoDetails.set_dataSource(new Array());
                        rgMemoDetails.dataBind();
                        rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                        var Status = $telerik.findControl(document, "rtbbill_Status").get_value();
                        if (document.getElementById("<%=hfView.ClientID%>").value == "View") {
                            document.getElementById("<%=imgInsert.ClientID%>").style.display = 'none';
                            $telerik.findElement(document, "AddNewRecordButton").style.display = 'none';
                            $telerik.findElement(document, "InitInsertButton").style.display = 'none';
                            $telerik.findElement(document, "lblTitBillDtl").style.display = '';
                            $telerik.findElement(document, "BilldtlCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "imgHotKeys").style.display = 'none';
                        }
                        $telerik.findElement(document, "imgPrevRec").style.display = "none";
                        $telerik.findElement(document, "imgNextRec").style.display = "none";
                    }
                    if ($telerik.findElement($find("<%= rgMemoDetails.ClientID%>").get_element(), "lnkRptFilter").innerHTML = "Hide Filter")
                        $telerik.findElement($find("<%= rgMemoDetails.ClientID%>").get_element(), "lnkRptFilter").click();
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

                function imgHotKeys_OnMouseOver(sender, args) {
                    var grid = sender.id.split("_")[0];
                    var radToolTip = $find("<%=ucHotKeys.ClientID %>" + "_rtHotKey");
                    radToolTip.show();
                    $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                    if (grid == "rgMemoDetails") {
                        ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'Y');
                    }
                }

                function imgFind_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                    else if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || $find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                            alert("Please save or cancel the changes");
                        }
                        else {
                            BindEmptyCvgGrid();
                            ucDebitMemo("N");
                        }
                        return false;
                    }
                    else {
                        BindEmptyCvgGrid();
                        ucDebitMemo("N");
                        return false;
                    }
                }
                var filtercond, StatusTyp, billStatID;
                function ucDebitMemoSelectReturn(BillHdrId, Status_id, StatusCode, bil_typ_id, cr_for_bil_hdr_id, rep_loc_id, filterCond, StatusType) {
                    filtercond = filterCond;
                    StatusTyp = StatusType;
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = BillHdrId;
                    document.getElementById("<%= hfBillStaId.ClientID %>").value = Status_id;
                    document.getElementById("<%= hfBillTypID.ClientID %>").value = bil_typ_id;
                    document.getElementById("<%= hfRcdExists.ClientID %>").value = BillHdrId;
                    PageMethods.GetNextPrevPrecert("SELECT", filtercond.toList(), StatusTyp, BillHdrId, "", GetNextPrevPrecertSuccess, GetNextPrevPrecertFailure);
                }

                function GetNextPrevPrecertSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (CurrentUpdatedControl == "") {
                            CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                            $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                        }
                        document.getElementById("<%=hfBillHdrId.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfRcdExists.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%=hfSortOrder.ClientID %>").value = result.split("|")[2];
                        document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[3];
                        $telerik.findElement(document, "imgPrevRec").style.display = "";
                        $telerik.findElement(document, "imgNextRec").style.display = "";
                    }
                    else if (result.split("|")[0] == "SINGLE_RECORD") {
                        document.getElementById("<%=hfBillHdrId.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfRcdExists.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[2];
                        $telerik.findElement(document, "imgPrevRec").style.display = "none";
                        $telerik.findElement(document, "imgNextRec").style.display = "none";
                    }
                    else if (result.split("|")[0] == "LAST_RECORD") {
                        document.getElementById("<%=hfBillHdrId.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfRcdExists.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%=hfSortOrder.ClientID %>").value = result.split("|")[2];
                        document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[3];
                        $telerik.findElement(document, "imgPrevRec").style.display = "";
                        $telerik.findElement(document, "imgNextRec").style.display = "none";
                    }
                    else if (result.split("|")[0] == "FIRST_RECORD") {
                        document.getElementById("<%=hfBillHdrId.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfRcdExists.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%=hfSortOrder.ClientID %>").value = result.split("|")[2];
                        document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[3];
                        $telerik.findElement(document, "imgPrevRec").style.display = "none";
                        $telerik.findElement(document, "imgNextRec").style.display = "";
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                        return false;
                    }
                    BindBillHdrs();
                }

                function GetNextPrevPrecertFailure(result) {
                    alert(result.get_message());
                }

                function BindBillHdrs() {
                    if (document.getElementById("<%= hfBillHdrId.ClientID %>").value != "") {
                        if (CurrentUpdatedControl == "") {
                            CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                            $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                        }
                        PageMethods.GetBillHdrs(document.getElementById("<%= hfBillHdrId.ClientID %>").value, GetBillHdrsSuccess, GetBillHdrsFailure);
                    }
                    return false;
                }

                function GetBillHdrsSuccess(result) {                    
                    if (result.split("|")[0] == "SUCCESS") {
                        $telerik.findControl(document, "rtbmemonum").set_value(result.split("|")[1]);
                        $telerik.findControl(document, "rdpGlDate").set_selectedDate(new Date(result.split("|")[2]));
                        $telerik.findControl(document, "rtbbill_Status").set_value(result.split("|")[3]);
                        $telerik.findControl(document, "rtbGrpNumber").set_value(result.split("|")[4]);
                        var rfvLocation = document.getElementById($find("<%=rcbLocation.ClientID%>").get_id().replace("rcbLocation", "rfvLocation"));
                        ValidatorEnable(rfvLocation, false);
                        $telerik.findControl(document, "rcbLocation").disable();
                        $telerik.findControl(document, "rcbLocation").set_text(result.split("|")[5]);
                        $telerik.findControl(document, "rcbLocation").set_value(result.split("|")[13]);
                        $telerik.findControl(document, "rdpbilldate").set_selectedDate(new Date(result.split("|")[6]));
                        $telerik.findControl(document, "rdpStartDate").set_selectedDate(new Date(result.split("|")[7]));
                        $telerik.findControl(document, "rdpEndDate").set_selectedDate(new Date(result.split("|")[8]));
                        $telerik.findControl(document, "rtbBillDescription").set_value(result.split("|")[9]);
                        $telerik.findControl(document, "rtbMemo").set_value(result.split("|")[10]);
                        $telerik.findControl(document, "rtbReason").set_value(result.split("|")[11]);
                        document.getElementById("<%=hfGrpID.ClientID %>").value = result.split("|")[12];
                        document.getElementById("<%= hfBillStaId.ClientID %>").value = result.split("|")[14];
                        billStatID = result.split("|")[14];
                        if (document.getElementById("<%=hfView.ClientID%>").value == "View") {
                            document.getElementById("<%=imgInsert.ClientID%>").style.display = 'none';
                        }
                        else {
                            document.getElementById("<%=imgInsert.ClientID%>").style.display = '';
                        }

                        var table = $find("<%=rgMemoDetails.ClientID%>").get_masterTableView();
                        var DeleteColumn = table.getColumnByUniqueName("DeleteCommandcolumn");
                        if (result.split("|")[3] != "NEW" || document.getElementById("<%=hfView.ClientID%>").value == "View") {
                            $telerik.findControl(document, "rdpStartDate").set_enabled(false);
                            $telerik.findControl(document, "rtbBillDescription").disable();
                            $telerik.findControl(document, "rdpEndDate").set_enabled(false);
                            $telerik.findControl(document, "rtbMemo").disable();
                            $telerik.findControl(document, "rtbReason").disable();
                            $telerik.findControl(document, "rdpGlDate").set_enabled(false);
                            $telerik.findControl(document, "rdpbilldate").set_enabled(false);
                            document.getElementById("<%=imgBtnSave.ClientID%>").style.display = 'none';
                            document.getElementById("<%=imgBtnCancel.ClientID%>").style.display = 'none';
                            document.getElementById("<%=imgBtnDel.ClientID %>").style.display = 'none';
                            $telerik.findElement(document, "AddNewRecordButton").style.display = 'none';
                            $telerik.findElement(document, "InitInsertButton").style.display = 'none';
                            $telerik.findElement(document, "lblTitBillDtl").style.display = '';

                            $telerik.findElement(document, "BilldtlCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = 'none';
                            $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = 'none';
                            $telerik.findElement(document, "imgHotKeys").style.display = 'none';
                            table.hideColumn(DeleteColumn.get_element().cellIndex);
                        }
                        else {
                            $telerik.findControl(document, "rdpStartDate").set_enabled(true);
                            $telerik.findControl(document, "rtbBillDescription").enable();
                            $telerik.findControl(document, "rdpEndDate").set_enabled(true);
                            $telerik.findControl(document, "rtbMemo").enable();
                            $telerik.findControl(document, "rtbReason").enable();
                            $telerik.findControl(document, "rdpGlDate").set_enabled(true);
                            PageMethods.GetBilTypId(document.getElementById("<%= hfBillHdrId.ClientID %>").value, function GetUserStmtDt_Success(result) {
                                if (result.split("|")[0] == "ERROR") {
                                    alert(result.split("|")[1]);
                                    return false;
                                }
                                else if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[3] == "TRUE") {
                                        $telerik.findControl(document, "rdpbilldate").set_enabled(true);
                                    }
                                    else {
                                        $telerik.findControl(document, "rdpbilldate").set_enabled(false);
                                    }
                                }
                            }, GetBilTypId_Failure);

                            document.getElementById("<%=imgBtnSave.ClientID%>").style.display = '';
                            document.getElementById("<%=imgBtnCancel.ClientID%>").style.display = '';
                            document.getElementById("<%=imgBtnDel.ClientID %>").style.display = '';
                            $telerik.findElement(document, "AddNewRecordButton").style.display = '';
                            $telerik.findElement(document, "InitInsertButton").style.display = '';
                            $telerik.findElement(document, "lblTitBillDtl").style.display = 'none';

                            $telerik.findElement(document, "BilldtlCancelChanges").style.display = '';
                            $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = '';
                            $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = '';
                            $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = '';
                            $telerik.findElement(document, "imgHotKeys").style.display = '';
                            table.showColumn(DeleteColumn.get_element().cellIndex);
                        }
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                        $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                    }
                    BindBillDetails();
                    return false;
                }

                function GetBillHdrsFailure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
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

                function imgInsert_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                    else if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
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
                    return false;
                }

                function EmptyBillHdrs() {
                    $telerik.findControl(document, "rtbmemonum").set_value("");
                    wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                        $telerik.findControl(document, "rdpGlDate").set_selectedDate(retDate);
                    }, function GetServerCurrentDateFailure(retVal) {
                        alert(retVal.get_message());
                    });
                    document.getElementById("<%= hfBillHdrId.ClientID %>").value = "";
                    $telerik.findControl(document, "rtbbill_Status").set_value("NEW");
                    $telerik.findControl(document, "rtbGrpNumber").set_value("");
                    $telerik.findControl(document, "rcbLocation").enable();
                    $telerik.findControl(document, "rcbLocation").set_text("");
                    var rfvLocation = document.getElementById($find("<%=rcbLocation.ClientID%>").get_id().replace("rcbLocation", "rfvLocation"));
                    ValidatorEnable(rfvLocation, true);
                    $telerik.findControl(document, "rdpbilldate").set_selectedDate(null);
                    $telerik.findControl(document, "rdpStartDate").set_selectedDate(null);
                    $telerik.findControl(document, "rdpEndDate").set_selectedDate(null);
                    $telerik.findControl(document, "rtbBillDescription").set_value("");
                    $telerik.findControl(document, "rtbMemo").set_value("");
                    $telerik.findControl(document, "rtbReason").set_value("");
                    document.getElementById("<%=hfGrpID.ClientID %>").value = "";
                    $telerik.findControl(document, "rdpStartDate").set_enabled(true);
                    $telerik.findControl(document, "rtbBillDescription").enable();
                    $telerik.findControl(document, "rdpEndDate").set_enabled(true);
                    $telerik.findControl(document, "rtbMemo").enable();
                    $telerik.findControl(document, "rtbReason").enable();
                    PageMethods.GetBilTypId(document.getElementById("<%= hfBillHdrId.ClientID %>").value, function GetStmtDt_Success(result) {
                        if (result.split("|")[0] == "ERROR") {
                            alert(result.split("|")[1]);
                            return false;
                        }
                        else if (result.split("|")[0] == "SUCCESS") {
                            if (result.split("|")[3] == "TRUE") {
                                $telerik.findControl(document, "rdpbilldate").set_enabled(true);
                                $telerik.findControl(document, "rdpGlDate").set_enabled(true);
                            }
                            else {
                                $telerik.findControl(document, "rdpbilldate").set_enabled(false);
                                $telerik.findControl(document, "rdpGlDate").set_enabled(false);
                            }
                        }
                    }, GetBilTypId_Failure);

                    document.getElementById("<%=imgBtnSave.ClientID%>").style.display = '';
                    document.getElementById("<%=imgBtnCancel.ClientID%>").style.display = '';
                    document.getElementById("<%=imgInsert.ClientID %>").style.display = 'none';
                    document.getElementById("<%=imgBtnDel.ClientID %>").style.display = 'none';
                    $telerik.findElement(document, "imgPrevRec").style.display = "none";
                    $telerik.findElement(document, "imgNextRec").style.display = "none";
                    $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                    $telerik.findElement(document, "lblmdtotalamt").innerHTML = "0.00";
                    $telerik.findControl(document, "rdpStartDate").get_dateInput().focus();
                    var table = $find("rgMemoDetails").get_masterTableView();
                    var DeleteColumn = table.getColumnByUniqueName("DeleteCommandcolumn");
                    $telerik.findElement(document, "AddNewRecordButton").style.display = '';
                    $telerik.findElement(document, "InitInsertButton").style.display = '';
                    $telerik.findElement(document, "BilldtlCancelChanges").style.display = '';
                    $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = '';
                    $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = '';
                    $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = '';
                    $telerik.findElement(document, "lblTitBillDtl").style.display = 'none';
                    $telerik.findElement(document, "imgHotKeys").style.display = '';
                    table.showColumn(DeleteColumn.get_element().cellIndex);
                    BindEmptyBillDetails();
                    return false;
                }

                function rdpStartDate_OnValueChanged(sender, args) {
                    var StartDate = sender.get_selectedDate();
                    var rdpEndDate = $find(sender.get_id().replace("rdpStartDate", "rdpEndDate"))
                    var billEndDate = rdpEndDate.get_selectedDate();
                    if (StartDate != null) {
                        if (billEndDate == null) {
                            if (CurrentUpdatedControl == "") {
                                CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                                $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                            }
                            PageMethods.GetBillEndDate(new Date(StartDate).format("dd-MMM-yyyy"), function GetBillEndDateSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    rdpEndDate.set_selectedDate(new Date(result.split("|")[1]));
                                }
                                else if (result.split("|")[0] == "ERROR") {
                                    alert(result.split("|")[1]);
                                }
                                $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                                CurrentUpdatedControl = "";
                                return false;
                            }, function GetBillEndDatefailure(result) {
                                alert(result.get_message());
                            });
                        }
                    }
                }

                function rcbLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function rcbLocation_OnClientSelectedIndexChanged(sender, args) {
                    $find(sender.get_id().replace("rcbLocation", "rtbGrpNumber")).set_value(sender.get_selectedItem().get_attributes().getAttribute("GrpNum"));
                    document.getElementById("<%= hfGrpID.ClientID%>").value = args.get_item().get_attributes().getAttribute("GroupId");
                    document.getElementById("<%= hfreplocid.ClientID %>").value = sender.get_value();
                    if ($find("<%=rdpbilldate.ClientID %>").get_selectedDate() == null || $find("<%=rdpbilldate.ClientID %>").get_dateInput().get_value() == "") {
                        PageMethods.GetStmtDate(sender.get_value(), GetLoationSuccess, GetLocationFailure);
                    }
                }
                function GetLoationSuccess(GetSmtDate) {
                    if (GetSmtDate.split("|")[0] == "SUCCESS") {
                        if (GetSmtDate.split("|")[1] != "") {
                            var billdate;
                            var rdpbilldate;
                            billdate = new Date(GetSmtDate.split("|")[1]);
                            rdpbilldate = new Date(billdate.getFullYear(), billdate.getMonth(), billdate.getDate());
                            $find("<%= rdpbilldate.ClientID%>").set_selectedDate(new Date(GetSmtDate.split("|")[1]));
                        }
                    }
                    else if (GetSmtDate.split("|")[0] == "ERROR") {
                        alert(GetSmtDate.split("|")[1]);
                    }
                }

                function GetLocationFailure(GetSmtDate) {
                    alert(GetSmtDate.get_message());
                }

                function rcbPlnNum_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue($find(sender.get_id().replace("pln_num_rcbPlnNum", "pln_id_rtbPlnId")).get_value());
                            if (item != null) {
                                item.select();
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    sender.hideDropDown();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbLocation_OnClientItemsRequested(sender, args) {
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

                function rcbLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        sender.clearSelection();
                        sender.clearItems();
                        sender.set_text("");
                        sender.set_value("");
                        $find("<%= rtbGrpNumber.ClientID %>").set_value("");
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function imgBtnSave_OnClientClick(sender, btnName) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (!Page_ClientValidate("VgDebitMemo")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        var Mode, bil_hdr_id;
                        if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                            Mode = "INSERT";
                            bil_hdr_id = "";
                        }
                        else {
                            if (btnName == "Save" || btnName == "CANCEL") {
                                Mode = "UPDATE";
                            }
                            else {
                                Mode = "DELETE";
                            }
                            bil_hdr_id = document.getElementById("<%=hfBillHdrId.ClientID %>").value;
                        }
                        var start_date = new Date($telerik.findControl(document, "rdpStartDate").get_selectedDate()).format("dd-MMM-yy");
                        var end_date = new Date($telerik.findControl(document, "rdpEndDate").get_selectedDate()).format("dd-MMM-yy");
                        var gl_date = new Date($telerik.findControl(document, "rdpGlDate").get_selectedDate()).format("dd-MMM-yy");
                        var bill_date = new Date($telerik.findControl(document, "rdpbilldate").get_selectedDate()).format("dd-MMM-yy");
                        var description = $telerik.findControl(document, "rtbBillDescription").get_value();
                        var void_reason = $telerik.findControl(document, "rtbReason").get_value();
                        var memo = $telerik.findControl(document, "rtbMemo").get_value();
                        var rep_loc_id = document.getElementById("<%=hfreplocid.ClientID %>").value;
                        if (CurrentUpdatedControl == "") {
                            CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                            $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                        }
                        if (btnName == "CANCEL") {
                            PageMethods.Manage_Bill_hdrs(bil_hdr_id, Mode, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, Bill_hdrs_Cancel_Success, Manage_Bill_hdrs_Failure);
                        }
                        else {                          
                            PageMethods.Manage_Bill_hdrs(bil_hdr_id, Mode, start_date, end_date, gl_date, bill_date, description, void_reason, memo, rep_loc_id, Manage_Bill_hdrs_Success, Manage_Bill_hdrs_Failure);
                        }
                        return false;
                    }
                }

                function Manage_Bill_hdrs_Success(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfBillHdrId.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfRcdExists.ClientID %>").value = result.split("|")[1];
                        $telerik.findControl(document, "rtbmemonum").set_value(result.split("|")[1]);
                        if (result.split("|")[2] == "DELETE") {
                            EmptyBillHdrs();
                        }
                        else {
                            BindBillHdrs();
                            document.getElementById("<%=imgInsert.ClientID %>").style.display = '';
                            document.getElementById("<%=imgBtnDel.ClientID %>").style.display = '';
                        }
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    BindBillDetails();
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    return false;
                }

                function Manage_Bill_hdrs_Failure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }

                function imgBtnCancel_OnClientClick(sender) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    else {
                        BindBillHdrs();
                        return false;
                    }
                    return false;
                }

                var browserWinHeight;
                function ResizebrowserWinHeight(sender, args) {
                    browserWinHeight = document.body.clientHeight;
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
                }

                function rgMemoDetails_OnGridCreated(sender, args) {
                    ResizebrowserWinHeight();
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.53;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }


                function FormMemoDetailXML() {
                    var result;
                    MemoDetailXML = ""
                    //Insert Items
                    var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                    var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                    var bil_hdr_id = document.getElementById("<%=hfBillHdrId.ClientID %>").value;
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var bil_amt, pln_id, bil_start_date, bil_end_date, bil_adjust_flag, bil_receivable_flag, prt_cvg_id, bil_hdr_id, fee_typ_id, pln_id, claim_reserve_flag;
                            bil_amt = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bil_amt"));
                            pln_id = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("pln_id"));
                            prt_cvg_id = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("prt_cvg_id"));
                            fee_typ_id = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("fee_typ_id"));
                            coll_deposit_flag = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("collect_clm_rsv_flag"));
                            recv_flag = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("bil_receivable_flag"));
                            claim_res_flag = rgMemoDetails.get_batchEditingManager().getCellValue(dataItem.get_cell("claim_reserve_flag"));
                            MemoDetail_XMLForm("", bil_amt, pln_id, recv_flag, prt_cvg_id, bil_hdr_id, fee_typ_id, claim_res_flag, coll_deposit_flag, "INSERT");
                        }
                        else
                            break;
                    }
                    //Update Items
                    var rlbMemoDtl = $find("<%= rlbMemoDtl .ClientID %>");
                    var listBoxItemCnt = rlbMemoDtl.get_items().get_count();
                    for (listItemIndex = 0; listItemIndex < listBoxItemCnt; listItemIndex++) {
                        var item = rlbMemoDtl.getItem(listItemIndex);
                        MemoDetail_XMLForm(item.get_value(), item.get_text().split("|")[3], item.get_text().split("|")[0], item.get_text().split("|")[6], item.get_text().split("|")[1], bil_hdr_id,
                                           item.get_text().split("|")[2], item.get_text().split("|")[4], item.get_text().split("|")[5], "UPDATE");
                    }

                }

                function MemoDetail_XMLForm(bil_dtl_id, bil_amt, pln_id, bil_receivable_flag, prt_cvg_id, bil_hdr_id, fee_typ_id, claim_reserve_flag, coll_deposit_flag, Mode) {
                    var bil_adjust_flag = "N";
                    var bil_amt = bil_amt.replace(/,/g, "");
                    MemoDetailXML = MemoDetailXML + "<bill_details><bil_dtl_id>" + bil_dtl_id + "</bil_dtl_id>";
                    MemoDetailXML = MemoDetailXML + "<bil_amt>" + bil_amt + "</bil_amt>";
                    MemoDetailXML = MemoDetailXML + "<pln_id>" + pln_id + "</pln_id>";
                    MemoDetailXML = MemoDetailXML + "<bil_adjust_flag>" + bil_adjust_flag + "</bil_adjust_flag>";
                    MemoDetailXML = MemoDetailXML + "<bil_receivable_flag>" + bil_receivable_flag + "</bil_receivable_flag>";
                    MemoDetailXML = MemoDetailXML + "<prt_cvg_id>" + prt_cvg_id + "</prt_cvg_id>";
                    MemoDetailXML = MemoDetailXML + "<bil_hdr_id>" + bil_hdr_id + "</bil_hdr_id>";
                    MemoDetailXML = MemoDetailXML + "<fee_typ_id>" + fee_typ_id + "</fee_typ_id>";
                    MemoDetailXML = MemoDetailXML + "<claim_reserve_flag>" + claim_reserve_flag + "</claim_reserve_flag>";
                    MemoDetailXML = MemoDetailXML + "<collect_clm_rsv_flag>" + coll_deposit_flag + "</collect_clm_rsv_flag>"
                    MemoDetailXML = MemoDetailXML + "<mode>" + Mode + "</mode></bill_details>";
                }

                function rgMemoDetails_onkeyDown(sender, eve) {
                    var Status = $telerik.findControl(document, "rtbbill_Status").get_value();
                    if (document.getElementById("<%= hfView.ClientID%>").value != "View") {
                        if (Status == "NEW") {
                            if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                                alert("Please select Bill.")
                                return false;
                            }
                            //F6 Option 
                            if (eve.keyCode == '<%=Resources.ShortCutKeys.AddNewRecord %>') {
                                apply_per = "";
                                eve.preventDefault();
                                $find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().addNewRecord($find("<%=rgMemoDetails.ClientID %>").get_masterTableView());
                                rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID%>"), '');
                                eve.preventDefault();
                            }
                            // F4 Option 
                            if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                                apply_per = "";
                                populateAllRec = "Y";
                                var rgMemoDetails = $find("<%= rgMemoDetails.ClientID %>");
                                if (rgMemoDetails.get_masterTableView().get_selectedItems().length == 0) {
                                    alert("Please select a record to copy");
                                    return false;
                                }
                                else if (rgMemoDetails.get_masterTableView().get_dataItems().length == 0) {
                                    alert("No record to copy");
                                    return false;
                                }
                                $find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().addNewRecord(rgMemoDetails.get_masterTableView());
                                populateAllRec = "N";
                                eve.preventDefault();
                            }

                            //F10 Option
                            if (eve.keyCode == 121) {
                                $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                ibBilldtlSaveChanges_OnClientClick();
                                return false;
                            }
                        }
                    }
                }

                function rgMemoDetails_OnBatchEditOpening(sender, args) {
                    if ($telerik.findControl(document, "rtbbill_Status").get_value() != "NEW") {
                        args.set_cancel(true);
                    }
                }

                var apply_per;
                function rgMemoDetails_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() == "apply_per") {
                        var rtbapply_per = $telerik.findElement(args.get_cell(), "rtbapply_per");
                        if ($find(rtbapply_per.id).get_value() != "") {
                            apply_per = $find(rtbapply_per.id).get_value();
                        }
                    }

                    if (args.get_columnUniqueName() == "bil_amt") {
                        var rntbBilAmt = $telerik.findElement(args.get_cell(), "rntbBilAmt");
                        if ($find(rntbBilAmt.id).get_value() == "") {
                            $find(rntbBilAmt.id).set_value("0.00");
                            AmtAlertFlag = "N";
                        }
                        else if ($find(rntbBilAmt.id).get_value() >= 0) {
                            AmtAlertFlag = "N";
                        }
                        if (apply_per == "M") {
                            document.getElementById(rntbBilAmt.id).readOnly = true;
                        }
                        else {
                            document.getElementById(rntbBilAmt.id).readOnly = false;
                        }
                    }

                    if (args.get_columnUniqueName() == "fee_code") {
                        var rcbFeecode = $telerik.findControl(args.get_cell(), "rcbFeecode");
                        if (rcbFeecode != null) {
                            rcbFeecode.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "pty_num") {
                        var rcbSSN = $telerik.findControl(args.get_cell(), "rcbSSN");
                        if (rcbSSN != null) {
                            rcbSSN.clearItems();
                        }
                    }
                    if (args.get_columnUniqueName() == "pln_num") {
                        var rcbPlnNum = $telerik.findControl(args.get_cell(), "rcbPlnNum");
                        if (rcbPlnNum != null) {
                            rcbPlnNum.clearItems();
                        }
                    }

                    if (populateAllRec == "Y") {
                        var selectedItemToCopy = sender.get_masterTableView().get_selectedItems()[0];
                        var masterTableView = sender.get_masterTableView();
                        if (args.get_columnUniqueName() == "pln_num") {
                            var pln_num, pln_id;
                            pln_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pln_id").children[0].innerHTML.trim();
                            pln_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pln_num").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rcbPlnNum").set_text(pln_num);
                            $telerik.findControl(args.get_cell(), "rcbPlnNum").set_value(pln_id);
                        }
                        if (args.get_columnUniqueName() == "pln_id") {
                            var pln_id;
                            pln_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pln_id").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbPlnId").set_value(pln_id);
                        }

                        if (args.get_columnUniqueName() == "pty_num") {
                            var pty_num, prt_cvg_id;
                            pty_num = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "pty_num").children[0].innerHTML.trim();
                            prt_cvg_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "prt_cvg_id").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rcbSSN").set_text(pty_num);
                            $telerik.findControl(args.get_cell(), "rcbSSN").set_value(prt_cvg_id);
                        }
                        if (args.get_columnUniqueName() == "prt_cvg_id") {
                            var prt_cvg_id;
                            prt_cvg_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "prt_cvg_id").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbPrtcvgID").set_value(prt_cvg_id);
                        }

                        if (args.get_columnUniqueName() == "member_id") {
                            var member_id;
                            member_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "member_id").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblMemberID").innerHTML = member_id;
                        }

                        if (args.get_columnUniqueName() == "cvg_typ_code") {
                            var cvg_typ_code;
                            cvg_typ_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "cvg_typ_code").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblCvgTypCode").innerHTML = cvg_typ_code;
                        }


                        if (args.get_columnUniqueName() == "fee_code") {
                            var fee_code, fee_typ_id;
                            fee_code = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_code").children[0].innerHTML.trim();
                            fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rcbFeecode").set_text(fee_code);
                            $telerik.findControl(args.get_cell(), "rcbFeecode").set_value(fee_typ_id);

                        }
                        if (args.get_columnUniqueName() == "bil_receivable_flag") {
                            var bil_receivable_flag;
                            bil_receivable_flag = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "bil_receivable_flag").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbbilreceivableflag").set_value(bil_receivable_flag);
                        }


                        if (args.get_columnUniqueName() == "collect_clm_rsv_flag") {
                            var collect_clm_rsv_flag;
                            collect_clm_rsv_flag = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "collect_clm_rsv_flag").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbcollectclmrsvflag").set_value(collect_clm_rsv_flag);
                        }

                        if (args.get_columnUniqueName() == "claim_reserve_flag") {
                            var claim_reserve_flag;
                            claim_reserve_flag = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "claim_reserve_flag").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbclaimreserveflag").set_value(claim_reserve_flag);
                        }

                        if (args.get_columnUniqueName() == "fee_typ_id") {
                            var fee_typ_id;
                            fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "fee_typ_id").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbfeetypId").set_value(fee_typ_id);
                        }

                        if (args.get_columnUniqueName() == "apply_per") {
                            var rtbapply_per = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "apply_per").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rtbapply_per").set_value(rtbapply_per);
                            if (rtbapply_per != "") {
                                apply_per = rtbapply_per;
                            }
                        }

                        if (args.get_columnUniqueName() == "bil_amt") {
                            var amt;
                            amt = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "bil_amt").children[0].innerHTML.trim();
                            $telerik.findControl(args.get_cell(), "rntbBilAmt").set_value(amt);
                            if (apply_per == "M") {
                                document.getElementById(rntbBilAmt.id).readOnly = true;
                            }
                            else {
                                document.getElementById(rntbBilAmt.id).readOnly = false;
                            }
                        }
                        if (args.get_columnUniqueName() == "effective_date") {
                            var eff_date;
                            eff_date = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "effective_date").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblEffDate").innerHTML = eff_date;
                        }
                        if (args.get_columnUniqueName() == "termination_date") {
                            var term_date;
                            term_date = masterTableView.getCellByColumnUniqueName(selectedItemToCopy, "termination_date").children[0].innerHTML.trim();
                            $telerik.findElement(args.get_cell(), "lblTermDate").innerHTML = term_date;
                        }

                    }
                    rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                }
                function rgMemoDetails_OnBatchEditCellValueChanged(sender, args) {
                    var dataItem = args.get_row().control;
                    if (dataItem.getDataKeyValue("bil_dtl_id") != undefined) {
                        if (args.get_columnUniqueName() == "pln_id" || args.get_columnUniqueName() == "prt_cvg_id" || args.get_columnUniqueName() == "fee_typ_id" ||
                         args.get_columnUniqueName() == "bil_amt" || args.get_columnUniqueName() == "collect_clm_rsv_flag" || args.get_columnUniqueName() == "claim_reserve_flag" || args.get_columnUniqueName() == "bil_receivable_flag") {
                            var bil_dtl_id = dataItem.getDataKeyValue("bil_dtl_id");
                            var old_pln_id = dataItem.getDataKeyValue("pln_id");
                            var old_prt_cvg_id = dataItem.getDataKeyValue("prt_cvg_id");
                            var old_fee_typ_id = dataItem.getDataKeyValue("fee_typ_id");
                            var old_bil_amt = dataItem.getDataKeyValue("bil_amt");
                            var old_collect_clm_rsv_flag = dataItem.getDataKeyValue("collect_clm_rsv_flag");
                            var old_claim_reserve_flag = dataItem.getDataKeyValue("claim_reserve_flag");
                            var old_bil_receivable_flag = dataItem.getDataKeyValue("bil_receivable_flag");

                            if (args.get_columnUniqueName() == "pln_id") {
                                var pln_id = args.get_editorValue();
                                var prt_cvg_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "prt_cvg_id"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var bil_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_amt"));
                                var collect_clm_rsv_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag"));
                                var claim_reserve_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag"));
                                var bil_receivable_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_receivable_flag"));
                            }
                            if (args.get_columnUniqueName() == "prt_cvg_id") {
                                var prt_cvg_id = args.get_editorValue();
                                var pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_id"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var bil_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_amt"));
                                var collect_clm_rsv_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag"));
                                var claim_reserve_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag"));
                                var bil_receivable_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_receivable_flag"));
                            }
                            if (args.get_columnUniqueName() == "fee_typ_id") {
                                var fee_typ_id = args.get_editorValue();
                                var pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_id"));
                                var prt_cvg_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "prt_cvg_id"));
                                var bil_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_amt"));
                                var collect_clm_rsv_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag"));
                                var claim_reserve_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag"));
                                var bil_receivable_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_receivable_flag"));
                            }

                            if (args.get_columnUniqueName() == "bil_amt") {
                                var bil_amt = args.get_editorValue();
                                var pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_id"));
                                var prt_cvg_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "prt_cvg_id"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var collect_clm_rsv_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag"));
                                var claim_reserve_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag"));
                                var bil_receivable_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_receivable_flag"));
                            }

                            if (args.get_columnUniqueName() == "collect_clm_rsv_flag") {
                                var collect_clm_rsv_flag = args.get_editorValue();
                                var pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_id"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var prt_cvg_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "prt_cvg_id"));
                                var bil_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_amt"));
                                var claim_reserve_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag"));
                                var bil_receivable_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_receivable_flag"));
                            }

                            if (args.get_columnUniqueName() == "claim_reserve_flag") {
                                var claim_reserve_flag = args.get_editorValue();
                                var pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_id"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var prt_cvg_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "prt_cvg_id"));
                                var bil_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_amt"));
                                var collect_clm_rsv_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag"));
                                var bil_receivable_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_receivable_flag"));
                            }
                            if (args.get_columnUniqueName() == "bil_receivable_flag") {
                                var bil_receivable_flag = args.get_editorValue();
                                var pln_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "pln_id"));
                                var fee_typ_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "fee_typ_id"));
                                var prt_cvg_id = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "prt_cvg_id"));
                                var bil_amt = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "bil_amt"));
                                var claim_reserve_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "claim_reserve_flag"));
                                var collect_clm_rsv_flag = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "collect_clm_rsv_flag"));
                            }
                            var rlbMemoDtl = $find("<%=rlbMemoDtl.ClientID %>");
                            var matchItem = rlbMemoDtl.findItemByValue(bil_dtl_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(pln_id + "|" + prt_cvg_id + "|" + fee_typ_id + "|" + bil_amt + "|" + collect_clm_rsv_flag + "|" + claim_reserve_flag + "|" + bil_receivable_flag);
                                item.set_value(bil_dtl_id);
                                rlbMemoDtl.trackChanges();
                                rlbMemoDtl.get_items().add(item);
                                rlbMemoDtl.commitChanges();
                            }

                            else {
                                if (pln_id != old_pln_id || prt_cvg_id != old_prt_cvg_id || fee_typ_id != old_fee_typ_id || bil_amt != old_bil_amt || collect_clm_rsv_flag != old_collect_clm_rsv_flag || claim_reserve_flag != old_claim_reserve_flag || bil_receivable_flag != old_bil_receivable_flag) {
                                    matchItem.set_text(pln_id + "|" + prt_cvg_id + "|" + fee_typ_id + "|" + bil_amt + "|" + collect_clm_rsv_flag + "|" + claim_reserve_flag + "|" + bil_receivable_flag);
                                }
                                else {
                                    rlbMemoDtl.trackChanges();
                                    rlbMemoDtl.get_items().remove(matchItem);
                                    rlbMemoDtl.commitChanges();
                                }
                            }
                        }
                    }
                }
                var currEditRow;
                function rgMemoDetails_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "bil_amt") {
                        currEditRow = $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                        var rntbBilAmt = $telerik.findElement(args.get_cell(), "rntbBilAmt");
                        if ($find(rntbBilAmt.id).get_value() == "") {
                            $find(rntbBilAmt.id).set_value("0.00");
                        }
                        else if ($find(rntbBilAmt.id).get_value() < 0) {
                            setTimeout(function () {
                                $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                            }, 300);
                            return false;
                        }
                    }
                    rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                }

                function ibBilldtlSaveChanges_OnClientClick(sender) {
                    var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                    var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                    var result;
                    if (!Page_ClientValidate("vgMemoDetails")) {
                        Page_BlockSubmit = false;
                        return false;
                    }
                    else {
                        var GridHasChanges = rgMemoDetails.get_batchEditingManager().hasChanges(masterTableView);
                        if (GridHasChanges == true) {
                            result = FormMemoDetailXML();
                            if (result == false) {
                                return false;
                            }
                            $find("<%= ralpDebitMemo.ClientID %>").show("<%= tblDebitMemo.ClientID%>");
                            PageMethods.ManageMemoDetailXML("<memo_detail>" + MemoDetailXML + "</memo_detail>", ManageMemoDetailXMLSuccesss, ManageMemoDetailXMLFailure);
                        }
                        else {
                            alert("No changes to save");
                            return false;
                        }
                    }
                    return false;
                }

                function ibBilldtlCancelChanges_OnClientClick(sender) {
                    var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                    var GridHasChanges = rgMemoDetails.get_batchEditingManager().hasChanges(rgMemoDetails.get_masterTableView());
                    if (GridHasChanges == true) {
                        if (confirm("There are unsaved changes.Are you sure you want to continue?") == false) {
                            return false;
                        }
                        else {
                            var rlbMemoDtl = $find("<%= rlbMemoDtl.ClientID %>").get_items();
                            rlbMemoDtl.clear();
                            BindBillDetails();
                            return false;
                        }
                    }
                    else {
                        DeleteNegativeIndexItem(rgMemoDetails);
                        var rlbMemoDtl = $find("<%= rlbMemoDtl.ClientID %>").get_items();
                        rlbMemoDtl.clear();
                        BindBillDetails();
                        return false;
                    }
                }

                function ManageMemoDetailXMLSuccesss(result) {
                    MemoDetailXML = "";
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpDebitMemo.ClientID %>").hide("<%= tblDebitMemo.ClientID%>");
                    var rlbMemoDtl = $find("<%=rlbMemoDtl.ClientID %>").get_items();
                    rlbMemoDtl.clear();
                    BindBillDetails();
                }

                function ManageMemoDetailXMLFailure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").hide("<%= tblDebitMemo.ClientID%>");
                    alert(result.get_message());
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
                    $find("<%=rlbMemoDtl .ClientID%>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function BindEmptyBillDetails() {
                    $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                    $telerik.findElement(document, "lblmdtotalamt").innerHTML = "0.00";
                    var rgMemoDetails = $find("<%= rgMemoDetails.ClientID %>").get_masterTableView();
                    rgMemoDetails.set_virtualItemCount(0);
                    rgMemoDetails.set_dataSource(new Array());
                    rgMemoDetails.dataBind();
                    rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                }

                function BindBillDetails() {
                    var rgMemoDetails = $find("<%= rgMemoDetails.ClientID%>").get_masterTableView();
                    var MemoDetails_HasChanges = $find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView());
                    if (CurrentUpdatedControl == "") {
                        CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                        $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                    }
                    if (MemoDetails_HasChanges == true) {
                        ClearBatchEditingChanges($find("<%=rgMemoDetails.ClientID%>"));
                        DeleteNegativeIndexItem($find("<%=rgMemoDetails.ClientID %>"));
                    }

                    if (document.getElementById("<%=hfBillHdrId.ClientID %>").value != "") {
                        PageMethods.GetBillDetails(document.getElementById("<%=hfBillHdrId.ClientID %>").value, rgMemoDetails.get_currentPageIndex(), rgMemoDetails.get_pageSize(), rgMemoDetails.get_sortExpressions().toString(), rgMemoDetails.get_filterExpressions().toList(), GetBillDetailsSuccess, GetBillDetailsFailure);
                    }

                    else {
                        $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        BindEmptyBillDetails();
                    }
                    return false;
                }

                function GetBillDetailsSuccess(BillDetailsList) {
                    var rgMemoDetails = $find("<%= rgMemoDetails.ClientID%>").get_masterTableView();
                    if (BillDetailsList.length > 0) {
                        if (BillDetailsList[0].ErrMsg == "SUCCESS") {
                            rgMemoDetails.clearSelectedItems();
                            rgMemoDetails.set_virtualItemCount(BillDetailsList[0].RowCount);
                            rgMemoDetails.set_dataSource(BillDetailsList);
                            rgMemoDetails.dataBind();
                            rgMemoDetails_OnGridCreated($find("<%= rgMemoDetails.ClientID %>"), '');
                            rgMemoDetails.selectItem(rgMemoDetails.get_dataItems()[0].get_element());
                        }
                        else {
                            alert(BillDetailsList[0].ErrMsg);

                        }
                    }
                    else {
                        BindEmptyBillDetails();
                    }
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                }

                function GetBillDetailsFailure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }

                var AmtAlertFlag = "N";
                function rntbBilAmt_OnBlur(sender, args) {
                    if (sender.get_value() < 0) {
                        if (AmtAlertFlag == "N") {
                            alert("Amount Should Be In Positive");
                            AmtAlertFlag = "Y";
                            return false;
                        }
                    }
                    else {
                        AmtAlertFlag = "N";
                    }
                    return false;
                }



                function rgMemoDetails_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var rgMemoDetails = $find("<%=rgMemoDetails.ClientID%>");
                    var filterRow = $telerik.$(rgMemoDetails.get_element()).find(".rgFilterRow");
                    var eff_date = $telerik.findElement(filterRow[0], "effective_date");
                    var term_date = $telerik.findElement(filterRow[0], "termination_date");

                    var Grid_HasChanges = $find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView());
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (Grid_HasChanges == true) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                alert("Please save or cancel the changes");
                                return false;
                            }
                        }
                        else {
                            if (eff_date.value.indexOf("%") < 0 && eff_date.value.indexOf("-") < 0) {
                                if (eff_date.value.length >= 6) {
                                    eff_date.value = eff_date.value.substring(0, 2) + "-" + eff_date.value.substring(2, 4) + "-" + eff_date.value.substring(4);
                                }
                            }
                            if (term_date.value.indexOf("%") < 0 && term_date.value.indexOf("-") < 0) {
                                if (term_date.value.length >= 6) {
                                    term_date.value = term_date.value.substring(0, 2) + "-" + term_date.value.substring(2, 4) + "-" + term_date.value.substring(4);
                                }
                            }
                            BindBillDetails();
                        }
                        BindBillDetails();
                    }
                }

                function rgMemoDetails_OnRowDataBound(sender, args) {
                    var lblTotalAmt = $telerik.findElement(document, "lblTotalAmt");
                    if (lblTotalAmt != null) {
                        lblTotalAmt.innerHTML = args.get_dataItem()["total_amt"];
                    }
                    var lblmdtotalamt = $telerik.findElement(document, "lblmdtotalamt");
                    if (lblmdtotalamt != null) {
                        lblmdtotalamt.innerHTML = args.get_dataItem()["md_total_amt"];
                    }
                    var bil_dtl_id = args.get_dataItem()["bil_dtl_id"];
                    var Apply_Per = args.get_dataItem()["apply_per"];
                    var Index = args.get_item().get_itemIndex();
                    if (args.get_item().findElement("ViewAmt") != null) {
                        document.getElementById(args.get_item().findElement("ViewAmt").id).setAttribute("bil_dtl_id", bil_dtl_id);
                        document.getElementById(args.get_item().findElement("ViewAmt").id).setAttribute("Index", Index);
                        document.getElementById(args.get_item().findElement("ViewAmt").id).setAttribute("Apply_Per", Apply_Per);
                        document.getElementById(args.get_item().findElement("ViewAmt").id).setAttribute("onclick", "javascript:return imgViewAmt(this)");
                    }

                    if (args.get_item().findElement("DeleteCommandcolumn") != null) {
                        args.get_item().findElement("DeleteCommandcolumn").setAttribute("pln_num", args.get_dataItem()["pln_num"]);
                        args.get_item().findElement("DeleteCommandcolumn").setAttribute("bil_dtl_id", args.get_dataItem()["bil_dtl_id"]);
                        args.get_item().findElement("DeleteCommandcolumn").setAttribute("onclick", "javascript:return DeleteMemoDetails(this);");
                    }
                }


                function DeleteMemoDetails(sender, args) {
                    var pln_num = sender.getAttribute("pln_num");
                    var bil_dtl_id = sender.getAttribute("bil_dtl_id");
                    rgMemoDetails = $find("<%= rgMemoDetails.ClientID%>");
                    if (confirm("Are you sure you want to delete the Memo Detail - " + pln_num + "?")) {
                        if (rgMemoDetails.get_batchEditingManager().hasChanges(rgMemoDetails.get_masterTableView()) == false) {
                            MemoDetailXML = "";
                            MemoDetail_XMLForm(bil_dtl_id, '', '', '', '', '', '', '', '', 'DELETE');
                            $find("<%= ralpDebitMemo.ClientID %>").show("<%= tblDebitMemo.ClientID%>");
                            PageMethods.ManageMemoDetailXML("<memo_detail>" + MemoDetailXML + "</memo_detail>", ManageMemoDetailXMLSuccesss, ManageMemoDetailXMLFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function MemoDetails_insert(sender) {
                    var lnkRptFilter = $telerik.findElement($find("<%= rgMemoDetails.ClientID %>").get_element(), "lnkRptFilter");
                    if (lnkRptFilter.innerHTML == "Hide Filter") {
                        alert("Please Hide Filter");
                        return false;
                    }
                    apply_per = "";
                    var rgMemoDetails = $find("<%=rgMemoDetails.ClientID %>");
                    if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                        alert("Please save or select the Bill");
                    }
                    else {
                        rgMemoDetails.get_batchEditingManager().addNewRecord(rgMemoDetails.get_masterTableView());
                        document.getElementById("<%=hfBilDtlId.ClientID %>").value = "";
                    }
                    return false;
                }

                function lnkRptClearFilter_OnClientClick(sender) {
                    ClearBillDetails();
                    return false;
                }

                function ClearBillDetails() {
                    var grid = $find("<%= rgMemoDetails.ClientID %>");
                    var filterRow = $telerik.$(grid.get_element()).find(".rgFilterRow");
                    var pln_num = $telerik.findElement(filterRow[0], "pln_num");
                    var pty_num = $telerik.findElement(filterRow[0], "pty_num");
                    var member_id = $telerik.findElement(filterRow[0], "member_id");
                    var cvg_typ_code = $telerik.findElement(filterRow[0], "cvg_typ_code");
                    var fee_code = $telerik.findElement(filterRow[0], "fee_code");
                    var bil_amt = $telerik.findElement(filterRow[0], "bil_amt");
                    var effective_date = $telerik.findElement(filterRow[0], "effective_date");
                    var termination_date = $telerik.findElement(filterRow[0], "termination_date");

                    grid.get_masterTableView().get_filterExpressions().clear();
                    if (pln_num.value != "" || pty_num.value != "" || member_id.value != "" || cvg_typ_code.value != "" || fee_code.value != "" || bil_amt.value != "" || effective_date.value != "" || termination_date.value != "") {
                        BindBillDetails();
                    }
                    pln_num.value = "";
                    pty_num.value = "";
                    member_id.value = "";
                    cvg_typ_code.value = "";
                    fee_code.value = "";
                    bil_amt.value = "";
                    effective_date.value = "";
                    termination_date.value = "";

                }
                function lnkRptFilter_OnClientClick(sender) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            return false;
                        }
                        else {
                            $find('<%= rgMemoDetails.ClientID%>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgMemoDetails.ClientID%>").get_element(), "lnkRptClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%= rgMemoDetails.ClientID%>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgMemoDetails.ClientID%>").get_element(), "lnkRptClearFilter").style.display = "none";
                        ClearBillDetails();
                    }
                    return false;
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%=hfBillHdrId.ClientID %>").value == "") {
                        alert("Please select Bill");
                        return false;
                    }
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    else {
                        BindBillDetails();
                    }
                    return false;
                }

                function rcbPlnNum_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function rcbPlnNum_OnClientDropDownClosed(sender, args) {
                    var rtbPlnId = $find(sender.get_id().replace("pln_num_rcbPlnNum", "pln_id_rtbPlnId"));
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).set_value("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).set_text("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "prt_cvg_id_rtbPrtcvgID")).set_value("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "pln_id_rtbPlnId")).set_value("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).set_value("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).set_text("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_typ_id_rtbfeetypId")).set_value("");

                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "bil_receivable_flag_rtbbilreceivableflag")).set_value("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value("");
                        $find(sender.get_id().replace("pln_num_rcbPlnNum", "claim_reserve_flag_rtbclaimreserveflag")).set_value("");
                        document.getElementById(sender.get_id().replace("pln_num_rcbPlnNum", "cvg_typ_code_lblCvgTypCode")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("pln_num_rcbPlnNum", "member_id_lblMemberID")).innerHTML = "";

                    }
                    else {
                        if (sender.get_value() != null) {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("pln_num_rcbPlnNum", "pln_id_rtbPlnId")).get_value()) {
                                    document.getElementById(sender.get_id().replace("pln_num_rcbPlnNum", "effective_date_lblEffDate")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("EffDate");
                                    document.getElementById(sender.get_id().replace("pln_num_rcbPlnNum", "termination_date_lblTermDate")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("TermDate");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).clearItems();
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).clearSelection();
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).clearSelection();
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).clearItems();
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).set_value("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).set_text("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).set_value("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).set_text("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "fee_typ_id_rtbfeetypId")).set_value("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "prt_cvg_id_rtbPrtcvgID")).set_value("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "bil_receivable_flag_rtbbilreceivableflag")).set_value("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value("");
                                    $find(sender.get_id().replace("pln_num_rcbPlnNum", "claim_reserve_flag_rtbclaimreserveflag")).set_value("");
                                    document.getElementById(sender.get_id().replace("pln_num_rcbPlnNum", "cvg_typ_code_lblCvgTypCode")).innerHTML = "";
                                    document.getElementById(sender.get_id().replace("pln_num_rcbPlnNum", "member_id_lblMemberID")).innerHTML = "";
                                    rtbPlnId.set_value(sender.get_value());
                                }
                            }
                        }
                    }
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    if ($find(sender.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).get_value() != "") {
                        args.get_context()["pln_id"] = $find(sender.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).get_value();
                        args.get_context()["matchStr"] = sender.get_text();
                    }
                }

                function rcbSSN_OnClientDropDownOpening(sender, args) {
                    if ($find(sender.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).get_value() == "") {
                        alert("Please select Plan Num.");
                        args.set_cancel(true);
                    }
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    var rtbSSN = $find(sender.get_id().replace("pty_num_rcbSSN", "prt_cvg_id_rtbPrtcvgID"));
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("pty_num_rcbSSN", "prt_cvg_id_rtbPrtcvgID")).set_value("");
                        $find(sender.get_id().replace("pty_num_rcbSSN", "fee_code_rcbFeecode")).set_value("");
                        $find(sender.get_id().replace("pty_num_rcbSSN", "fee_code_rcbFeecode")).set_text("");
                        $find(sender.get_id().replace("pty_num_rcbSSN", "fee_typ_id_rtbfeetypId")).set_value("");

                        $find(sender.get_id().replace("pty_num_rcbSSN", "bil_receivable_flag_rtbbilreceivableflag")).set_value("");
                        $find(sender.get_id().replace("pty_num_rcbSSN", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value("");
                        $find(sender.get_id().replace("pty_num_rcbSSN", "claim_reserve_flag_rtbclaimreserveflag")).set_value("");
                        document.getElementById(sender.get_id().replace("pty_num_rcbSSN", "cvg_typ_code_lblCvgTypCode")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("pty_num_rcbSSN", "member_id_lblMemberID")).innerHTML = "";
                    }
                    else {
                        if (sender.get_value() != null) {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("pty_num_rcbSSN", "prt_cvg_id_rtbPrtcvgID")).get_value()) {
                                    document.getElementById(sender.get_id().replace("pty_num_rcbSSN", "cvg_typ_code_lblCvgTypCode")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("Coverage");
                                    document.getElementById(sender.get_id().replace("pty_num_rcbSSN", "member_id_lblMemberID")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("MemberId");
                                    var pln_id = $find(sender.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).get_value();
                                    document.getElementById(sender.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).innerHTML = sender.get_highlightedItem().get_attributes().getAttribute("PrtCvgId");
                                    var prt_cvg_id = document.getElementById(sender.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).innerHTML;
                                    var fee_typ_id = $find(sender.get_id().replace("pty_num_rcbSSN", "fee_typ_id_rtbfeetypId")).get_value();
                                    if (fee_typ_id != "") {
                                        PageMethods.GetFeeType(pln_id, prt_cvg_id, fee_typ_id, function GetFeeTypeSuccess(result) {
                                            if (result.split("|")[0] == "SUCCESS") {
                                                if (result.split("|")[1] == 0) {
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "fee_code_rcbFeecode")).clearSelection();
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "fee_code_rcbFeecode")).clearItems();
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "fee_code_rcbFeecode")).set_text("");
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "fee_code_rcbFeecode")).set_value("");
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "fee_typ_id_rtbfeetypId")).set_value("");
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "bil_receivable_flag_rtbbilreceivableflag")).set_value("");
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value("");
                                                    $find(sender.get_id().replace("pty_num_rcbSSN", "claim_reserve_flag_rtbclaimreserveflag")).set_value("");
                                                }
                                            }
                                        }, GetFeeTypeCountFailure);
                                    }
                                    rtbSSN.set_value(sender.get_value());
                                }
                            }
                        }
                    }
                }

                function rcbFeecode_OnClientDropDownOpening(sender, args) {
                    if ($find(sender.get_id().replace("fee_code_rcbFeecode", "pln_id_rtbPlnId")).get_value() == "") {
                        alert("Please select Plan Num.");
                        args.set_cancel(true);
                    }
                }

                function rcbFeecode_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    if ($find(sender.get_id().replace("fee_code_rcbFeecode", "pln_id_rtbPlnId")).get_value() != "") {
                        args.get_context()["prt_cvg_id"] = $find(sender.get_id().replace("fee_code_rcbFeecode", "prt_cvg_id_rtbPrtcvgID")).get_value();
                        args.get_context()["pln_id"] = $find(sender.get_id().replace("fee_code_rcbFeecode", "pln_id_rtbPlnId")).get_value();
                        args.get_context()["matchStr"] = sender.get_text();
                    }
                }

                function rcbFeecode_OnClientDropDownClosed(sender, args) {
                    var rtbfeetypId = $find(sender.get_id().replace("fee_code_rcbFeecode", "fee_typ_id_rtbfeetypId"));
                    if (sender.get_value() == "" || sender.get_text() == "") {
                        sender.set_text("");
                        $find(sender.get_id().replace("fee_code_rcbFeecode", "fee_typ_id_rtbfeetypId")).set_value("");
                        $find(sender.get_id().replace("fee_code_rcbFeecode", "bil_receivable_flag_rtbbilreceivableflag")).set_value("");
                        $find(sender.get_id().replace("fee_code_rcbFeecode", "claim_reserve_flag_rtbclaimreserveflag")).set_value("");
                        $find(sender.get_id().replace("fee_code_rcbFeecode", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value("");
                        $find(sender.get_id().replace("fee_code_rcbFeecode", "apply_per_rtbapply_per")).set_value("");
                    }
                    else {
                        if (sender.get_value() != null) {
                            if (sender.get_value() == sender.get_highlightedItem().get_value()) {
                                if (sender.get_value() != $find(sender.get_id().replace("fee_code_rcbFeecode", "fee_typ_id_rtbfeetypId")).get_value()) {
                                    $find(sender.get_id().replace("fee_code_rcbFeecode", "bil_receivable_flag_rtbbilreceivableflag")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("Receivable"));
                                    $find(sender.get_id().replace("fee_code_rcbFeecode", "claim_reserve_flag_rtbclaimreserveflag")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("ClaimReserve"));
                                    $find(sender.get_id().replace("fee_code_rcbFeecode", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("CollectAndDeposit"));
                                    $find(sender.get_id().replace("fee_code_rcbFeecode", "apply_per_rtbapply_per")).set_value(sender.get_highlightedItem().get_attributes().getAttribute("ApplyPer"));
                                    rtbfeetypId.set_value(sender.get_value());
                                    apply_per = sender.get_highlightedItem().get_attributes().getAttribute("ApplyPer");
                                    if (apply_per == "M") {
                                        document.getElementById(sender.get_id().replace("fee_code_rcbFeecode", "bil_amt_rntbBilAmt")).readOnly = true;
                                    }
                                    else {
                                        document.getElementById(sender.get_id().replace("fee_code_rcbFeecode", "bil_amt_rntbBilAmt")).readOnly = false;
                                    }
                                }
                            }
                        }
                    }
                }

                function imgViewAmt(sender) {
                    var Index = sender.getAttribute("Index");
                    if (document.getElementById("<%=hfview.ClientID%>").value == "View" || $telerik.findControl(document, "rtbbill_Status").get_value() != "NEW") {
                        var Apply_Per = sender.getAttribute("Apply_Per");
                        BindCvgGridFlag = "Y";
                        if (Apply_Per == "M") {
                            document.getElementById("<%=hfViewAmt.ClientID%>").value = "ViewAmt";
                            document.getElementById("<%=hfBilDtlId.ClientID %>").value = sender.getAttribute("bil_dtl_id");
                            BindCvgGrid();
                        }
                        else {

                            alert("Only for Member Level Fee Types Details can be entered");
                            return false;
                        }
                        return false;
                    }
                    else {
                        if ($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow() != null) {
                            if ($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow().id.split("__")[1] == Index) {
                                totalCvgAmt = "0.00";
                                BindCvgGridFlag = "Y";
                                if (apply_per == "M") {
                                    document.getElementById("<%=hfViewAmt.ClientID%>").value = "ViewAmt";
                                    document.getElementById("<%=hfBilDtlId.ClientID %>").value = sender.getAttribute("bil_dtl_id");
                                    BindCvgGrid();
                                }
                                else {

                                    alert("Only for Member Level Fee Types Details can be entered");
                                    $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                    return false;
                                }
                                return false;
                            }
                            else {
                                return false;
                            }
                        }
                        else {
                            return false;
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

                function rcbPlnNum_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                        var pln_num, pln_id, eff_date, term_date;
                        if (GetSelectedItem() == false) {
                            return false;
                        }
                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        pln_num = masterTableView.getCellByColumnUniqueName(selectedItem, "pln_num").children[0].innerHTML.trim();
                        pln_id = masterTableView.getCellByColumnUniqueName(selectedItem, "pln_id").children[0].innerHTML.trim();
                        eff_date = masterTableView.getCellByColumnUniqueName(selectedItem, "effective_date").children[0].innerHTML.trim();
                        term_date = masterTableView.getCellByColumnUniqueName(selectedItem, "termination_date").children[0].innerHTML.trim();
                        sender.control.set_text(pln_num);
                        sender.control.showDropDown();
                        $find(sender.control.get_id().replace("pln_num_rcbPlnNum", "pln_id_rtbPlnId")).set_value(pln_id);
                        document.getElementById(sender.control.get_id().replace("pln_num_rcbPlnNum", "effective_date_lblEffDate")).innerHTML = eff_date;
                        document.getElementById(sender.control.get_id().replace("pln_num_rcbPlnNum", "termination_date_lblTermDate")).innerHTML = term_date;
                        $find(sender.control.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).clearItems();
                        $find(sender.control.get_id().replace("pln_num_rcbPlnNum", "pty_num_rcbSSN")).clearSelection();
                        $find(sender.control.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).clearSelection();
                        $find(sender.control.get_id().replace("pln_num_rcbPlnNum", "fee_code_rcbFeecode")).clearItems();
                        document.getElementById(sender.control.get_id().replace("pln_num_rcbPlnNum", "cvg_typ_code_lblCvgTypCode")).innerHTML = "";
                        document.getElementById(sender.control.get_id().replace("pln_num_rcbPlnNum", "member_id_lblMemberID")).innerHTML = "";
                        eve.preventDefault();
                    }
                }

                function rcbSSN_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                        var SSN, prt_cvg_id, coverage, pln_id;
                        if (GetSelectedItem() == false) {
                            return false;
                        }
                        sender.control.get_items().clear();
                        sender.control.showDropDown();
                        pln_id = $find(sender.control.get_id().replace("pty_num_rcbSSN", "pln_id_rtbPlnId")).get_value();
                        SSN = masterTableView.getCellByColumnUniqueName(selectedItem, "pty_num").children[0].innerHTML.trim();
                        prt_cvg_id = masterTableView.getCellByColumnUniqueName(selectedItem, "prt_cvg_id").children[0].innerHTML.trim();
                        coverage = masterTableView.getCellByColumnUniqueName(selectedItem, "cvg_typ_code").children[0].innerHTML.trim();
                        member_id=masterTableView.getCellByColumnUniqueName(selectedItem, "member_id").children[0].innerHTML.trim();
                        if (SSN != undefined) {
                            PageMethods.GetSSNCount(pln_id, prt_cvg_id, function GetSSNCountSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] == 0) {
                                        alert("This SSN does not belong to this Plan");
                                        $find(sender.control.get_id().replace("pty_num_rcbSSN", "pty_num_rcbSSN")).set_text("")
                                        $find(sender.control.get_id().replace("pty_num_rcbSSN", "prt_cvg_id_rtbPrtcvgID")).set_value("");
                                        document.getElementById(sender.control.get_id().replace("pty_num_rcbSSN", "cvg_typ_code_lblCvgTypCode")).innerHTML = "";
                                        document.getElementById(sender.control.get_id().replace("pty_num_rcbSSN", "member_id_lblMemberID")).innerHTML = "";
                                        sender.control.hideDropDown();
                                        return false;
                                    }
                                }
                                else if (result.split("|")[0] == "ERROR") {
                                    alert(result.split("|")[1]);
                                    return false;
                                }
                            }, GetSSNCountFailure);
                            sender.control.set_text(SSN);
                            $find(sender.control.get_id().replace("pty_num_rcbSSN", "prt_cvg_id_rtbPrtcvgID")).set_value(prt_cvg_id);
                            document.getElementById(sender.control.get_id().replace("pty_num_rcbSSN", "cvg_typ_code_lblCvgTypCode")).innerHTML = coverage;
                            document.getElementById(sender.control.get_id().replace("pty_num_rcbSSN", "member_id_lblMemberID")).innerHTML = member_id ;
                            sender.control.showDropDown();
                        }
                        eve.preventDefault();
                    }
                }


                function GetSSNCountFailure(result) {
                    alert(result.get_message());
                }

                function rcbFeecode_onkeyDown(sender, eve) {
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                        var fee_code, fee_typ_id, recv_flag, collect_clm_flag, clm_reserve_flag, pln_id;
                        if (GetSelectedItem() == false) {
                            return false;
                        }
                        sender.control.clearSelection();
                        sender.control.get_items().clear();
                        pln_id = $find(sender.control.get_id().replace("fee_code_rcbFeecode", "pln_id_rtbPlnId")).get_value();
                        fee_code = masterTableView.getCellByColumnUniqueName(selectedItem, "fee_code").children[0].innerHTML.trim();
                        fee_typ_id = masterTableView.getCellByColumnUniqueName(selectedItem, "fee_typ_id").children[0].innerHTML.trim();
                        recv_flag = masterTableView.getCellByColumnUniqueName(selectedItem, "bil_receivable_flag").children[0].innerHTML.trim();
                        collect_clm_flag = masterTableView.getCellByColumnUniqueName(selectedItem, "collect_clm_rsv_flag").children[0].innerHTML.trim();
                        clm_reserve_flag = masterTableView.getCellByColumnUniqueName(selectedItem, "claim_reserve_flag").children[0].innerHTML.trim();
                        if (fee_typ_id != undefined) {
                            PageMethods.GetFeeTypeCount(pln_id, fee_typ_id, function GetFeeTypeCountSuccess(result) {
                                if (result.split("|")[0] == "SUCCESS") {
                                    if (result.split("|")[1] == 0) {
                                        alert("This FeeType does not belong to this Plan");
                                        sender.set_text("");
                                        sender.set_value("");
                                        return false;
                                    }
                                }
                                else if (result.split("|")[0] == "ERROR") {
                                    alert(result.split("|")[1]);
                                    return false;
                                }
                            }, GetFeeTypeCountFailure);
                            sender.control.set_text(fee_code);
                            sender.control.showDropDown();
                            $find(sender.control.get_id().replace("fee_code_rcbFeecode", "fee_typ_id_rtbfeetypId")).set_value(fee_typ_id);
                            $find(sender.control.get_id().replace("fee_code_rcbFeecode", "bil_receivable_flag_rtbbilreceivableflag")).set_value(recv_flag);
                            $find(sender.control.get_id().replace("fee_code_rcbFeecode", "collect_clm_rsv_flag_rtbcollectclmrsvflag")).set_value(collect_clm_flag);
                            $find(sender.control.get_id().replace("fee_code_rcbFeecode", "claim_reserve_flag_rtbclaimreserveflag")).set_value(clm_reserve_flag);
                        }
                        eve.preventDefault();
                    }
                }

                function GetFeeTypeCountFailure(result) {
                    alert(result.get_message());
                }

                function rntbBilAmt_onkeyDown(sender, eve) {
                    if (sender.readOnly) {
                        var evt = event || window.event;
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
                    if (eve.keyCode == '<%=Resources.ShortCutKeys.CopyField %>') {
                        var masterTableView = $find("<%=rgMemoDetails.ClientID %>").get_masterTableView();
                        var amt;
                        if (GetSelectedItem() == false) {
                            return false;
                        }
                        if (selectedItem.get_itemIndexHierarchical() < 0)
                            amt = masterTableView.getCellByColumnUniqueName(selectedItem, "bil_amt").children[0].innerHTML;
                        else
                            amt = masterTableView.getCellByColumnUniqueName(selectedItem, "bil_amt").children[0].innerHTML;
                        sender.control.set_value(amt);
                        eve.preventDefault();
                    }
                }

                // Copy Bill functionality
                function rbCopyBill_OnClientClicking(sender, args) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfRcdExists.ClientID %>").value == "") {
                        alert("No previous record to copy value from");
                        return false;
                    }
                    else {
                        if (CurrentUpdatedControl == "") {
                            CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                            $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                        }
                        document.getElementById("<%= hfBillHdrId.ClientID %>").value = "";
                        PageMethods.GetBillHdrs(document.getElementById("<%= hfRcdExists.ClientID %>").value, GetBillHdrsCopySuccess, GetBillHdrsFailure);
                    }
                    return false;
                }

                function GetBillHdrsCopySuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $telerik.findControl(document, "rtbmemonum").set_value(result.split("|")[1]);
                        $telerik.findControl(document, "rdpGlDate").set_selectedDate(new Date(result.split("|")[2]));
                        $telerik.findControl(document, "rtbbill_Status").set_value(result.split("|")[3]);
                        $telerik.findControl(document, "rtbGrpNumber").set_value(result.split("|")[4]);
                        $telerik.findControl(document, "rcbLocation").enable();
                        $telerik.findControl(document, "rcbLocation").set_text(result.split("|")[5]);
                        $telerik.findControl(document, "rdpbilldate").set_selectedDate(new Date(result.split("|")[6]));
                        $telerik.findControl(document, "rdpStartDate").set_selectedDate(new Date(result.split("|")[7]));
                        $telerik.findControl(document, "rdpEndDate").set_selectedDate(new Date(result.split("|")[8]));
                        $telerik.findControl(document, "rtbBillDescription").set_value(result.split("|")[9]);
                        $telerik.findControl(document, "rtbMemo").set_value(result.split("|")[10]);
                        $telerik.findControl(document, "rtbReason").set_value(result.split("|")[11]);
                        document.getElementById("<%=hfGrpID.ClientID %>").value = result.split("|")[12];
                        document.getElementById("<%= hfreplocid.ClientID %>").value = result.split("|")[13];
                        document.getElementById("<%=imgInsert.ClientID%>").style.display = 'none';
                        document.getElementById("<%=imgBtnDel.ClientID%>").style.display = 'none';
                        document.getElementById("<%=imgBtnSave.ClientID%>").style.display = '';
                        document.getElementById("<%=imgBtnCancel.ClientID%>").style.display = '';
                        $telerik.findElement(document, "AddNewRecordButton").style.display = '';
                        $telerik.findElement(document, "InitInsertButton").style.display = '';
                        $telerik.findElement(document, "BilldtlCancelChanges").style.display = '';
                        $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = '';
                        $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = '';
                        $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = '';
                        $telerik.findElement(document, "imgHotKeys").style.display = '';

                        $telerik.findElement(document, "lblTotalAmt").innerHTML = "0.00";
                        $telerik.findElement(document, "lblmdtotalamt").innerHTML = "0.00";
                        var table = $find("<%=rgMemoDetails.ClientID%>").get_masterTableView();
                        var DeleteColumn = table.getColumnByUniqueName("DeleteCommandcolumn");
                        $telerik.findControl(document, "rdpStartDate").set_enabled(true);
                        $telerik.findControl(document, "rtbBillDescription").enable();
                        $telerik.findControl(document, "rdpEndDate").set_enabled(true);
                        $telerik.findControl(document, "rtbMemo").enable();
                        $telerik.findControl(document, "rtbReason").enable();
                        $telerik.findControl(document, "rdpGlDate").set_enabled(true);
                        $telerik.findControl(document, "rdpbilldate").set_enabled(true);
                        document.getElementById("<%=imgBtnSave.ClientID%>").style.display = '';
                        document.getElementById("<%=imgBtnCancel.ClientID%>").style.display = '';
                        document.getElementById("<%=imgBtnDel.ClientID %>").style.display = '';
                        $telerik.findElement(document, "AddNewRecordButton").style.display = '';
                        $telerik.findElement(document, "InitInsertButton").style.display = '';
                        $telerik.findElement(document, "BilldtlCancelChanges").style.display = '';
                        $telerik.findElement(document, "lbBilldtlCancelChanges").style.display = '';
                        $telerik.findElement(document, "ibBilldtlSaveChanges").style.display = '';
                        $telerik.findElement(document, "lbBilldtlSaveChanges").style.display = '';
                        $telerik.findElement(document, "lblTitBillDtl").style.display = 'none';
                        $telerik.findElement(document, "imgHotKeys").style.display = '';
                        table.showColumn(DeleteColumn.get_element().cellIndex);
                        BindEmptyBillDetails();
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    return false;
                }

                function rgCvgMembers_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 120;
                    if (decideHeight < dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function BindEmptyCvgGrid() {
                    $telerik.findElement(document, "lblCvgTotAmt").innerHTML = "0.00";
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>").get_masterTableView();
                    rgCvgMembers.set_virtualItemCount(0);
                    rgCvgMembers.set_dataSource(new Array());
                    rgCvgMembers.dataBind();
                    rgCvgMembers_OnGridCreated($find("<%= rgCvgMembers.ClientID %>"), '');
                }

                function ClearBatchEditingChanges(sender) {
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function DeleteNegativeIndexItem(sender) {
                    var masterTableView = sender.get_masterTableView();
                    var itemCount = masterTableView.get_dataItems().length;
                    if (itemCount > 0) {
                        for (itemIndex = 0; itemIndex < itemCount; itemIndex++) {
                            if (masterTableView.get_dataItems()[0].get_itemIndexHierarchical() < 0) {
                                sender.get_batchEditingManager().deleteRecord(masterTableView, masterTableView.get_dataItems()[0].get_element());
                            }
                            else
                                break;
                        }
                    }
                }

                function BindCvgGrid() {
                    var table = $find("<%=rgCvgMembers.ClientID%>").get_masterTableView();
                    var DeleteColumn = table.getColumnByUniqueName("DeleteCommandcolumn");
                    if (document.getElementById("<%=hfview.ClientID%>").value == "View") {
                        $telerik.findElement(document, "ibSaveChanges").style.display = 'none';
                        $telerik.findElement(document, "lbSaveChanges").style.display = 'none';
                        $telerik.findElement(document, "lbProvCancelChanges").style.display = 'none';
                        $telerik.findElement(document, "ibCancelChanges").style.display = 'none';
                        $telerik.findControl(document, "rbpopmembers").set_enabled(false);
                        table.hideColumn(DeleteColumn.get_element().cellIndex);
                    }
                    else {
                        $telerik.findElement(document, "ibSaveChanges").style.display = '';
                        $telerik.findElement(document, "lbSaveChanges").style.display = '';
                        $telerik.findElement(document, "lbProvCancelChanges").style.display = '';
                        $telerik.findElement(document, "ibCancelChanges").style.display = '';
                        $telerik.findControl(document, "rbpopmembers").set_enabled(true);
                        table.showColumn(DeleteColumn.get_element().cellIndex);
                    }
                    if (BindCvgGridFlag == "Y") {
                        var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>").get_masterTableView();
                        var GridHasChanges = $find("<%= rgCvgMembers.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgCvgMembers.ClientID %>").get_masterTableView());
                        if (GridHasChanges == true)
                            ClearBatchEditingChanges($find("<%= rgCvgMembers.ClientID %>"));
                        DeleteNegativeIndexItem($find("<%= rgCvgMembers.ClientID %>"));
                        if (CurrentUpdatedControl == "") {
                            CurrentUpdatedControl = "<%= tblmember.ClientID%>";
                            $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                        }
                        PageMethods.GetCvgMembers(document.getElementById("<%=hfBilDtlId.ClientID %>").value, GetCvgMembersSuccess, GetCvgMembersFailure);
                    }
                    else {
                        $find("<%=rwCvgMembers.ClientID%>").show();
                    }

                }

                function GetCvgMembersSuccess(CvgMemList) {
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID%>").get_masterTableView();
                    if (CvgMemList.length > 0) {
                        if (CvgMemList[0].ErrMsg == "SUCCESS") {
                            rgCvgMembers.set_virtualItemCount(CvgMemList[0].rows_count);
                            rgCvgMembers.set_dataSource(CvgMemList);
                            rgCvgMembers.dataBind();
                            rgCvgMembers_OnGridCreated($find("<%= rgCvgMembers.ClientID %>"), '');
                            $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                            CurrentUpdatedControl = "";
                        }
                        else {
                            alert(CvgMemList[0].ErrMsg);
                            $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                            CurrentUpdatedControl = "";
                            return false;
                        }
                    }
                    else {
                        BindEmptyCvgGrid();
                    }
                    rgCvgMembers.clearSelectedItems();
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    $find("<%=rwCvgMembers.ClientID%>").show();
                }

                function GetCvgMembersFailure(result) {
                    alert(result.get_message());
                }

                function rgCvgMembers_OnRowDataBound(sender, args) {
                    var lblCvgTotAmt = $telerik.findElement(document, "lblCvgTotAmt");
                    if (lblCvgTotAmt != null) {
                        lblCvgTotAmt.innerHTML = args.get_dataItem()["CvgTotAmt"];
                    }
                    var cbsmoker = args.get_item().findElement("cbsmoker");
                    if (cbsmoker != null) {
                        if (args.get_dataItem()["SmokerFlag"] == "Y")
                            cbsmoker.checked = true;
                        else
                            cbsmoker.checked = false;
                    }
                    var CvgMemId = args.get_dataItem()["CvgMemId"];
                    var LastName = args.get_dataItem()["LastName"];
                    var FirstName = args.get_dataItem()["FirstName"];

                    if (args.get_item().findElement("DeleteCommandcolumn") != null) {
                        document.getElementById(args.get_item().findElement("DeleteCommandcolumn").id).setAttribute("CvgMemId", CvgMemId);
                        document.getElementById(args.get_item().findElement("DeleteCommandcolumn").id).setAttribute("LastName", LastName);
                        document.getElementById(args.get_item().findElement("DeleteCommandcolumn").id).setAttribute("FirstName", FirstName);

                        if (args.get_dataItem()["CvgMemId"] != null) {
                            document.getElementById(args.get_item().findElement("DeleteCommandcolumn").id).setAttribute("onclick", "javascript:return DeleteCvgMem(this)");
                        }
                        else {
                            document.getElementById(args.get_item().findElement("DeleteCommandcolumn").id).setAttribute("onclick", "javascript:return DelCvgMem(this)");
                        }
                    }
                }

                function DelCvgMem(sender) {
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>").get_masterTableView();
                    rgCvgMembers.clearSelectedItems();
                    rgCvgMembers.selectItem(sender.parentNode.parentNode.rowIndex - 1);
                    rgCvgMembers.deleteItem(rgCvgMembers.get_selectedItems()[0].get_element());
                    return false;
                }

                function DeleteCvgMem(sender) {
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>");
                    var dataItems = rgCvgMembers.get_masterTableView().get_dataItems().length;
                    var CvgMemId = sender.getAttribute("CvgMemId");
                    var LastName = sender.getAttribute("LastName");
                    var FirstName = sender.getAttribute("FirstName");
                    var rec_count = 0;
                    for (var itemIndex = 0; itemIndex < dataItems; itemIndex++) {
                        if (rgCvgMembers.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("CvgMemId") == null) {
                            rec_count++;
                        }
                    }
                    if (rgCvgMembers.get_batchEditingManager().hasChanges(rgCvgMembers.get_masterTableView()) == false && rec_count == 0) {
                        if (confirm("Are you sure you want to delete this Age Rated Plan Member - " + LastName + " " + FirstName + "?")) {
                            if (CurrentUpdatedControl == "") {
                                CurrentUpdatedControl = "<%= tblmember.ClientID%>";
                                $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                            }
                            PageMethods.Manage_Bill_Dtl_Cvg_Mem("", "", CvgMemId, Manage_Bill_Dtl_Cvg_Mem_Success, Manage_Bill_Dtl_Cvg_Mem_Failure);
                        }

                    }
                    else {
                        alert("Please save or cancel the changes");
                    }
                    return false;
                }

                function rgCvgMembers_OnCommand(sender, args) {
                    args.set_cancel(true);
                }

                function GetAgeFromDeterDateFailure(result) {
                    alert(result.get_message());
                }

                function Manage_Bill_Dtl_Cvg_Mem_Failure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }

                function rbpopmembers_OnClientClicking(sender, args) {
                    if ($telerik.findControl(document, "rtbbill_Status").get_value() != "NEW") {
                        alert("Bill Status needs to be NEW");
                        return false;
                    }
                    else {
                        BindPopCvgGrid();
                        return false;
                    }
                }


                function BindPopCvgGrid() {
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>").get_masterTableView();
                    var GridHasChanges = $find("<%= rgCvgMembers.ClientID %>").get_batchEditingManager().hasChanges(rgCvgMembers);
                    if (GridHasChanges == true) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        var PtyId = $find("rgMemoDetails").get_masterTableView().get_selectedItems()[0].getDataKeyValue("pty_id")
                        var Period_Start_Date = new Date($telerik.findControl(document, "rdpStartDate").get_selectedDate()).format("dd-MMM-yy");
                        if (CurrentUpdatedControl == "") {
                            CurrentUpdatedControl = "<%= tblmember.ClientID%>";
                            $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                        }
                        PageMethods.GetPopCvgMembers(document.getElementById("<%= hfBilDtlId.ClientID%>").value, PtyId, Period_Start_Date, GetPopCvgMembersSuccess, GetCvgMembersFailure);
                    }
                }

                function GetPopCvgMembersSuccess(CvgMemList) {
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID%>").get_masterTableView();
                    if (CvgMemList.length > 0) {
                        if (CvgMemList[0].ErrMsg == "SUCCESS") {
                            rgCvgMembers.set_virtualItemCount(CvgMemList[0].rows_count);
                            rgCvgMembers.set_dataSource(CvgMemList);
                            rgCvgMembers.dataBind();
                            rgCvgMembers_OnGridCreated($find("<%= rgCvgMembers.ClientID %>"), '');
                            $telerik.findElement(document, "lblCvgTotAmt").innerHTML = "0.00";
                        }
                        else {
                            alert(CvgMemList[0].ErrMsg);
                            $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                            CurrentUpdatedControl = "";
                            return false;
                        }
                    }
                    else {
                        BindEmptyCvgGrid();
                    }
                    rgCvgMembers.clearSelectedItems();
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    $find("<%=rwCvgMembers.ClientID%>").show();
                }


                var totalCvgAmt = "0.00";
                function rwCvgMembers_OnClientBeforeClose(sender, args) {
                    var rgCvgMembers = $find("<%=rgCvgMembers.ClientID %>");
                    var rec_count = 0;
                    var dataItem = rgCvgMembers.get_masterTableView().get_dataItems().length;
                    if (document.getElementById("<%=hfView.ClientID%>").value != "View") {
                        if (dataItem > 0) {
                            if (rgCvgMembers.get_batchEditingManager().hasChanges(rgCvgMembers.get_masterTableView()) == true) {
                                if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                    $find("<%= rwCvgMembers.ClientID %>").show();
                                    args.set_cancel(true);
                                }
                            }
                            else {
                                for (var itemIndex = 0; itemIndex < dataItem; itemIndex++) {
                                    if (rgCvgMembers.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("CvgMemId") == null) {
                                        rec_count++;
                                    }
                                }
                                if (rec_count > 0) {
                                    if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                        $find("<%= rwCvgMembers.ClientID%>").show();
                                        args.set_cancel(true);
                                    }
                                }
                                else {
                                    totalCvgAmt = $telerik.findElement(document, "lblCvgTotAmt").innerHTML;
                                    if ($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow() == null) {
                                        $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                                        setTimeout(function () {
                                            $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").focus();
                                            if ($telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").get_value() != totalCvgAmt) {
                                                $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").set_value(totalCvgAmt);
                                                $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                            }
                                        }, 300);
                                    }
                                    else {
                                        setTimeout(function () {
                                            $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").focus();
                                            if ($telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").get_value() != totalCvgAmt) {
                                                $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").set_value(totalCvgAmt);
                                                $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                            }
                                        }, 300);
                                    }
                                }

                            }
                        }
                        else {
                            totalCvgAmt = $telerik.findElement(document, "lblCvgTotAmt").innerHTML;
                            if ($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow() == null) {
                                $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
                                setTimeout(function () {
                                    $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").focus();
                                    if ($telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").get_value() != totalCvgAmt) {
                                        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").set_value(totalCvgAmt);
                                        $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                    }
                                }, 300);
                            }
                            else {
                                setTimeout(function () {
                                    $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").focus();
                                    if ($telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").get_value() != totalCvgAmt) {
                                        $telerik.findControl($find("rgMemoDetails").get_batchEditingManager().get_currentlyEditedRow(), "rntbBilAmt").set_value(totalCvgAmt);
                                        $find("<%= rgMemoDetails.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);
                                    }
                                }, 300);
                            }
                        }
                    }
                    else {
                        return false;
                    }
                }

                function rbPrint_OnClientClicking(sender, args) {                   
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                    else {
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value != "") {
                            if (confirm("Are you sure want to Print this Memo?")) {
                                if (CurrentUpdatedControl == "") {
                                    CurrentUpdatedControl = "<%= tblDebitMemo.ClientID%>";
                                    $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                                }
                                param = "+P_BIL_HDR_ID=" + document.getElementById("<%= hfBillHdrId.ClientID %>").value + "+P_SHOW_RATE_BREAKUP=N+P_CR_DB=DB";
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunDebitMemoReport(param, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {

                                                wsBackStage.GetReportFileName("cr_db_memo", "PDF", param, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("cr_db_memo", "PDF", param, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunDebitMemoReport(param, RunReportSuccess, RunReportFailure);
                                    }
                                }

                            }
                        }
                        else {
                            alert("Please select Bill");
                            args.set_cancel(true);
                        }
                    }
                }

                function GetBilTypId_Failure(result) {
                    $find('<%= ralpDebitMemo.ClientID %>').hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%= ralpDebitMemo.ClientID %>').hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        $find("<%= rbFile.ClientID %>").click();
                    }
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpDebitMemo.ClientID %>').hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(retval.get_message());
                }

                function rbCancel_OnClientClicking(sender, args) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("hfSaveChanges").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                    else {
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            args.set_cancel(true);
                        }
                        else if (document.getElementById("<%= hfBillHdrId.ClientID %>").value != "") {
                            PageMethods.GetCancelMemoDetails(document.getElementById("<%= hfBillHdrId.ClientID %>").value, GetCancelMemoDetailsSuccess, GetCancelMemoDetailsFailure);
                        }
                    }
                }

                function GetCancelMemoDetailsSuccess(returnvalue) {
                    if (returnvalue.split("|")[0] == "SUCCESS") {
                        if (returnvalue.split("|")[1] == "FALSE") {
                            alert("Memo Can Not Be Cancelled/Voided");
                            return false;
                        }
                        else if ($telerik.findControl(document, "rtbReason").get_value() == "") {
                            alert("Cancel/Void Reason Should Be Entered");
                            $telerik.findControl(document, "rtbReason").focus();
                            return false;
                        }
                        else {
                            if (confirm("Are you sure want to cancel this Memo?") == true) {
                                imgBtnSave_OnClientClick("imgBtnSave", "CANCEL");
                            }
                        }
                    }
                    else {
                        alert(returnvalue.split("|")[0]);
                    }
                }

                function GetCancelMemoDetailsFailure(returnvalue) {
                    alert(returnvalue.get_message());
                }

                function Bill_hdrs_Cancel_Success(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%=hfBillHdrId.ClientID %>").value = result.split("|")[1];
                        document.getElementById("<%= hfRcdExists.ClientID %>").value = result.split("|")[1];
                        PageMethods.GetCancel(document.getElementById("<%= hfBillHdrId.ClientID %>").value, GetCancelSuccess, GetCancelFailure);
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                }

                function GetCancelSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%=rtbbill_Status.ClientID %>").value = result.split("|")[1];
                        $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        alert("Debit Memo Cancelled successfully");
                        BindBillHdrs();
                    }
                    else {
                        alert(result.split("|")[0]);
                    }
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                }

                function GetCancelFailure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }

                function ibCancelChanges_OnClientClick(sender) {
                    var rgCvgMembers = $find("<%=rgCvgMembers.ClientID %>");
                    var rec_count = 0;
                    var dataItem = rgCvgMembers.get_masterTableView().get_dataItems().length;
                    if (dataItem > 0) {
                        if (rgCvgMembers.get_batchEditingManager().hasChanges(rgCvgMembers.get_masterTableView()) == true) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                $find("<%= rwCvgMembers.ClientID %>").show();
                                return false;
                            }
                            else {
                                DeleteNegativeIndexItem(rgCvgMembers);
                                var rlbCvgMembers = $find("<%= rlbCvgMembers.ClientID %>").get_items();
                                rlbCvgMembers.clear();
                                BindCvgGrid();
                                return false;
                            }
                        }
                        else {
                            for (var itemIndex = 0; itemIndex < dataItem; itemIndex++) {
                                if (rgCvgMembers.get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("CvgMemId") == null) {
                                    rec_count++;
                                }
                            }
                            if (rec_count > 0) {
                                if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                    $find("<%= rwCvgMembers.ClientID%>").show();
                                    return false;
                                }
                                else {
                                    BindCvgGrid();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rgCvgMembers_OnBatchEditOpening(sender, args) {
                    if (args.get_columnUniqueName() == "SmokerFlag") {
                        if (sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1].getDataKeyValue("CvgMemId") == null) {
                            args.set_cancel(true);
                        }
                    }
                }

                function rgCvgMembers_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() == "Amount") {
                        if (AmtChgFlag == "N") {
                            AmtChgFlag = "Y";
                        }
                        rntbamount = $telerik.findElement(args.get_cell(), "rntbamount");

                        if ($find(rntbamount.id).get_value() == "") {
                            $find(rntbamount.id).set_value("0");
                        }
                    }

                }

                var batchCurrentEditRow;
                function rgCvgMembers_OnBatchEditClosed(sender, args) {
                    batchCurrentEditRow = $find("<%= rgCvgMembers.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
                    if (args.get_columnUniqueName() == "Amount") {
                        AmtChgFlag = "Y";
                        var CvgAmt = 0.00;
                        var rgCvgMembers = $find("<%=rgCvgMembers.ClientID %>");
                        if (AmtChgFlag == "Y") {
                            if (rgCvgMembers != null) {
                                if (rgCvgMembers.get_masterTableView().get_dataItems().length != 0) {
                                    for (var i = 0; i < rgCvgMembers.get_masterTableView().get_dataItems().length; i++) {
                                        var row = rgCvgMembers.get_masterTableView().get_dataItems()[i];
                                        var CvgMemId_Cell = row.get_cell("CvgMemId");
                                        var CvgMemId_CellValue = rgCvgMembers.get_batchEditingManager().getCellValue(CvgMemId_Cell);
                                        if (CvgMemId_CellValue == null) {
                                            var amount_Cell = row.get_cell("Amount");
                                            var amount_CellValue = rgCvgMembers.get_batchEditingManager().getCellValue(amount_Cell);
                                            if (amount_CellValue == "")
                                                CvgAmt = parseFloat(CvgAmt) + 0;
                                            else
                                                CvgAmt = parseFloat(CvgAmt) + parseFloat(numberFormat(amount_CellValue));
                                        }
                                    }
                                    $telerik.findElement(document, "lblCvgTotAmt").innerHTML = CvgAmt.toFixed(2);
                                    AmtChgFlag = "N";
                                }
                            }
                        }
                    }
                }

                function rntbamount_OnBlur(sender, args) {
                    var CvgAmt = 0.00;
                    if (sender.get_value() == "") {
                        sender.set_value(0);
                    }
                    var rgCvgMembers = $find("<%=rgCvgMembers.ClientID %>");
                    if (AmtChgFlag == "Y") {
                        if (rgCvgMembers != null) {
                            if (rgCvgMembers.get_masterTableView().get_dataItems().length != 0) {
                                for (var i = 0; i < rgCvgMembers.get_masterTableView().get_dataItems().length; i++) {
                                    var row = rgCvgMembers.get_masterTableView().get_dataItems()[i];
                                    var CvgMemId_Cell = row.get_cell("CvgMemId");
                                    var CvgMemId_CellValue = rgCvgMembers.get_batchEditingManager().getCellValue(CvgMemId_Cell);
                                    if (CvgMemId_CellValue == null) {
                                        var amount_Cell = row.get_cell("Amount");
                                        var amount_CellValue = rgCvgMembers.get_batchEditingManager().getCellValue(amount_Cell);

                                        if (i == 0) {
                                            if (sender.get_value() == "")
                                                CvgAmt = parseFloat(CvgAmt) + 0;
                                            else
                                                CvgAmt = parseFloat(CvgAmt) + parseFloat(numberFormat(amount_CellValue));
                                        }
                                        else {
                                            if (amount_CellValue == "")
                                                CvgAmt = parseFloat(CvgAmt) + 0;
                                            else
                                                CvgAmt = parseFloat(CvgAmt) + parseFloat(numberFormat(amount_CellValue));
                                        }
                                    }

                                }
                                $telerik.findElement(document, "lblCvgTotAmt").innerHTML = CvgAmt.toFixed(2);
                            }
                        }
                    }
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

                function Formxml(CvgMemId, FirstName, LastName, BirthDate, Relationship, Amount, Ageasof, Age, Smoker, PtyId, Mode) {
                    if (Ageasof != "")
                        var Ageasof = new Date(Ageasof).format("dd-MMM-yy");
                    if (BirthDate != "")
                        var BirthDate = new Date(BirthDate).format("dd-MMM-yy");
                    CvgXml = CvgXml + "<CvgMember><CvgMemId>" + CvgMemId + "</CvgMemId>";
                    CvgXml = CvgXml + "<FirstName>" + FirstName + "</FirstName>";
                    CvgXml = CvgXml + "<LastName>" + LastName + "</LastName>";
                    CvgXml = CvgXml + "<BirthDate>" + BirthDate + "</BirthDate>";
                    CvgXml = CvgXml + "<Relationship>" + Relationship + "</Relationship>";
                    CvgXml = CvgXml + "<Amount>" + parseFloat(numberFormat( Amount)) + "</Amount>";
                    CvgXml = CvgXml + "<AgeAsOf>" + Ageasof + "</AgeAsOf>";
                    CvgXml = CvgXml + "<Age>" + Age + "</Age>";
                    CvgXml = CvgXml + "<Smoker>" + Smoker + "</Smoker>";
                    CvgXml = CvgXml + "<PtyId>" + PtyId + "</PtyId>";
                    CvgXml = CvgXml + "<Mode>" + Mode + "</Mode></CvgMember>";
                }

                var l_years = "", l_mmdd = "", next_dob = "";
                function rgCvgMembers_OnBatchEditCellValueChanged(sender, args) {
                    if (sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1].getDataKeyValue("CvgMemId") != null) {
                        if (args.get_columnUniqueName() == "Amount" || args.get_columnUniqueName() == "AgeDetDate" || args.get_columnUniqueName() == "Age" || args.get_columnUniqueName() == "SmokerFlag") {
                            var dataItem = args.get_row().control;
                            var CvgMemId = dataItem.getDataKeyValue("CvgMemId");
                            var old_Amount = dataItem.getDataKeyValue("Amount");
                            var old_AgeAsOf = new Date(dataItem.getDataKeyValue("AgeDetDate")).format("MM-dd-yyyy");
                            var old_Age = dataItem.getDataKeyValue("Age");
                            var old_Smoker_flag = dataItem.getDataKeyValue("SmokerFlag");
                            var SmokerFlag;
                            if (args.get_columnUniqueName() == "Amount") {
                                var Amount = args.get_editorValue();
                                var AgeDetDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AgeDetDate"));
                                var Age = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Age"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "SmokerFlag")) == true) {
                                    SmokerFlag = "Y";
                                }
                                else {
                                    SmokerFlag = "N";
                                }
                            }
                            else if (args.get_columnUniqueName() == "AgeDetDate") {
                                var AgeDetDate = args.get_editorValue();
                                var dob = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "BirthDate"));
                                var Amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Amount"));
                                var Age = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Age"));
                                var month = new Date(AgeDetDate).format("MM");
                                var year = new Date(AgeDetDate).format("yyyy");
                                var date = new Date(AgeDetDate).format("dd");
                                var birthyear = new Date(dob).format("yyyy");
                                var birthdate = new Date(dob).format("dd");
                                var birthmonth = new Date(dob).format("MM");

                                l_years = year - birthyear;
                                l_mmdd = new Date(dob).format("MMdd");
                                if (year % 4 != 0 && l_mmdd == "0229") {
                                    l_mmdd = new Date(birthmonth + "-" + (parseInt(birthdate) - 1) + "-" + birthyear).format("MMdd");
                                }

                                next_dob = new Date(year, birthmonth - 1, birthdate).format("MM-dd-yyyy")

                                if (AgeDetDate < next_dob) {
                                    l_years = l_years - 1;
                                }
                                $telerik.findControl(document, "rntbAge").set_value(l_years);

                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "SmokerFlag")) == true) {
                                    SmokerFlag = "Y";
                                }
                                else {
                                    SmokerFlag = "N";
                                }
                            }
                            else if (args.get_columnUniqueName() == "Age") {
                                var Age = args.get_editorValue();
                                var Amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Amount"));
                                var AgeDetDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AgeDetDate"));
                                if (sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "SmokerFlag")) == true) {
                                    SmokerFlag = "Y";
                                }
                                else {
                                    SmokerFlag = "N";
                                }
                            }
                            else {
                                if (args.get_editorValue() == true) {
                                    SmokerFlag = "Y";
                                }
                                else {
                                    SmokerFlag = "N";
                                }
                                var Amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Amount"));
                                var AgeDetDate = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "AgeDetDate"));
                                var Age = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Age"));
                            }

                            var rlbCvgMembers = $find("<%= rlbCvgMembers.ClientID %>");
                            var matchItem = rlbCvgMembers.findItemByValue(CvgMemId);

                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(Amount + "|" + AgeDetDate + "|" + Age + "|" + SmokerFlag);
                                item.set_value(CvgMemId);
                                rlbCvgMembers.trackChanges();
                                rlbCvgMembers.get_items().add(item);
                                rlbCvgMembers.commitChanges();
                            }
                            else {
                                if (Amount != old_Amount || AgeDetDate != old_AgeAsOf || Age != old_Age || SmokerFlag != old_Smoker_flag) {
                                    matchItem.set_text(Amount + "|" + AgeDetDate + "|" + Age + "|" + SmokerFlag);
                                }
                                else {
                                    rlbCvgMembers.trackChanges();
                                    rlbCvgMembers.get_items().remove(matchItem);
                                    rlbCvgMembers.commitChanges();
                                }
                            }
                        }
                    }
                    else if (sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1].getDataKeyValue("CvgMemId") == null) {
                        if (args.get_columnUniqueName() == "AgeDetDate") {
                            var AgeDetDate = args.get_editorValue();
                            var Amount = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Amount"));
                            var Age = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "Age"));
                            var dob = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(dataItem, "BirthDate"));
                            var month = new Date(AgeDetDate).format("MM");
                            var year = new Date(AgeDetDate).format("yyyy");
                            var date = new Date(AgeDetDate).format("dd");
                            var birthyear = new Date(dob).format("yyyy");
                            var birthdate = new Date(dob).format("dd");
                            var birthmonth = new Date(dob).format("MM");

                            l_years = year - birthyear;
                            l_mmdd = new Date(dob).format("MMdd");
                            if (year % 4 != 0 && l_mmdd == "0229") {
                                l_mmdd = new Date(birthmonth + "-" + (parseInt(birthdate) - 1) + "-" + birthyear).format("MMdd");
                            }

                            next_dob = new Date(year, birthmonth - 1, birthdate).format("MM-dd-yyyy")

                            if (AgeDetDate < next_dob) {
                                l_years = l_years - 1;
                            }
                            $telerik.findControl(document, "rntbAge").set_value(l_years);
                        }
                    }
                }

                function NewRecordFormXml() {
                    var masterTableView = $find("<%= rgCvgMembers.ClientID %>").get_masterTableView();
                    var dataItemCount = masterTableView.get_dataItems().length;
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>");
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if ($find("<%=rgCvgMembers.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("CvgMemId") == null) {
                            var CvgMemId, Amount, AgeDetDate, Age, SmokerFlag, FirstName, LastName, Relationship, BirthDate, PtyId, Amount_cell, AgeDetDate_cell, Age_cell, SmokerFlag_cell, FirstName_cell, LastName_cell, Relationship_cell, BirthDate_cell, PtyId_cell;
                            FirstName_cell = dataItem.get_cell("FirstName");
                            FirstName = rgCvgMembers.get_batchEditingManager().getCellValue(FirstName_cell);
                            LastName_cell = dataItem.get_cell("LastName");
                            LastName = rgCvgMembers.get_batchEditingManager().getCellValue(LastName_cell);
                            Relationship_cell = dataItem.get_cell("Relationship");
                            Relationship = rgCvgMembers.get_batchEditingManager().getCellValue(Relationship_cell);
                            BirthDate_cell = dataItem.get_cell("BirthDate");
                            BirthDate = rgCvgMembers.get_batchEditingManager().getCellValue(BirthDate_cell);
                            Amount_cell = dataItem.get_cell("Amount");
                            Amount = rgCvgMembers.get_batchEditingManager().getCellValue(Amount_cell);
                            AgeDetDate_cell = dataItem.get_cell("AgeDetDate");
                            AgeDetDate = rgCvgMembers.get_batchEditingManager().getCellValue(AgeDetDate_cell);
                            Age_cell = dataItem.get_cell("Age");
                            Age = rgCvgMembers.get_batchEditingManager().getCellValue(Age_cell);
                            SmokerFlag_cell = dataItem.get_cell("SmokerFlag");
                            if (rgCvgMembers.get_batchEditingManager().getCellValue(SmokerFlag_cell) == true) {
                                SmokerFlag = "Y";
                            }
                            else {
                                SmokerFlag = "N";
                            }
                            PtyId_cell = dataItem.get_cell("PtyId");
                            PtyId = rgCvgMembers.get_batchEditingManager().getCellValue(PtyId_cell);
                            Formxml(CvgMemId, FirstName, LastName, BirthDate, Relationship, Amount, AgeDetDate, Age, SmokerFlag, PtyId, "INSERT");
                        }
                    }
                }

                function ibSaveChanges_OnClientClick(sender) {
                    CvgXml = "";
                    var rgCvgMembers = $find("<%= rgCvgMembers.ClientID %>");
                    if (rgCvgMembers.get_masterTableView().get_dataItems().length > 0) {
                        if (document.getElementById("<%= hfBilDtlId.ClientID%>").value != "") {
                            var rec_count = 0;
                            var dataItem = rgCvgMembers.get_masterTableView().get_dataItems().length;
                            for (var itemIndex = 0; itemIndex < dataItem; itemIndex++) {
                                if ($find("<%=rgCvgMembers.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("CvgMemId") != null) {
                                    rec_count++;
                                }
                            }
                            if (rec_count > 0) {
                                var rgCvgMembers = rgCvgMembers.get_batchEditingManager().hasChanges(rgCvgMembers.get_masterTableView());
                                if (rgCvgMembers == true) {
                                    var rlbCvgMembers = $find("<%= rlbCvgMembers.ClientID %>");
                                    var listBoxItemCount = rlbCvgMembers.get_items().get_count();
                                    if (listBoxItemCount > 0) {
                                        for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                                            var item = rlbCvgMembers.getItem(listItemIndex);
                                            Formxml(item.get_value(), "", "", "", "", item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], item.get_text().split("|")[3], "", "UPDATE");
                                        }
                                    }

                                }
                            }
                            NewRecordFormXml();
                            if (CvgXml != "") {
                                CvgXml = "<PopMembers>" + CvgXml + "</PopMembers>";
                                var BilDtlId = document.getElementById("<%= hfBilDtlId.ClientID%>").value;
                                if (CurrentUpdatedControl == "") {
                                    CurrentUpdatedControl = "<%= tblmember.ClientID%>";
                                    $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                                }
                                PageMethods.Manage_Bill_Dtl_Cvg_Mem(CvgXml, BilDtlId, "", Manage_Bill_Dtl_Cvg_Mem_Success, Manage_Bill_Dtl_Cvg_Mem_Failure);
                            }
                            else {
                                alert("No changes to save");
                                return false;
                            }
                        }
                    }
                    return false;
                }

                function Manage_Bill_Dtl_Cvg_Mem_Success(result) {
                    if (result[0] == "SUCCESS") {
                        $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        BindCvgGrid();
                        return false;
                    }
                    else if (result[0] == "ERROR") {
                        $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        alert(result[1]);
                        return false;
                    }
                    $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                }

                function rbApprove_OnClientClicking(sender, args) {
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                    }
                    if (document.getElementById("hfSaveChanges").value == "yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                    else {

                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            args.set_cancel(true);
                        }

                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value != "") {
                            PageMethods.GetBilCanApprove(document.getElementById("<%= hfBillHdrId.ClientID %>").value, GetBilCanApproveSuccess, GetBilCanApproveDetailsFailure);
                        }
                    }
                }

                function GetBilCanApproveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == "FALSE") {
                            alert("Memo Can Not Be Authorised");
                            return false;
                        }
                        else {
                            if (confirm("Are you sure want to  Approve this Memo?")) {
                                if (CurrentUpdatedControl == "") {
                                    CurrentUpdatedControl = "<%= tblmember.ClientID%>";
                                    $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                                }
                                PageMethods.Bill_Status_insert(document.getElementById("<%= hfBillHdrId.ClientID %>").value, Bill_Status_insert_Success, Bill_Status_insert_Failure);
                            }
                        }
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                        return false;
                    }
                }


                function GetBilCanApproveDetailsFailure(result) {
                    $find("<%= ralpDebitMemo.ClientID %>").show(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }

                function Bill_Status_insert_Success(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        $telerik.findControl(document, "rtbbill_Status").set_value(retval.split("|")[1]);
                        $find("<%= ralpDebitMemo.ClientID %>").hide(CurrentUpdatedControl);
                        CurrentUpdatedControl = "";
                        alert("Debit Memo Approved successfully");
                        BindBillHdrs();
                    }
                    else {
                        if (retval.split("|")[0] == "ERROR") {
                            $find('<%= ralpDebitMemo.ClientID %>').hide(CurrentUpdatedControl);
                            CurrentUpdatedControl = "";
                            alert(retval.split("|")[1]);
                            return false;
                        }
                    }
                }
                function Bill_Status_insert_Failure(result) {
                    $find('<%= ralpDebitMemo.ClientID %>').hide(CurrentUpdatedControl);
                    CurrentUpdatedControl = "";
                    alert(result.get_message());
                }

                function imgNextPrevRec_OnClientClick(sender, imgName) {
                    var sortOrder = document.getElementById("<%= hfSortOrder.ClientID%>").value;
                    if (imgName == "NEXT" && billStatID != StatusTyp) {
                        sortOrder = parseInt(sortOrder) - 1;
                    } 
                    if ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                        if ($find("<%=rgMemoDetails.ClientID %>").get_batchEditingManager().hasChanges($find("<%=rgMemoDetails.ClientID %>").get_masterTableView()) == true || ($find("<%=rgMemoDetails.ClientID %>").get_masterTableView().get_dataItems()[0].get_itemIndexHierarchical() < 0)) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        if (document.getElementById("<%= hfBillHdrId.ClientID %>").value == "") {
                            alert("Please select Bill");
                            return false;
                        }
                        else {
                            PageMethods.GetNextPrevPrecert(imgName, filtercond.toList(), StatusTyp, document.getElementById("<%= hfBillHdrId.ClientID %>").value, sortOrder, GetNextPrevPrecertSuccess, GetNextPrevPrecertFailure);
                        }
                    }
                    else {
                        PageMethods.GetNextPrevPrecert(imgName, filtercond.toList(), StatusTyp, document.getElementById("<%= hfBillHdrId.ClientID %>").value, sortOrder, GetNextPrevPrecertSuccess, GetNextPrevPrecertFailure);
                    }
                    return false;
                }

                function tblBillHdrs_onkeydown(eve) {
                    if (eve.keyCode == 121) {
                        $telerik.findElement(document, "imgBtnSave").focus();
                        setTimeout(function () {
                            imgBtnSave_OnClientClick('', 'Save');
                        }, 300);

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
        <table id="tblDebitMemo" runat="server" width="100%">
            <tr>
                <td>
                    <uc:ucDebitMemo ID="DebitMemo" runat="server" />
                    <uc:ucHotKeys ID="ucHotKeys" runat="server" />
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblBillHdrs" runat="server" onkeydown="tblBillHdrs_onkeydown(event);">
                        <tr>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgPrevRec" runat="server" ImageUrl="~/Picture/PreviousRecord.png"
                                                Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Previous Record"
                                                OnClientClick="return imgNextPrevRec_OnClientClick(this,'PREV');" />
                                            <asp:ImageButton ID="imgNextRec" runat="server" ImageUrl="~/Picture/NextRecord.png"
                                                Style="vertical-align: middle;" Width="15px" Height="15px" ToolTip="Next Record"
                                                OnClientClick="return imgNextPrevRec_OnClientClick(this,'NEXT');" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgInsert" runat="server" CommandName="InitInsert" Height="20px"
                                                Width="20px" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add New Details" OnClientClick="return imgInsert_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:ImageButton ID="imgBtnDel" runat="server" CommandName="Delete" ToolTip="Delete"
                                                Style="display: none" ImageUrl="~/Picture/Delete.gif" OnClientClick="return imgBtnSave_OnClientClick(this,'Delete');" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td>
                                <table>
                                    <tr>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblDB" runat="server" Text="DB Memo " Width="80px"></asp:Label>
                                        </td>
                                        <td width="130px" valign="top">
                                            <telerik:RadTextBox ID="rtbmemonum" runat="server" Width="120px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                SkinID="NoBold" TabIndex="1">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="60px" valign="top">
                                            <asp:Label ID="lblDate" runat="server" Text="GL Date" Width="60px">
                                            </asp:Label>
                                        </td>
                                        <td width="125px" valign="top">
                                            <telerik:RadDatePicker ID="rdpGlDate" runat="server" Width="100px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" SkinID="NoBold">
                                                <DateInput ID="digldate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblStartDate" runat="server" Text="DB Start Date" Width="90px"></asp:Label>
                                        </td>
                                        <td width="120px" valign="top">
                                            <telerik:RadDatePicker ID="rdpStartDate" runat="server" Width="100px" SkinID="NoBold"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                <DateInput ID="diStartDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3">
                                                    <ClientEvents OnValueChanged="rdpStartDate_OnValueChanged" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblBillStartDate" runat="server" Text="*" ForeColor="red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvStartDate" runat="server" Display="Dynamic" ControlToValidate="rdpStartDate"
                                                Font-Size="Small" ErrorMessage="Please select DB Start Date" ForeColor="red"
                                                ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td width="60px" valign="top">
                                            <asp:Label ID="lblEndDate" runat="server" Text="DB End Date" Width="80px"></asp:Label>
                                        </td>
                                        <td width="130px" valign="top">
                                            <telerik:RadDatePicker ID="rdpEndDate" runat="server" Width="100px" SkinID="NoBold"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                <DateInput ID="diEndDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblBillEndDate" runat="server" Text="*" ForeColor="red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvEndDate" runat="server" Display="Dynamic" ControlToValidate="rdpEndDate"
                                                Font-Size="Small" ErrorMessage="Please select DB End Date" ForeColor="red" ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblStatusCode" runat="server" Text="Status" Width="80px">
                                            </asp:Label>
                                        </td>
                                        <td width="130px" valign="top">
                                            <telerik:RadTextBox ID="rtbbill_Status" runat="server" Width="120px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                SkinID="NoBold" TabIndex="5">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="60px" valign="top">
                                            <asp:Label ID="lblLocation" runat="server" Text="Location" Width="60px"></asp:Label>
                                        </td>
                                        <td width="170px" valign="top">
                                            <telerik:RadComboBox ID="rcbLocation" runat="server" Height="200px" DropDownWidth="450px"
                                                OnClientItemsRequesting="rcbLocation_OnClientItemsRequesting" OnClientDropDownClosed="rcbLocation_OnClientDropDownClosed"
                                                OnClientItemsRequested="rcbLocation_OnClientItemsRequested" EnableLoadOnDemand="true"
                                                MarkFirstMatch="true" Filter="StartsWith" AutoPostBack="false" OnClientSelectedIndexChanged="rcbLocation_OnClientSelectedIndexChanged"
                                                OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                HighlightTemplatedItems="true" SkinID="NoBold" TabIndex="6">
                                                <WebServiceSettings Method="getLocations" Path="DebitMemo.aspx">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 70px;">
                                                                <asp:Label ID="lblrepLocCode" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 120px;">
                                                                <asp:Label ID="lblGroup_Num" runat="server" Text="Location"></asp:Label>
                                                            </td>
                                                            <td align="left">
                                                                <asp:Label ID="lbldesCRIption" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>        
                                                                            <table>
                                                                                 <tr>
                                                                                  <td align="left" style="width: 70px;" >
                                                                                        #= Attributes.GrpNum #     
                                                                                    </td>
                                                                                    <td align="left" style="width: 120px;">
                                                                                        #= Text #
                                                                                    </td>                                                                                    
                                                                                    <td align="left">
                                                                                        #= Attributes.Descriptions #     
                                                                                    </td>
                                                                                 
                                                                                </tr>
                                                                         </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblRepLoc" runat="server" Text="*" ForeColor="red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvLocation" runat="server" Display="Dynamic" ControlToValidate="rcbLocation"
                                                Font-Size="Small" ErrorMessage="Please select Location" ForeColor="red" ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td width="45px" valign="top">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group" Width="45px"></asp:Label>
                                        </td>
                                        <td width="120px" valign="top">
                                            <telerik:RadTextBox ID="rtbGrpNumber" runat="server" Width="100px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                SkinID="NoBold" TabIndex="7">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblgrp" runat="server" Text="*" ForeColor="red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvgrpnum" runat="server" Display="Dynamic" ControlToValidate="rtbGrpNumber"
                                                Font-Size="Small" ErrorMessage="Please select Group" ForeColor="red" ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblStmtDate" runat="server" Text="Stmt Date" Width="70px"></asp:Label>
                                        </td>
                                        <td width="110px" valign="top">
                                            <telerik:RadDatePicker ID="rdpbilldate" runat="server" Width="100px" SkinID="NoBold"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                                <DateInput ID="distmtdate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="8">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblSmt" runat="server" Text="*" ForeColor="red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvStmtDate" runat="server" Display="Dynamic" ControlToValidate="rdpbilldate"
                                                Font-Size="Small" ErrorMessage="Please select Stmt Date" ForeColor="red" ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblDescription" runat="server" Text="Description" Width="80px"></asp:Label>
                                        </td>
                                        <td width="540px" valign="top">
                                            <telerik:RadTextBox ID="rtbBillDescription" runat="server" TextMode="MultiLine" Width="520px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Style="text-transform: uppercase"
                                                MaxLength="255" SkinID="NoBold" TabIndex="9">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lbldesc" runat="server" Text="*" ForeColor="red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvDesc" runat="server" Display="Dynamic" ControlToValidate="rtbBillDescription"
                                                Font-Size="Small" ErrorMessage="<br/>Please enter Description" ForeColor="red"
                                                ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                        <td>
                                            <telerik:RadButton ID="rbCopyBill" runat="server" Text="Copy Bill" ToolTip="Copy Bill"
                                                UseSubmitBehavior="false" AutoPostBack="false" OnClientClicking="rbCopyBill_OnClientClicking"
                                                Width="90px" Style="text-align: center;">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblMemo" runat="server" Text="Memo" Width="80px"></asp:Label>
                                        </td>
                                        <td width="530px" valign="top">
                                            <telerik:RadTextBox ID="rtbMemo" runat="server" TextMode="MultiLine" Width="520px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Style="text-transform: uppercase"
                                                MaxLength="255" SkinID="NoBold" TabIndex="10">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblMemoErr" runat="server" Text="*" ForeColor="red"></asp:Label>
                                            <asp:RequiredFieldValidator ID="rfvMemo" runat="server" Display="Dynamic" ControlToValidate="rtbMemo"
                                                Font-Size="Small" ErrorMessage="<br/>Please enter Memo" ForeColor="red" ValidationGroup="VgDebitMemo">
                                            </asp:RequiredFieldValidator>
                                        </td>
                                      </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="80px" valign="top">
                                            <asp:Label ID="lblVoidReason" runat="server" Text="Void Reason" Width="80px"></asp:Label>
                                        </td>
                                        <td width="530px" valign="top">
                                            <telerik:RadTextBox ID="rtbReason" runat="server" TextMode="MultiLine" Width="520px"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Style="text-transform: uppercase"
                                                MaxLength="255" SkinID="NoBold" TabIndex="11">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="middle" style="padding-left: 6px;">
                                            <asp:ImageButton ID="imgBtnSave" runat="server" CommandName="Update" ToolTip="Save"
                                                OnClientClick="return imgBtnSave_OnClientClick(this,'Save');" Style="display: none;"
                                                ValidationGroup="VgDebitMemo" ImageUrl="~/Picture/Update.gif" TabIndex="12" />
                                            <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                Style="display: none;" ImageUrl="~/Picture/Cancel.gif" TabIndex="13" OnClientClick="return imgBtnCancel_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table runat="server" style="table-layout: fixed;" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgMemoDetails" runat="server" AllowSorting="True" GroupPanelPosition="Top"
                                    onkeyDown="return rgMemoDetails_onkeyDown(this,event);" ResolvedRenderMode="Classic"
                                    AllowFilteringByColumn="true" PageSize="100" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                                    <GroupingSettings CaseSensitive="true" />
                                    <ValidationSettings ValidationGroup="vgMemoDetails" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <ClientEvents OnGridCreated="rgMemoDetails_OnGridCreated" OnCommand="rgMemoDetails_OnCommand"
                                            OnBatchEditOpened="rgMemoDetails_OnBatchEditOpened" OnBatchEditCellValueChanged="rgMemoDetails_OnBatchEditCellValueChanged"
                                            OnBatchEditClosed="rgMemoDetails_OnBatchEditClosed" OnRowDataBound="rgMemoDetails_OnRowDataBound"
                                            OnBatchEditOpening="rgMemoDetails_OnBatchEditOpening" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" EditMode="Batch" CommandItemDisplay="Top"
                                        ShowFooter="true" AllowSorting="true" ClientDataKeyNames="prt_cvg_id,fee_typ_id,bil_hdr_id,bil_dtl_id,pln_num,pln_id,pty_num,prt_cvg_id,cvg_typ_code,fee_code,fee_typ_id,bil_amt,effective_date,termination_date,apply_per,pty_id,collect_clm_rsv_flag,claim_reserve_flag,bil_receivable_flag"
                                        AllowMultiColumnSorting="true" AllowPaging="true">
                                        <BatchEditingSettings EditType="Row" OpenEditingEvent="Click" />
                                        <CommandItemTemplate>
                                            <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return MemoDetails_insert(this);" ToolTip="Add Memo Detail" CommandName="InitInsert" />
                                                    </td>
                                                    <td style="width: 57px; white-space: nowrap">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Debit Memo Details"
                                                            OnClientClick="return MemoDetails_insert(this);" SkinID="NoBold"></asp:LinkButton>
                                                        <asp:Label ID="lblTitBillDtl" runat="server" Text="Debit Memo Details" SkinID="NoBold"
                                                            Style="display: none"></asp:Label>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibBilldtlSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                            ToolTip="Save Changes" OnClientClick="return ibBilldtlSaveChanges_OnClientClick(this);" />
                                                    </td>
                                                    <td style="width: 75px; white-space: nowrap">
                                                        <asp:LinkButton ID="lbBilldtlSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibBilldtlSaveChanges_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="BilldtlCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                            OnClientClick="return ibBilldtlCancelChanges_OnClientClick(this);" ToolTip="Cancel changes" />
                                                    </td>
                                                    <td align="left" style="white-space: nowrap">
                                                        <asp:LinkButton ID="lbBilldtlCancelChanges" runat="server" OnClientClick="return ibBilldtlCancelChanges_OnClientClick(this);"
                                                            Text="Cancel Changes">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="center" style="white-space: nowrap">
                                                        <asp:Label ID="lblMemodetailstotalamt" runat="server" Text="Total Detail Amount:"></asp:Label>
                                                        <asp:Label ID="lblmdtotalamt" runat="server"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lnkRptClearFilter_OnClientClick(this);">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lnkRptFilter_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 25px">
                                                        <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                            ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="pln_num" FilterControlAltText="Filter pln_num column"
                                                HeaderText="Plan Num" SortExpression="pln_num" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="pln_num" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPlnNum" runat="server" SkinID="NoBold" onkeyDown="return rcbPlnNum_onkeyDown(this,event);"
                                                        Width="120px" Filter="StartsWith" HighlightTemplatedItems="true" EmptyMessage=""
                                                        OnClientItemsRequesting="rcbPlnNum_OnClientItemsRequesting" DropDownWidth="650px"
                                                        OnClientDropDownClosed="rcbPlnNum_OnClientDropDownClosed" OnClientItemsRequested="rcbPlnNum_OnClientItemsRequested"
                                                        ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" AppendDataBoundItems="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="100">
                                                        <WebServiceSettings Method="GetPlanNum" Path="DebitMemo.aspx">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 120px;">
                                                                        <asp:Label ID="lblplan" runat="server" Text="Plan Num"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lbleffdate" runat="server" Text="Eff Date"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblTermdate" runat="server" Text="Term Date"></asp:Label>
                                                                    </td>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                           <table>
                                                                <tr>
                                                                    <td align="left" style="width: 120px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        #= Attributes.EffDate #
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        #= Attributes.TermDate #
                                                                    </td>
                                                                    <td align="left" >
                                                                        #= Attributes.Description #
                                                                    </td>
                                                                   
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblPlanNumber" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvPlnNum" runat="server" ControlToValidate="rcbPlnNum"
                                                        Font-Size="Small" Display="Dynamic" ErrorMessage="Please select Plan Num" ForeColor="Red"
                                                        ValidationGroup="ValidateMemoDetails"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=pln_num#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                    Width="125px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="125px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pln_id" FilterControlAltText="Filter pln_id column"
                                                HeaderText="" UniqueName="pln_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPlnId" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=pln_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pty_num" FilterControlAltText="Filter pty_num column"
                                                HeaderText="SSN" SortExpression="pty_num" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="pty_num" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbSSN" runat="server" SkinID="NoBold" MarkFirstMatch="true"
                                                        onkeyDown="return rcbSSN_onkeyDown(this,event);" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                        Width="125px" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed"
                                                        ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" DropDownWidth="730px" AppendDataBoundItems="true"
                                                        OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" OnClientKeyPressing="OnClientKeyPressing"
                                                        TabIndex="101" OnClientItemsRequested="rcbLocation_OnClientItemsRequested" OnClientDropDownOpening="rcbSSN_OnClientDropDownOpening">
                                                        <WebServiceSettings Method="SSN" Path="DebitMemo.aspx">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblMemberID" runat="server" Text="Member ID"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 150px;">
                                                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 150px;">
                                                                        <asp:Label ID="lblFirstname" runat="server" Text="FirstName"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblcvg" runat="server" Text="Coverage"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 50px;">
                                                                        <asp:Label ID="lblcobra" runat="server" Text="Cobra?"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblhire" runat="server" Text="Hire Date"></asp:Label>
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
                                                                        #= Attributes.MemberId #
                                                                    </td>
                                                                    <td align="left" style="width: 150px;">
                                                                        #= Attributes.Name #
                                                                    </td>
                                                                    <td align="left" style="width: 150px;">
                                                                        #= Attributes.FirstName #
                                                                    </td>
                                                                    <td align="left" style="width: 80px;">
                                                                        #= Attributes.Coverage #
                                                                    </td>
                                                                    <td align="center" style="width: 50px;">
                                                                        #= Attributes.Cobra #
                                                                    </td>
                                                                    <td align="center" style="width:100px;">
                                                                        #= Attributes.HireDate #
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=pty_num#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                    Width="130px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                                SortExpression="member_id" UniqueName="member_id" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" HeaderText="Member ID" FilterControlWidth="80px">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblMemberID" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=member_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="cvg_typ_code" FilterControlAltText="Filter cvg_typ_code column"
                                                SortExpression="cvg_typ_code" UniqueName="cvg_typ_code" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="true" HeaderText="Coverage" FilterControlWidth="80px">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblCvgTypCode" runat="server" SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=cvg_typ_code#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="True"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="prt_cvg_id" FilterControlAltText="Filter prt_cvg_id"
                                                HeaderText="" UniqueName="prt_cvg_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPrtcvgID" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=prt_cvg_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="pty_id" FilterControlAltText="Filter pty_id"
                                                HeaderText="" UniqueName="pty_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPtyId" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=pty_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="fee_code" FilterControlAltText="Filter fee_code column"
                                                HeaderText="Fee Type" SortExpression="fee_code" AutoPostBackOnFilter="true" FilterControlWidth="70%"
                                                UniqueName="fee_code" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbFeecode" runat="server" SkinID="NoBold" HighlightTemplatedItems="true"
                                                        Width="120px" OnClientItemsRequesting="rcbFeecode_OnClientItemsRequesting" EmptyMessage=""
                                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true"
                                                        onkeyDown="return rcbFeecode_onkeyDown(this,event);" DropDownWidth="700px" AppendDataBoundItems="true"
                                                        OnClientDropDownOpening="rcbFeecode_OnClientDropDownOpening" MarkFirstMatch="true"
                                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="102" OnClientDropDownClosed="rcbFeecode_OnClientDropDownClosed"
                                                        OnClientItemsRequested="rcbLocation_OnClientItemsRequested">
                                                        <WebServiceSettings Method="FeeType" Path="DebitMemo.aspx">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblcode" runat="server" Text="Code"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 250px;">
                                                                        <asp:Label ID="lblDescrip" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblRecv" runat="server" Text="Receivable?"></asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblCollect" runat="server" Text="Collect And Deposit?"></asp:Label>
                                                                    </td>
                                                                    <td align="left">
                                                                        <asp:Label ID="lblClaim" runat="server" Text="Claim Reserve?"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                     <table>
                                                                <tr>
                                                                    <td  align="left" style="width: 100px;">
                                                                        #= Text #
                                                                    </td>
                                                                    <td align="left" style="width: 250px;">
                                                                        #= Attributes.Description #
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        #= Attributes.Receivable #
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        #= Attributes.CollectAndDeposit #
                                                                    </td>
                                                                    <td align="left">
                                                                        #= Attributes.ClaimReserve #
                                                                            </td>
                                                                  
                                                                </tr>
                                                            </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblFee" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvFeeCode" runat="server" ControlToValidate="rcbFeecode"
                                                        Font-Size="Small" Display="Dynamic" ErrorMessage="Please select Fee Type" ForeColor="Red"
                                                        ValidationGroup="ValidateMemoDetails"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=fee_code#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="120px"
                                                    Wrap="true" />
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="fee_typ_id" FilterControlAltText="Filter fee_typ_id column"
                                                HeaderText="" UniqueName="fee_typ_id">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbfeetypId" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=fee_typ_id#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="apply_per" FilterControlAltText="Filter apply_per column"
                                                HeaderText="" UniqueName="apply_per">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbapply_per" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=apply_per#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="bil_amt" FilterControlAltText="Filter bil_amt column"
                                                HeaderText="Amount" SortExpression="bil_amt" UniqueName="bil_amt" AllowFiltering="true"
                                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                                Aggregate="Sum" FooterAggregateFormatString="{0:n2}" DataType="System.Decimal">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbBilAmt" runat="server" SkinID="NoBold" onkeyDown="return rntbBilAmt_onkeyDown(this,event);"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" EnabledStyle-HorizontalAlign="Right"
                                                        ClientEvents-OnBlur="rntbBilAmt_OnBlur" Width="110px" TabIndex="103" MaxLength="9"
                                                        IncrementSettings-InterceptMouseWheel="false">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:RangeValidator ID="rvAmount" runat="server" MinimumValue="-999999.99" MaximumValue="999999.99"
                                                        ControlToValidate="rntbBilAmt" ValidationGroup="ValidateMemoDetails" ForeColor="Red"
                                                        Type="Currency" Display="Dynamic" Text="Field must be of form 999999.99"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=bil_amt#
                                                </ClientItemTemplate>
                                                <FooterTemplate>
                                                    <asp:Label ID="lblTotalAmt" runat="server"></asp:Label>
                                                </FooterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Font-Bold="true"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" Wrap="True" />
                                                <FooterStyle HorizontalAlign="right" Font-Bold="true" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn AllowFiltering="false" UniqueName="ViewAmt">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgViewAmt" runat="server" Width="20px" Height="20px" ImageUrl="~/Picture/Billing.gif" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" Width="30px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="effective_date" FilterControlAltText="filter effective_date column"
                                                SortExpression="effective_date" AutoPostBackOnFilter="true" HeaderText="Pln Eff Dt"
                                                UniqueName="effective_date" FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" DateFormat="MM-dd-yyyy"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=effective_date#
                                                </ClientItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="140px" HorizontalAlign="Center"
                                                    VerticalAlign="Top" />
                                                <ItemStyle Wrap="False" Width="140px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="termination_date" FilterControlAltText="filter termination_date column"
                                                SortExpression="termination_date" AutoPostBackOnFilter="true" HeaderText="Pln Term Dt"
                                                UniqueName="termination_date" FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" DateFormat="MM-dd-yyyy"></asp:Label>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                                #=termination_date#
                                                </ClientItemTemplate>
                                                <HeaderStyle Wrap="False" Font-Bold="True" Width="140px" HorizontalAlign="Center"
                                                    VerticalAlign="Top" />
                                                <ItemStyle Wrap="False" Width="140px" HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="bil_receivable_flag" FilterControlAltText="Filter bil_receivable_flag column"
                                                HeaderText="" UniqueName="bil_receivable_flag">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbbilreceivableflag" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                            #=bil_receivable_flag#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="collect_clm_rsv_flag" FilterControlAltText="Filter collect_clm_rsv_flag column"
                                                HeaderText="" UniqueName="collect_clm_rsv_flag">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbcollectclmrsvflag" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                            #=collect_clm_rsv_flag#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="claim_reserve_flag" FilterControlAltText="Filter claim_reserve_flag column"
                                                HeaderText="" UniqueName="claim_reserve_flag">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbclaimreserveflag" runat="server">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ClientItemTemplate>
                                            #=claim_reserve_flag#
                                                </ClientItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandcolumn">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                                    Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <telerik:RadListBox ID="rlbMemoDtl" runat="server" Style="display: none;">
                                </telerik:RadListBox>
                            </td>
                        </tr>
                    </table>
                    <table width="100%">
                        <tr>
                            <td width="500px">
                            </td>
                            <td>
                                <telerik:RadButton ID="rbApprove" runat="server" Text="Approve" AutoPostBack="false"
                                    UseSubmitBehavior="false" OnClientClicking="rbApprove_OnClientClicking" ToolTip="Enter value for Approve"
                                    Width="90px" Style="text-align: center;">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" Width="90px" Style="text-align: center;"
                                    UseSubmitBehavior="false" ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking"
                                    AutoPostBack="false">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" Width="90px" Style="text-align: center;"
                                    UseSubmitBehavior="false" ToolTip="Enter value for Cancel" AutoPostBack="false"
                                    OnClientClicking="rbCancel_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfBillHdrId" runat="server" />
                    <asp:HiddenField ID="hfBillStaId" runat="server" />
                    <asp:HiddenField ID="hfBillTypID" runat="server" />
                    <asp:HiddenField ID="hfDmBillTypId" runat="server" />
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfRcdExists" runat="server" />
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                    <asp:HiddenField ID="hfreplocid" runat="server" />
                    <asp:HiddenField ID="hfFeeTypeId" runat="server" />
                    <asp:HiddenField ID="hfBilDtlId" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfView" runat="server" />
                    <asp:HiddenField ID="hfViewAmt" runat="server" />
                    <asp:HiddenField ID="hfSortOrder" runat="server" />
                    <asp:HiddenField ID="hfReceivable" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <telerik:RadWindow ID="rwCvgMembers" runat="server" Title="Age Rated Plan Members"
            Behaviors="Close, Move" Modal="true" VisibleStatusbar="false" VisibleOnPageLoad="false"
            DestroyOnClose="true" KeepInScreenBounds="true" Height="300px" Width="950px"
            OnClientBeforeClose="rwCvgMembers_OnClientBeforeClose">
            <ContentTemplate>
                <table id="tblmember" runat="server" width="900px" style="table-layout: fixed">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgCvgMembers" runat="server" ShowFooter="true" Width="900px"
                                AllowAutomaticDeletes="True" PageSize="100" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                <ClientSettings>
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling UseStaticHeaders="true" AllowScroll="true" />
                                    <ClientEvents OnCommand="rgCvgMembers_OnCommand" OnGridCreated="rgCvgMembers_OnGridCreated"
                                        OnRowDataBound="rgCvgMembers_OnRowDataBound" OnBatchEditCellValueChanged="rgCvgMembers_OnBatchEditCellValueChanged"
                                        OnBatchEditOpened="rgCvgMembers_OnBatchEditOpened" OnBatchEditClosed="rgCvgMembers_OnBatchEditClosed"
                                        OnBatchEditOpening="rgCvgMembers_OnBatchEditOpening" />
                                </ClientSettings>
                                <ValidationSettings ValidationGroup="ValidateCvgMembers" />
                                <MasterTableView AutoGenerateColumns="false" ClientDataKeyNames="PtyId,CvgMemId,BilDtlId,LastName,FirstName,Relationship,BirthDate,Amount,AgeDetDate,Age,SmokerFlag"
                                    CommandItemDisplay="Top" EditMode="Batch" AllowAutomaticDeletes="true" AllowAutomaticInserts="true"
                                    AllowAutomaticUpdates="true" BatchEditingSettings-EditType="Row">
                                    <CommandItemTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td style="width: 100px" valign="top">
                                                    <asp:ImageButton ID="ibSaveChanges" runat="server" Style="vertical-align: top" ImageUrl="~/Picture/Update.gif"
                                                        OnClientClick="return ibSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" Style="vertical-align: top"
                                                        OnClientClick="return ibSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                                <td valign="top">
                                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                        OnClientClick="return ibCancelChanges_OnClientClick(this);" ToolTip="Cancel Changes" />
                                                    <asp:LinkButton ID="lbProvCancelChanges" runat="server" Text="Cancel changes" Style="vertical-align: top"
                                                        OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn DataField="CvgMemId" HeaderText="" UniqueName="CvgMemId"
                                            SortExpression="CvgMemId">
                                            <ClientItemTemplate>
                                            #=CvgMemId#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="0px" />
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="PtyId" HeaderText="" UniqueName="PtyId" SortExpression="PtyId"
                                            Display="false">
                                            <EditItemTemplate>
                                                #=PtyId#
                                            </EditItemTemplate>
                                            <EditItemTemplate>
                                                <telerik:RadTextBox ID="rtbPtyId" runat="server">
                                                </telerik:RadTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #=PtyId#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="0px" />
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="0px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="LastName" HeaderText="Last Name" UniqueName="LastName"
                                            SortExpression="LastName">
                                            <EditItemTemplate>
                                                #=LastName#
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #=LastName#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" />
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="FirstName" HeaderText="First Name" UniqueName="FirstName"
                                            SortExpression="FirstName">
                                            <EditItemTemplate>
                                                #=FirstName#
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #=FirstName#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" />
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Relationship" HeaderText="Relationship" UniqueName="Relationship"
                                            SortExpression="Relationship">
                                            <EditItemTemplate>
                                                #=Relationship#
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #=Relationship#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" Width="120px" />
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="BirthDate" HeaderText="DOB" UniqueName="BirthDate"
                                            SortExpression="BirthDate">
                                            <EditItemTemplate>
                                                #=BirthDate#
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #=BirthDate#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                            <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Amount" FilterControlAltText="Filter Amount column"
                                            HeaderText="Amount" SortExpression="Amount" UniqueName="Amount" AllowFiltering="true"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                            Aggregate="Sum" FooterAggregateFormatString="{0:n2}" DataType="System.Decimal">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbamount" runat="server" TabIndex="201" Width="100px"
                                                    EnabledStyle-HorizontalAlign="Right" SkinID="NoBold" MaxLength="9" ClientEvents-OnBlur="rntbamount_OnBlur"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    IncrementSettings-InterceptMouseWheel="false">
                                                </telerik:RadNumericTextBox>
                                                <asp:Label ID="lblamt" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvAmt" runat="server" ControlToValidate="rntbamount"
                                                    Font-Size="Small" Display="Dynamic" ErrorMessage="Please enter Amount" ForeColor="Red"
                                                    ValidationGroup="ValidateCvgMembers"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                                                            #=Amount#
                                            </ClientItemTemplate>
                                            <FooterTemplate>
                                                <asp:Label ID="lblCvgTotAmt" runat="server"></asp:Label>
                                            </FooterTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Font-Bold="true"
                                                Wrap="True" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="140px" Wrap="True" />
                                            <FooterStyle HorizontalAlign="right" Font-Bold="true" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="AgeDetDate" HeaderText="Age as of" UniqueName="AgeDetDate"
                                            SortExpression="AgeDetDate">
                                            <EditItemTemplate>
                                                <telerik:RadDatePicker ID="rdpdeterdate" runat="server" Width="100px" AutoPostBack="false"
                                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    MinDate="01/01/1900" MaxDate="01/01/3000">
                                                    <DateInput ID="dideterdate" runat="server" TabIndex="202" DateFormat="MM-dd-yyyy">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lbldeterdate" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                <asp:RequiredFieldValidator ID="rfvdeterdate" runat="server" ControlToValidate="rdpdeterdate"
                                                    Font-Size="Small" Display="Dynamic" ErrorMessage="Please enter Age as of" ForeColor="Red"
                                                    ValidationGroup="ValidateCvgMembers"></asp:RequiredFieldValidator>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                            #=AgeDetDate#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="Age" HeaderText="Age" UniqueName="Age" SortExpression="Age">
                                            <EditItemTemplate>
                                                <telerik:RadNumericTextBox ID="rntbAge" runat="server" TabIndex="203" Width="40px"
                                                    ReadOnly="true" NumberFormat-DecimalDigits="0" EnabledStyle-HorizontalAlign="Right"
                                                    SkinID="NoBold" MaxLength="3" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </telerik:RadNumericTextBox>
                                            </EditItemTemplate>
                                            <ClientItemTemplate>
                                                #=Age#
                                            </ClientItemTemplate>
                                            <ItemStyle Font-Bold="false" HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                            <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="SmokerFlag" HeaderText="Smoker?" UniqueName="SmokerFlag"
                                            SortExpression="SmokerFlag">
                                            <EditItemTemplate>
                                                <asp:CheckBox ID="cbsmoker" runat="server" TabIndex="204" />
                                            </EditItemTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbsmoker" runat="server" Enabled="false" />
                                            </ItemTemplate>
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Width="60px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandcolumn">
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px"
                                                Wrap="false" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30px" Wrap="false" />
                                        </telerik:GridButtonColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <telerik:RadListBox ID="rlbCvgMembers" runat="server" Style="display: none;">
                            </telerik:RadListBox>
                        </td>
                    </tr>
                    <tr>
                        <td align="center">
                            <telerik:RadButton ID="rbpopmembers" runat="server" Text="Pop Members" AutoPostBack="false"
                                UseSubmitBehavior="false" OnClientClicking="rbpopmembers_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
                  <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
