<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetUpOnlineEnrollmentOptions.aspx.vb"
    Inherits="Groups_SetUpOnlineEnrollmentOptions" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucOnlineEnrollBenefitClasses.ascx" TagName="ucOnlineEnrollBenefitClasses"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmStUpOnlineEnrollOptions" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmSetUpOnlEnroptions" runat="server">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbSetUpOnlEnroptions" runat="server">
                <script language="javascript" type="text/javascript">
                    var PlanRowIndex;
                    var AllowRowSelect = "Y";
                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        rgStUpOnEnrPlans_GridCreated($find("<%= rgStUpOnEnrPlans.ClientID %>"), '');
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


                    function imgFind_OnClientClick(sender) {
                        if ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_editItems().length > 0) {
                        alert("Please save or cancel the Plan changes");
                        return false;
                    }
                    var grid = $find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                            alert("Please save or cancel the Contributions Per Payroll changes");
                            return false;
                        }
                    }
                    if ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted()) {
                            alert("Please save or cancel the Benefit Class Changes");
                            return false;
                        }
                        else {
                            ucSearchGroup("", "N");
                            return false;
                        }
                    }

                    function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                        document.getElementById('<%= hfGrpID.ClientID %>').value = GrpID;
                    document.getElementById("<%=ucOnlineEnrollBenefitClasses.ClientID %>_hfBenefClsGrpID").value = GrpID;
                    $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                    $find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().rebind();
                    }

                    function Group_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                        document.getElementById("<%=ucOnlineEnrollBenefitClasses.ClientID %>_hfBenefClsGrpID").value = sender.get_value();
                            document.getElementById("btnGrpSel").click();
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%=ucOnlineEnrollBenefitClasses.ClientID %>_hfBenefClsGrpID").value = "";
                            document.getElementById("btnGrpSel").click();
                        }
                    }

                    function Group_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_editItems().length > 0) {
                        alert("Please save or cancel the Plan changes");
                        args.set_cancel(true);
                    }
                    var grid = $find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                            alert("Please save or cancel the Contributions Per Payroll changes");
                            args.set_cancel(true);
                        }
                    }
                    if ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted()) {
                            alert("Please save or cancel the Benefit Class Changes");
                            args.set_cancel(true);
                        }
                    }


                    function rgStUpOnEnrPlans_GridCreated(sender, args) {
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
                        var browserWinHeight = browserWinHeight - 320;
                        var scrollArea = $find("<%= rgStUpOnEnrPlans.ClientID %>").GridDataDiv;
                    var dataHeight = $find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_element().clientHeight;
                        var decideHt = (browserWinHeight * 0.4);
                        if (decideHt < 50)
                            decideHt = 50;

                        if (scrollArea != null) {

                            if (decideHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = decideHt + "px";
                            }
                        }
                    }

                    function rtsOnlineEnrollInfo_OnClientTabSelecting(sender, args) {
                        if (($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll").get_editItems().length > 0) || ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll").get_masterTableView().get_isItemInserted())) {
                        alert("Please save or cancel the Contributions Per Payroll Changes");
                        args.set_cancel(true);
                    }
                    else if (($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_editItems().length > 0) || ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted())) {
                        alert("Please save or cancel the Benefit Class Changes");
                        args.set_cancel(true);
                    }

                    if ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_editItems().length > 0) {
                        alert("Please save or cancel the Plan changes");
                        args.set_cancel(true);
                    }
                    else {
                        rgBenCon_GridCreated($find("<%= ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass"), '');
                        rgBenCon_GridCreated($find("<%= ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll"), '');
                        }
                    }

                    function rgStUpOnEnrPlans_OnRowClick(sender, args) {

                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            PlanRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }

                    function rgStUpOnEnrPlans_OnRowSelecting(sender, args) {
                        if (AllowRowSelect == "Y") {
                            var grid = $find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll");
                        if (grid.get_batchEditingManager() != null) {
                            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                                alert("Please save or cancel the Contributions Per Payroll changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[PlanRowIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }
                        }

                        if (($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_editItems().length > 0) || ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_insertItem() != null)) {
                                alert("Please save or cancel the Benefit Class Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                AllowRowSelect = "N";
                                sender.get_masterTableView().get_dataItems()[PlanRowIndex].set_selected(true);
                                AllowRowSelect = "Y"
                            }
                        }
                    }

                    function imgInsNewEmp_OnClientClick(sender) {
                        if (($find("<%= rgStUpOnEnrPlans.ClientID %>").get_editItems().length > 0) || ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_isItemInserted())) {
                        alert("Please save or cancel the Plan Changes");
                        return false;
                    }
                    else if (document.getElementById("<%= hfPlnID.ClientId %>").value == "") {
                            alert("Please select a Plan");
                            return false;
                        }
                    }

                    function rcbPayrollCde_OnClientSelectedIndexChanged(sender, eventArgs) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById(sender.get_id().replace("rcbPayrollCde", "lblEdPayrollDesc")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblItPayrollDesc").innerHTML;
                        }
                    }

                    function rcbPayrollCde_OnClientDropDownClosed(sender, eventArgs) {
                        if (sender.get_value() == "") {
                            document.getElementById(sender.get_id().replace("rcbPayrollCde", "lblEdPayrollDesc")).innerHTML = "";
                        }
                    }

                    function rgGrpBenefitClass_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgGrpBenefclass")) {
                                args.set_cancel(true);
                            }
                        }
                        else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                            Page_BlockSubmit = false;
                        }

                        if ((args.get_commandName() == "RebindGrid") || (args.get_commandName() == "Sort")) {
                            if ((sender.get_masterTableView().get_isItemInserted()) || (sender.get_masterTableView().get_editItems().length > 0)) {
                                alert("Please save or cancel changes");
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rgGrpBenefitClass_GridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                        if (120 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = 120 + "px"
                            sender.GridHeaderDiv.style.marginRight = "17px";
                            sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rwBenefitClass.ClientID %>") != null) {
                        $find("<%= rwBenefitClass.ClientID %>").set_height($find("<%= rwBenefitClass.ClientID %>" + "_C_rgGrpBenefitClass").get_element().clientHeight + 80 + "px");
                        }
                    }

                    function rwBenefitClass_OnClientShow(sender, args) {
                        rgGrpBenefitClass_GridCreated($find("<%= rwBenefitClass.ClientID %>" + "_C_rgGrpBenefitClass"), '');
                    }

                    function rwBenefitClass_OnClientClose(sender, args) {
                        document.getElementById("<%= hfShowBenClass.ClientID %>").value = "";
                    }

                    function rwBenefitClass_OnClientBeforeClose(sender, args) {
                        var rgGrpBenefitClass = $find("<%= rgGrpBenefitClass.ClientID %>").get_masterTableView();
                        if ((rgGrpBenefitClass.get_insertItem() != null) || (rgGrpBenefitClass.get_editItems().length > 0)) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                    }

                    function rbBenefitClasses_OnClientClicking(sender, args) {
                        if ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel the Plan changes");
                        args.set_cancel(true);
                    }
                    if (($find("<%= ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_editItems().length > 0) || ($find("<%= ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted())) {
                        alert("Please save or cancel the Benefit Class Changes");
                        args.set_cancel(true);
                    }
                    var grid = $find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                            alert("Please save or cancel the Contributions Per Payroll changes");
                            args.set_cancel(true);
                        }
                    }

                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                    }
                    else {
                        document.getElementById("<%= hfShowBenClass.ClientID %>").value = "SHOW_BEN";
                        }
                    }

                    function rgStUpOnEnrPlans_OnCommand(sender, args) {
                        var grid = $find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                            alert("Please save or cancel the Contributions Per Payroll changes");
                            args.set_cancel(true);
                            return false;
                        }
                    }
                    if (args.get_commandName() == "Edit") {
                        if (($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_editItems().length > 0) || ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted())) {
                            alert("Please save or cancel the Benefit Class Changes");
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Sort") {
                        if ((sender.get_masterTableView().get_isItemInserted()) || (sender.get_masterTableView().get_editItems().length > 0)) {
                            alert("Please save or cancel changes");
                            args.set_cancel(true);
                        }
                        else if (($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_editItems().length > 0) || ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted())) {
                                alert("Please save or cancel the Benefit Class Changes");
                                args.set_cancel(true);
                            }
                        }

                        if (args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgStPlans")) {
                                args.set_cancel(true);
                            }
                        }
                        else if (args.get_commandName() == "CancelUpdate") {
                            Page_BlockSubmit = false;
                        }
                    }

                    function imgbtnSave_OnClientClick(sender) {
                        if ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the Plan changes");
                            return false;
                        }
                        if (!Page_ClientValidate("vgOnlineEnrInfo"))
                            return false;
                    }

                    function imgbtnDelete_OnClientClick(sender) {
                        if ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                            alert("Please save or cancel the Plan changes");
                            return false;
                        }
                    }

                    function imgplanRefresh_OnClientClick(sender) {
                        if (($find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_isItemInserted()) || ($find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                        alert("Please save or cancel changes")
                        return false;
                    }
                    var grid = $find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgContriPerPayroll");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                            alert("Please save or cancel the Contributions Per Payroll changes");
                            return false;
                        }
                    }
                    if (($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_editItems().length > 0) || ($find("<%=ucOnlineEnrollBenefitClasses.ClientID %>_rgPlnBenefClass").get_masterTableView().get_isItemInserted())) {
                            alert("Please save or cancel the Benefit Class Changes");
                            return false;
                        }
                    }

                    function rcbComboBox_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function cbInsAutoEnroll_OnClick(sender, args) {
                        var planTypCode = $find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLAN_TYPES.PLN_TYP_CODE");
                        //if (sender.checked == true && (planTypCode == "LIFE" || planTypCode == "ADD")) {
                        //    document.getElementById(sender.id.replace("cbInsAutoEnroll", "tdInsRequiredBeneficiary")).style.display = '';
                        //}
                        //else {
                        //    document.getElementById(sender.id.replace("cbInsAutoEnroll", "cbInsRequiredBeneficiary")).checked = false;
                        //    document.getElementById(sender.id.replace("cbInsAutoEnroll", "tdInsRequiredBeneficiary")).style.display = 'none';
                        //}
                    }

                    function cbEditAutoEnroll_OnClick(sender, args) {
                        var planTypCode = $find("<%= rgStUpOnEnrPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("PLAN_TYPES.PLN_TYP_CODE");
                        //if (sender.checked == true && (planTypCode == "LIFE" || planTypCode == "ADD")) {
                        //    document.getElementById(sender.id.replace("cbEditAutoEnroll", "tdEditRequiredBeneficiary")).style.display = '';
                        //}
                        //else {
                        //    document.getElementById(sender.id.replace("cbEditAutoEnroll", "cbEditRequiredBeneficiary")).checked = false;
                        //    document.getElementById(sender.id.replace("cbEditAutoEnroll", "tdEditRequiredBeneficiary")).style.display = 'none';
                        //}
                    }

                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxLoadingPanel ID="ralpSetUpOnEnroll" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramSetUpOnEnroll" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblSetUpOnEnroll">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSetUpOnEnroll" LoadingPanelID="ralpSetUpOnEnroll" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnGrpSel">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSetUpOnEnroll" LoadingPanelID="ralpSetUpOnEnroll" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rbBenefitClasses">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblSetUpOnEnroll" LoadingPanelID="ralpSetUpOnEnroll" />
                            <telerik:AjaxUpdatedControl ControlID="tb1BenefitClass" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblSetUpOnEnroll" runat="server" width="100%" style="table-layout: fixed;">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td style="padding-left: 12px">
                                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                        ToolTip="Search Groups" OnClientClick="return imgFind_OnClientClick(this);" />
                                </td>
                                <td style="padding-left: 10px">
                                    <asp:Label ID="lblSetUpGrp" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td style="padding: 5px">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td style="padding-left: 30px">
                                    <asp:Label ID="lblSetUpName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td style="padding: 5px">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                                        onkeydown="PreventBackSpaceTemp(this,event)" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbBenefitClasses" runat="server" Text="Benefit Classes" AutoPostBack="true"
                                        OnClientClicking="rbBenefitClasses_OnClientClicking" Width="90px">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Button ID="btnGrpSel" runat="server" Style="display: none;" />
                                    <asp:HiddenField ID="hfGrpID" runat="server" />
                                    <asp:HiddenField ID="hfPlnID" runat="server" />
                                    <asp:HiddenField ID="hfShowBenClass" runat="server" />
                                    <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table id="tb1SetUpOnPlans" runat="server" width="100%" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgStUpOnEnrPlans" runat="server" CellSpacing="-1" DataSourceID="edsSetUpOnlinePlans"
                                        AllowFilteringByColumn="false" GridLines="None" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                        AllowAutomaticUpdates="True" Width="100%" AllowSorting="true">
                                        <ValidationSettings ValidationGroup="vgStPlans" />
                                        <ClientSettings EnablePostBackOnRowClick="true">
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" FrozenColumnsCount="4" />
                                            <ClientEvents OnGridCreated="rgStUpOnEnrPlans_GridCreated" OnRowSelecting="rgStUpOnEnrPlans_OnRowSelecting"
                                                OnRowClick="rgStUpOnEnrPlans_OnRowClick" OnCommand="rgStUpOnEnrPlans_OnCommand" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_ID" DataSourceID="edsSetUpOnlinePlans"
                                            EditMode="InPlace" CommandItemDisplay="Top" AllowMultiColumnSorting="True" ClientDataKeyNames="PLAN_TYPES.PLN_TYP_CODE">
                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                            <CommandItemTemplate>
                                                <table id="tblPlanCmItmTmplte" runat="server" width="100%">
                                                    <tr>
                                                        <td align="left" style="white-space: nowrap;">
                                                            <asp:Label ID="lblCmdItemTempl" runat="server" Text="Plans"></asp:Label>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkPlansClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" OnClientClick="return imgplanRefresh_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 63px">
                                                            <asp:LinkButton ID="lnkPlansLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter" OnClientClick="return imgplanRefresh_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgplanRefresh_OnClientClick(this);" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="SetUpOnEnrPlansEdit"
                                                    HeaderStyle-Width="50px">
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn DataField="PLAN_TYPES.PLN_TYP_CODE" FilterControlAltText="Filter PLAN_TYPES.PLN_TYP_CODE column"
                                                    HeaderText="Plan Type" SortExpression="PLAN_TYPES.PLN_TYP_CODE" UniqueName="PLAN_TYPES.PLN_TYP_CODE"
                                                    AutoPostBackOnFilter="true">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblSetPlanTypes" SkinID="NoBold" runat="server" Text='<%# Eval("PLAN_TYPES.PLN_TYP_CODE") %>' />
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrPlnType" runat="server" SkinID="NoBold" Text='<%#Eval("PLAN_TYPES.PLN_TYP_CODE")%>'>
                                                        </asp:Label>
                                                    </EditItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PLN_NUM" FilterControlAltText="Filter PLN_NUM column"
                                                    HeaderText="Plan Num" SortExpression="PLN_NUM" UniqueName="PLN_NUM" AutoPostBackOnFilter="true"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70px">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrPlnNum" runat="server" Text='<%# Eval("PLN_NUM") %>' SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblSetUpOnlinePlanNum" runat="server" SkinID="NoBold" Text='<%# Eval("PLN_NUM") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="110px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="110px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE" FilterControlAltText="Filter PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE column"
                                                    HeaderText="Fund Type" SortExpression="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE" UniqueName="PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrPlnFundType" runat="server" Text='<%# Eval("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblSetUpOnlinePlnFundType" runat="server" SkinID="NoBold" Text='<%# Eval("PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="110px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="110px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridDateTimeColumn DataField="EFFECTIVE_DATE" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                    FilterControlWidth="85px" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                    ReadOnly="true" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                    SortExpression="EFFECTIVE_DATE" FilterDateFormat="MM-dd-yyyy" UniqueName="EffDate"
                                                    ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                                    ItemStyle-Wrap="false">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridDateTimeColumn DataField="TERMINATION_DATE" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                    FilterControlWidth="85px" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" PickerType="None"
                                                    ReadOnly="true" SortExpression="TERMINATION_DATE" FilterDateFormat="MM-dd-yyyy"
                                                    UniqueName="TERMINATION_DATE" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                    ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                                </telerik:GridDateTimeColumn>
                                                <telerik:GridTemplateColumn HeaderText="Portal Description" DataField="PORTAL_DESCRIPTION"
                                                    FilterControlAltText="Filter PORTAL_DESCRIPTION column" SortExpression="PORTAL_DESCRIPTION"
                                                    AutoPostBackOnFilter="true" UniqueName="PORTAL_DESCRIPTION" FilterControlWidth="310px">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblPortDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PORTAL_DESCRIPTION") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbStUpOnEnrPortDesc" runat="server" Text='<%# Bind("PORTAL_DESCRIPTION") %>'
                                                            Width="320px" MaxLength="512" TabIndex="41" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblReqPortDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvPortDesc" runat="server" ControlToValidate="rtbStUpOnEnrPortDesc"
                                                            ErrorMessage="Please select Portal Description" ForeColor="Red" ValidationGroup="vgStPlans"
                                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="False"
                                                        Width="400px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="False" Width="400px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="Rate Schedule Type" DataField="RATE_SCHEDULE_TYPE"
                                                    FilterControlAltText="Filter RATE_SCHEDULE_TYPE column" SortExpression="RATE_SCHEDULE_TYPE"
                                                    AutoPostBackOnFilter="true" UniqueName="RATE_SCHEDULE_TYPE" FilterControlWidth="110px">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrRate" runat="server" SkinID="NoBold" Text='<%# Eval("RATE_SCHEDULE_TYPE") %>'></asp:Label>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrRateType" runat="server" Text='<%# Eval("RATE_SCHEDULE_TYPE") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="150px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="150px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="SALARY_REQUIRED_FLAG" FilterControlAltText="Filter SALARY_REQUIRED_FLAG column"
                                                    HeaderText="Salary Required?" SortExpression="SALARY_REQUIRED_FLAG" UniqueName="SALARY_REQUIRED_FLAG"
                                                    AutoPostBackOnFilter="true" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                                    FilterControlWidth="56%">
                                                    <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbSalaryReqrflag" runat="server" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SALARY_REQUIRED_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbSalaryReqrflag_OnClientSelectedIndexChanged"
                                                            Width="70px" MarkFirstMatch="true" Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbSalaryReqrflag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbSalaryReqrflag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All") {
                                                                        tableView.filter("SALARY_REQUIRED_FLAG", args.get_item().get_value(), "NoFilter");
                                                                    }
                                                                    else {
                                                                        tableView.filter("SALARY_REQUIRED_FLAG", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <EditItemTemplate>
                                                        <asp:CheckBox ID="cbStUpOnEnrSalreq" runat="server" Checked='<%# IIf(Eval("SALARY_REQUIRED_FLAG") = "Y", "True", "False") %>'
                                                            Enabled="false" />
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="cbStUpOnEnrSalreq" runat="server" Checked='<%# IIF(Eval("SALARY_REQUIRED_FLAG")="Y","True","False") %>'
                                                            Enabled="false" />
                                                    </ItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="120px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="120px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                    AutoPostBackOnFilter="true" FilterControlWidth="160px">
                                                    <EditItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrEditDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </EditItemTemplate>
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblStUpOnEnrDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                                            SkinID="NoBold"></asp:Label>
                                                    </ItemTemplate>
                                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="250px" />
                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Wrap="false" Width="250px" />
                                                </telerik:GridTemplateColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:EntityDataSource ID="edsSetUpOnlinePlans" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                                        EnableFlattening="False" EnableUpdate="True" EntitySetName="PLANS" Include="PLAN_TYPES, PLAN_FUNDING_TYPES"
                                        OrderBy="it.EFFECTIVE_DATE DESC,it.TERMINATION_DATE DESC">
                                        <WhereParameters>
                                            <asp:ControlParameter ControlID="hfGrpID" Name="GRP_ID" PropertyName="Value" DbType="Int32"
                                                DefaultValue="0" />
                                        </WhereParameters>
                                    </asp:EntityDataSource>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <telerik:RadTabStrip ID="rtsOnlineEnrollInfo" runat="server" MultiPageID="rmpOnlineEnrollInfo"
                                        SelectedIndex="0" AutoPostBack="true" OnClientTabSelecting="rtsOnlineEnrollInfo_OnClientTabSelecting">
                                        <Tabs>
                                            <telerik:RadTab Text="Online Enrollment Info" runat="server" PageViewID="rpvOnlineEnrollInfo"
                                                Value="ENROLLINFO" Selected="true">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="Benefit Classes" runat="server" PageViewID="rpvBenefitClass"
                                                Value="BENEFITCLASS">
                                            </telerik:RadTab>
                                        </Tabs>
                                    </telerik:RadTabStrip>
                                    <telerik:RadMultiPage ID="rmpOnlineEnrollInfo" runat="server" SelectedIndex="0">
                                        <telerik:RadPageView ID="rpvOnlineEnrollInfo" runat="server" Selected="true">
                                            <table id="tb1OnlineEnrInfo" runat="server" width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadDataForm ID="rdfOnlineEnrollInfo" runat="server" datasourcecount="0"
                                                            DataSourceID="edsPlanOnlEnrInfo" resolvedrendermode="Classic" DataKeyNames="PLN_ONLINE_INFO_ID">
                                                            <ValidationSettings ValidationGroup="vgOnlineEnrInfo" CommandsToValidate="PeformInsert,Update" />
                                                            <ItemTemplate>
                                                            </ItemTemplate>
                                                            <InsertItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="padding-left: 130px" colspan="2">
                                                                            <asp:CheckBox ID="cbInsAutoEnroll" OnClick="cbInsAutoEnroll_OnClick(this)" runat="server" Text="Auto Enroll?" Checked='<%# IIF(Eval("AUTO_ENROLL_FLAG")="Y","True","False") %>'
                                                                                TabIndex="1" />
                                                                        </td>
                                                                        <td runat="server" style="padding-left: 190px" colspan="2">
                                                                            <asp:CheckBox ID="cbInsRequiredBeneficiary" runat="server" Text="Require Beneficiary?" Checked='<%# IIf(Eval("REQ_BENEFICIARY_FLAG") = "Y", "True", "False") %>' TabIndex="2" />
                                                                        </td>
                                                                        <td style="padding-left: 110px" colspan="2">
                                                                            <asp:CheckBox ID="cbInsAllowCoverageElection" runat="server" Text="Allow Coverage Election?" TabIndex="2" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblInsWaitingPerUnit" runat="server" Text="Waiting Period Unit"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadComboBox ID="rcbInsWaitPerUnit" runat="server" Width="100px" AutoPostBack="false"
                                                                                MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing"
                                                                                SelectedValue='<%# Bind("WAITING_PERIOD_UNIT") %>' TabIndex="2" EmptyMessage="Select">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="DAYS" Value="DAYS" />
                                                                                    <telerik:RadComboBoxItem Text="MONTHS" Value="MONTHS" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblInsWaitUnit" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvInsWaitUnit" runat="server" ControlToValidate="rcbInsWaitPerUnit"
                                                                                ErrorMessage="Please select Waiting Period Unit" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblInsWaiPeriod" runat="server" Text="Waiting Period"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rntbInsWaitPeriod" runat="server" Width="100px" Text='<%# Bind("WAITING_PERIOD") %>'
                                                                                TabIndex="3" MaxLength="4" NumberFormat-DecimalDigits="0" Style="text-align: right"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                                NumberFormat-GroupSeparator="">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblInsWaitPer" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvInsWaitPer" runat="server" ControlToValidate="rntbInsWaitPeriod"
                                                                                ErrorMessage="Please enter Waiting Period" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="padding-left: 50px" colspan="5" valign="top">
                                                                            <asp:Label ID="lblInsCalcMethod" runat="server" Text="Calc Method"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadComboBox ID="rcbInsCalcPeriod" runat="server" Width="200px" AutoPostBack="false"
                                                                                MarkFirstMatch="true" SelectedValue='<%# Bind("WAIT_PERIOD_CALC_METHOD") %>'
                                                                                TabIndex="4" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" Filter="StartsWith"
                                                                                EmptyMessage="Select">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="FIRST_OF_FOLLOWING_MONTH" Value="FIRST_OF_FOLLOWING_MONTH"
                                                                                        runat="server" />
                                                                                    <telerik:RadComboBoxItem Text="EVENT_DATE" Value="EVENT_DATE" runat="server" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblInsCalcPer" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvInsCalcPer" runat="server" ControlToValidate="rcbInsCalcPeriod"
                                                                                ErrorMessage="Please select Calc Method" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblInsEnrPerDays" runat="server" Text="Enroll Period Days"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rntbInsEnrPerDays" runat="server" Width="100px" Text='<%# Bind("ENROLL_PERIOD_DAYS") %>'
                                                                                TabIndex="5" MaxLength="3" Style="text-align: right" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                                onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="0"
                                                                                IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblInsEnrPer" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvInsEnrPer" runat="server" ControlToValidate="rntbInsEnrPerDays"
                                                                                ErrorMessage="Please enter Enroll Period Days" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="2">
                                                                            <asp:CheckBox ID="cbInsShwEEContri" runat="server" Text="Show EE Contribution?" Checked="true"
                                                                                TabIndex="6" />
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="6">
                                                                            <asp:CheckBox ID="cbInsShwERContri" runat="server" Text="Show ER Contribution?" Checked='<%# IIf(Eval("SHOW_ER_CONTRIB_FLAG") = "Y", "True", "False") %>'
                                                                                TabIndex="7" />
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblAdminAccessFrom" runat="server" Text="Admin Access From"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rdpAdminAccessFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("ADMIN_ACCESS_FROM_DATE") %>'>
                                                                                <DateInput runat="server" TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <br />
                                                                            <asp:CompareValidator ID="cvAdminAccessDateFrom" runat="server" ControlToCompare="rtbInsRenPerFrom"
                                                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgOnlineEnrInfo"
                                                                                ControlToValidate="rdpAdminAccessFrom" Operator="LessThanEqual" ErrorMessage="Admin Access From should fall outside the Renewal Period From">
                                                                            </asp:CompareValidator>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblAdminAccesssTo" runat="server" Text="Admin Access To"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rdpAdminAccessTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("ADMIN_ACCESS_TO_DATE") %>'>
                                                                                <DateInput runat="server" TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <br />
                                                                            <asp:CompareValidator ID="cvAdminAccessDateTo" runat="server" ControlToCompare="rtbInsRenPerTo"
                                                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgOnlineEnrInfo"
                                                                                ControlToValidate="rdpAdminAccessTo" Operator="GreaterThanEqual" ErrorMessage="Admin Access To should be greater than Renewal Period To">
                                                                            </asp:CompareValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblInsRenPerFrom" runat="server" Text="Renewal Period From"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rtbInsRenPerFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("RENEWAL_PERIOD_FROM") %>'>
                                                                                <DateInput runat="server" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblInsRenPerTo" runat="server" Text="Renewal Period To"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rtbInsRenPerTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("RENEWAL_PERIOD_TO") %>'>
                                                                                <DateInput runat="server" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="6">
                                                                            <asp:CheckBox ID="cbInsWaiveReason" runat="server" Text="Ask Waive Reason?" Checked='<%# IIf(Eval("WAIVE_REASON_FLAG") = "Y", "True", "False") %>'
                                                                                TabIndex="12" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td width="120px"></td>
                                                                        <td>
                                                                            <fieldset>
                                                                                <legend>
                                                                                    <asp:Label ID="lblInsNewClient" runat="server" Text="Use these fields only for NEW CLIENT"></asp:Label>
                                                                                </legend>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td style="padding-left: 50px" valign="top">
                                                                                            <asp:Label ID="lblInsOpnPerFrom" runat="server" Text="Open Period From"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbInsOpnPerFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_PERIOD_FROM") %>'>
                                                                                                <DateInput runat="server" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                        <td style="padding-left: 50px" valign="top">
                                                                                            <asp:Label ID="lblInsOpnPerTo" runat="server" Text="Open Period To"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbInsOpnPerTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_PERIOD_TO") %>'>
                                                                                                <DateInput runat="server" TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                    <tr>
                                                                                        <td style="padding-left: 50px" valign="top">
                                                                                            <asp:Label ID="lblInsOpnNewFrom" runat="server" Text="Open New From"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbInsOpnNewFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_NEW_PERIOD_FROM") %>'>
                                                                                                <DateInput runat="server" TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                        <td style="padding-left: 50px" valign="top">
                                                                                            <asp:Label ID="lblInsOpnNewTo" runat="server" Text="Open New To"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbInsOpnNewTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_NEW_PERIOD_TO") %>'>
                                                                                                <DateInput runat="server" TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </fieldset>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td align="center" colspan="9" height="30px">
                                                                            <asp:ImageButton ID="imgbtnSave" CommandName="PerformInsert" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                                                                runat="server" ValidationGroup="vgOnlineEnrInfo" TabIndex="17" OnClientClick="return imgbtnSave_OnClientClick (this)" />
                                                                            <asp:ImageButton ID="imgbtnCancel" CommandName="Cancel" ToolTip="Cancel" ImageUrl="~/Picture/Cancel.gif"
                                                                                runat="server" TabIndex="18" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="padding-left: 130px" colspan="2">
                                                                            <asp:CheckBox ID="cbEditAutoEnroll" runat="server" Text="Auto Enroll?" OnClick="cbEditAutoEnroll_OnClick(this)" Checked='<%# IIf(Eval("AUTO_ENROLL_FLAG") = "Y", "True", "False") %>'
                                                                                TabIndex="1" />
                                                                        </td>
                                                                        <td runat="server" style="padding-left: 190px" colspan="2">
                                                                            <asp:CheckBox ID="cbEditRequiredBeneficiary" runat="server" Text="Require Beneficiary?" Checked='<%# IIf(Eval("REQ_BENEFICIARY_FLAG") = "Y", "True", "False") %>' TabIndex="2" />
                                                                        </td>
                                                                        <td style="padding-left: 110px" colspan="2">
                                                                            <asp:CheckBox ID="cbEditAllowCoverageElection" runat="server" Text="Allow Coverage Election?" Checked='<%# IIf(Eval("ALLOW_CVG_ELECT_FLAG") = "Y", "True", "False") %>' TabIndex="2" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblEditWaitingPerUnit" runat="server" Text="Waiting Period Unit"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadComboBox ID="rcbEditWaitPerUnit" runat="server" Width="100px" AutoPostBack="false"
                                                                                SelectedValue='<%# Bind("WAITING_PERIOD_UNIT") %>' TabIndex="2" MarkFirstMatch="true"
                                                                                Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="DAYS" Value="DAYS" />
                                                                                    <telerik:RadComboBoxItem Text="MONTHS" Value="MONTHS" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblEditWaitUnit" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvEditWaitUnit" runat="server" ControlToValidate="rcbEditWaitPerUnit"
                                                                                ErrorMessage="Please select Waiting Period Unit" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblEditWaiPeriod" runat="server" Text="Waiting Period"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rntbEditWaitPeriod" runat="server" Width="100px" Text='<%# Bind("WAITING_PERIOD") %>'
                                                                                TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                                                MaxLength="4" NumberFormat-DecimalDigits="0" Style="text-align: right" IncrementSettings-InterceptArrowKeys="false"
                                                                                NumberFormat-GroupSeparator="" IncrementSettings-InterceptMouseWheel="false">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblEditWaitPer" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvEditWaitPer" runat="server" ControlToValidate="rntbEditWaitPeriod"
                                                                                ErrorMessage="Please enter Waiting Period" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="padding-left: 50px" colspan="5" valign="top">
                                                                            <asp:Label ID="lblEditCalcMethod" runat="server" Text="Calc Method"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadComboBox ID="rcbEditCalcPeriod" runat="server" Width="200px" AutoPostBack="false"
                                                                                SelectedValue='<%# Bind("WAIT_PERIOD_CALC_METHOD") %>' TabIndex="4" MarkFirstMatch="true"
                                                                                Filter="StartsWith" OnClientKeyPressing="rcbComboBox_OnClientKeyPressing">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="FIRST_OF_FOLLOWING_MONTH" Value="FIRST_OF_FOLLOWING_MONTH"
                                                                                        runat="server" />
                                                                                    <telerik:RadComboBoxItem Text="EVENT_DATE" Value="EVENT_DATE" runat="server" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblEditCalcPer" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvEditCalcPer" runat="server" ControlToValidate="rcbEditCalcPeriod"
                                                                                ErrorMessage="Please select Calc Method" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblEditEnrPerDays" runat="server" Text="Enroll Period Days"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rntbEditEnrPerDays" runat="server" Width="100px" Text='<%# Bind("ENROLL_PERIOD_DAYS") %>'
                                                                                TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="0"
                                                                                IncrementSettings-InterceptArrowKeys="false" MaxLength="3" Style="text-align: right"
                                                                                IncrementSettings-InterceptMouseWheel="false">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblEditEnrPer" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvEditEnrPer" runat="server" ControlToValidate="rntbEditEnrPerDays"
                                                                                ErrorMessage="Please enter Enroll Period Days" ForeColor="Red" ValidationGroup="vgOnlineEnrInfo"
                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="2">
                                                                            <asp:CheckBox ID="cbEditShwEEContri" runat="server" Text="Show EE Contribution?"
                                                                                Checked='<%# IIf(Eval("SHOW_EE_CONTRIB_FLAG") = "Y", "True", "False") %>' TabIndex="6" />
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="6">
                                                                            <asp:CheckBox ID="cbEditShwERContri" runat="server" Text="Show ER Contribution?"
                                                                                Checked='<%# IIf(Eval("SHOW_ER_CONTRIB_FLAG") = "Y", "True", "False") %>' TabIndex="7" />
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblAdminAccessFrom" runat="server" Text="Admin Access From"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rdpAdminAccessFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("ADMIN_ACCESS_FROM_DATE") %>'>
                                                                                <DateInput runat="server" TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <br />
                                                                            <asp:CompareValidator ID="cvAdminAccessDateFrom" runat="server" ControlToCompare="rtbEditRenPerFrom"
                                                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgOnlineEnrInfo"
                                                                                ControlToValidate="rdpAdminAccessFrom" Operator="LessThanEqual" ErrorMessage="Admin Access From should fall outside the Renewal Period From">
                                                                            </asp:CompareValidator>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblAdminAccesssTo" runat="server" Text="Admin Access To"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rdpAdminAccessTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("ADMIN_ACCESS_TO_DATE") %>'>
                                                                                <DateInput runat="server" TabIndex="9" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <br />
                                                                            <asp:CompareValidator ID="cvAdminAccessDateTo" runat="server" ControlToCompare="rtbEditRenPerTo"
                                                                                ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgOnlineEnrInfo"
                                                                                ControlToValidate="rdpAdminAccessTo" Operator="GreaterThanEqual" ErrorMessage="Admin Access To should be greater than Renewal Period To">
                                                                            </asp:CompareValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblEditRenPerFrom" runat="server" Text="Renewal Period From"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rtbEditRenPerFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("RENEWAL_PERIOD_FROM") %>'>
                                                                                <DateInput runat="server" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblEditRenPerTo" runat="server" Text="Renewal Period To"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rtbEditRenPerTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("RENEWAL_PERIOD_TO") %>'>
                                                                                <DateInput runat="server" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="6">
                                                                            <asp:CheckBox ID="cbEditWaiveReason" runat="server" Text="Ask Waive Reason?"
                                                                                Checked='<%# IIf(Eval("WAIVE_REASON_FLAG") = "Y", "True", "False") %>' TabIndex="12" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td width="120px"></td>
                                                                        <td>
                                                                            <fieldset>
                                                                                <legend>
                                                                                    <asp:Label ID="lblEditNewClient" runat="server" Text="Use these fields only for NEW CLIENT"></asp:Label>
                                                                                </legend>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td style="padding-left: 50px" valign="top">
                                                                                            <asp:Label ID="lblEditOpnPerFrom" runat="server" Text="Open Period From"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEditOpnPerFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_PERIOD_FROM") %>'>
                                                                                                <DateInput runat="server" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                        <td style="padding-left: 50px" valign="top">
                                                                                            <asp:Label ID="lblEditOpnPerTo" runat="server" Text="Open Period To"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEditOpnPerTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_PERIOD_TO") %>'>
                                                                                                <DateInput runat="server" TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                    <tr>
                                                                                        <td style="padding-left: 50px">
                                                                                            <asp:Label ID="lblEditOpnNewFrom" runat="server" Text="Open New From"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEditOpnNewFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_NEW_PERIOD_FROM") %>'>
                                                                                                <DateInput runat="server" TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                        <td style="padding-left: 50px">
                                                                                            <asp:Label ID="lblEditOpnNewTo" runat="server" Text="Open New To"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEditOpnNewTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DbSelectedDate='<%# Bind("OPEN_NEW_PERIOD_TO") %>'>
                                                                                                <DateInput runat="server" TabIndex="16" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </fieldset>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td align="center" colspan="9" height="30px">
                                                                            <asp:ImageButton ID="imgbtnSave" CommandName="Update" ToolTip="Update" ImageUrl="~/Picture/Update.gif"
                                                                                Text="Update" runat="server" ValidationGroup="vgOnlineEnrInfo" TabIndex="17"
                                                                                OnClientClick="return imgbtnSave_OnClientClick(this)" />
                                                                            <asp:ImageButton ID="imgbtnDelete" runat="server" CommandName="Delete" ImageUrl="~/Picture/Cancel.Gif"
                                                                                ToolTip="Delete" TabIndex="18" OnClientClick="return imgbtnDelete_OnClientClick(this)" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </EditItemTemplate>
                                                            <EmptyDataTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td style="padding-left: 20px">
                                                                            <asp:ImageButton ID="imgEmpNewEmp" runat="server" Height="18px" Width="18px" ToolTip="Add New Employee"
                                                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClientClick="return imgInsNewEmp_OnClientClick(this);" />
                                                                        </td>
                                                                        <td style="padding-left: 90px" colspan="2">
                                                                            <asp:CheckBox ID="cbEmpAutoEnroll" runat="server" Text="Auto Enroll?" Enabled="false" />
                                                                        </td>
                                                                        <td style="padding-left: 190px" colspan="2">
                                                                            <asp:CheckBox ID="cbEmpRequireBeneficiary" runat="server" Text="Require Beneficiary?" Enabled="false" />
                                                                        </td>
                                                                        <td style="padding-left: 110px" colspan="2">
                                                                            <asp:CheckBox ID="cbEmpAllowCoverageElection" runat="server" Text="Allow Coverage Election?" Enabled="false" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblEmpWaitingPerUnit" runat="server" Text="Waiting Period Unit"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px">
                                                                            <telerik:RadTextBox ID="rtbEmpWaitPerUnit" runat="server" Width="100px" Enabled="false"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td style="padding-left: 50px">
                                                                            <asp:Label ID="lblEmpWaiPeriod" runat="server" Text="Waiting Period"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px">
                                                                            <telerik:RadTextBox ID="rtbEmpWaitPeriod" runat="server" Width="100px" Enabled="false"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td style="padding-left: 50px" colspan="5">
                                                                            <asp:Label ID="lblEmpCalcMethod" runat="server" Text="Calc Method"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px">
                                                                            <telerik:RadTextBox ID="rtbEmpCalcPeriod" runat="server" Width="100px" Enabled="false"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblEmpEnrPerDays" runat="server" Text="Enroll Period Days"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px">
                                                                            <telerik:RadTextBox ID="rtbEmpEnrPerDays" runat="server" Width="100px" Enabled="false"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="2">
                                                                            <asp:CheckBox ID="cbEmpShwEEContri" runat="server" Text="Show EE Contribution?" Enabled="false" />
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="6">
                                                                            <asp:CheckBox ID="cbEmpShwERContri" runat="server" Text="Show ER Contribution?" Enabled="false" />
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td valign="top">
                                                                            <asp:Label ID="lblAdminAccessFrom" runat="server" Text="Admin Access From"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rdpAdminAccessFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false">
                                                                                <DateInput runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 50px" valign="top">
                                                                            <asp:Label ID="lblAdminAccesssTo" runat="server" Text="Admin Access To"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px" valign="top">
                                                                            <telerik:RadDatePicker ID="rdpAdminAccessTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false">
                                                                                <DateInput runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" Enabled="false">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td>
                                                                            <asp:Label ID="lblEmpRenPerFrom" runat="server" Text="Renewal Period From"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px">
                                                                            <telerik:RadDatePicker ID="rtbEmpRenPerFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 50px">
                                                                            <asp:Label ID="lblEmpRenPerTo" runat="server" Text="Renewal Period To"></asp:Label>
                                                                        </td>
                                                                        <td style="padding-left: 10px">
                                                                            <telerik:RadDatePicker ID="rtbEmpRenPerTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadDatePicker>
                                                                        </td>
                                                                        <td style="padding-left: 45px" colspan="6">
                                                                            <asp:CheckBox ID="cbEmpWaiveReason" runat="server" Text="Ask Waive Reason?" Enabled="false" />
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table>
                                                                    <tr>
                                                                        <td width="120px"></td>
                                                                        <td>
                                                                            <fieldset>
                                                                                <legend>
                                                                                    <asp:Label ID="lblEmpNewClient" runat="server" Text="Use these fields only for NEW CLIENT"></asp:Label>
                                                                                </legend>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td style="padding-left: 50px">
                                                                                            <asp:Label ID="lblEmpOpnPerFrom" runat="server" Text="Open Period From"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEmpOpnPerFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                        <td style="padding-left: 50px">
                                                                                            <asp:Label ID="lblEmpOpnPerTo" runat="server" Text="Open Period To"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEmpOpnPerTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                    <tr>
                                                                                        <td style="padding-left: 50px">
                                                                                            <asp:Label ID="lblEmpOpnNewFrom" runat="server" Text="Open New From"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEmpOpnNewFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                        <td style="padding-left: 50px">
                                                                                            <asp:Label ID="lblEmpOpnNewTo" runat="server" Text="Open New To"></asp:Label>
                                                                                        </td>
                                                                                        <td style="padding-left: 10px">
                                                                                            <telerik:RadDatePicker ID="rtbEmpOpnNewTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                                                                DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" Enabled="false" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                            </telerik:RadDatePicker>
                                                                                        </td>
                                                                                    </tr>
                                                                                </table>
                                                                            </fieldset>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </EmptyDataTemplate>
                                                        </telerik:RadDataForm>
                                                        <asp:EntityDataSource ID="edsPlanOnlEnrInfo" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                                                            EnableFlattening="False" EnableUpdate="True" EnableDelete="True" EnableInsert="True"
                                                            EntitySetName="PLAN_ONLINE_ENROLL_INFO">
                                                            <InsertParameters>
                                                                <asp:ControlParameter ControlID="hfPlnID" DbType="Int32" Name="PLN_ID" />
                                                                <asp:Parameter Name="SHOW_EE_CONTRIB_FLAG" DbType="String" />
                                                                <asp:Parameter Name="SHOW_ER_CONTRIB_FLAG" DbType="String" />
                                                                <asp:Parameter Name="AUTO_ENROLL_FLAG" DbType="String" />
                                                                <asp:Parameter Name="REQ_BENEFICIARY_FLAG" DbType="String" />
                                                                <asp:Parameter Name="ALLOW_CVG_ELECT_FLAG" DbType="String" />
                                                                <asp:Parameter Name="WAIVE_REASON_FLAG" DbType="String" />
                                                            </InsertParameters>
                                                            <UpdateParameters>
                                                                <asp:Parameter Name="SHOW_EE_CONTRIB_FLAG" DbType="String" />
                                                                <asp:Parameter Name="SHOW_ER_CONTRIB_FLAG" DbType="String" />
                                                                <asp:Parameter Name="AUTO_ENROLL_FLAG" DbType="String" />
                                                                <asp:Parameter Name="REQ_BENEFICIARY_FLAG" DbType="String" />
                                                                <asp:Parameter Name="ALLOW_CVG_ELECT_FLAG" DbType="String" />
                                                                <asp:Parameter Name="WAIVE_REASON_FLAG" DbType="String" />
                                                            </UpdateParameters>
                                                        </asp:EntityDataSource>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvBenefitClass" runat="server">
                                            <table>
                                                <tr>
                                                    <td>
                                                        <UC:ucOnlineEnrollBenefitClasses ID="ucOnlineEnrollBenefitClasses" runat="server" />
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
            </table>
            <table id="tb1BenefitClass" runat="server" width="100%" height="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwBenefitClass" runat="server" Title="Benefit Classes" VisibleOnPageLoad="false"
                            Behaviors="Move,close" Opacity="100" VisibleStatusbar="false" Modal="true" Width="800px"
                            Height="500px" OnClientShow="rwBenefitClass_OnClientShow" OnClientClose="rwBenefitClass_OnClientClose"
                            OnClientBeforeClose="rwBenefitClass_OnClientBeforeClose">
                            <ContentTemplate>
                                <table id="tb1Benefit" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgGrpBenefitClass" runat="server" AllowAutomaticUpdates="True"
                                                DataSourceID="edsBenefitClasses" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                Width="100%" AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticDeletes="True">
                                                <ValidationSettings ValidationGroup="vgGrpBenefclass" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnCommand="rgGrpBenefitClass_OnCommand" OnGridCreated="rgGrpBenefitClass_GridCreated" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="BEN_CLS_ID" DataSourceID="edsBenefitClasses"
                                                    CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True">
                                                    <CommandItemSettings AddNewRecordText="Add Benefit Class" RefreshText="" />
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="GrpBenefClassEdit">
                                                            <HeaderStyle Wrap="false" HorizontalAlign="Center" Width="20px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="20px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="BEN_CLASS_CODE" UniqueName="BEN_CLASS_CODE"
                                                            HeaderText="Benefit Class" FilterControlAltText="FilterBEN_CLASS_CODE column"
                                                            SortExpression="BEN_CLASS_CODE">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblBenefitCde" runat="server" Text='<%#Eval("BEN_CLASS_CODE")%>' SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbBenefitCode" runat="server" Text='<%# Bind("BEN_CLASS_CODE") %>'
                                                                    Width="92%" MaxLength="10" Style="text-transform: uppercase" TabIndex="21" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqBenCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvBenefCde" runat="server" ControlToValidate="rtbBenefitCode"
                                                                    ErrorMessage="Please enter Benefit Class" ForeColor="Red" ValidationGroup="vgGrpBenefclass"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <HeaderStyle Width="50px" HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" />
                                                            <ItemStyle Width="50px" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbBenefDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                                                    Width="96%" MaxLength="60" Style="text-transform: uppercase" TabIndex="22" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblReqDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbBenefDescription"
                                                                    ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgGrpBenefclass"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblBenefitDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold">  </asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="false"
                                                                VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PAYROLL_CYCLES.PRC_CODE" FilterControlAltText="Filter PAYROLL_CYCLES.PRC_CODE column"
                                                            HeaderText="Payroll Cycle" SortExpression="PAYROLL_CYCLES.PRC_CODE" UniqueName="PAYROLL_CYCLES.PRC_CODE">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbPayrollCde" runat="server" DataSourceID="edsPlnPayrollCycles"
                                                                    Filter="StartsWith" DataTextField="PRC_CODE" DataValueField="PRC_ID" SelectedValue='<%# Bind("PRC_ID") %>'
                                                                    EmptyMessage="Select" DropDownWidth="500px" Width="120px" MarkFirstMatch="true"
                                                                    OnClientKeyPressing="rcbComboBox_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbPayrollCde_OnClientSelectedIndexChanged"
                                                                    OnClientDropDownClosed="rcbPayrollCde_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                                                    EnableLoadOnDemand="true" TabIndex="23">
                                                                    <HeaderTemplate>
                                                                        <table width="550px">
                                                                            <tr>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblHdPayrollCode" runat="server" Text="Cycle"></asp:Label>
                                                                                </td>
                                                                                <td align="left">
                                                                                    <asp:Label ID="lblHdPayrollDesc" runat="server" Text="Description"></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td style="width: 170px;">
                                                                                    <asp:Label ID="lblItPayrollCode" runat="server" SkinID="NoBold" Text='<%# Eval("PRC_CODE") %>'></asp:Label>
                                                                                </td>
                                                                                <td style="width: 170px;">
                                                                                    <asp:Label ID="lblItPayrollDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblReqPayCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvPayCde" runat="server" ControlToValidate="rcbPayrollCde"
                                                                    ErrorMessage="Please select Payroll Cycle" ForeColor="Red" ValidationGroup="vgGrpBenefclass"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblEdPayrCycleCde" runat="server" Text='<%# Eval("PAYROLL_CYCLES.PRC_CODE") %>'
                                                                    SkinID="NoBold">  </asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="60px"
                                                                VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="PAYROLL_CYCLES.DESCRIPTION" FilterControlAltText="Filter PAYROLL_CYCLES.DESCRIPTION column"
                                                            HeaderText="Payroll Cycle Description" SortExpression="PAYROLL_CYCLES.DESCRIPTION"
                                                            UniqueName="PAYROLL_CYCLES.DESCRIPTION">
                                                            <InsertItemTemplate>
                                                                <asp:Label ID="lblEdPayrollDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                            </InsertItemTemplate>
                                                            <EditItemTemplate>
                                                                <asp:Label ID="lblEdPayrollDesc" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_CYCLES.DESCRIPTION") %>'></asp:Label>
                                                            </EditItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPayrollDesc" runat="server" Text='<%# Eval("PAYROLL_CYCLES.DESCRIPTION") %>'
                                                                    SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="70px" Wrap="false"
                                                                VerticalAlign="Top" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="false" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                            UniqueName="GrpBenfClassDelete" ConfirmTextFormatString="Are you sure you want to delete the Benefit Class- {0}?"
                                                            ConfirmTextFields="BEN_CLASS_CODE">
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10px" Wrap="false" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsBenefitClasses" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                                                EnableFlattening="False" EnableUpdate="True" EntitySetName="BENEFIT_CLASSES"
                                                EnableInsert="True" EnableDelete="True" Include="PAYROLL_CYCLES" Where="it.GRP_ID=@GRP_ID"
                                                OrderBy="it.BEN_CLASS_CODE">
                                                <WhereParameters>
                                                    <asp:ControlParameter ControlID="hfGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                </WhereParameters>
                                                <InsertParameters>
                                                    <asp:ControlParameter ControlID="hfGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                                                </InsertParameters>
                                            </asp:EntityDataSource>
                                            <asp:EntityDataSource ID="edsPlnPayrollCycles" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                                                EnableFlattening="False" EnableUpdate="True" EntitySetName="PAYROLL_CYCLES">
                                            </asp:EntityDataSource>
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
