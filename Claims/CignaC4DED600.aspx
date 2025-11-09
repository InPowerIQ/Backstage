<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CignaC4DED600.aspx.vb" Inherits="Support_CignaC4DED600" %>

<%@ Register TagPrefix="telerik" Namespace="Telerik.Web.UI" Assembly="Telerik.Web.UI" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .tdPadding {
            padding-left: 0px !important;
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
    <form id="frmCignaC4DED600" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCignaC4DED600" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCignaC4DED600" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramCignaC4DED600" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblCignaC4DED600">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblCignaC4DED600" LoadingPanelID="ralpCignaC4DED600" />
                            <telerik:AjaxUpdatedControl ControlID="tblCignaC4DED600" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbCarriers" runat="server">
                <script type="text/javascript" language="javascript">
                    var grpInured = "";
                    var participatingPlan = "";
                    var participatingnw = "";
                    var otherCvg = "";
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
                        $find("<%=rgCignaC4DED600.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgCignaC4DED600.ClientID %>").get_element(), "lnkCignaC4DED600ClearFilter").style.display = "none";
                        BindCignaC4DED600();
                        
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

                    function rgCignaC4DED600_OnGridCreated(sender, args) {
                        var browserWinHeight = document.body.clientHeight;
                        var decidedHt;
                        if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }

                        if ($telerik.findElement($find("<%= rgCignaC4DED600.ClientID%>").get_element(), "lnkCignaC4DED600Filter").innerHTML == "Show Filter") {
                            decidedHt = browserWinHeight * 0.75;
                        }
                        else {
                            decidedHt = browserWinHeight - 36;
                            decidedHt = decidedHt * 0.69;
                        }
                        if (decidedHt < 50)
                            decidedHt = 50;

                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 20 + "px";
                                $find("<%= rgCignaC4DED600.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgCignaC4DED600.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                $find("<%= rgCignaC4DED600.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgCignaC4DED600.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }

                    function rgCignaC4DED600_OnCommand(sender, args) {
                        $find("<%= rcbPlanNum.ClientID%>").get_inputDomElement().focus();
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter") {
                            BindCignaC4DED600();
                            return false;

                        }
                    }

                    function rgCignaC4DED600_OnRowSelected(sender, args) {
                        document.getElementById("<%= hfGrpId.ClientID%>").value = args.getDataKeyValue("grp_id");
                        document.getElementById("<%= hfPtyId.ClientID%>").value = args.getDataKeyValue("pty_id");
                        document.getElementById("<%= hfDosID.ClientID%>").value = args.getDataKeyValue("dos");
                        document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value = args.getDataKeyValue("cig_rx_clm_det_id");
                        document.getElementById("<%= hfcerrxclmid.ClientID%>").value = args.getDataKeyValue("cer_rx_clm_id");
                        document.getElementById("<%= hfPatientName.ClientID%>").value = args.getDataKeyValue("patient_name");
                        document.getElementById("<%= hfGrpNum.ClientID%>").value = args.getDataKeyValue("grp_num");
                        document.getElementById("<%= hfVendor.ClientID%>").value = args.getDataKeyValue("vendor");
                        if (args.getDataKeyValue("notes") != "") {
                            document.getElementById("<%= hfNotes.ClientID%>").value = args.getDataKeyValue("notes");
                        }
                        else {
                            document.getElementById("<%= hfNotes.ClientID%>").value = "";
                        }
                        if (args.getDataKeyValue("void_reason") != "") {
                            document.getElementById("<%= hfVoidReason.ClientID%>").value = args.getDataKeyValue("void_reason");
                        }
                        else {
                            document.getElementById("<%= hfVoidReason.ClientID%>").value = "";
                        }
                        return false;
                    }

                    function rgCignaC4DED600_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value == args.get_item().get_dataItem().cig_rx_clm_det_id) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                            document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value = "";
                        }
                        if (document.getElementById("<%= hfcerrxclmid.ClientID%>").value == args.get_item().get_dataItem().cer_rx_clm_id) {
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                              document.getElementById("<%= hfcerrxclmid.ClientID%>").value = "";
                          }

                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];

                        var selectPlanCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "SelectPlan");
                        if (args.get_dataItem()["patient_name"].trim() == "") {
                            selectPlanCell.innerHTML = "";
                            selectPlanCell.onclick = "";
                        }
                        else {
                            selectPlanCell.onclick = function () { imgView_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        }

                        var patientPlanCell = sender.get_masterTableView().getCellByColumnUniqueName(Row, "member_name");
                        patientPlanCell.onclick = function () { imgPatientName_OnClientClick(args.get_item().get_itemIndexHierarchical()) };

                        var lnkpatientname = document.createElement("a");
                        lnkpatientname.href = args.get_dataItem()["patient_name"];
                        lnkpatientname.innerHTML = args.get_dataItem()["patient_name"];
                        lnkpatientname.style.color = "#0000ff";
                        lnkpatientname.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                        lnkpatientname.setAttribute("onclick", "lblpatientname_OnClientClick(this); return false;");
                        if (args.get_item().get_cell("patient_name").children.length >= 1) {
                            args.get_item().get_cell("patient_name").removeChild(args.get_item().get_cell("patient_name").childNodes[1]);
                        }
                        args.get_item().get_cell("patient_name").appendChild(lnkpatientname);

                        var recordString = sender.get_masterTableView().getCellByColumnUniqueName(Row, "RecordString");
                        recordString.onclick = function () { imgRecordString_OnClientClick(args.get_item().get_itemIndexHierarchical()) };

                        var voidReason = sender.get_masterTableView().getCellByColumnUniqueName(Row, "VoidReason");
                        voidReason.onclick = function () { imgVoidReason_OnClientClick(args.get_item().get_itemIndexHierarchical()) };
                        return false;
                    }

                    function BindCignaC4DED600() {
                        $find("<%=ralpCignaC4DED600.ClientID %>").show("<%=tblCignaC4DED600.ClientID %>");
                        var rgCignaC4DED600 = $find("<%=rgCignaC4DED600.ClientID %>").get_masterTableView();
                        PageMethods.GetCignaC4DED600(rgCignaC4DED600.get_currentPageIndex(), rgCignaC4DED600.get_pageSize(), rgCignaC4DED600.get_sortExpressions().toString(), rgCignaC4DED600.get_filterExpressions().toList(), getCignaC4DED600Success, getCignaC4DED600Failure);
                        return false;
                    }

                    function getCignaC4DED600Success(result) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID%>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgCignaC4DED600.set_dataSource(result);
                                rgCignaC4DED600.set_virtualItemCount(result[0].RowCount);
                                rgCignaC4DED600.clearSelectedItems();
                                rgCignaC4DED600.dataBind();
                                rgCignaC4DED600_OnGridCreated($find("<%= rgCignaC4DED600.ClientID%>"), '');
                                if (rgCignaC4DED600.get_selectedItems().length == 0)
                                    rgCignaC4DED600.selectItem(rgCignaC4DED600.get_dataItems()[0].get_element());
                            }
                            else {
                                $find("<%=ralpCignaC4DED600.ClientID %>").hide("<%=tblCignaC4DED600.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyCignaC4DED600();
                            $find("<%=ralpCignaC4DED600.ClientID %>").hide("<%=tblCignaC4DED600.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpCignaC4DED600.ClientID %>").hide("<%=tblCignaC4DED600.ClientID %>");
                    }

                    function getCignaC4DED600Failure(result) {
                        $find('<%= ralpCignaC4DED600.ClientID %>').hide('<%= tblCignaC4DED600.ClientID %>');
                        alert(result.get_message());
                    }

                    function BindEmptyCignaC4DED600() {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        rgCignaC4DED600.clearSelectedItems();
                        rgCignaC4DED600.set_virtualItemCount(0);
                        rgCignaC4DED600.set_dataSource(new Array());                        
                        rgCignaC4DED600.dataBind();
                        rgCignaC4DED600_OnGridCreated($find("<%= rgCignaC4DED600.ClientID%>"), '');
                        $find("<%=ralpCignaC4DED600.ClientID %>").hide("<%=tblCignaC4DED600.ClientID %>");
                    }

                    function lnkCignaC4DED600ClearFilter_OnClientClick(sender, args) {
                        ClearCignaC4DED600();
                        return false;
                    }

                    function ClearCignaC4DED600() {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID%>");
                        var filterRow = $telerik.$(rgCignaC4DED600.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "grp_num").value = "";
                        $telerik.findElement(filterRow[0], "dos").value = "";
                        $telerik.findElement(filterRow[0], "member_ssn").value = "";
                        $telerik.findElement(filterRow[0], "member_dob").value = "";
                        $telerik.findElement(filterRow[0], "ded_ind_amount").value = "";
                        $telerik.findElement(filterRow[0], "oop_ind_amount").value = "";
                        $telerik.findElement(filterRow[0], "patient_name").value = "";
                        $telerik.findElement(filterRow[0], "err_mesg").value = "";
                        rgCignaC4DED600.get_masterTableView().get_filterExpressions().clear();
                        BindCignaC4DED600();
                    }

                    function lnkCignaC4DED600ShowFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgCignaC4DED600.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgCignaC4DED600.ClientID%>").get_element(), "lnkCignaC4DED600ClearFilter").style.display = "";
                        }
                        else {
                            $find("<%=rgCignaC4DED600.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgCignaC4DED600.ClientID%>").get_element(), "lnkCignaC4DED600ClearFilter").style.display = "none";
                            ClearCignaC4DED600();

                        }
                        return false;
                    }

                    function imgCignaC4DED600Refresh_OnClientClick(sender, args) {
                        if ($find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView().get_dataItems().length != 0) {
                            BindCignaC4DED600();
                        }
                        else {
                            BindEmptyCignaC4DED600();

                        }
                        return false;
                    }

                    function imgView_OnClientClick(index) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        rgCignaC4DED600.clearSelectedItems();
                        rgCignaC4DED600.get_dataItems()[index].set_selected(true);
                        $find("<%= rwCignaC4DED600.ClientID %>").show();
                        return false;
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbPlanNum_OnClientItemsRequested(sender, args) {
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

                    function rcbPlanNum_OnClientItemsRequesting(sender, args) {
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpId.ClientID%>").value;
                        args.get_context()["pty_id"] = document.getElementById("<%= hfPtyId.ClientID%>").value;
                        args.get_context()["dos"] = document.getElementById("<%= hfDosID.ClientID%>").value;
                        args.get_context()["record_string"] = document.getElementById("<%= hfRecordString.ClientID%>").value;
                        args.get_context()["cig_rx_clm_det_id"] = document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value;
                        args.get_context()["cer_rx_clm_id"] = document.getElementById("<%= hfcerrxclmid.ClientID%>").value;
                        args.get_context()["vendor"] = document.getElementById("<%= hfVendor.ClientID%>").value;
                        return false;
                    }

                    function rcbPlanNum_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != null) {
                            $find(sender.get_id().replace("rcbPlanNum", "rtbPartEffDate")).set_value(sender.get_selectedItem().get_attributes().getAttribute("effective_date"));
                            $find(sender.get_id().replace("rcbPlanNum", "rtbPartTermDate")).set_value(sender.get_selectedItem().get_attributes().getAttribute("termination_date"));
                            $find(sender.get_id().replace("rcbPlanNum", "rtbPlnEffDate")).set_value(sender.get_selectedItem().get_attributes().getAttribute("Planeffdate"));
                            $find(sender.get_id().replace("rcbPlanNum", "rtbPlnTermDate")).set_value(sender.get_selectedItem().get_attributes().getAttribute("Plantermdate"));
                        }
                    }

                    function rcbPlanNum_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbPartEffDate.ClientID %>").set_value("");
                            $find("<%= rtbPartTermDate.ClientID %>").set_value("");
                            $find("<%= rtbPlnEffDate.ClientID %>").set_value("");
                            $find("<%= rtbPlnTermDate.ClientID %>").set_value("");
                        }
                    }

                    function rwCignaC4DED600_OnClientShow(sender, args) {
                        $find("<%= rcbPlanNum.ClientID%>").get_inputDomElement().focus();
                        $find("<%= rcbPlanNum.ClientID%>").set_value("");
                        $find("<%= rcbPlanNum.ClientID %>").set_value("");
                        $find("<%= rcbPlanNum.ClientID %>").set_text("");
                        $find("<%= rcbPlanNum.ClientID %>").set_text("");
                        $find("<%= rcbPlanNum.ClientID %>").get_items().clear;
                        $find("<%= rcbPlanNum.ClientID %>").clearSelection();
                        $find("<%= rcbPlanNum.ClientID %>").requestItems();
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        var grp_num = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("grp_num");
                        var patient_name = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("patient_name");
                        var dos = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("dos");
                        var notes = document.getElementById("<%= hfNotes.ClientID%>").value
                        if (notes == "") {
                            $find("<%= rtbNotes.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbNotes.ClientID %>").set_value(notes);
                        }
                        $find("<%= rtbGroupNum.ClientID %>").set_value(grp_num);
                        $find("<%= rtbPatientName.ClientID %>").set_value(patient_name);
                        $find("<%= rtbDosDate.ClientID %>").set_value(dos);
                        var rfvMandateNotes = document.getElementById($find("<%= rtbNotes.ClientID%>").get_id().replace("rtbNotes", "rfvMandateNotes"));
                        ValidatorEnable(rfvMandateNotes, false);
                        return false;
                        args.set_cancel(true);
                    }

                    function rwCignaC4DED600_OnClientClose(sender, args) {
                        $find("<%= rcbPlanNum.ClientID %>").clearSelection();
                        $find("<%= rtbPartEffDate.ClientID %>").clear();
                        $find("<%= rtbPartTermDate.ClientID %>").clear();
                        $find("<%= rtbPlnEffDate.ClientID %>").clear();
                        $find("<%= rtbPlnTermDate.ClientID %>").clear();
                    }

                    function rbPlanSave_OnClientClicked(sender, args) {
                        var rfvMandateNotes = document.getElementById($find("<%= rtbNotes.ClientID%>").get_id().replace("rtbNotes", "rfvMandateNotes"));
                        ValidatorEnable(rfvMandateNotes, true);
                        if (($find("<%= rtbNotes.ClientID  %>").get_value().trim() == "")) {
                            ValidatorEnable(rfvMandateNotes, true);
                            return false;
                        }
                        else {
                            ValidatorEnable(rfvMandateNotes, false);
                        }
                        var planpartid = $find("<%=rcbPlanNum.ClientID %>").get_value();
                        var Notes = $find("<%= rtbNotes.ClientID %>").get_value().trim();
                        PageMethods.PlanSave(document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value, planpartid, Notes, document.getElementById("<%= hfVendor.ClientID%>").value, document.getElementById("<%= hfcerrxclmid.ClientID%>").value, PlanSaveSuccess, PlanSaveFailure);
                    }

                    function PlanSaveSuccess(result) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result == "SUCCESS") {
                                BindCignaC4DED600();
                                rgCignaC4DED600_OnGridCreated($find("<%= rgCignaC4DED600.ClientID%>"), '');
                                $find( "<% =rwCignaC4DED600.ClientID %>").close();
                            }
                            else {
                                alert(result);
                            }
                        }
                    }

                    function PlanSaveFailure(result) {
                        $find("<%= ralpCignaC4DED600.ClientID%>").hide("<%= tblCignaC4DED600.ClientID%>");
                        $find("<%= rwCignaC4DED600.ClientID %>").close();
                        alert(result.get_message());
                    }

                    function rbPlanCancel_OnClientClicked(sender, args) {
                        $find("<%= rcbPlanNum.ClientID %>").clearSelection();
                        $find("<%= rtbPartEffDate.ClientID %>").clear();
                        $find("<%= rtbPartTermDate.ClientID %>").clear();
                        $find("<%= rtbPlnEffDate.ClientID %>").clear();
                        $find("<%= rtbPlnTermDate.ClientID %>").clear();
                        $find("<%= rwCignaC4DED600.ClientID %>").close();
                    }
                    //Eligibility radwindow
                    function rwEligibility_OnClientClose(sender, args) {
                        return false;
                    }

                    function rwEligibility_OnClientShow(sender, args) {
                        sender.set_title("Eligibility- " + document.getElementById("<%= hfPatientName.ClientId %>").value + "," + document.getElementById("<%= hfGrpNum.ClientId %>").value);
                        if (grpInured == "YES") {
                            var rgGroupInsured = $find("<%= rgGroupInsured.ClientID %>");
                            if (rgGroupInsured.get_masterTableView().get_element().clientHeight < 60) {
                                rgGroupInsured.get_element().style.height = rgGroupInsured.get_masterTableView().get_element().clientHeight + 28 + "px";
                                rgGroupInsured.repaint();
                            }
                            else {
                                rgGroupInsured.get_element().style.height = "80" + "px";
                                rgGroupInsured.repaint();
                            }
                        }
                        else if (grpInured == "NO") {
                            GrpInsuredEmptyGrid();
                            GrpPartipatingPlanGrid();
                            ParticipatingNetworksEmptyGrid();
                        }
                        if (participatingPlan == "YES") {
                            var rgPartipatingPlan = $find("<%= rgPartipatingPlan.ClientID %>");
                            if (rgPartipatingPlan.get_masterTableView().get_element().clientHeight < 140) {
                                rgPartipatingPlan.get_element().style.height = rgPartipatingPlan.get_masterTableView().get_element().clientHeight + 60 + "px";
                                rgPartipatingPlan.repaint();
                            }
                            else {
                                rgPartipatingPlan.get_element().style.height = "180" + "px";
                                rgPartipatingPlan.repaint();
                            }
                        }
                        else if (participatingPlan == "NO") {
                            GrpPartipatingPlanGrid();
                            ParticipatingNetworksEmptyGrid();
                        }
                        if (participatingnw == "YES") {
                            var rgParticipatingNetworks = $find("<%= rgParticipatingNetworks.ClientID %>");
                            if (rgParticipatingNetworks.get_masterTableView().get_element().clientHeight < 90) {
                                rgParticipatingNetworks.get_element().style.height = rgParticipatingNetworks.get_masterTableView().get_element().clientHeight + 28 + "px";
                                rgParticipatingNetworks.repaint();
                            }
                            else {
                                rgParticipatingNetworks.get_element().style.height = "130" + "px";
                                rgParticipatingNetworks.repaint();
                            }
                        }
                        else if (participatingnw == "NO") {
                            ParticipatingNetworksEmptyGrid();
                        }
                        if (otherCvg == "YES") {
                            var rgOtherCoverage = $find("<%= rgOtherCoverage.ClientID %>");
                            if (rgOtherCoverage.get_masterTableView().get_element().clientHeight < 90) {
                                rgOtherCoverage.get_element().style.height = rgOtherCoverage.get_masterTableView().get_element().clientHeight + 45 + "px";
                                rgOtherCoverage.repaint();
                            }
                            else {
                                rgOtherCoverage.get_element().style.height = "130" + "px";
                                rgOtherCoverage.repaint();
                            }
                        }
                        else if (otherCvg == "NO") {
                            GrpOthCvgEmptyGrid();
                        }

                    }

                    function lblpatientname_OnClientClick(sender, args) {
                        $find("<%= ralpCignaC4DED600.ClientID%>").show("<%= rwEligibility.ClientID%>");
                        $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                        BindEligibility();
                        return false;
                    }

                    function BindEligibility() {
                        BindGroupInsured();
                        BindOthCvg();
                    }

                    function BindGroupInsured() {
                        var PtyID = document.getElementById("<%= hfPtyId.ClientID %>").value;
                        var sortExpressionsAsSQL = $find("<%= rgGroupInsured.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                        if (hfPtyID != "") {
                            wsClaims.GetGrpInsured(hfPtyID, sortExpressionsAsSQL, GetGroupInsuredSuccess, GetGroupInsuredFailure);
                            return false;
                        }
                    }

                    function GetGroupInsuredSuccess(GrpInsuredList) {
                        var rgGroupInsured = $find("<%= rgGroupInsured.ClientID %>");
                        if (GrpInsuredList.length > 0) {
                            if (GrpInsuredList[0].ErrMsg == "SUCCESS") {
                                rgGroupInsured.get_masterTableView().set_virtualItemCount(GrpInsuredList[0].RowCount);
                                rgGroupInsured.get_masterTableView().set_dataSource(GrpInsuredList);
                                rgGroupInsured.get_masterTableView().dataBind();
                                if (rgGroupInsured.get_masterTableView().get_element().clientHeight < 60) {
                                    rgGroupInsured.get_element().style.height = rgGroupInsured.get_masterTableView().get_element().clientHeight + 28 + "px";
                                    rgGroupInsured.repaint();
                                }
                                else {
                                    rgGroupInsured.get_element().style.height = "80" + "px";
                                    rgGroupInsured.repaint();
                                }
                                grpInured = "YES";
                            }
                            else {
                                alert(GrpInsuredList[0].ErrMsg);
                                grpInured = "NO";
                            }
                        }
                        else {
                            GrpInsuredEmptyGrid();
                            GrpPartipatingPlanGrid();
                            ParticipatingNetworksEmptyGrid();
                            grpInured = "NO";
                            $find("<%= rwEligibility.ClientID%>").show();
                        }
                    }

                    function GetGroupInsuredFailure(result) {
                        alert(result.get_message());
                    }

                    function rgGroupInsured_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            BindGroupInsured();
                        }
                    }
                    // call the web method to bind the group insured grid
                    function BindGroupInsured() {
                        var hfPtyID = document.getElementById("<%= hfPtyId.ClientID %>").value;
                        var sortExpressionsAsSQL = $find("<%= rgGroupInsured.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                        if (hfPtyID != "") {
                            wsClaims.GetGrpInsured(hfPtyID, sortExpressionsAsSQL, GetGroupInsuredSuccess, GetGroupInsuredFailure);
                            return false;
                        }
                    }

                    function GetGroupInsuredSuccess(GrpInsuredList) {
                        var rgGroupInsured = $find("<%= rgGroupInsured.ClientID %>");
                        if (GrpInsuredList.length > 0) {
                            if (GrpInsuredList[0].ErrMsg == "SUCCESS") {
                                rgGroupInsured.get_masterTableView().set_virtualItemCount(GrpInsuredList[0].RowCount);
                                rgGroupInsured.get_masterTableView().set_dataSource(GrpInsuredList);
                                rgGroupInsured.get_masterTableView().dataBind();
                                if (rgGroupInsured.get_masterTableView().get_element().clientHeight < 60) {
                                    rgGroupInsured.get_element().style.height = rgGroupInsured.get_masterTableView().get_element().clientHeight + 28 + "px";
                                    rgGroupInsured.repaint();
                                }
                                else {
                                    rgGroupInsured.get_element().style.height = "80" + "px";
                                    rgGroupInsured.repaint();
                                }
                                grpInured = "YES";
                            }
                            else {
                                alert(GrpInsuredList[0].ErrMsg);
                                grpInured = "NO";
                            }
                        }
                        else {
                            GrpInsuredEmptyGrid();
                            GrpPartipatingPlanGrid();
                            ParticipatingNetworksEmptyGrid();
                            grpInured = "NO";

                            $find("<%= rwEligibility.ClientID%>").show();
                        }
                    }

                    function GetGroupInsuredFailure(result) {
                        alert(result.get_message());
                    }

                    function Eligiblity_OnDataBound(sender, args) {
                        if ($find(sender.get_id()).get_masterTableView().get_dataItems().length > 0) {
                            $find(sender.get_id()).get_masterTableView().selectItem(0);
                        }
                    }

                    function rgGroupInsured_OnRowDataBound(sender, args) {
                        var chkboxCobra = document.createElement("input");
                        chkboxCobra.type = "checkbox";
                        chkboxCobra.disabled = true;
                        var cobraCell = args.get_item().get_cell("cobra_flag");
                        if (args.get_dataItem()["cobra_flag"] == "Y") {
                            chkboxCobra.checked = true;
                        }
                        else {
                            chkboxCobra.checked = false;
                        }
                        if (cobraCell.children.length >= 1) {
                            cobraCell.removeChild(args.get_item().get_cell("cobra_flag").childNodes[1]);
                        }
                        cobraCell.appendChild(chkboxCobra);
                    }

                    var grp_ins_id = "";
                    function rgGroupInsured_OnRowSelected(sender, args) {
                        grp_ins_id = args.getDataKeyValue("grp_ins_id");
                        BindPartipatingPlan();
                    }

                    //call the webmethod to bind the participating plan grid
                    function BindPartipatingPlan() {
                        var sortExpressionsAsSQL = $find("<%= rgPartipatingPlan.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                        $find("<%= ralpCignaC4DED600.ClientID %>").show("<%= tblEligibility.ClientID %>");
                        wsClaims.GetPartipatingPlan(document.getElementById("<%=hfPtyId.ClientID %>").value, grp_ins_id, "", sortExpressionsAsSQL, GetPartipatingPlanSuccess, GetPartipatingPlanFailure);
                        return false;
                    }

                    function GetPartipatingPlanSuccess(PartipatingPlanList) {
                        var rgPartipatingPlan = $find("<%= rgPartipatingPlan.ClientID %>");
                        if (PartipatingPlanList.length > 0) {
                            if (PartipatingPlanList[0].ErrMsg == "SUCCESS") {
                                rgPartipatingPlan.get_masterTableView().set_virtualItemCount(PartipatingPlanList[0].RowCount);
                                rgPartipatingPlan.get_masterTableView().set_dataSource(PartipatingPlanList);
                                rgPartipatingPlan.get_masterTableView().dataBind();
                                participatingPlan = "YES";
                                var rgPartipatingPlan = $find("<%= rgPartipatingPlan.ClientID %>");
                                if (rgPartipatingPlan.get_masterTableView().get_element().clientHeight < 140) {
                                    rgPartipatingPlan.get_element().style.height = rgPartipatingPlan.get_masterTableView().get_element().clientHeight + 60 + "px";
                                    rgPartipatingPlan.repaint();
                                }
                                else {
                                    rgPartipatingPlan.get_element().style.height = "180" + "px";
                                    rgPartipatingPlan.repaint();
                                }
                            }
                            else {
                                $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                                GrpPartipatingPlanGrid();
                                ParticipatingNetworksEmptyGrid();
                                participatingPlan = "NO";
                                alert(PartipatingPlanList[0].ErrMsg);
                            }
                            $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                        }
                        else {
                            $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                            participatingPlan = "NO";

                            $find("<%= rwEligibility.ClientID%>").show();
                        }
                    }

                    function GetPartipatingPlanFailure(result) {
                        alert(result.get_message());
                    }

                    function GrpInsuredEmptyGrid() {
                        var rgGroupInsured = $find("<%= rgGroupInsured.ClientID %>");
                        rgGroupInsured.get_masterTableView().set_virtualItemCount(0);
                        rgGroupInsured.get_masterTableView().set_dataSource(new Array());
                        rgGroupInsured.get_masterTableView().dataBind();
                        rgGroupInsured.get_element().style.height = "50" + "px";
                        rgGroupInsured.repaint();
                    }

                    function GrpPartipatingPlanGrid() {
                        var rgPartipatingPlan = $find("<%= rgPartipatingPlan.ClientID %>");
                        rgPartipatingPlan.get_masterTableView().set_virtualItemCount(0);
                        rgPartipatingPlan.get_masterTableView().set_dataSource(new Array());
                        rgPartipatingPlan.get_masterTableView().dataBind();
                        rgPartipatingPlan.get_element().style.height = "80" + "px";
                        rgPartipatingPlan.repaint();
                    }

                    function rgPartipatingPlan_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindPartipatingPlan();
                        }
                    }

                    function rgPartipatingPlan_OnRowDataBound(sender, args) {
                        var chkboxSec = document.createElement("input");
                        chkboxSec.type = "checkbox";
                        chkboxSec.disabled = true;
                        var SecCell = args.get_item().get_cell("secondary_insurance_flag");
                        if (args.get_dataItem()["secondary_insurance_flag"] == "Y") {
                            chkboxSec.checked = true;
                        }
                        else {
                            chkboxSec.checked = false;
                        }
                        if (SecCell.children.length >= 1) {
                            SecCell.removeChild(args.get_item().get_cell("secondary_insurance_flag").childNodes[1]);
                        }
                        SecCell.appendChild(chkboxSec);

                        var chkboxGFP = document.createElement("input");
                        chkboxGFP.type = "checkbox";
                        chkboxGFP.disabled = true;
                        var GFPCell = args.get_item().get_cell("grand_fathered_plan_flag");
                        if (args.get_dataItem()["grand_fathered_plan_flag"] == "Y") {
                            chkboxGFP.checked = true;
                        }
                        else {
                            chkboxGFP.checked = false;
                        }
                        if (GFPCell.children.length >= 1) {
                            GFPCell.removeChild(args.get_item().get_cell("grand_fathered_plan_flag").childNodes[1]);
                        }
                        GFPCell.appendChild(chkboxGFP);

                        var chkboxBill = document.createElement("input");
                        chkboxBill.type = "checkbox";
                        chkboxBill.disabled = true;
                        var BillCell = args.get_item().get_cell("billable_flag");
                        if (args.get_dataItem()["billable_flag"] == "Y") {
                            chkboxBill.checked = true;
                        }
                        else {
                            chkboxBill.checked = false;
                        }
                        if (BillCell.children.length >= 1) {
                            BillCell.removeChild(args.get_item().get_cell("billable_flag").childNodes[1]);
                        }
                        BillCell.appendChild(chkboxBill);
                    }

                    var PlnPrtId = "";
                    function rgPartipatingPlan_OnRowSelected(sender, args) {
                        PlnPrtId = args.getDataKeyValue("pln_prt_id");
                        BindParticipatingNetworks();
                    }

                    //call the webmethod to bind the participating network grid
                    function BindParticipatingNetworks() {
                        $find("<%= ralpCignaC4DED600.ClientID %>").show("<%= tblEligibility.ClientID %>");
                        var sortExpressionsAsSQL = $find("<%= rgParticipatingNetworks.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                        wsClaims.GetParticipatingNetworks(PlnPrtId, sortExpressionsAsSQL, GetPartipatingNetworkSuccess, GetPartipatingNetworkFailure);
                        return false;
                    }

                    function GetPartipatingNetworkSuccess(ParticipatingNetworksList) {
                        var rgParticipatingNetworks = $find("<%= rgParticipatingNetworks.ClientID %>");
                        if (ParticipatingNetworksList.length > 0) {
                            if (ParticipatingNetworksList[0].ErrMsg == "SUCCESS") {
                                rgParticipatingNetworks.get_masterTableView().set_virtualItemCount(ParticipatingNetworksList[0].RowCount);
                                rgParticipatingNetworks.get_masterTableView().set_dataSource(ParticipatingNetworksList);
                                rgParticipatingNetworks.get_masterTableView().dataBind();
                                if (rgParticipatingNetworks.get_masterTableView().get_element().clientHeight < 90) {
                                    rgParticipatingNetworks.get_element().style.height = rgParticipatingNetworks.get_masterTableView().get_element().clientHeight + 28 + "px";
                                    rgParticipatingNetworks.repaint();
                                }
                                else {
                                    rgParticipatingNetworks.get_element().style.height = "130" + "px";
                                    rgParticipatingNetworks.repaint();
                                }
                                participatingnw = "YES";
                            }
                            else {
                                participatingnw = "NO";
                                alert(ParticipatingNetworksList[0].ErrMsg);
                            }
                            $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                            $find("<%= rwEligibility.ClientID%>").show();
                        }
                        else {
                            $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                            ParticipatingNetworksEmptyGrid();
                            participatingnw = "NO";
                            $find("<%= rwEligibility.ClientID%>").show();
                        }
                    }

                    function GetPartipatingNetworkFailure(result) {
                        $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                        alert(result.get_message());
                    }

                    function ParticipatingNetworksEmptyGrid() {
                        var rgParticipatingNetworks = $find("<%= rgParticipatingNetworks.ClientID %>");
                        rgParticipatingNetworks.get_masterTableView().set_virtualItemCount(0);
                        rgParticipatingNetworks.get_masterTableView().set_dataSource(new Array());
                        rgParticipatingNetworks.get_masterTableView().dataBind();
                        rgParticipatingNetworks.get_element().style.height = "50" + "px";
                        rgParticipatingNetworks.repaint();
                    }

                    function rgParticipatingNetworks_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            BindParticipatingNetworks();
                        }
                    }

                    function rgOtherCoverage_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort") {
                            BindOthCvg();
                        }
                    }

                    // call the web method to bind the other coverage grid
                    function BindOthCvg() {
                        var hfPatientPtyID = document.getElementById("<%= hfPatientPtyID.ClientID %>").value;
                        var sortExpressionsAsSQL = $find("<%= rgOtherCoverage.ClientID %>").get_masterTableView().get_sortExpressions().toString();
                        if (hfPatientPtyID != "") {
                            $find("<%= ralpCignaC4DED600.ClientID %>").show("<%= tblEligibility.ClientID %>");

                            wsClaims.GetOhtCvgGrid(hfPatientPtyID, sortExpressionsAsSQL, GetOthCvgSuccess, GetOthCvgFailure);
                            return false;
                        }
                        else {
                            GrpOthCvgEmptyGrid();
                        }
                    }

                    function GetOthCvgSuccess(OhtCvgList) {
                        var rgOtherCoverage = $find("<%= rgOtherCoverage.ClientID %>");
                        if (OhtCvgList.length > 0) {
                            if (OhtCvgList[0].ErrMsg == "SUCCESS") {
                                rgOtherCoverage.get_masterTableView().set_virtualItemCount(OhtCvgList[0].RowCount);
                                rgOtherCoverage.get_masterTableView().set_dataSource(OhtCvgList);
                                rgOtherCoverage.get_masterTableView().dataBind();
                                if (rgOtherCoverage.get_masterTableView().get_element().clientHeight < 90) {
                                    rgOtherCoverage.get_element().style.height = rgOtherCoverage.get_masterTableView().get_element().clientHeight + 45 + "px";
                                    rgOtherCoverage.repaint();
                                }
                                else {
                                    rgOtherCoverage.get_element().style.height = "130" + "px";
                                    rgOtherCoverage.repaint();
                                }
                                otherCvg = "YES";
                            }
                            else {
                                otherCvg = "NO";
                                alert(OhtCvgList[0].ErrMsg);
                            }
                            $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                        }
                        else {
                            $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                            GrpOthCvgEmptyGrid();
                            otherCvg = "NO";
                        }
                    }

                    function GetOthCvgFailure(result) {
                        $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= tblEligibility.ClientID %>");
                        alert(result.get_message());
                    }

                    // bind the value to other coverage type label in other coverage grid
                    function rgOtherCoverage_OnRowDataBound(sender, args) {
                        var chkboxPrimary = document.createElement("input");
                        chkboxPrimary.type = "checkbox";
                        chkboxPrimary.disabled = true;
                        var PrimaryCell = args.get_item().get_cell("primary_flag");
                        if (args.get_dataItem()["primary_flag"] == "Y") {
                            chkboxPrimary.checked = true;
                        }
                        else {
                            chkboxPrimary.checked = false;
                        }
                        if (PrimaryCell.children.length >= 1) {
                            PrimaryCell.removeChild(args.get_item().get_cell("primary_flag").childNodes[1]);
                        }
                        PrimaryCell.appendChild(chkboxPrimary);
                        var lblType = document.createElement("span");
                        var other_coverage_type = args.get_dataItem()["other_coverage_type"];

                        if (other_coverage_type == "OTHER") {
                            lblType.innerHTML = "Other Insurance Carrier";
                        }
                        else if (other_coverage_type == "CCC") {
                            lblType.innerHTML = "Continuous Coverage Certificate";
                        }
                        else if (other_coverage_type == "STUDENT") {
                            lblType.innerHTML = "Attenstation/ Student";
                        }
                        else if (other_coverage_type == "ORIG_CVG") {
                            lblType.innerHTML = "Original Coverage";
                        }
                        else if (other_coverage_type == "DISABILITY") {
                            lblType.innerHTML = "Disability";
                        }
                        else if (other_coverage_type == "LATE_ENTRY") {
                            lblType.innerHTML = "Late Entrant";
                        }
                        else if (other_coverage_type == "MEDICARE_A") {
                            lblType.innerHTML = "Entitled to Part A";
                        }
                        else if (other_coverage_type == "MEDICARE_B") {
                            lblType.innerHTML = "Entitled to Part B";
                        }
                        else if (other_coverage_type == "ESRD") {
                            lblType.innerHTML = "End Stage Renal Disease";
                        }
                        else {
                            lblType.innerHTML = "Special Enrollment";
                        }

                        if (args.get_item().get_cell("OtherCvgType").children.length >= 1) {
                            args.get_item().get_cell("OtherCvgType").removeChild(args.get_item().get_cell("OtherCvgType").childNodes[1]);
                        }
                        args.get_item().get_cell("OtherCvgType").appendChild(lblType);
                    }

                    function GrpOthCvgEmptyGrid() {
                        var rgOtherCoverage = $find("<%= rgOtherCoverage.ClientID %>");
                        rgOtherCoverage.get_masterTableView().set_virtualItemCount(0);
                        rgOtherCoverage.get_masterTableView().set_dataSource(new Array());
                        rgOtherCoverage.get_masterTableView().dataBind();
                        rgOtherCoverage.get_element().style.height = "65" + "px";
                        rgOtherCoverage.repaint();
                    }
                    //  party radwindow 
                    function imgPatientName_OnClientClick(index) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        rgCignaC4DED600.clearSelectedItems();
                        rgCignaC4DED600.get_dataItems()[index].set_selected(true);
                        var grp_num = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("grp_num");
                        var ssn = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("member_ssn");
                        var name = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("name");
                        var first_name = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("first_name");
                        $find("<%= rtbLastName.ClientID %>").set_value(name);
                        $find("<%= rtbFirstName.ClientID %>").set_value(first_name);
                        $find("<%= rtbSSN.ClientID %>").set_value(ssn);
                        $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
                        $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                        $find("<%= rtbNameMem.ClientID %>").set_value(grp_num);
                        $find("<%= rwParties.ClientID %>").show();
                        PartyEmptyGrid();
                        return false;
                    }

                    function EnterKeyRestrict(sender, event) {
                        if (event.get_keyCode() == 13 || event.get_keyCode() == 10) {
                            sender.set_value(sender.get_textBoxValue());
                            $find("<%= rbPartyFind.ClientID %>").click();
                            event.set_cancel(true);
                        }
                    }

                    function PartyEmptyGrid() {
                        var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                        rgParties.clearSelectedItems();
                        rgParties.set_virtualItemCount(0);
                        rgParties.set_dataSource(new Array());
                        rgParties.dataBind();
                        $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                    }

                    function rbPartyFind_OnClientClicked(sender, args) {
                        var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                        var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                        var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                        var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                        var grpId = $find("<%= rtbNameMem.ClientID %>").get_value();
                        var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                        if (lastname == "" && name == "" && SSN == "" && DOB == null && grpId == "" && PtyNum == "") {
                            alert("Please enter Search Condition");
                        }
                        else {
                            BindPartyGrid();
                        }
                    }

                    function BindPartyGrid() {
                        $find("<%= ralpCignaC4DED600.ClientID %>").show("<%= rgParties.ClientID %>");
                        var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                        var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                        var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                        var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                        var grpId = $find("<%= rtbNameMem.ClientID %>").get_value();
                        var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                        var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                        var filterCond = "";
                        if (lastname != "") {
                            filterCond = filterCond + " AND LastName like '" + lastname + "%'";
                        }
                        if (name != "") {
                            filterCond = filterCond + " AND FirstName like '" + name + "%'";
                        }
                        if (SSN != "") {
                            var rtbSSNValue = SSN.trim();
                            if (rtbSSNValue.charAt(0) == "%" || rtbSSNValue.charAt(rtbSSNValue.length - 1) == "%") {
                                filterCond = filterCond + " AND ( SSN like '" + rtbSSNValue + "' OR MemberID like '" + rtbSSNValue + "')";
                            } else {
                                filterCond = filterCond + " AND ( SSN like '%" + rtbSSNValue + "%' OR MemberID like '%" + rtbSSNValue + "%')";
                            }
                        }
                        if (DOB != null) {
                            filterCond = filterCond + " AND DOB like '" + DOB.format("dd-MMM-yy") + "%'";
                        }
                        if (PtyNum != "") {
                            filterCond = filterCond + "AND PtyNum like '" + PtyNum + "%'";
                        }
                        if (grpId != "") {
                            filterCond = filterCond + " AND GroupNum like '" + grpId + "%'";
                        }
                        pageIndex = rgParties.get_currentPageIndex();
                        PageMethods.GetPtyList(rgParties.get_currentPageIndex(), rgParties.get_sortExpressions().toString(), filterCond, grpId, GetPtyListSuccess, GetPtyListFailure);
                        return false;
                    }

                    function GetPtyListSuccess(ptyList) {
                        var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                        if (ptyList.length > 0) {
                            if (ptyList[0].ErrMsg == "SUCCESS") {
                                rgParties.clearSelectedItems();
                                rgParties.set_virtualItemCount(ptyList[0].RowCount);
                                rgParties.set_dataSource(ptyList);
                                rgParties.dataBind();
                            }
                            else {
                                alert(ptyList[0].ErrMsg);
                            }
                        }
                        else {
                            PartyEmptyGrid();
                        }
                        $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                        $find("<%= rwParties.ClientID %>").set_width(document.getElementById("<%= rgParties.ClientID %>").clientWidth + 50 + "px");
                        $find("<%= ralpCignaC4DED600.ClientID %>").hide("<%= rgParties.ClientID %>");
                        return false;
                    }

                    function GetPtyListFailure(result) {
                        alert(result.get_message());
                    }

                    function rgParties_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                        var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                        var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                        var DOB = $find("<%= rdpDOB.ClientID %>").get_selectedDate();
                        var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                        var grpId = $find("<%= rtbNameMem.ClientID %>").get_value();
                        if (lastname == "" && name == "" && SSN == "" && DOB == null && PtyNum == "" && grpId == "") {
                            PartyEmptyGrid();
                        }
                        else {
                            BindPartyGrid();
                        }
                    }

                    function rbClear_OnClientClicked(sender, args) {
                        $find("<%= rtbLastName.ClientID %>").set_value("");
                        $find("<%= rtbFirstName.ClientID %>").set_value("");
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                        $find("<%= rtbNameMem.ClientID %>").set_value("");
                        $find("<%= rgParties.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rdpDOB.ClientID %>").set_selectedDate(null);
                        $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                        PartyEmptyGrid();
                    }

                    function rgParties_OnRowSelected(sender, args) {                      
                        var PtyID =args.get_item().get_dataItem()["PtyID"]
                        var GrpID = args.get_item().get_dataItem()["GrpID"]
                        var SSN = args.get_item().get_dataItem()["SSN"]
                        var DOB = args.get_item().get_dataItem()["DOB"]
                        $find("<%= rwParties.ClientID %>").close();
                        PageMethods.GetParties(PtyID, document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value, GrpID, SSN, DOB, document.getElementById("<%= hfVendor.ClientID%>").value, document.getElementById("<%= hfcerrxclmid.ClientID%>").value, GetPartiesSucess, GetpartiesFailure)
                    }

                    function GetPartiesSucess(result) {
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwParties.ClientID %>").close();
                            var vendor = document.getElementById("<%= hfVendor.ClientID%>").value;
                            if (vendor == "CIGNA")
                            {
                                document.getElementById("<%=hfcigrxclmdetid.ClientID%>").value = result.split("|")[1];
                            }
                            else if (vendor == "CERPASS")
                            {
                                document.getElementById("<%=hfcerrxclmid.ClientID%>").value = result.split("|")[1];
                            }
                            BindCignaC4DED600();
                        }
                        else {
                            alert(result.split("|")[1]);
                        }
                        $find("<%= ralpCignaC4DED600.ClientID%>").hide("<%= rwParties.ClientID%>");
                        return false;
                    }

                    function GetpartiesFailure(result) {
                        alert(result.get_message());
                    }

                    function rwParties_OnClientClose(sender, args) {
                        $find("<%= rgParties.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgParties.ClientID %>").get_masterTableView().dataBind();
                    }

                    function imgRecordString_OnClientClick(index) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        rgCignaC4DED600.clearSelectedItems();
                        rgCignaC4DED600.get_dataItems()[index].set_selected(true);
                        $find("<%= rwRecordString.ClientID %>").show();
                        return false;
                    }

                    function rwRecordString_OnClientShow(sender, args) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        var recordstring = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("record_string");
                        $find("<%= rtbRecordString.ClientID %>").set_value(recordstring);
                        return false;
                    }

                    function rwRecordString_OnClientClose(sender, args) {
                        return false;
                    }
                    // Void Column
                    function imgVoidReason_OnClientClick(index) {
                        var rfvMandateVoidReason = document.getElementById($find("<%= rtbVoidReason.ClientID%>").get_id().replace("rtbVoidReason", "rfvMandateVoidReason"));
                        $find("<%= rtbVoidReason.ClientID %>")._textBoxElement.readOnly = false;
                        ValidatorEnable(rfvMandateVoidReason, false);
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        rgCignaC4DED600.clearSelectedItems();
                        rgCignaC4DED600.get_dataItems()[index].set_selected(true);
                        $find("<%= rwVoidReason.ClientID %>").show();
                        return false;
                    }

                    function rwVoidReason_OnClientShow(sender, args) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        var grp_num = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("grp_num");
                        var patient_name = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("patient_name");
                        var dos = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("dos");
                        var oop_ind_amount = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("oop_ind_amount");
                        var ded_ind_amount = rgCignaC4DED600.get_selectedItems()[0].getDataKeyValue("ded_ind_amount");
                        var voidReason = document.getElementById("<%= hfVoidReason.ClientID%>").value
                        if (voidReason == "") {
                            $find("<%= rtbVoidReason.ClientID %>").set_value("");
                        }
                        else {
                            $find("<%= rtbVoidReason.ClientID %>").set_value(voidReason);
                        }
                        $find("<%= rtbGroupNumVoid.ClientID %>").set_value(grp_num);
                        $find("<%= rtbPatientNameVoid.ClientID %>").set_value(patient_name);
                        $find("<%= rtbDosVoid.ClientID %>").set_value(dos);
                        $find("<%= rtbOopVoid.ClientID %>").set_value(oop_ind_amount);
                        $find("<%= rtbDedVoid.ClientID %>").set_value(ded_ind_amount);
                        var rfvMandateVoidReason = document.getElementById($find("<%= rtbVoidReason.ClientID%>").get_id().replace("rtbVoidReason", "rfvMandateVoidReason"));
                        ValidatorEnable(rfvMandateVoidReason, false);
                        return false;
                        args.set_cancel(true);
                    }

                    function rwVoidReason_OnClientClose(sender, args) {
                        return false;
                    }

                    function rbVoidSave_OnClientClicked(sender, args) {
                        var rfvMandateVoidReason = document.getElementById($find("<%= rtbVoidReason.ClientID%>").get_id().replace("rtbVoidReason", "rfvMandateVoidReason"));
                        ValidatorEnable(rfvMandateVoidReason, true);
                        if (($find("<%= rtbVoidReason.ClientID  %>").get_value().trim() == "")) {
                            ValidatorEnable(rfvMandateVoidReason, true);
                            return false;
                        }
                        else {
                            ValidatorEnable(rfvMandateVoidReason, false);
                        }
                        PageMethods.VoidSave(document.getElementById("<%= hfcigrxclmdetid.ClientID%>").value, $find("<%= rtbVoidReason.ClientID %>").get_value().trim(), document.getElementById("<%= hfVendor.ClientID%>").value, document.getElementById("<%= hfcerrxclmid.ClientID%>").value,VoidSaveSuccess, VoidSaveFailure);
                    }

                    function VoidSaveSuccess(result) {
                        var rgCignaC4DED600 = $find("<%= rgCignaC4DED600.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result == "SUCCESS") {
                                BindCignaC4DED600();
                                rgCignaC4DED600_OnGridCreated($find("<%= rgCignaC4DED600.ClientID%>"), '');
                                $find( "<% =rwVoidReason.ClientID %>").close();
                            }
                            else {
                                alert(result);
                            }
                        }
                    }

                    function VoidSaveFailure(result) {
                        $find("<%= ralpCignaC4DED600.ClientID%>").hide("<%= tblCignaC4DED600.ClientID%>");
                        $find("<%= rwVoidReason.ClientID %>").close();
                        alert(result.get_message());
                    }

                    function rbVoidCancel_OnClientClicked(sender, args) {
                        $find("<%= rtbVoidReason.ClientID %>").clear();
                        $find("<%= rwVoidReason.ClientID %>").close();
                    }
                </script>

            </telerik:RadScriptBlock>
            <table id="tblCignaC4DED600" runat="server" width="99%" style="table-layout:fixed;">
                <tr>
                    <td>
                         <telerik:RadGrid ID="rgCignaC4DED600" runat="server" Width="100%"  GridLines="None" AlternatingItemStyle-VerticalAlign="Top"
                            AllowFilteringByColumn="true" AllowSorting="true" PageSize="100" AllowPaging="true" PagerStyle-AlwaysVisible="true">
                            <PagerStyle AlwaysVisible="true" PageSizeLabelText="Page Size: " Mode="NextPrevAndNumeric"  />
                            <ClientSettings Selecting-AllowRowSelect="true">
                               <Scrolling AllowScroll="true" UseStaticHeaders="true"/>
                                <ClientEvents OnGridCreated="rgCignaC4DED600_OnGridCreated" OnCommand="rgCignaC4DED600_OnCommand" OnRowSelected="rgCignaC4DED600_OnRowSelected"
                                    OnRowDataBound="rgCignaC4DED600_OnRowDataBound"/>
                            </ClientSettings>
                            <MasterTableView AllowMultiColumnSorting="true" AllowPaging="true" PageSize="100" PagerStyle-PageSizes="10,20,50,100"
                                AutoGenerateColumns="false" CommandItemDisplay="Top" AllowFilteringByColumn="true"  DataKeyNames="grp_id,pty_id" 
                                ClientDataKeyNames="grp_id,cig_rx_clm_det_id,cer_rx_clm_id,vendor,pln_prt_id,grp_Name,grp_num,dos,member_ssn,member_dob,ded_ind_amount,oop_ind_amount,patient_name,pty_id,record_string,err_mesg,record_status,void_reason,notes,name,first_name">
                                <NoRecordsTemplate>
                                    <div style="text-align: left">
                                        No records to display
                                    </div>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td align="left">
                                               <%-- CignaC4/DED600--%>
                                                <asp:LinkButton ID="lbGetDetails" runat="server" Text="Rx Claim" AutoPostBack="false"
                                                    ToolTip="Rx Claim">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                <asp:LinkButton ID="lnkCignaC4DED600ClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkCignaC4DED600ClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                <asp:LinkButton ID="lnkCignaC4DED600Filter" runat="server" Text="Show Filter" CommandName="ShowFilter" 
                                                    OnClientClick="return lnkCignaC4DED600ShowFilter_OnClientClick(this);">
                                                 </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                <asp:ImageButton ID="imgCignaC4DED600Refresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png" 
                                                    OnClientClick="return imgCignaC4DED600Refresh_OnClientClick(this);" CommandName="RebindGrid" Width="18px" Height="18px" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>                                    
                                    <telerik:GridBoundColumn DataField="vendor" FilterControlAltText="Filter vendor column"
                                        FilterControlWidth="68%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Vendor"
                                        SortExpression="vendor" UniqueName="vendor" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="9px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="13px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridBoundColumn> 
                                    <telerik:GridBoundColumn DataField="grp_num" FilterControlAltText="Filter grp_num column"
                                        FilterControlWidth="68%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Group Num"
                                        SortExpression="grp_num" UniqueName="grp_num" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="9px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="13px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridTemplateColumn DataField="patient_name" FilterControlAltText="Filter patient_name column"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Member Name"
                                        SortExpression="patient_name" UniqueName="patient_name" AutoPostBackOnFilter="true"> 
                                        <HeaderStyle Width="17px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="17px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn HeaderText=" " AllowFiltering="false" UniqueName="member_name" >                                      
                                          <ClientItemTemplate>
                                            <img id="imgPatientName" runat="server" ToolTip="View" src="../Picture/view.jpg"
                                                Width="18px" Height="18px" >
                                            </img>
                                        </ClientItemTemplate>
                                       <HeaderStyle Width="5px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="5px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="err_mesg" FilterControlAltText="Filter err_mesg column"
                                        FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Error Message"
                                        SortExpression="err_mesg" UniqueName="err_mesg" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="30px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="30px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>                                    
                                    <telerik:GridTemplateColumn HeaderText="Select Plan" AllowFiltering="false" Display="true" UniqueName="SelectPlan" AutoPostBackOnFilter="true">                                        
                                        <ClientItemTemplate>
                                            <img id="imgView" runat="server" ToolTip="View" src="../Picture/view.jpg"
                                                Width="18px" Height="18px" >
                                            </img>
                                        </ClientItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="5px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="5px" />
                                    </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="member_ssn" FilterControlAltText="Filter member_ssn column"
                                        FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Member SSN"
                                        SortExpression="member_ssn" UniqueName="member_ssn" AutoPostBackOnFilter="true"  ItemStyle-Wrap="true" >
                                        <HeaderStyle Width="10px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            />
                                        <ItemStyle Width="10px" HorizontalAlign="left" VerticalAlign="top"  />
                                         </telerik:GridBoundColumn>
                                       <telerik:GridTemplateColumn  DataField="record_string" HeaderText="Record" AllowFiltering="false" Display="true" UniqueName="RecordString" AutoPostBackOnFilter="true">
                                            <ClientItemTemplate>
                                            <img id="imgRecordString" runat="server" ToolTip="View" src="../Picture/view.jpg"
                                                Width="18px" Height="18px" >
                                            </img>
                                        </ClientItemTemplate>
                                        <HeaderStyle Width="6px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="5px" HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridDateTimeColumn DataField="member_dob" FilterControlAltText="Filter member_dob column"
                                        ShowFilterIcon="true" DataType="System.DateTime" HeaderText="Member DOB" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterDateFormat="MM-dd-yyyy" SortExpression="member_dob" UniqueName="member_dob"
                                        PickerType="None" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        FilterControlWidth="75%">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="12px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12px" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridDateTimeColumn DataField="dos" FilterControlAltText="Filter dos column"
                                        ShowFilterIcon="true" DataType="System.DateTime" HeaderText="DOS" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterDateFormat="MM-dd-yyyy" SortExpression="dos" UniqueName="dos"
                                        PickerType="None" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        FilterControlWidth="78%">
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="12px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="12px" />
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="ded_ind_amount" FilterControlAltText="Filter ded_ind_amount column"
                                        FilterControlWidth="72%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="DED"
                                        SortExpression="ded_ind_amount" UniqueName="ded_ind_amount" AutoPostBackOnFilter="true"  DataFormatString="{0:n2}">
                                        <HeaderStyle Width="10px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="10px" HorizontalAlign="Right" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="oop_ind_amount" FilterControlAltText="Filter oop_ind_amount column"
                                        FilterControlWidth="72%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="OOP"
                                        SortExpression="oop_ind_amount" UniqueName="oop_ind_amount" AutoPostBackOnFilter="true"  DataFormatString="{0:n2}">
                                        <HeaderStyle Width="10px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="10px" HorizontalAlign="Right" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="notes" FilterControlAltText="Filter notes column" Display="false"
                                        FilterControlWidth="72%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="notes"
                                        SortExpression="notes" UniqueName="notes" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="6px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="6px" HorizontalAlign="Right" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>
                                  <telerik:GridTemplateColumn DataField="void_reason" HeaderText="Void" AllowFiltering="false" Display="true" 
                                      UniqueName="VoidReason" AutoPostBackOnFilter="true">     
                                        <ClientItemTemplate>
                                            <img id="imgVoidReason" runat="server" ToolTip="View" src="../Picture/VoidClaim.png"
                                                Width="35px" Height="13px" >
                                            </img>  
                                        </ClientItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" Width="7px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="false" Width="5px" />
                                    </telerik:GridTemplateColumn>
                                     <telerik:GridBoundColumn DataField="name"  Display="false" UniqueName="name">                                        
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="first_name"  Display="false" UniqueName="first_name" >                         
                                    </telerik:GridBoundColumn>
                                  </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>                       
                    </td>
                </tr>
            </table>
            
            <telerik:RadWindow ID="rwCignaC4DED600" runat="server" Modal="true" VisibleStatusbar="false" Title="Select Plan"
                Behaviors="move,Resize,Close" Width="700px" Height="295px" KeepInScreenBounds="true" OnClientShow="rwCignaC4DED600_OnClientShow"  OnClientClose="rwCignaC4DED600_OnClientClose">
                <ContentTemplate>
                    <table id="tblCignaC4DED600Grid" runat="server">
                        <tr>
                            <td valign="top" style="width: 10px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Grp Num : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 100px">
                                <telerik:RadTextBox ID="rtbGroupNum" runat="server" Width="150px" Style="text-transform: uppercase" ReadOnly="true" 
                                    TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="20">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 20px">
                                <asp:Label ID="lblPatientName" runat="server" Text="Patient Name : " Width="100px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbPatientName" runat="server" Width="150px" Style="text-transform: uppercase" 
                                    TabIndex="2"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                         <tr>
                            <td valign="top" style="width: 130px">
                                <asp:Label ID="lblPartEffDate" runat="server" Text="Participant Eff Date : " Width="150px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 170px">
                                <telerik:RadTextBox ID="rtbPartEffDate" runat="server" Width="150px" Style="text-transform: uppercase"
                                    TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="20" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 150px">
                                <asp:Label ID="lblPartTermDate" runat="server" Text="Participant Term Date : " Width="150px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbPartTermDate" runat="server" Width="150px" Style="text-transform: uppercase" 
                                    TabIndex="4"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" ReadOnly="true" >
                                </telerik:RadTextBox>
                            </td>
                        </tr>                        
                        <tr>
                            <td valign="top" style="width: 80px">
                                <asp:Label ID="lblPlnEffDate" runat="server" Text="Plan Eff Date: ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 170px">
                                <telerik:RadTextBox ID="rtbPlnEffDate" runat="server" Width="150px" Style="text-transform: uppercase"
                                    TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="20" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="width: 50px">
                                <asp:Label ID="lblPlnTermDate" runat="server" Text="Plan Term Date : " >
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbPlnTermDate" runat="server" Width="150px" Style="text-transform: uppercase" 
                                    TabIndex="6"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>                            
                        <td valign="top" style="width: 70px">
                                <asp:Label ID="lblPln" runat="server" Text="Plan Num : ">
                                </asp:Label>
                            </td>
                            <td>
                             <telerik:RadComboBox ID="rcbPlanNum" runat="server" DropDownWidth="480px"  MarkFirstMatch="true" AutoPostBack="false" EnableLoadOnDemand ="true" HighlightTemplatedItems="true"
                    ChangeTextOnKeyBoardNavigation ="true" TabIndex="7" Width="150px" DataValueField="pln_prt_id" DataTextField="pln_num" OnClientItemsRequested="rcbPlanNum_OnClientItemsRequested" 
                        OnClientItemsRequesting="rcbPlanNum_OnClientItemsRequesting" MaxLength="60" OnClientSelectedIndexChanged="rcbPlanNum_OnClientSelectedIndexChanged"
                                 OnClientDropDownClosed="rcbPlanNum_OnClientDropDownClosed" EmptyMessage ="Select">
                                  <HeaderTemplate>
                            <table style="width: 450px ";>
                                <tr>
                                    <td align="left" style="width: 95px;" >
                                        <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 120px;" >
                                        <asp:Label ID="lblPartEffDate" runat="server" Text="Part Eff Date">
                                        </asp:Label>
                                    </td>
                                     <td align="left" style="width: 130px;">
                                        <asp:Label ID="lblPartTermDate" runat="server" Text="Part Term Date">
                                        </asp:Label>
                                    </td>
                                    <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblPlnEffDate" runat="server" Text="Pln Eff Date">
                                        </asp:Label>
                                    </td>
                                     <td align="left" style="width: 140px;">
                                        <asp:Label ID="lblPlnTermDate" runat="server" Text="Pln Term Date">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                                        <ClientItemTemplate>                                            
                                           <table  style="width: 450px "; >
                                                     <tr>
                                                   <td align="left" style="width: 95px;">
                                                        #= Text #
                                                    </td>
                                                         <td align="left" style="width: 120px;">
                                                        #= Attributes.effective_date #
                                                    </td>
                                                          <td align="left" style="width: 135px;" >
                                                        #= Attributes.termination_date #
                                                   </td>
                                                          <td align="left" style="width: 150px;" >
                                                        #= Attributes.Planeffdate #
                                                    </td>
                                                         
                                                          <td align="left" style="width: 140px;" >
                                                        #= Attributes.Plantermdate #
                                                    </td>                    
                                                        </tr>
                                                  </table>  
                                        </ClientItemTemplate>      
                                  <WebServiceSettings Path="CignaC4DED600.aspx" Method="GetPlan">
                                  </WebServiceSettings>
                                  </telerik:RadComboBox>
                                </td>
                            <td valign="top" style="width: 80px">
                                <asp:Label ID="lblDos" runat="server" Text="DOS : ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbDosDate" runat="server" Width="150px" Style="text-transform: uppercase" ReadOnly="true"
                                    TabIndex="8"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60">
                                </telerik:RadTextBox>
                            </td>     
                        </tr>
                       <tr>
                             <td  valign="top" style="width: 85px" >
                                <asp:Label ID="lblNotes" runat="server" Text="Notes : " Width="150px">
                                </asp:Label>
                            </td>
                              <td valign="top" style="width: 200px" colspan="3" >
                                 <telerik:RadTextBox ID="rtbNotes" runat="server" TextMode="MultiLine"  TabIndex="9"
                                            Width="480px" Height="80px" onkeydown="PreventBackSpaceTemp(this, event);"  MaxLength="4000">
                                        </telerik:RadTextBox>
                                  </br>
                                <asp:RequiredFieldValidator ID="rfvMandateNotes" runat="server" Display="Dynamic"
                                  ControlToValidate="rtbNotes" ErrorMessage="Please enter Notes" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                             <td>
                                 <asp:Label ID="lblMandateNotes" runat="server" Text="*" ForeColor="Red" valign="top"></asp:Label>
                             </td>
                          </tr>
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" AutoPostBack="false"
                                    OnClientClicked="rbPlanSave_OnClientClicked" TabIndex="10" Width="70px">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                    TabIndex="11" OnClientClicked="rbPlanCancel_OnClientClicked" >
                                </telerik:RadButton>
                            </td>
                            <td>
                                <asp:HiddenField ID="hfGrpId" runat="server" />
                                <asp:HiddenField ID="hfPtyId" runat="server" />
                                <asp:HiddenField ID="hfDosID" runat="server" />
                                <asp:HiddenField ID="hfRecordString" runat="server" />
                                <asp:HiddenField ID="hfcigrxclmdetid" runat="server" />
                                 <asp:HiddenField ID="hfcerrxclmid" runat="server" />
                                <asp:HiddenField ID="hfPatientPtyID" runat="server" />
                                <asp:HiddenField ID="hfPatientName" runat="server" />
                                <asp:HiddenField ID="hfGrpNum" runat="server" />
                                <asp:HiddenField ID="hfNotes" runat="server" />
                                <asp:HiddenField ID="hfVoidReason" runat="server" />
                                <asp:HiddenField ID="hfVendor" runat="server" />
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
             <telerik:RadWindow ID="rwEligibility" EnableShadow="true" Behaviors="Move,Close,Resize"
                OnClientClose="rwEligibility_OnClientClose" Width="950px" Height="520px" Top="20"
                Title="Eligibility" Modal="true" VisibleStatusbar="false" OnClientShow="rwEligibility_OnClientShow"
                KeepInScreenBounds="true" runat="server">
                <Shortcuts>
                    <telerik:WindowShortcut CommandName="Close" Shortcut="Esc" />
                </Shortcuts>
                <ContentTemplate>
                    <table id="tblEligibility" runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                    <td>
                    <table runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td style="width: 30%" valign="top">
                            </td>
                            <td style="width: 70%" valign="top">
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" valign="top">
                                <telerik:RadGrid ID="rgGroupInsured" GroupPanelPosition="Top" runat="server" AllowSorting="true"
                                    AutoGenerateColumns="false" Width="100%">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="rgGroupInsured_OnCommand" OnDataBound="Eligiblity_OnDataBound"
                                            OnRowSelected="rgGroupInsured_OnRowSelected" OnRowDataBound="rgGroupInsured_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" AllowMultiColumnSorting="true"
                                        ClientDataKeyNames="grp_ins_id" HeaderStyle-Font-Bold="true" AutoGenerateColumns="false">
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Group" DataField="grp_num" SortExpression="grp_num"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="name" SortExpression="name"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="200px" ItemStyle-Width="200px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Hire Date" DataField="hire_date" SortExpression="hire_date"
                                                DataFormatString="{0:d}" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Trm Dt" DataField="termination_date" ItemStyle-HorizontalAlign="Center"
                                                SortExpression="termination_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" DataFormatString="{0:d}" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="cobra_flag" HeaderText="COBRA?" UniqueName="cobra_flag">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                                                <ItemStyle Wrap="False" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Event" DataField="event_code" SortExpression="event_code"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" valign="top">
                                <asp:Label ID="lblPrtPln" runat="server" Text="Participating Plans"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2" valign="top">
                                <telerik:RadGrid ID="rgPartipatingPlan" runat="server" AllowSorting="true" GroupPanelPosition="Top"
                                    AutoGenerateColumns="false" Width="100%">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="true" />
                                        <ClientEvents OnCommand="rgPartipatingPlan_OnCommand" OnRowDataBound="rgPartipatingPlan_OnRowDataBound"
                                            OnDataBound="Eligiblity_OnDataBound" OnRowSelected="rgPartipatingPlan_OnRowSelected" />
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" ClientDataKeyNames="pln_prt_id">
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="pln_typ_code" HeaderText="Type" SortExpression="pln_typ_code"
                                                UniqueName="pln_typ_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="planparteffdate" HeaderText="Eff Dt" SortExpression="planparteffdate"
                                                UniqueName="planparteffdate">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="planparttrmdate" HeaderText="Trm Dt" SortExpression="planparttrmdate"
                                                UniqueName="planparttrmdate" DataFormatString="{0:d}">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                               <telerik:GridTemplateColumn DataField="secondary_insurance_flag" HeaderText="Secondary Insurance?"
                                                UniqueName="secondary_insurance_flag">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="True" />
                                                <ItemStyle Wrap="False" HorizontalAlign="Center" Width="70px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="run_out_date" HeaderText="Run Out" SortExpression="run_out_date"
                                                UniqueName="run_out_date" DataFormatString="{0:d}">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pln_num" HeaderText="Plan" SortExpression="pln_num"
                                                UniqueName="pln_num">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="grand_fathered_plan_flag" HeaderText="GFP?"
                                                UniqueName="grand_fathered_plan_flag">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" VerticalAlign="Top" />
                                                <ItemStyle Wrap="False" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="effective_date" HeaderText="Pln Eff" SortExpression="effective_date"
                                                UniqueName="effective_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="termination_date" AndCurrentFilterFunction="EqualTo"
                                                HeaderText="Pln Trm" SortExpression="termination_date" UniqueName="termination_date">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="false" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="pln_fnd_typ_code" HeaderText="Fund Type" SortExpression="pln_fnd_typ_code"
                                                UniqueName="pln_fnd_typ_code">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="description" HeaderText="Pln Desc" SortExpression="description"
                                                UniqueName="description">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="260px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" Wrap="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="billable_flag" HeaderText="Bill?" UniqueName="billable_flag">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                                                <ItemStyle Wrap="False" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 30%" valign="top">
                                <asp:Label ID="lblPrtNw" runat="server" Text="Participating Networks"></asp:Label>
                            </td>
                            <td style="width: 70%" valign="top">
                                <asp:Label ID="lblOtherCvg" runat="server" Text="Other Coverages"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 30%" valign="top">
                                <telerik:RadGrid ID="rgParticipatingNetworks" runat="server" AllowSorting="true"
                                    AllowPaging="false" AutoGenerateColumns="false" Width="100%">
                                    <ClientSettings EnablePostBackOnRowClick="false" Scrolling-AllowScroll="true" Selecting-AllowRowSelect="true"
                                        ClientEvents-OnCommand="rgParticipatingNetworks_OnCommand" Scrolling-UseStaticHeaders="true">
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <div style="width: 300px;">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Network" DataField="pty_num" SortExpression="pty_num"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="true" HeaderStyle-Width="80px" ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Eff Dt" DataField="effective_date" SortExpression="effective_date"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Trm Dt" DataField="termination_date" ItemStyle-HorizontalAlign="Center"
                                                SortExpression="termination_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                            <td style="width: 70%" valign="top">
                                <telerik:RadGrid ID="rgOtherCoverage" runat="server" AllowSorting="true" AllowPaging="false"
                                    AutoGenerateColumns="false" Width="100%">
                                    <ClientSettings EnablePostBackOnRowClick="false" Scrolling-AllowScroll="true" ClientEvents-OnCommand="rgOtherCoverage_OnCommand"
                                        Selecting-AllowRowSelect="true" ClientEvents-OnRowDataBound="rgOtherCoverage_OnRowDataBound"
                                        Scrolling-UseStaticHeaders="true" Scrolling-FrozenColumnsCount="1">
                                    </ClientSettings>
                                    <GroupingSettings CaseSensitive="false" />
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <div style="width: 300px;">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn HeaderText="Type" HeaderStyle-Font-Bold="true" UniqueName="OtherCvgType"
                                                AllowFiltering="false" ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="200px"
                                                ItemStyle-Width="200px">
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Plan" DataField="pln_typ_code" SortExpression="pln_typ_code"
                                                ItemStyle-HorizontalAlign="Left" HeaderStyle-HorizontalAlign=" Center" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Eff Dt" DataField="effective_date" SortExpression="effective_date"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" ItemStyle-HorizontalAlign="Center"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Trm Dt" DataField="termination_date" ItemStyle-HorizontalAlign="Center"
                                                SortExpression="termination_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="primary_flag" HeaderText="Primary?" UniqueName="primary_flag">
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60px" Wrap="False" />
                                                <ItemStyle Wrap="False" HorizontalAlign="Center" Width="60px" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Comments" DataField="comments" SortExpression="comments"
                                                FilterControlWidth="60%" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="300px"
                                                ItemStyle-Width="300px">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                        <ItemStyle Wrap="false" />
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>                                        
                    </td>
                    </tr>
                      
                  </table>                                      
                </ContentTemplate>
            </telerik:RadWindow>            
             <telerik:RadWindow ID="rwParties" runat="server" Title="Persons" VisibleStatusbar="false"
                Width="1290px" Height="290px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
                KeepInScreenBounds="true" OnClientClose="rwParties_OnClientClose">
                <ContentTemplate>
                    <table id="tblPartySearch" runat="server" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <asp:Label ID="lblSSN" runat="server" Text="SSN/ Member ID: "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbSSN" runat="server" Width="145px" MaxLength="12" TabIndex="1"
                                   ClientEvents-OnKeyPress="EnterKeyRestrict">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="145px" MaxLength="40"
                                    TabIndex="2" ClientEvents-OnKeyPress="EnterKeyRestrict" >
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblLastName" runat="server" Text="Name : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" MaxLength="40"
                                    TabIndex="3" ClientEvents-OnKeyPress="EnterKeyRestrict" >
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblGrpNumparties" runat="server" Text="Group Num : "></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbNameMem" runat="server" Width="145px" MaxLength="20"
                                    ClientEvents-OnKeyPress="EnterKeyRestrict" TabIndex="4">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblDOB" runat="server" Text="DOB :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpDOB" runat="server" Width="100px" Culture="en-US" MaxDate="01-01-3000"
                                    MinDate="01-01-1800">
                                    <DateInput ID="diDob" runat="server" TabIndex="5" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="EnterKeyRestrict">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblrwPtyNum" runat="server" Text="Party Num :"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbrwPtyNum" runat="server" Width="145px" MaxLength="20"
                                    ClientEvents-OnKeyPress="EnterKeyRestrict" TabIndex="6">
                                </telerik:RadTextBox>
                            </td>
                        </tr>                       
                        <tr>
                            <td colspan="4" align="center">
                                <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                                    OnClientClicked="rbPartyFind_OnClientClicked" TabIndex="7">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                                    TabIndex="8" OnClientClicked="rbClear_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4">
                                <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="true"
                                    Width="1250px" Font-Size="8pt" EnableViewState="false" PagerStyle-AlwaysVisible="true"
                                    PagerStyle-PageButtonCount="10" PageSize="50" PagerStyle-Mode="NumericPages">
                                    <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" Selecting-AllowRowSelect="true"
                                        ClientEvents-OnRowSelected="rgParties_OnRowSelected" Scrolling-AllowScroll="true"
                                        Scrolling-UseStaticHeaders="true">
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        ClientDataKeyNames="pty_id" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No Party records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                            </telerik:GridClientSelectColumn>
                                            <telerik:GridBoundColumn HeaderText="Party Num" DataField="PtyNum" SortExpression="PtyNum" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="150px"
                                                ItemStyle-Width="150px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="40px"
                                                ItemStyle-Width="40px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Name" DataField="LastName" SortExpression="LastName"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Member ID" DataField="MemberID" SortExpression="MemberID" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="90px"
                                                ItemStyle-Width="90px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Suffix" DataField="Suffix" SortExpression="Suffix"
                                                HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                HeaderStyle-Width="60px" ItemStyle-Width="60px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="DOB" DataField="DOB" SortExpression="DOB" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Group Num" DataField="GroupNum" SortExpression="GroupNum" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="85px"
                                                ItemStyle-Width="70px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Cobra Flag" DataField="cobra_flag" SortExpression="cobra_flag" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="50px"
                                                ItemStyle-Width="50px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Hire Date" DataField="hire_date" SortExpression="hire_date" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Termination Date" DataField="termination_date" SortExpression="termination_date" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                                ItemStyle-Width="80px">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="PtyID" Visible="false" DataField="PtyID">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn UniqueName="GrpID" Visible="false" DataField="GrpID">
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
             <telerik:RadWindow ID="rwRecordString" runat="server" Title="Record String" VisibleStatusbar="false"   
                Width="750px" Height="200px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
                KeepInScreenBounds="true" OnClientShow="rwRecordString_OnClientShow" OnClientClose="rwRecordString_OnClientClose">
                <ContentTemplate>
                    <table id="tblRecordstring" runat="server">
                      <tr>
                             <td id="tdRecordStringText" valign="top" style="width: 400px" colspan="3" runat="server">
                                 <telerik:RadTextBox ID="rtbRecordString" ReadOnly="true" runat="server" TextMode="MultiLine"
                                            Width="700px" Height="105px" onkeydown="PreventBackSpaceTemp(this, event);"  MaxLength="4000">
                                        </telerik:RadTextBox>
                            </td>
                          </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
                <telerik:RadWindow ID="rwVoidReason" runat="server" Modal="true" VisibleStatusbar="false" Title="Void"
                Behaviors="move,Resize,Close" Width="640px" Height="265px" KeepInScreenBounds="true" OnClientShow="rwVoidReason_OnClientShow" OnClientClose="rwVoidReason_OnClientClose">
                <ContentTemplate>
                    <table id="tblVoidReason" runat="server">
                        <tr>
                            <td >
                                <table>
                                    <tr>
                                        <td >
                                        <asp:Label ID="lblGrpNumVoid" runat="server" Text="Grp Num : " style="width:20px">
                                        </asp:Label>
                                        </td>
                                        <td style="padding-left : 37px">
                                        <telerik:RadTextBox ID="rtbGroupNumVoid" runat="server" Width="150px" Style="text-transform: uppercase;" ReadOnly="true" 
                                        TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        MaxLength="20" >
                                    </telerik:RadTextBox>
                                    </td>
                                         <td style="padding-left : 50px">
                                <asp:Label ID="lblPatientNameVoid" runat="server" Text="Patient Name : " style="width:20px">
                                </asp:Label>
                                </td>
                                  <td style="padding-left : 20px">
                                <telerik:RadTextBox ID="rtbPatientNameVoid" runat="server" Width="158px" Style="text-transform: uppercase" 
                                    TabIndex="2"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60" ReadOnly="true">
                                </telerik:RadTextBox>
                                </td>
                                     </tr>
                                        </table>
                                 <table>
                                    <tr>
                                        <td >
                                            <asp:Label ID="lblOopVoid" runat="server" Text="OOP : " style="width:20px">
                                            </asp:Label>
                                        </td>
                                  <td style="padding-left : 63px" >
                                        <telerik:RadTextBox ID="rtbOopVoid" runat="server" Width="150px" Style="text-transform: uppercase" ReadOnly="true" 
                                        TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        MaxLength="20">
                                        </telerik:RadTextBox>
                                 </td>
                                 <td style="padding-left : 50px" >
                                    <asp:Label ID="lblDedVoid" runat="server" Text="DED : " style="width:20px">
                                    </asp:Label>
                                </td>
                                <td style="padding-left : 73px">
                                    <telerik:RadTextBox ID="rtbDedVoid" runat="server" Width="158px" Style="text-transform: uppercase" ReadOnly="true" 
                                    TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="20">
                                    </telerik:RadTextBox>
                                </td>
                                  </tr>
                                </table>
                            <table>
                              <tr>
                                 <td >
                                    <asp:Label ID="lblDosVoid" runat="server" Text="DOS : " style="width:20px">
                                    </asp:Label>
                                </td> 
                               <td style="padding-left : 65px">
                                    <telerik:RadTextBox ID="rtbDosVoid" runat="server" Width="150px" Style="text-transform: uppercase" ReadOnly="true" 
                                    TabIndex="5"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60">
                                    </telerik:RadTextBox>
                                </td>      
                                   </tr>
                                </table>
                              <table>
                                    <tr>
                                      <td >
                                    <asp:Label ID="lblVoidReason" runat="server" Text="Void Reason : " style="width:18px">
                                    </asp:Label>
                                    </td>
                                        <td  style="padding-left : 19px">
                                        <telerik:RadTextBox ID="rtbVoidReason" runat="server" TextMode="MultiLine" TabIndex="6" 
                                        Width="467px" Height="80px" onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="4000">
                                        </telerik:RadTextBox>
                                    </br>
                                        <asp:RequiredFieldValidator ID="rfvMandateVoidReason" runat="server" Display="Dynamic"
                                        ControlToValidate="rtbVoidReason" ErrorMessage="Please Enter Void Reason" ForeColor="Red" ValidationGroup="vgVoidReason"></asp:RequiredFieldValidator>
                                    <td>
                                        <asp:Label ID="lblMandateVoidReason" runat="server" Text="*" ForeColor="Red" valign="top"></asp:Label>
                                    </td>
                                     </td>
                                    </tr>
                                </table>
                           <table>
                          <tr>
                            <td style="padding-left : 230px" align="center">
                                    <telerik:RadButton ID="rbVoidSave" runat="server" Text="Save" AutoPostBack="false" OnClientClicked="rbVoidSave_OnClientClicked" 
                                    TabIndex="7" Width="70px">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbVoidCancel" runat="server" Text="Cancel" AutoPostBack="false" OnClientClicked="rbVoidCancel_OnClientClicked" 
                                    TabIndex="8"  Width="70px" >
                                     </telerik:RadButton>
                            </td>
                          </tr>
                            </table>
                              </td>
                            </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>        
    </form>
</body>
</html>
