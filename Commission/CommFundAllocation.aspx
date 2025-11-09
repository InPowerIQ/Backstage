<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommFundAllocation.aspx.vb"
    Inherits="Commission_CommFundAllocation" %>

<%@ Register Src="~/Tools/ucSearchCommGroups.ascx" TagName="ucSearchCommGroups" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .RadButton_WebBlue .rbDecorated
        {
            width:60px;
            padding-left:0px;
            padding-right:0px;
            }
    </style>
</head>
<body>
    <form id="frmFundAlloc" runat="server">
    <telerik:RadScriptManager ID="rsmFundAlloc" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpFundAlloc" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramFundAlloc" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblFundAlloc">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblFundAlloc" LoadingPanelID="ralpFundAlloc" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbFundAlloc" runat="server">
            <script type="text/javascript">
                var browserWinHeight;
                var SelectedIndex;
                var AllowRowSelect = "Y";
                var agentPercentage = "";
                var commPercentage = "";
                var ecsPercentage = "";
                var ReceivedComm = "";                

                function imgFind_OnClientClicked(sender, args) {
                    ucSearchCommGroup();
                    return false;
                }

                function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID) {
                    document.getElementById("<%= hfCommGroupID.ClientID %>").value = CommGrpID;
                    document.getElementById("<%=btnSelectgroup.ClientID %>").click();
                }

                function rcbGroupSel_SelectedIndexChanged(sender, args) {
                    document.getElementById("<%=hfCommGroupID.ClientID %>").value = sender.get_value();
                    document.getElementById("<%=btnSelectgroup.ClientID %>").click();
                }

                function rcbGroupSel_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=btnClear.ClientID %>").click();
                    }
                }

                function pageLoad() {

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

                    rgPlan_OnGridCreated();
                    rgFundAllocation_OnGridCreated();
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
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

                function rgPlan_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPlan.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.21;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPlan.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgPlan.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPlan.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgPlan.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgPlan.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgFundAllocation_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgFundAllocation.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.36;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgFundAllocation.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFundAllocation.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgFundAllocation.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgFundAllocation.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                var alertFlag = "YES";
                function rcbPartiesRecp_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();


                }

                function rcbPartiesRecp_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {

                            var item = sender.findItemByValue(sender.findItemByValue(sender.get_value()));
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
                                    return false;
                                }
                            }
                        }
                    }

                }

                function rcbPartiesRecp_OnClientSelectedIndexChanged(sender, args) {
                    document.getElementById("<%= hfRecepPtyID.ClientID %>").value = sender.get_value();

                }                

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rntbAgenRecd_OnBlur(sender, args) {
                    agentPercentage = sender.get_value();
                    if (agentPercentage == "") {
                        agentPercentage = 0.00;
                        sender.set_value(agentPercentage);
                        return false;
                    }
                }

                function rntbAgenRecd_OnValueChanged(sender, args) {
                    agentPercentage = sender.get_value();
                    var AgentComm = $find(sender.get_id().replace("rntbAgenRecd", "rntbAgentComm")).get_value();
                    ReceivedComm = $telerik.findElement($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "lblProjComm").innerHTML;
                    ReceivedComm = parseFloat(ReceivedComm.replace(/,/g, ""));
                    if ((agentPercentage != "") && (AgentComm != "")) {
                        ecsPercentage = (agentPercentage / ReceivedComm) * AgentComm;
                        $find(sender.get_id().replace("rntbAgenRecd", "rntbPercentage")).set_value(ecsPercentage);
                        return false;
                    }
                    if ((agentPercentage == "") && (AgentComm != "")) {
                        ecsPercentage = 0.00;
                        $find(sender.get_id().replace("rntbAgenRecd", "rntbPercentage")).set_value(ecsPercentage);
                        return false;
                    }
                }

                function rntbAgentComm_OnBlur(sender, args) {

                    commPercentage = sender.get_value();
                    if (commPercentage == "") {
                        commPercentage = 0.00;
                        sender.set_value(commPercentage);
                    }
                    ReceivedComm = $telerik.findElement($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "lblProjComm").innerHTML;
                    ReceivedComm = parseFloat(ReceivedComm.replace(/,/g, ""));
                    if ((commPercentage == 0.00) || (agentPercentage == 0.00)) {
                        ecsPercentage = 0.00;
                        $find(sender.get_id().replace("rntbAgentComm", "rntbPercentage")).set_value(ecsPercentage);
                        return false;
                    }
                    else {
                        ecsPercentage = (agentPercentage / ReceivedComm) * commPercentage;
                        $find(sender.get_id().replace("rntbAgentComm", "rntbPercentage")).set_value(ecsPercentage);
                        return false;

                    }

                }


                function rntbPercentage_OnFocus(sender, args) {
                    ReceivedComm = $telerik.findElement($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "lblProjComm").innerHTML;
                    ReceivedComm = parseFloat(ReceivedComm.replace(/,/g, ""));
                    if ((commPercentage == 0.00) || (agentPercentage == 0.00)) {
                        ecsPercentage = 0.00;
                        sender.set_value(ecsPercentage);
                        return false
                    }
                    else {
                        ecsPercentage = (agentPercentage / ReceivedComm) * commPercentage;
                        sender.set_value(ecsPercentage);
                        return false
                    }
                }



                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                function radgrid_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function radgrid_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function AddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select the Group");
                        return false;
                    }
                    if ($find("<%= rgPlan.ClientID %>").get_selectedItems().length == 0) {
                        alert("Please select the Plan");
                        return false;

                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                }

                function rgFundAllocation_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgFundAllocation")) {
                            return false;
                        }
                    }

                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rgPlan_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgPlans")) {
                            return false;
                        }

                    }

                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }

                //-------------------Added by Sowndary for F4 option Begin------------------------------//

                // F4 option - Copy All Column values in selected row.
                function gridKeyDown(sender, eve) {
                    // while update not show the F4 option.                   
                    var rgFundAllocation = $find("<%= rgFundAllocation.ClientID %>");
                    if (eve.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                        if (rgFundAllocation.get_masterTableView().get_selectedItems().length > 0) {
                            if (rgFundAllocation.get_masterTableView().get_editItems().length == 0) {
                                $find("<%= rwSelectRecord.ClientID %>").show();
                                $find("<%= rwSelectRecord.ClientID %>").set_height(document.getElementById("<%= tblSelectCurrentRec.ClientID %>").clientHeight + 70);
                                $find("<%= rntbAgenRepRec.ClientID %>").set_value(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "AGENT_REP_RECD_PERCENT").innerText.trim());
                                $find("<%= rntbAgenRepRec.ClientID %>").focus();
                                $find("<%= rntbAgenRepComm.ClientID %>").set_value(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "AGENT_REP_COMM_PERCENT").innerText.trim());
                                $find("<%= rntECSAmount.ClientID %>").set_value(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "PERCENTAGE").innerText.trim());
                                $find("<%= rdpEfDate.ClientID %>").set_selectedDate(new Date(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "EFFECTIVE_DATE").innerText.trim()));
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "TERMINATION_DATE").innerText.trim() != "")
                                    $find("<%= rdptermdate.ClientID %>").set_selectedDate(new Date(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "TERMINATION_DATE").innerText.trim()));
                                else
                                    $find("<%= rdptermdate.ClientID %>").set_selectedDate(null);
                                $find("<%= rcbRecipient.ClientID %>").get_items().clear();
                                $find("<%= rcbRecipient.ClientID %>").clearSelection();
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "PARTIES.PTY_NUM").innerText.trim() != "") {
                                    $find("<%= rcbRecipient.ClientID %>").set_text(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName($find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_selectedItems()[0], "PARTIES.PTY_NUM").innerText.trim());
                                    $find("<%= rcbRecipient.ClientID %>").set_value(rgFundAllocation.get_masterTableView().get_selectedItems()[0].getDataKeyValue("RECIPIENT_PTY_ID"));
                                }
                                $find("<%= rcbGLAcc.ClientID %>").get_items().clear();
                                $find("<%= rcbGLAcc.ClientID %>").clearSelection();
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER").innerText.trim() != "") {
                                    $find("<%= rcbGLAcc.ClientID %>").set_text(rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER").innerText.trim());
                                    $find("<%= rcbGLAcc.ClientID %>").set_value(rgFundAllocation.get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_ACC_ID"));
                                }
                                if (rgFundAllocation.get_masterTableView().getCellByColumnUniqueName(rgFundAllocation.get_masterTableView().get_selectedItems()[0], "ALLOC_ADJUST_FLAG").getElementsByTagName("input")[0].checked == true) {
                                    document.getElementById("<%= cbAdjFlg.ClientID %>").checked = true;
                                }
                                else {
                                    document.getElementById("<%= cbAdjFlg.ClientID %>").checked = false;
                                }
                                Page_ClientValidate("vgFundAllocationF4");
                            }
                        }
                        else {
                            alert("Please select a record to copy");
                        }
                        eve.preventDefault();
                    }
                }

                function rbSaveRecord_OnClientClicked(sender, args) {
                    if (Page_ClientValidate("vgFundAllocationF4")) {
                        $find("<%= ralpFundAlloc.ClientID %>").show("<%= rwSelectRecord.ClientID %>_C");
                        var comm_pln_id = $find("<%= rgFundAllocation.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                        var rntbAgenRepRec = $find("<%= rntbAgenRepRec.ClientID %>").get_value();
                        var rntbAgenRepComm = $find("<%= rntbAgenRepComm.ClientID %>").get_value();
                        var rntECSAmount = $find("<%= rntECSAmount.ClientID %>").get_value();
                        var rdpEfDate = $find("<%= rdpEfDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        var rdptermdate;
                        if ($find("<%= rdptermdate.ClientID %>").get_selectedDate() != null)
                            rdptermdate = $find("<%= rdptermdate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        else
                            rdptermdate = "";
                        var rcbRecipient = $find("<%= rcbRecipient.ClientID %>").get_value();
                        var rcbGLAcc = $find("<%= rcbGLAcc.ClientID %>").get_value();
                        var cbAdjFlg
                        if (document.getElementById("<%= cbAdjFlg.ClientID %>").checked == true)
                            cbAdjFlg = "Y";
                        else
                            cbAdjFlg = "N";
                        PageMethods.SaveF4Record(comm_pln_id, rntbAgenRepRec, rntbAgenRepComm, rntECSAmount, rdpEfDate, rdptermdate, rcbRecipient, rcbGLAcc, cbAdjFlg, SaveF4RecordSuccess, SaveF4RecordFailure);
                    }
                    else {
                        $find("<%= rwSelectRecord.ClientID %>").set_height(document.getElementById("<%= tblSelectCurrentRec.ClientID %>").clientHeight + 70);
                    }
                }

                function SaveF4RecordSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {                        
                        alert(result.split("|")[1]);
                    }
                    else {
                        $find("<%= rwSelectRecord.ClientID %>").close();
                        $find("<%= rbCommFund.ClientID %>").set_value(result.split("|")[1]);
                        $find("<%= rbCommFund.ClientID %>").click();
                    }
                    $find("<%= ralpFundAlloc.ClientID %>").hide("<%= rwSelectRecord.ClientID %>_C");
                }

                 function SaveF4RecordFailure(result) {
                     $find("<%= ralpFundAlloc.ClientID %>").hide("<%= rwSelectRecord.ClientID %>_C");
                     alert(result.get_message());
                 }

                function rbCancelRecord_OnClientClicked(sender, args) {
                    $find("<%= rwSelectRecord.ClientID %>").close();
                }

                function cvRecipient_ClientValidationFunction(sender, args) {
                    var rcbRecipient = $find("<%= rcbRecipient.ClientID %>");
                    if (rcbRecipient.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function cvGLAcc_ClientValidationFunction(sender, args) {
                    var rcbGLAcc = $find("<%= rcbGLAcc.ClientID %>");
                    if (rcbGLAcc.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rntbAgenRepRec_OnBlur(sender, args) {
                    var agentPercentage;
                    agentPercentage = sender.get_value();
                    if (agentPercentage == "") {
                        agentPercentage = 0;
                    }
                    var receivedComm = $telerik.findElement($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "lblProjComm").innerHTML.toString().trim().replace(/,/g, "");
                    var rntbPercentage = $find(sender.get_id().replace("rntbAgenRepRec", "rntECSAmount"));
                    var commPercentage = $find(sender.get_id().replace("rntbAgenRepRec", "rntbAgenRepComm")).get_value();
                    if ((commPercentage == 0) || (agentPercentage == 0)) {
                        rntbPercentage.set_value(0);
                    }
                    else {
                        rntbPercentage.set_value((agentPercentage / receivedComm) * commPercentage);
                    }
                }

                function rntbAgenRepComm_OnBlur(sender, args) {
                    var commPercent = sender.get_value();
                    if (commPercent == "") {
                        commPercent = 0;
                    }
                    var receivedComm = $telerik.findElement($find("<%= rgPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element(), "lblProjComm").innerHTML.toString().trim().replace(/,/g, "");
                    var agentPercent = $find(sender.get_id().replace("rntbAgenRepComm", "rntbAgenRepRec")).get_value();
                    if ((commPercent == 0) || (agentPercent == 0)) {
                        $find(sender.get_id().replace("rntbAgenRepComm", "rntECSAmount")).set_value(0);
                    }
                    else {
                        $find(sender.get_id().replace("rntbAgenRepComm", "rntECSAmount")).set_value((agentPercent / receivedComm) * commPercent);
                    }
                }

                function rcbGLAcc_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                }

                function rcbRecipient_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGLAcc_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgFundAllocationF4");
                }
                //-------------------------------------F4 Option End--------------------------------------------------//
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFundAlloc" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="white-space: nowrap;">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Enter value for Find" OnClientClick="return imgFind_OnClientClicked(this);" />
                            </td>
                            <td>
                                <UC:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                            </td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblType" runat="server" Text="Type">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbReceivableType" runat="server" ReadOnly="true" MaxLength="20"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Width="90px">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <asp:Label ID="lblgrpNum" runat="server" Text="Group #">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGrpNum" runat="server" ReadOnly="true" Width="75px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td width="5px">
                            </td>
                            <td style="white-space: nowrap;">
                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name ">
                                </asp:Label>
                            </td>
                            <td>
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    EnabledStyle-HorizontalAlign="Left">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table id="tblPlans" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgPlan" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                    GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="True" AllowAutomaticUpdates="true"
                                    DataSourceID="edsPlans" AllowFilteringByColumn="False">
                                    <ValidationSettings ValidationGroup="vgPlans" />
                                    <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                                        <ClientEvents OnGridCreated="rgPlan_OnGridCreated" OnCommand="rgPlan_OnCommand" OnRowClick="radgrid_OnRowClick"
                                            OnRowSelecting="radgrid_OnRowSelecting" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_PLN_ID" CommandItemDisplay="Top"
                                        AllowMultiColumnSorting="true" DataSourceID="edsPlans" EditMode="Inplace">
                                        <CommandItemSettings ShowAddNewRecordButton="false" />
                                        <NoRecordsTemplate>
                                            <left>
                                                No Records to display.</left>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:Label ID="lblPlansFund" runat="server" Text="Plans" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkPlan" runat="server" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="CommPlansEdtCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLAN_TYPES.COMM_PLN_TYP_CODE column"
                                                HeaderText="Plan Type" SortExpression="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" UniqueName="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTypeCode" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                HeaderText="Policy Number" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPolicy" runat="server" SkinID="NoBold" Text='<%# Eval("POLICY_NUMBER") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARTIES2.PTY_NUM" FilterControlAltText="Filter PARTIES2.PTY_NUM column"
                                                AllowFiltering="True" HeaderText="Carrier" SortExpression="PARTIES2.PTY_NUM"
                                                UniqueName="PARTIES2.PTY_NUM" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPty2Name" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES2.PTY_NUM") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PROJ_COMM_PERCENT" FilterControlAltText="Filter PROJ_COMM_PERCENT column"
                                                HeaderText="Recd Comm %" SortExpression="PROJ_COMM_PERCENT" UniqueName="PROJ_COMM_PERCENT"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbProjCommPercent" NumberFormat-DecimalDigits="2"
                                                        MaxLength="14" runat="server" TabIndex="1" EnabledStyle-HorizontalAlign="Right"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        Width="80%" Text='<%# Bind("PROJ_COMM_PERCENT") %>' MinValue="0">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblEProjComm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br>
                                                    <asp:RequiredFieldValidator ID="rfvProjRecd" runat="server" ControlToValidate="rntbProjCommPercent"
                                                        ValidationGroup="vgPlans" Display="Dynamic" ErrorMessage="Please enter Recd Comm %"
                                                        Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProjComm" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("PROJ_COMM_PERCENT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px" />
                                                <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                DataType="System.DateTime" AllowFiltering="True" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                DataType="System.DateTime" AllowFiltering="True" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARTIES1.PTY_NUM" FilterControlAltText="Filter PARTIES1.PTY_NUM column"
                                                HeaderText="Agent" SortExpression="PARTIES1.PTY_NUM" UniqueName="PARTIES1.PTY_NUM"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPartyNum" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES1.PTY_NUM") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="RENEWAL_DATE" FilterControlAltText="Filter RENEWAL_DATE column"
                                                HeaderText="Renew Date" SortExpression="RENEWAL_DATE" UniqueName="RENEWAL_DATE"
                                                DataType="System.DateTime" AllowFiltering="True" AutoPostBackOnFilter="true"
                                                FilterControlWidth="70%" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRenewDate" runat="server" SkinID="NoBold" Text='<%# Eval("RENEWAL_DATE", "{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PRODUCT_TYPE" FilterControlAltText="Filter PRODUCT_TYPE column"
                                                HeaderText="Product Type" SortExpression="PRODUCT_TYPE" UniqueName="PRODUCT_TYPE"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProjType" runat="server" SkinID="NoBold" Text='<%# Eval("PRODUCT_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUP_TYPE" FilterControlAltText="Filter GROUP_TYPE column"
                                                HeaderText="Group Type" SortExpression="GROUP_TYPE" UniqueName="GROUP_TYPE" AllowFiltering="True"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrptype" runat="server" SkinID="NoBold" Text='<%# Eval("GROUP_TYPE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="120px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARTIES2.NAME" FilterControlAltText="Filter PARTIES2.NAME column"
                                                AllowFiltering="True" HeaderText="Carrier Name" SortExpression="PARTIES2.NAME"
                                                UniqueName="PARTIES2.NAME" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblITPartyName" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES2.NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARTIES1.NAME" FilterControlAltText="Filter PARTIES1.NAME column"
                                                HeaderText="Agent Name" SortExpression="PARTIES1.NAME" UniqueName="PARTIES1.NAME"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblITPartyNum" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES1.NAME") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="350px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="350px" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsPlans" runat="server" DefaultContainerName="CommissionEntities"
                                    EnableDelete="True" EnableFlattening="False" Include="PARTIES2,COMM_PLAN_TYPES,PARTIES1"
                                    OrderBy="it.EFFECTIVE_DATE" EnableInsert="True" EnableUpdate="True" EntitySetName="COMM_PLANS"
                                    EntityTypeFilter="COMM_PLANS" Where="it.COMM_GRP_ID=@COMM_GRP_ID">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="hfCommGroupID" Name="COMM_GRP_ID" PropertyName="Value"
                                            DbType="Int32" DefaultValue="0" />
                                    </WhereParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                    <table id="FundAllocation" runat="server">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgFundAllocation" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                    AllowFilteringByColumn="false"  GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                    GridLines="None" AllowSorting="True" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                    AllowAutomaticUpdates="True" DataSourceID="edsFundAllocation" onkeydown="gridKeyDown(this, event);">
                                    <ValidationSettings ValidationGroup="vgFundAllocation" />
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <ClientEvents OnGridCreated="rgFundAllocation_OnGridCreated" OnCommand="rgFundAllocation_OnCommand"
                                            OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="COMM_FND_ID,COMM_PLN_ID,ALLOC_ADJUST_FLAG,RECIPIENT_PTY_ID,COMM_ACC_ID" DataKeyNames="COMM_FND_ID" CommandItemDisplay="Top"
                                        EditMode="InPlace" AllowMultiColumnSorting="true" DataSourceID="edsFundAllocation">
                                        <CommandItemSettings AddNewRecordText="Add Fund Allocation" />
                                        <NoRecordsTemplate>
                                            <left>
                                                No Records to display.</left>
                                        </NoRecordsTemplate>
                                        <CommandItemTemplate>
                                            <table width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            OnClientClick="return AddNewButton_OnClientClick(this);" CommandName="InitInsert" />
                                                    </td>
                                                    <td style="width:110px; white-space:nowrap;">
                                                        <asp:LinkButton ID="lnkFundAllocation" runat="server" Text="Add Fund Allocation"
                                                            OnClientClick="return AddNewButton_OnClientClick(this);" CommandName="InitInsert"
                                                            SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="center">
                                                        <asp:Label ID="lblF4" runat="server" Text="Please click on the record & press F4 to copy" SkinID="NoBold"></asp:Label>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="FundAllocEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="AGENT_REP_RECD_PERCENT" DataType="System.Decimal"
                                                FilterControlAltText="Filter AGENT_REP_RECD_PERCENT column" HeaderText="Agent Rep Recd%"
                                                AllowFiltering="True" SortExpression="AGENT_REP_RECD_PERCENT" UniqueName="AGENT_REP_RECD_PERCENT"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <InsertItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbAgenRecd" NumberFormat-DecimalDigits="2" runat="server"
                                                        MaxLength="9" ClientEvents-OnValueChanged="rntbAgenRecd_OnValueChanged" ClientEvents-OnBlur="rntbAgenRecd_OnBlur"
                                                        TabIndex="1" EnabledStyle-HorizontalAlign="Right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="80%" Text='<%# Bind("AGENT_REP_RECD_PERCENT") %>'
                                                        MinValue="0">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblAgentRep" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br>
                                                    <asp:RequiredFieldValidator ID="rfvAgenRecd" runat="server" ControlToValidate="rntbAgenRecd"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please enter Agent Rep %"
                                                        Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblAgentRecd" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_RECD_PERCENT")) %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAgentRep" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_RECD_PERCENT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="AGENT_REP_COMM_PERCENT" DataType="System.Decimal"
                                                AllowFiltering="True" FilterControlAltText="Filter AGENT_REP_COMM_PERCENT column"
                                                HeaderText="Agent Rep Comm%" SortExpression="AGENT_REP_COMM_PERCENT" UniqueName="AGENT_REP_COMM_PERCENT"
                                                FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <InsertItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbAgentComm" NumberFormat-DecimalDigits="2" runat="server"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="9" ClientEvents-OnBlur="rntbAgentComm_OnBlur" TabIndex="2" EnabledStyle-HorizontalAlign="Right"
                                                        Width="80%" Text='<%# Bind("AGENT_REP_COMM_PERCENT") %>' MinValue="0">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblagentComm" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br>
                                                    <asp:RequiredFieldValidator ID="rfvAgentcomm" runat="server" ControlToValidate="rntbAgentComm"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please enter Agent Comm %"
                                                        Font-Size="11px" ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblAgentRepComm" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_COMM_PERCENT")) %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblAgentComm" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_COMM_PERCENT")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                                                HeaderText="Recipient" SortExpression="PARTIES.PTY_NUM" UniqueName="PARTIES.PTY_NUM"
                                                AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbPartiesRecp" runat="server" EmptyMessage="Select" Height="200px"
                                                        TabIndex="3" MarkFirstMatch="true" HighlightTemplatedItems="true" Width="80%"
                                                        AppendDataBoundItems="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPartiesRecp_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbPartiesRecp_OnClientItemsRequested" DropDownWidth="350px"
                                                        OnClientSelectedIndexChanged="rcbPartiesRecp_OnClientSelectedIndexChanged">
                                                        <WebServiceSettings Path="CommFundAllocation.aspx" Method="GetRecipientParties">
                                                        </WebServiceSettings>
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 150px;">
                                                                        <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 150px;">
                                                                        <asp:Label ID="lblName" runat="server" Text="Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            #= Text #
                                        </td>
                                       
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblRecepName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfRecpName" runat="server" ControlToValidate="rcbPartiesRecp"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please select Recipient"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblRecep" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.PTY_NUM") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRecipient" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.PTY_NUM") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="150px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER" FilterControlAltText="Filter COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER column"
                                                HeaderText="GL Number" SortExpression="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER"
                                                UniqueName="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER" FilterControlWidth="70%"
                                                AutoPostBackOnFilter="true" AllowFiltering="True">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbGLAccount" runat="server" Width="85%" DataSourceID="sdsGLAccount"
                                                        ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("COMM_ACC_ID") %>'
                                                        OnClientKeyPressing="OnClientKeyPressing" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                        Filter="StartsWith" DataTextField="COMM_GL_NUMBER" DataValueField="COMM_ACC_ID"
                                                        EmptyMessage="Select" DropDownWidth="350px" HighlightTemplatedItems="true" TabIndex="4">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td style="width: 100px">
                                                                        <asp:Label ID="lblGlAccHdr" runat="server" Text="GL Number"></asp:Label>
                                                                    </td>
                                                                    <td style="width: 100px">
                                                                        <asp:Label ID="lblGLDescHdr" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ItemTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td valign="top" style="width: 100px">
                                                                        <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_GL_NUMBER") %>'></asp:Label>
                                                                    </td>
                                                                    <td valign="top">
                                                                        <asp:Label ID="lblGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </ItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblGLStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                    <asp:RequiredFieldValidator ID="rfvGLAccount" runat="server" ControlToValidate="rcbGLAccount"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" InitialValue="" ErrorMessage="Please select GL Account"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblglnumberInterface" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGL" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PERCENTAGE" DataType="System.Decimal" FilterControlAltText="Filter PERCENTAGE column"
                                                HeaderText="ECS %" SortExpression="PERCENTAGE" UniqueName="PERCENTAGE" FilterControlWidth="70%"
                                                AllowFiltering="True" AutoPostBackOnFilter="true" AllowSorting="true">
                                                <InsertItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbPercentage" NumberFormat-DecimalDigits="2" runat="server"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                        MaxLength="9" TabIndex="5" ClientEvents-OnFocus="rntbPercentage_OnFocus" EnabledStyle-HorizontalAlign="Right"
                                                        Width="80%" Text='<%# Bind("PERCENTAGE") %>' MinValue="0">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblPercentage" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvInPercentage" runat="server" ControlToValidate="rntbPercentage"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please enter ECS %"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEcsPercent" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("PERCENTAGE")) %>'></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItEcsPercent" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("PERCENTAGE")) %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                    Width="70px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="70px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                AllowFiltering="True" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                AllowSorting="true">
                                                <InsertItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                                        <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblSterDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpEffDate"
                                                        ValidationGroup="vgFundAllocation" Display="Dynamic" ErrorMessage="Please enter Eff Date"
                                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItEffDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblEffdate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                AllowFiltering="True" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                AllowSorting="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblItTermDate" runat="server" SkinID="NoBold" Text='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                </ItemTemplate>
                                                <InsertItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                        <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="7" onkeydown="PreventBackSpaceTemp(this, event);">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:CompareValidator ID="cvTermDate" runat="server" ControlToCompare="rdpEffDate"
                                                        ForeColor="Red" ControlToValidate="rdpTermDate" Display="Dynamic" ErrorMessage="<br>Please enter the <br>Termination Date <br>greater than<br>Effective Date "
                                                        Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgFundAllocation">
                                                    </asp:CompareValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermEDate" runat="server" Width="90%" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                                        <DateInput ID="diDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" ValidationGroup="vgFundAllocation">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                    Width="100px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="ALLOC_ADJUST_FLAG" FilterControlAltText="Filter ALLOC_ADJUST_FLAG column"
                                                HeaderText="Adj ?" SortExpression="ALLOC_ADJUST_FLAG" UniqueName="ALLOC_ADJUST_FLAG"
                                                AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbAdjFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOC_ADJUST_FLAG").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbAdjFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                                        Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbAdj" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbAdjFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("ALLOC_ADJUST_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("ALLOC_ADJUST_FLAG", args.get_item().get_value(), "EqualTo");

                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbInAdjFLAG" runat="server" Checked='<%# If(Eval("ALLOC_ADJUST_FLAG") Is DBNull.Value, "False", IIF(Eval("ALLOC_ADJUST_FLAG")="Y","True","False")) %>'
                                                        TabIndex="8" />
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbInAdjFLAG" runat="server" Checked='<%# If(Eval("ALLOC_ADJUST_FLAG") Is DBNull.Value, "False", IIF(Eval("ALLOC_ADJUST_FLAG")="Y","True","False")) %>'
                                                        TabIndex="2" />
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbAdjFLAG" runat="server" Checked='<%# IIF(Eval("ALLOC_ADJUST_FLAG")="Y","True","False") %>'
                                                        Enabled="false" />
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="50px"
                                                    Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="FundaDelCmdClmn"
                                                ConfirmTextFormatString="Are you sure you want to delete Fund Allocation - {0}?"
                                                ConfirmTextFields="PARTIES.PTY_NUM" FilterControlAltText="Filter DelCmdClmn column">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsFundAllocation" runat="server" DefaultContainerName="CommissionEntities"
                                    EnableDelete="True" EnableFlattening="False" Include="PARTIES,COMM_INTERFACE_ACCOUNTS"
                                    OrderBy="it.PARTIES.PTY_NUM,it.EFFECTIVE_DATE" EnableInsert="True" EnableUpdate="True"
                                    EntitySetName="COMM_FUND_ALLOCATIONS">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="rgPlan" PropertyName="SelectedValue" DbType="Int32" />
                                    </WhereParameters>
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgPlan" PropertyName="SelectedValue" DefaultValue="0"
                                            Name="COMM_PLN_ID" DbType="Int32" />
                                        <asp:Parameter Name="ALLOC_ADJUST_FLAG" DbType="String" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:Parameter Name="ALLOC_ADJUST_FLAG" DbType="String" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                                <asp:SqlDataSource ID="sdsGLAccount" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	comm_gl_number
	, description
    , comm_acc_id
FROM
	comm_interface_accounts
ORDER BY
    comm_gl_number"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <UC:ucSearchCommGroups ID="ucSearchCommGroups" runat="server" />
                                <asp:HiddenField ID="hfCommGroupID" runat="server" />
                                <asp:HiddenField ID="hfRecepPtyID" runat="server" />
                                <asp:Button ID="btnSelectgroup" runat="server" Style="display: none;" />
                                <asp:Button ID="btnClear" runat="server" Style="display: none;" />
                                <asp:HiddenField ID="hfSaveChanges" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadButton ID="rbCommFund" runat="server" Value="" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <table id="tblSelectRecord" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwSelectRecord" runat="server" Modal="true" VisibleStatusbar="false"
                        Behaviors="Move, Close" AutoSizeBehaviors="Default" Title="Add Fund Allocation" Width="740px"
                        KeepInScreenBounds="true" Opacity="100">
                        <ContentTemplate>
                            <table id="tblSelectCurrentRec" runat="server" width="100%">                                
                                <tr>
                                    <td style="width: 105px; padding-left:10px;">
                                        <asp:Label ID="lblAgenreprec" runat="server" Text="Agent Rep Recd%"></asp:Label>
                                    </td>
                                    <td style="width: 150px;">
                                        <telerik:RadNumericTextBox ID="rntbAgenRepRec" runat="server" Font-Bold="false" Width="100px"
                                            MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="101" ClientEvents-OnBlur="rntbAgenRepRec_OnBlur">
                                                <EnabledStyle HorizontalAlign="Right" />
                                                <NumberFormat DecimalDigits="2" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblAgenreprecd" runat="server" Text="*" ForeColor="Red"></asp:Label>                                        
                                    </td>
                                    <td style="width: 113px;">
                                        <asp:Label ID="lblAgenrepcomm" runat="server" Text="Agent Rep Comm%">
                                        </asp:Label>
                                    </td>
                                    <td style="width: 150px;">
                                        <telerik:RadNumericTextBox ID="rntbAgenRepComm" runat="server" Font-Bold="false"
                                            Width="100px" MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="102" ClientEvents-OnBlur="rntbAgenRepComm_OnBlur">
                                                <EnabledStyle HorizontalAlign="Right" />
                                                <NumberFormat DecimalDigits="2" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblAgentComm" runat="server" Text="*" ForeColor="Red"></asp:Label>                                        
                                    </td>                                    
                                    <td style="width: 50px;">
                                        <asp:Label ID="lblECSAmoun" runat="server" Text="ECS %">
                                        </asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadNumericTextBox ID="rntECSAmount" runat="server" Font-Bold="false" Width="100px"
                                            MaxLength="6" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right;
                                            vertical-align: top" Value="0.00" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                            <NumberFormat DecimalDigits="2" />
                                        </telerik:RadNumericTextBox>
                                    </td>
                                </tr>       
                                <tr>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:RangeValidator ID="rvAgenRepRec" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                        ControlToValidate="rntbAgenRepRec" ValidationGroup="vgFundAllocationF4" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                        <asp:RequiredFieldValidator ID="rfvAgenreprecd" runat="server" ErrorMessage="Please enter Agent Recd%"
                                            ControlToValidate="rntbAgenRepRec" Display="Dynamic" Style="vertical-align: top;" Font-Size="11px"
                                            ForeColor="Red" ValidationGroup="vgFundAllocationF4"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:RangeValidator ID="rvAgenRepComm" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                        ControlToValidate="rntbAgenRepComm" ValidationGroup="vgFundAllocationF4" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                        <asp:RequiredFieldValidator ID="rfvAgentComm" runat="server" ErrorMessage="Please enter Agent Comm%"
                                            ControlToValidate="rntbAgenRepComm" Display="Dynamic" Style="vertical-align: top;" Font-Size="11px"
                                            ForeColor="Red" ValidationGroup="vgFundAllocationF4"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:RangeValidator ID="rvECSAmount" runat="server" MinimumValue="-999.99" MaximumValue="999.99"
                                                        ControlToValidate="rntECSAmount" ValidationGroup="vgFundAllocationF4" ForeColor="Red"
                                                        Display="Dynamic" Type="Currency" Text="Must be in range -999.99 to 999.99"></asp:RangeValidator>
                                    </td>
                                </tr>                     
                                <tr>                                    
                                    <td style="padding-left:10px;">
                                        <asp:Label ID="lblrecipient" runat="server" Text="Recipient"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbRecipient" runat="server" Filter="StartsWith" EnableLoadOnDemand="true"
                                            ChangeTextOnKeyBoardNavigation="true" Height="300px" Width="130px" DropDownWidth="500px"
                                            HighlightTemplatedItems="true" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                            TabIndex="103" OnClientItemsRequesting="rcbRecipient_OnClientItemsRequesting" OnClientItemsRequested="rcbPartiesRecp_OnClientItemsRequested"
                                            OnClientSelectedIndexChanged="rcbGLAcc_OnClientSelectedIndexChanged">
                                            <WebServiceSettings Path="CommFundAllocation.aspx" Method="GetRecipientParties">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table id="tblhdrrecp" runat="server" width="470px">
                                                    <tr>
                                                        <td style="width: 170px">
                                                            <asp:Label ID="lblPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblname" runat="server" Text="Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            #= Text #
                                        </td>
                                       
                                        <td align="left" valign="top" style="width: 150px; white-space: normal;">
                                            #= Attributes.name #
                                        </td>
                                    </tr>
                                </table>
                                            </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblRecpName" runat="server" Text="*" ForeColor="Red"></asp:Label>                                        
                                    </td>
                                    <td>
                                        <asp:Label ID="lblGl" runat="server" Text="GL Number"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbGLAcc" runat="server" Filter="StartsWith" EnableLoadOnDemand="true"
                                            ChangeTextOnKeyBoardNavigation="true" Height="300px" Width="130px" DropDownWidth="500px"
                                            HighlightTemplatedItems="true" DataTextField="COMM_GL_NUMBER" MarkFirstMatch="true"
                                            DataValueField="COMM_ACC_ID" OnClientKeyPressing="OnClientKeyPressing" TabIndex="104" OnClientItemsRequesting="rcbGLAcc_OnClientItemsRequesting"
                                            OnClientItemsRequested="rcbPartiesRecp_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGLAcc_OnClientSelectedIndexChanged">
                                            <WebServiceSettings Path="CommFundAllocClient.aspx" Method="GetGLAccount">
                                            </WebServiceSettings>
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 170px">
                                                            <asp:Label ID="lblGlAccountHdr" runat="server" Text="GL Number"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblGLDescpHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 100px; ">
                                                                 #= Text #
                                                            </td>                                                           
                                                             <td align="left" valign="top" >
                                                                 #= Attributes.description #     
                                                            </td>
                                                        </tr>
                                                     </table>
                                        </ClientItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblGLacct" runat="server" Text="*" ForeColor="Red"></asp:Label>                                        
                                    </td>   
                                    <td>
                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpEfDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'>
                                            <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="105" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblEfDate" runat="server" Text="*" ForeColor="Red"></asp:Label>                                        
                                    </td>                                 
                                </tr>
                                <tr>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:CustomValidator ID="cvRecipient" runat="server" ControlToValidate="rcbRecipient"
                                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select Recipient"
                                                        ValidationGroup="vgFundAllocationF4" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvRecipient_ClientValidationFunction"></asp:CustomValidator>
                                    </td>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:CustomValidator ID="cvGLAcc" runat="server" ControlToValidate="rcbGLAcc"
                                                        Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select GL Acc."
                                                        ValidationGroup="vgFundAllocationF4" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvGLAcc_ClientValidationFunction"></asp:CustomValidator>
                                    </td>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:RequiredFieldValidator ID="rfvEfDate" runat="server" ControlToValidate="rdpEfDate"
                                            ValidationGroup="vgFundAllocationF4" Display="Dynamic" ErrorMessage="Please enter Eff Date"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>                                                                  
                                    <td style="padding-left:10px;">
                                        <asp:Label ID="lbltermDate" runat="server" Text="Term Date"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdptermdate" runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'>
                                            <DateInput ID="ditrmdate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="106" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td style="width: 40px;">
                                        <asp:Label ID="lblAdj" runat="server" Text="Adj?"></asp:Label>
                                    </td>
                                    <td>
                                        <asp:CheckBox ID="cbAdjFlg" runat="server" TabIndex="107"/>
                                    </td>
                                </tr>
                                <tr>
                                    <td valign="top"></td>
                                    <td valign="top">
                                        <asp:CompareValidator ID="cvTrmDate" runat="server" ControlToCompare="rdpEfDate"
                                             ForeColor="Red" ControlToValidate="rdptermdate" Display="Dynamic" ErrorMessage="Term Date should be greater than Eff Date "
                                             Operator="GreaterThanEqual" Type="Date" ValidationGroup="vgFundAllocationF4" Font-Size="11px">
                                        </asp:CompareValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="6" align="center">
                                        <telerik:RadButton ID="rbSaveRecord" runat="server"  AutoPostBack="false" Text="Save" TabIndex="108" 
                                            CausesValidation="true" ValidationGroup="vgFundAllocationF4" OnClientClicked="rbSaveRecord_OnClientClicked">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancelRecord" runat="server"  Text="Cancel" CausesValidation="false"  
                                            AutoPostBack="false" OnClientClicked="rbCancelRecord_OnClientClicked" TabIndex="109">
                                        </telerik:RadButton>                                     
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
