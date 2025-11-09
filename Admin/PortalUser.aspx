<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalUser.aspx.vb" Inherits="Admin_PortalUser" %>

<%@ Register Src="~/Tools/ucPortalUserLocation.ascx" TagName="ucPortalUserLocation"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgBatchChanged {
            background-color: Yellow;
            background-image: none;
        }

        .Groupadminuser span label {
            vertical-align: top;
        }

        .cbtfa span label {
            vertical-align: top;
        }

        .fontNormal {
            font-weight: normal !important;
        }

        .bendropdown .rddtInner {
            max-height: 24px;
            margin-top: 7px;
        }


        .bendropdown .rddtIcon {
            margin-top: -4px;
        }

        .bendropdown .rddtFakeInput {
            margin-top: -4px;
        }

        .bendropdown .rddtIcon {
            margin-top: -2px;
        }

        .rootNode {
            font-size: 13px;
            font-weight: bold;
        }

        .lnkMenuTreeStyle {
            text-decoration: none;
            font-weight: bold;
        }

        #rwShowMenu_C .RadTreeView .rtMinus, #rwShowWidget_C .RadTreeView .rtMinus {
            width: 0px !important;
            left: 27px !important;
            margin-top: 6px !important;
        }

        #rwShowMenu_C .RadTreeView .rtPlus, #rwShowWidget_C .RadTreeView .rtPlus {
            width: 0px !important;
            left: 27px !important;
            margin-top: 6px !important;
        }

        #rwShowMenu_C .RadTreeView .rtLines .rtLI, #rwShowWidget_C .RadTreeView .rtLines .rtLI {
            background-image: unset !important;
        }

        #rwShowMenu_C .RadTreeView .rtUL .rtUL, #rwShowWidget_C .RadTreeView .rtUL .rtUL {
            padding-left: 8px !important;
        }

        #rwShowMenu_C .RadTreeView .rtLines .rtMid, #rwShowWidget_C .RadTreeView .rtLines .rtMid,
        #rwShowMenu_C .RadTreeView .rtLines .rtBot, #rwShowWidget_C .RadTreeView .rtLines .rtBot,
        #rwShowMenu_C .RadTreeView .rtLines .rtTop, #rwShowWidget_C .RadTreeView .rtLines .rtTop {
            background-image: unset !important;
        }
      
        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree  .rtLI, #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree  .rtLI {            
            background-image: unset !important;
            padding-top: 1px;
        }

        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree .rtLines .rtMid, #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtLines .rtMid {   
            padding-top: 2px;
        }

        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree .rtMinus, #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtMinus {
            top: 8px;
        }

        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree .rtPlus, #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtPlus{
             top: 8px;
        }

        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree .rtPlus, #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree .rtMinus,
        #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtPlus, #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtMinus {
             left: 19px !important;   
              background-image: none !important;
        }

        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree  .rtIn,
        #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree  .rtIn {
        margin-top: -2px  !important;
        }

        #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree  .rddtSlide input[type="checkbox"], #rwGrpAdmUsrDept_C_rddtClientReportingLocation_EmbeddedTree  input[type="checkbox"],
        #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree  .rddtSlide input[type="checkbox"], #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree  input[type="checkbox"] {
            margin: 0px 3px 3px 4px !important;
        }      
        #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtLines .rtBot,  
        #rwGrpAdmUsrDept_C_rddtBenefitLocation_EmbeddedTree .rtLines .rtMid {
            background-position: 1000px !important;
        }


    </style>
</head>
<body>
    <form id="frmPortalUser" runat="server">
        <telerik:RadScriptManager ID="rsmPortaUser" runat="server" EnablePageMethods="true">
            <Scripts>
                <telerik:RadScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <telerik:RadScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <telerik:RadScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalUser" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPortalUser" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPortalUser" runat="server">
            <script type="text/javascript">

                var PortalUserMode = "";
                var LocationMode = "";
                var clearFilter = "NO";
                var alertFlag = "YES";
                var Usersxml = "";
                var validate = "";
                var onProgressFlag = "Y";
                var OldPwd = "";
                var batchMode = "";
                var batchInsert = "";
                var SSNFlag = "N";
                var removeSelLocationItem = true;
                var Grp_ID = "";
                var Port_Role_ID = "";
                var showAllAdminUserFlag = 'N';
                var showAllFlag = 'N';

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                var mode = "";
                function pageLoad() {
                    if ($telerik.findElement($find("<%= rgPortalUser.ClientID%>").get_element(), "lnkPortUserShowFilter").innerHTML == "Hide Filter") {
                        BindrgPortalUserEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgLocations.ClientID%>").get_element(), "lnkLocShowFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgLocations.ClientID%>").get_element(), "lnkLocShowFilter").click();
                        BindrgLocationEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesShowFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesShowFilter").click();
                        BindrgRolesEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgUsers.ClientID%>").get_element(), "lnkUsersShowFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgUsers.ClientID%>").get_element(), "lnkUsersShowFilter").click();
                        BindrgUsersEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgTFAContacts.ClientID%>").get_element(), "lnkTFAContactsShowFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgTFAContacts.ClientID%>").get_element(), "lnkTFAContactsShowFilter").click();
                        BindrgTFAContactsEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgGrpAdminUser.ClientID%>").get_element(), "lnkGrpAdmShwFiltr").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgGrpAdminUser.ClientID%>").get_element(), "lnkGrpAdmShwFiltr").click();
                        BindEmptyGrpAdminUser();
                    }
                    if ($telerik.findElement($find("<%= rgGrpAdmUsrRoles.ClientID%>").get_element(), "lnkGrpAdmUsrRoleShwFiltr").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgGrpAdmUsrRoles.ClientID%>").get_element(), "lnkGrpAdmUsrRoleShwFiltr").click();
                        BindEmptyGrpAdmUsrRoles();
                    }
                    if ($telerik.findElement($find("<%= rgPortalUserApps.ClientID%>").get_element(), "lnkPortUsrAppsShowFilter").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgPortalUserApps.ClientID%>").get_element(), "lnkPortUsrAppsShowFilter").click();
                        BindrgPortalUserAppsEmptyGrid();
                    }
                    if ($telerik.findElement($find("<%= rgGrpadmusrDepartment.ClientID%>").get_element(), "lnkGrpadmusrDeptShwFiltr").innerHTML == "Hide Filter") {
                        $telerik.findElement($find("<%= rgGrpadmusrDepartment.ClientID%>").get_element(), "lnkGrpadmusrDeptShwFiltr").click();
                        BindEmptyGrpAdmUsrDepartments();
                    }
                    BindContactEmptyGrid();
                    BindEmploymentRecEmptyGrid();
                    $find("<%= rbAssignSports.ClientID %>").get_element().style.display = "none";
                }

                function rtsPortalUser_OnClientTabSelecting(sender, args) {
                    var tab = sender.get_selectedTab().get_value();
                    if (tab == "LOCATION") {
                        var rgUsers = $find("<%= rgUsers.ClientID %>");
                        if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == true) {
                            alert("Please save or cancel the changes.");
                            args.set_cancel(true);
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

                function rgPortalUser_OnGridCreated(sender, args) {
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
                    decidedHt = decidedHt * 0.20;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function BindrgPortalUserEmptyGrid() {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    rgPortalUser.clearSelectedItems();
                    rgPortalUser.set_virtualItemCount(0);
                    rgPortalUser.set_dataSource(new Array());
                    rgPortalUser.dataBind();
                    rgPortalUser_OnGridCreated($find("<%= rgPortalUser.ClientID%>"), '');
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                }

                function rgPortalUser_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (clearFilter == "NO") {
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            document.getElementById("<%= hfPKPortUserID.ClientID%>").value = "";
                            document.getElementById("<%= hfPortalUserID.ClientID%>").value = "";
                            $find("<%= rgPortalUser.ClientID%>").get_masterTableView().clearSelectedItems();
                            GetPortalUser();
                        }
                    }

                    if (args.get_commandName() == "Edit") {
                        PortalUserMode = "UPDATE";
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfPortalUserID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_id");
                        document.getElementById("<%= hfPartyID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pty_id");

                        var active_flag = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("active_flag");
                        if (active_flag == "Y") {
                            document.getElementById("<%= cbActive.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbActive.ClientID%>").checked = false;
                        }

                        var username = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("username");
                        if (username != null) {
                            $find("<%= rtbUserName.ClientID%>").set_value(username);
                        }
                        else {
                            $find("<%= rtbUserName.ClientID%>").set_value("");
                        }

                        var pwd = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("pwd");
                        if (pwd != null) {
                            $find("<%= rtbPwd.ClientID%>").set_value(pwd);
                            OldPwd = $find("<%= rtbPwd.ClientID%>").get_value();
                        }
                        else {
                            $find("<%= rtbPwd.ClientID%>").set_value("");
                        }

                        var fid_ssn = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("fid_ssn");
                        var rcbSSN = $find("<%= rcbSSN.ClientID%>");
                        rcbSSN.clearSelection();
                        rcbSSN.clearItems();
                        if (fid_ssn != null) {
                            rcbSSN.set_text(fid_ssn);
                            rcbSSN.set_value(document.getElementById("<%= hfPartyID.ClientID%>").value);
                        }
                        else {
                            rcbSSN.set_text("");
                        }

                        var name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("UserLastName");
                        if (name != null) {
                            $find("<%= rtbLastName.ClientID%>").set_value(name);
                        }
                        else {
                            $find("<%= rtbLastName.ClientID%>").set_value("");
                        }

                        var first_name = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("first_name");
                        if (first_name != null) {
                            $find("<%= rtbFirstName.ClientID%>").set_value(first_name);
                        }
                        else {
                            $find("<%= rtbFirstName.ClientID%>").set_value("");
                        }

                        var rcbPwdType = $find("<%= rcbPwdType.ClientID%>");
                        var password_type = rcbPwdType.findItemByValue(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("password_type"));
                        password_type.select();
                        rcbPwdType.commitChanges();

                        var reset_pwd_on_login = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("reset_pwd_on_login");
                        if (reset_pwd_on_login == "Y") {
                            document.getElementById("<%= cbResetLogin.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbResetLogin.ClientID%>").checked = false;
                        }

                        var no_of_attempts = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("no_of_attempts");
                        if (no_of_attempts != null) {
                            $find("<%= rntbAttempts.ClientID%>").set_value(no_of_attempts);
                        }
                        else {
                            $find("<%= rntbAttempts.ClientID%>").set_value("");
                        }

                        var tfa_grid_no_of_attempts = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tfa_grid_no_of_attempts");
                        if (tfa_grid_no_of_attempts != null) {
                            $find("<%= rntbTFAAttempts.ClientID%>").set_value(tfa_grid_no_of_attempts);
                        }
                        else {
                            $find("<%= rntbTFAAttempts.ClientID%>").set_value("");
                        }

                        var internal_user = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("internal_user");
                        if (internal_user == "Y") {
                            document.getElementById("<%= cbInternalUser.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbInternalUser.ClientID%>").checked = false;
                        }

                        $find("<%= rwPortalUserEdit.ClientID%>").set_title("Edit Portal User");
                        $find("<%= rwPortalUserEdit.ClientID%>").show();
                        document.getElementById("<%= cbActive.ClientID%>").focus();
                    }

                    if (args.get_commandName() == "Delete") {
                        PortalUserMode = "DELETE";
                        if (confirm("Are you sure you want to delete the Portal User - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("username") + "?")) {
                            PageMethods.EditPortalUser(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_id"), "", "",
                                "", "", "", "", "", "", "", PortalUserMode, GetPortUserSaveSuccess, GetPortUserSaveFailure);
                        }
                    }
                }

                function GetPortalUser() {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>");
                    var filterRow = $telerik.$(rgPortalUser.get_element()).find(".rgFilterRow");
                    var rcbPortActive = $telerik.findControl(filterRow[0], "rcbActive");
                    var username = $telerik.findElement(filterRow[0], "username");
                    var password_type = $telerik.findElement(filterRow[0], "password_type");
                    var rcbResetPwd = $telerik.findControl(filterRow[0], "rcbResetPwd");
                    var no_of_attempts = $telerik.findElement(filterRow[0], "no_of_attempts");
                    var rcbInternalUser = $telerik.findControl(filterRow[0], "rcbInternalUser");
                    var tfa_grid_no_of_attempts = $telerik.findElement(filterRow[0], "tfa_grid_no_of_attempts");
                    var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var name = $telerik.findElement(filterRow[0], "UserLastName");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");
                    var rgRefreshPortUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();

                    if (rcbPortActive.get_value() != "All" || username.value != "" || password_type.value != "" || rcbResetPwd.get_value() != "All" || no_of_attempts.value != "" || rcbInternalUser.get_value() != "All" || tfa_grid_no_of_attempts.value != "" || fid_ssn.value != "" || name.value != "" || first_name.value != "") {
                        BindrgPortalUser();
                    }
                    else {
                        ClearFilter();
                        BindrgPortalUserEmptyGrid();
                        BindrgLocationEmptyGrid();
                        BindrgRolesEmptyGrid();
                        BindrgTFAContactsEmptyGrid();
                        BindEmptyGrpAdminUser();
                        BindrgPortalUserAppsEmptyGrid();
                        BindEmptyGrpAdmUsrDepartments();
                        BindEmptyGrpAdmUsrRoles();
                    }
                }

                function rgPortalUser_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPortalUserID.ClientID%>").value == args.get_item().get_dataItem().port_user_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfPortalUserID.ClientID%>").value = "";
                    }
                    var active_flag = args.get_dataItem()["active_flag"];
                    var cbActive = args.get_item().findElement("cbActive");
                    if (cbActive != null) {
                        if (active_flag == "Y") {
                            cbActive.checked = true;
                        }
                        else {
                            cbActive.checked = false;
                        }
                    }
                    var reset_pwd_on_login = args.get_dataItem()["reset_pwd_on_login"];
                    var cbResetPwd = args.get_item().findElement("cbResetPwd");
                    if (cbResetPwd != null) {
                        if (reset_pwd_on_login == "Y")
                            cbResetPwd.checked = true;
                        else
                            cbResetPwd.checked = false;
                    }
                    var internal_user = args.get_dataItem()["internal_user"];
                    var cbInternalUser = args.get_item().findElement("cbInternalUser");
                    if (cbInternalUser != null) {
                        if (internal_user == "Y")
                            cbInternalUser.checked = true;
                        else
                            cbInternalUser.checked = false;
                    }
                }

                function rgPortalUser_OnRowSelecting(sender, args) {
                    document.getElementById("<%=hfSelPortUserID.ClientID %>").value = sender.get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("port_user_id");
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    onProgressFlag = "Y";
                    BindrgLocations();
                    BindrgRoles();
                    BindrgTFAContacts();
                    BindrgPortalUserApps();
                }

                function BindrgPortalUser() {
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    var l_filterExpression = $find("<%= rgPortalUser.ClientID %>").get_masterTableView().get_filterExpressions().toList();
                    var PortalUserPKID;
                    if (l_filterExpression.length > 0) {
                        PortalUserPKID = "";
                    }
                    else {
                        PortalUserPKID = document.getElementById("<%= hfPKPortUserID.ClientID%>").value;
                    }
                    PageMethods.GetPortalUSers(PortalUserPKID, $find("<%= rgPortalUser.ClientID %>").get_masterTableView().get_currentPageIndex(),
                        $find("<%= rgPortalUser.ClientID %>").get_masterTableView().get_sortExpressions().toString(), l_filterExpression,
                        GetPortalUserSuccess, GetPortalUserFailure);
                    return false;
                }

                function GetPortalUserSuccess(GetPortalUser) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if (GetPortalUser.length > 0) {
                        if (GetPortalUser[0].ErrMsg == "SUCCESS") {
                            rgPortalUser.set_virtualItemCount(GetPortalUser[0].RowCount);
                            rgPortalUser.set_dataSource(GetPortalUser);
                            rgPortalUser.clearSelectedItems();
                            rgPortalUser.dataBind();
                            rgPortalUser_OnGridCreated($find("<%= rgPortalUser.ClientID%>"), '');
                            if (rgPortalUser.get_selectedItems().length == 0)
                                rgPortalUser.selectItem(rgPortalUser.get_dataItems()[0].get_element());
                            $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                        }
                        else {
                            alert(GetPortalUser[0].ErrMsg);
                            $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                        }
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                        BindrgPortalUserEmptyGrid();
                        BindrgLocationEmptyGrid();
                        BindrgRolesEmptyGrid();
                        BindrgTFAContactsEmptyGrid();
                        BindrgPortalUserAppsEmptyGrid();
                        BindEmptyGrpAdminUser();
                        BindEmptyGrpAdmUsrRoles();
                        BindEmptyGrpAdmUsrDepartments();

                    }
                }

                function GetPortalUserFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    alert(result.get_message());
                }

                function lnkPortUserShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgPortalUser.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgPortalUser.ClientID%>").get_element(), "lnkPortUserClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgPortalUser.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPortalUser.ClientID%>").get_element(), "lnkPortUserClearFilter").style.display = "none";
                        ClearFilter();
                    }
                    return false;
                }

                function lnkPortUserClearFilter_OnClientClick(sender) {
                    ClearFilter();
                    return false;
                }

                function ClearFilter() {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>");
                    var rgLocations = $find("<%= rgLocations.ClientID%>");
                    var rgRoles = $find("<%= rgRoles.ClientID%>");
                    var filterRow = $telerik.$(rgPortalUser.get_element()).find(".rgFilterRow");
                    var rcbPortActive = $telerik.findControl(filterRow[0], "rcbActive");
                    var username = $telerik.findElement(filterRow[0], "username");
                    var password_type = $telerik.findElement(filterRow[0], "password_type");
                    var rcbResetPwd = $telerik.findControl(filterRow[0], "rcbResetPwd");
                    var no_of_attempts = $telerik.findElement(filterRow[0], "no_of_attempts");
                    var rcbInternalUser = $telerik.findControl(filterRow[0], "rcbInternalUser");
                    var tfa_grid_no_of_attempts = $telerik.findElement(filterRow[0], "tfa_grid_no_of_attempts");
                    var fid_ssn = $telerik.findElement(filterRow[0], "fid_ssn");
                    var student_id = $telerik.findElement(filterRow[0], "student_id");
                    var name = $telerik.findElement(filterRow[0], "UserLastName");
                    var first_name = $telerik.findElement(filterRow[0], "first_name");

                    rgPortalUser.get_masterTableView().get_filterExpressions().clear();

                    if (rcbPortActive.get_value() != "All") {
                        clearFilter = "YES";
                        rcbPortActive.findItemByText("All").select();
                        clearFilter = "NO";
                    }
                    username.value = "";
                    password_type.value = "";
                    if (rcbResetPwd.get_value() != "All") {
                        clearFilter = "YES";
                        rcbResetPwd.findItemByText("All").select();
                        clearFilter = "NO";
                    }
                    no_of_attempts.value = "";
                    if (rcbInternalUser.get_value() != "All") {
                        clearFilter = "YES";
                        rcbInternalUser.findItemByText("All").select();
                        clearFilter = "NO";
                    }
                    tfa_grid_no_of_attempts.value = "";
                    fid_ssn.value = "";
                    student_id.value = "";
                    name.value = "";
                    first_name.value = "";

                    BindrgPortalUserEmptyGrid();
                    BindrgLocationEmptyGrid();
                    BindrgRolesEmptyGrid();
                    BindrgTFAContactsEmptyGrid();
                    BindrgPortalUserAppsEmptyGrid();
                    BindEmptyGrpAdminUser();
                    BindEmptyGrpAdmUsrDepartments();
                    BindEmptyGrpAdmUsrRoles();
                }

                function imgRefreshPortalUser_OnClientClick(sender, args) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if ((rgPortalUser.get_virtualItemCount() > 0) && (rgPortalUser.get_filterExpressions().toList().length == 0)) {
                        BindrgPortalUser();
                    }
                    else {
                        GetPortalUser();
                    }
                    return false;
                }

                function AddPortalUser_OnClientClick(sender) {
                    document.getElementById("<%= hfPortalUserID.ClientID%>").value = "";
                    document.getElementById("<%= hfPartyID.ClientID%>").value = "";
                    document.getElementById("<%= cbActive.ClientID%>").checked = true;
                    $find("<%= rtbUserName.ClientID%>").set_value("");
                    $find("<%= rtbPwd.ClientID%>").set_value("");
                    var rcbSSN = $find("<%= rcbSSN.ClientID%>");
                    rcbSSN.clearSelection();
                    rcbSSN.clearItems();
                    $find("<%= rtbLastName.ClientID%>").set_value("");
                    $find("<%= rtbFirstName.ClientID%>").set_value("");
                    rcbPwdType = $telerik.findControl(document, "rcbPwdType");
                    rcbPwdType.findItemByText("PERSONAL").select();
                    document.getElementById("<%= cbResetLogin.ClientID%>").checked = false;
                    $find("<%= rntbAttempts.ClientID%>").set_value("0");
                    $find("<%= rntbTFAAttempts.ClientID%>").set_value("0");
                    document.getElementById("<%= cbInternalUser.ClientID%>").checked = false;
                    $find("<%= rwPortalUserEdit.ClientID%>").set_title("Add Portal User");
                    PortalUserMode = "INSERT";
                    $find("<%= rwPortalUserEdit.ClientID%>").show();
                    document.getElementById("<%= cbActive.ClientID%>").focus();
                    return false;
                }

                function rtbPwd_OnFocus(sender, args) {
                    OldPwd = $find("<%= rtbPwd.ClientID%>").get_value();
                    $find("<%= rtbPwd.ClientID%>").set_value("");
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbSSN_OnClientItemsRequested(sender, args) {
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
                        else if (sender.get_items().getItem(0).get_text() == "Error") {
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                return false;
                            }
                            sender.get_items().clear();
                            sender.hideDropDown();
                        }
                        else if (SSNFlag == "Y") {
                            if (sender.get_items().get_count() == 1) {
                                sender.get_items().getItem(0).select();
                                sender.hideDropDown();
                                $find("<%= rcbPwdType.ClientID %>").get_inputDomElement().focus();
                            }
                            else {
                                sender.get_inputDomElement().focus();
                            }
                        }
                    }

                    else {
                        var rcbSSN = $find("<%= rcbSSN.ClientID%>");
                        rcbSSN.clearSelection();
                        rcbSSN.clearItems();
                    }
                    SSNFlag = "N";
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>")
                }

                function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfPartyID.ClientID %>").value = sender.get_value();
                        var PartyID = document.getElementById("<%=hfPartyID.ClientID %>").value;
                        var LastName = $find("<%= rtbLastName.ClientID%>");
                        var FirstName = $find("<%= rtbFirstName.ClientID%>");
                        PartyID = sender.get_value();
                        LastName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        FirstName.set_value(sender.get_selectedItem().get_attributes().getAttribute("first_name"));
                    }
                }

                function rcbSSN_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            if (sender.get_text() != "" && sender.get_value() == "") {
                                sender.requestItems("", true);
                                $find("<%= ralpPortalUser.ClientID%>").show("<%= tblPortalUser.ClientID%>");
                                SSNFlag = "Y";
                            }
                        }
                    }
                }

                function rcbSSN_OnClientDropDownClosing(sender, args) {
                    if (sender.get_text() != "") {
                        if (sender.get_highlightedItem() == null) {
                            $find("<%= rtbLastName.ClientID%>").set_value("");
                            $find("<%= rtbFirstName.ClientID%>").set_value("");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfPartyID.ClientID %>").value = "";
                        $find("<%= rtbLastName.ClientID%>").set_value("");
                        $find("<%= rtbFirstName.ClientID%>").set_value("");
                    }
                }

                function rbPortUserSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgPortalUser")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        var NewPwd = $find("<%= rtbPwd.ClientID%>").get_value();
                        $find("<%= ralpPortalUser.ClientID%>").show("<%= tblPortalSave.ClientID%>");
                        if (PortalUserMode == "INSERT") {
                            PageMethods.EncryptPwd($find("<%= rtbPwd.ClientID%>").get_value(), EncryptPwdSuccess, EncryptPwdFailure);
                        }
                        else if ((PortalUserMode == "UPDATE") && (OldPwd != NewPwd)) {
                            PageMethods.EncryptPwd($find("<%= rtbPwd.ClientID%>").get_value(), EncryptPwdSuccess, EncryptPwdFailure);
                        }
                        else {
                            result();
                        }
                    }
                }

                function EncryptPwdSuccess(EncryptedPwd) {
                    if (EncryptedPwd.split("|")[0] == "SUCCESS") {
                        $find("<%= rtbPwd.ClientID%>").set_value(EncryptedPwd.split("|")[1]);
                        result();
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalSave.ClientID%>");
                        alert(EncryptedPwd.split("|")[1]);
                    }
                }

                function EncryptPwdFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalSave.ClientID%>");
                    alert(result.get_message());
                }

                function result() {
                    var Active = (document.getElementById("<%= cbActive.ClientID%>").checked == true) ? "Y" : "N";
                    var UserName = $find("<%=rtbUserName.ClientID %>").get_value();
                    UserName = UserName.toString().trim();
                    var EncryptPwd = $find("<%= rtbPwd.ClientID%>").get_value();
                    var PwdType = $find("<%= rcbPwdType.ClientID%>").get_value();
                    var ResetLogin = (document.getElementById("<%= cbResetLogin.ClientID%>").checked == true) ? "Y" : "N";
                    var Attempts = $find("<%=rntbAttempts.ClientID %>").get_value();
                    var TFAAttempts = $find("<%=rntbTFAAttempts.ClientID %>").get_value();
                    var InternalUser = (document.getElementById("<%=cbInternalUser.ClientID %>").checked == true) ? "Y" : "N";
                    PageMethods.EditPortalUser(document.getElementById("<%=hfPortalUserID.ClientID %>").value, Active, UserName, EncryptPwd,
                        document.getElementById("<%= hfPartyID.ClientID %>").value, PwdType, ResetLogin, Attempts, TFAAttempts, InternalUser, PortalUserMode,
                        GetPortUserSaveSuccess, GetPortUserSaveFailure);
                }

                function GetPortUserSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalSave.ClientID%>");
                        $find("<%=rwPortalUserEdit.ClientID %>").close();
                        document.getElementById("<%= hfPortalUserID.ClientID%>").value = result.split("|")[1];
                        if (PortalUserMode != "DELETE") {
                            if (document.getElementById("<%= hfPKPortUserID.ClientID%>").value == "") {
                                document.getElementById("<%= hfPKPortUserID.ClientID%>").value = result.split("|")[1];
                            }
                            else {
                                document.getElementById("<%= hfPKPortUserID.ClientID%>").value = document.getElementById("<%= hfPKPortUserID.ClientID%>").value + "," + result.split("|")[1];
                            }
                        }
                        BindrgPortalUser();
                    }
                    else {
                        $find("<%= rtbPwd.ClientID%>").set_value("");
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalSave.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function GetPortUserSaveFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalSave.ClientID%>");
                    alert(result.get_message());
                }

                function rbPortUserCancel_OnClientClicked(sender, args) {
                    $find("<%=rwPortalUserEdit.ClientID %>").close();
                }

                // --------------------------------------------------- Portal User Locations----------------------------------- //

                function rgLocations_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgLocations.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgLocations.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgLocations.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgLocations.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindrgLocationEmptyGrid() {
                    var rgLocation = $find("<%= rgLocations.ClientID%>").get_masterTableView();
                    rgLocation.clearSelectedItems();
                    rgLocation.set_virtualItemCount(0);
                    rgLocation.set_dataSource(new Array());
                    rgLocation.dataBind();
                    rgLocations_OnGridCreated($find("<%= rgLocations.ClientID%>"), '');
                    if (onProgressFlag == "N") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    }
                    else {
                        onProgressFlag = "N";
                    }
                }

                function rgLocations_OnCommand(sender, args) {
                    args.set_cancel(true);

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var PortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (PortalUser.get_selectedItems().length == 0) {
                            BindrgLocationEmptyGrid();
                            BindrgRolesEmptyGrid();
                        }
                        else {
                            $find("<%= rgLocations.ClientID%>").get_masterTableView().clearSelectedItems();
                            $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                            BindrgLocations();
                        }
                    }

                    if (args.get_commandName() == "Delete") {
                        LocationMode = "DELETE";
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                        if (confirm("Are you sure you want to delete the Location - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("locCode") +
                            " ( " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("GrpNum") + " ) " + "?")) {
                            PageMethods.GetLocSave(document.getElementById("<%= hfSelPortUserID.ClientID%>").value,
                                document.getElementById("<%= hfPortRepLocID.ClientID%>").value,
                                sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_loc_id"),
                                LocationMode, GetLocSaveSuccess, GetLocSaveFailure);
                        }
                        else {
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                }

                function BindrgLocations(sender, args) {
                    PageMethods.GetPortalUserLocations(document.getElementById("<%=hfSelPortUserID.ClientID %>").value,
                        $find("<%= rgLocations.ClientID%>").get_masterTableView().get_currentPageIndex(),
                        $find("<%= rgLocations.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                        $find("<%= rgLocations.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                        GetLocationSuccess, GetLocationFailure);
                    return false;
                }

                function GetLocationSuccess(GetLocation) {
                    var rgLocations = $find("<%= rgLocations.ClientID%>").get_masterTableView();
                    if (GetLocation.length > 0) {
                        if (GetLocation[0].ErrMsg == "SUCCESS") {
                            rgLocations.set_virtualItemCount(GetLocation[0].RowCount);
                            rgLocations.set_dataSource(GetLocation);
                            rgLocations.clearSelectedItems();
                            rgLocations.dataBind();
                            rgLocations_OnGridCreated($find("<%= rgLocations.ClientID%>"), '');
                        }
                        else {
                            alert(GetLocation[0].ErrMsg);
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                    else {
                        BindrgLocationEmptyGrid();
                        return false;
                    }
                    if (onProgressFlag == "N") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    }
                    else {
                        onProgressFlag = "N";
                    }
                }

                function GetLocationFailure(result) {
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>")
                    alert(result.get_message());
                }

                function imgRefreshLocation_OnClientClick(sender, args) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    if (rgPortalUser.get_selectedItems().length == 0) {
                        BindrgLocationEmptyGrid();
                    }
                    else {
                        BindrgLocations();
                    }
                    return false;
                }

                function lnkLocShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgLocations.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgLocations.ClientID%>").get_element(), "lnkLocClearFilter").style.display = "";
                        rgLocations_OnGridCreated($find("<%= rgLocations.ClientID%>"), '');

                    }
                    else {
                        $find("<%= rgLocations.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgLocations.ClientID%>").get_element(), "lnkLocClearFilter").style.display = "none";
                        ClearFilterLocation();
                    }
                    return false;
                }

                function lnkLocClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgPortalUser.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    }
                    ClearFilterLocation();
                    return false;
                }

                function ClearFilterLocation(sender, args) {
                    var rgLocations = $find("<%= rgLocations.ClientID%>");
                    var filterRow = $telerik.$(rgLocations.get_element()).find(".rgFilterRow");
                    var GrpNum = $telerik.findElement(filterRow[0], "GrpNum");
                    var locCode = $telerik.findElement(filterRow[0], "locCode");
                    var locDesc = $telerik.findElement(filterRow[0], "locDesc");
                    var grp_name = $telerik.findElement(filterRow[0], "name");

                    rgLocations.get_masterTableView().get_filterExpressions().clear();

                    if (GrpNum.value != "" || locCode.value != "" || locDesc.value != "" || grp_name.value != "") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgLocationEmptyGrid();
                        }
                        else {
                            BindrgLocations();
                        }
                    }
                    else {
                        $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                    }
                    GrpNum.value = "";
                    locCode.value = "";
                    locDesc.value = "";
                    grp_name.value = "";
                }

                function AddLocation_OnClientClick(sender) {
                    if ($find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Portal User");
                        return false;
                    }
                    else {
                        document.getElementById("<%= hfPortUserLocID.ClientID%>").value = "";
                        $find("<%= rwPortalUserLocations.ClientID %>").show();
                        $find("<%= rwPortalUserLocations.ClientID %>").set_title("Add Location For Username -" + $find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("username"));
                        EmptyPrtGridPortUserLoc();
                        return false;
                    }
                }

                function EmptyPrtGridPortUserLoc() {
                    $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rwPortalUserLocations.ClientID %>").set_height(document.getElementById("<%= tblPortalUserLocations.ClientID %>").clientHeight + 50);
                    $find("<%= rtbGrpNum.ClientID %>").set_value("");
                    $find("<%= rtbLoc.ClientID %>").set_value("");
                    $find("<%= rtbLocName.ClientID %>").set_value("");
                    $find("<%= rtbGrpNum.ClientID %>").focus();
                    $find("<%= rlbSelLocation.ClientID %>").trackChanges();
                    $find("<%= rlbSelLocation.ClientID %>").get_items().clear();
                    $find("<%= rlbSelLocation.ClientID %>").commitChanges();
                }

                function rbPrtUserLocation_OnClientClicked(sender, args) {
                    var grpnum = $find("<%= rtbGrpNum.ClientID%>").get_value();
                    var loc = $find("<%= rtbLoc.ClientID%>").get_value();
                    var locname = $find("<%= rtbLocName.ClientID%>").get_value();
                    if (grpnum == "" && loc == "" && locname == "") {
                        return false;
                    }
                    else {
                        $find("<%= rlbSelLocation.ClientID %>").trackChanges();
                        $find("<%= rlbSelLocation.ClientID %>").get_items().clear();
                        $find("<%= rlbSelLocation.ClientID %>").commitChanges();
                        $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().clearSelectedItems();
                        BindPrtPortUserLocGrid();
                    }
                }

                function BindPrtPortUserLocGrid() {
                    $find("<%= ralpPortalUser.ClientID %>").show("<%= rgPortalUserLocation.ClientID %>");
                    var pageIndex = "";
                    var filterCond = "";
                    var port_user_id = $find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_user_id");
                    var masterTableView = $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView();
                    removeSelLocationItem = false;

                    if ($find("<%= rtbGrpNum.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND g.grp_num like '" + $find("<%= rtbGrpNum.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rtbLoc.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND rl.rep_loc_code like '" + $find("<%= rtbLoc.ClientID %>").get_value() + "%'";
                    }

                    if ($find("<%= rtbLocName.ClientID %>").get_value() != "") {
                        filterCond = filterCond + " AND rl.description like '" + $find("<%= rtbLocName.ClientID %>").get_value() + "%'";
                    }

                    pageIndex = masterTableView.get_currentPageIndex();
                    PageMethods.GetPrtPortalUserLocation(pageIndex, filterCond, port_user_id, GetPrtPortalUserLocSuccess, GetPrtPortalUserLocFailure);
                }

                function GetPrtPortalUserLocSuccess(portaluserloc) {
                    var rgPortalUserLocation = $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView();
                    if (portaluserloc.length > 0) {
                        if (portaluserloc[0].ErrMsg == "SUCCESS") {
                            rgPortalUserLocation.set_virtualItemCount(portaluserloc[0].RowCount);
                            rgPortalUserLocation.set_dataSource(portaluserloc);
                            rgPortalUserLocation.dataBind();
                            var rlbSelLocation = $find("<%= rlbSelLocation.ClientID %>");
                            if (rlbSelLocation.get_items().get_count() != 0) {
                                removeSelLocationItem = false;
                                rgPortalUserLocation.clearSelectedItems();
                                for (var dataItem = 0; dataItem < rgPortalUserLocation.get_dataItems().length; dataItem++) {
                                    if (rlbSelLocation.findItemByValue(rgPortalUserLocation.get_dataItems()[dataItem].get_dataItem().replocid) != null) {
                                        rgPortalUserLocation.get_dataItems()[dataItem].set_selected(true);
                                    }
                                }
                            }
                            removeSelLocationItem = true;
                        }
                        else {
                            alert(portaluserloc[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyPrtGridPortUserLoc();
                    }
                    $find("<%= rwPortalUserLocations.ClientID %>").set_height(document.getElementById("<%= tblPortalUserLocations.ClientID %>").clientHeight + 50);
                    $find("<%= rtbGrpNum.ClientID %>").focus();
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= rgPortalUserLocation.ClientID %>");
                    return false;
                }

                function GetPrtPortalUserLocFailure(result) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= rgPortalUserLocation.ClientID %>");
                    alert(result.get_message());
                }

                function rgPrtPortalUserLocation_OnCommand(sender, args) {
                    BindPrtPortUserLocGrid();
                    args.set_cancel(true);
                }

                function rgPortalUserLocation_OnRowSelected(sender, args) {
                    if (removeSelLocationItem) {
                        var rlbSelLocation = $find("<%= rlbSelLocation.ClientID %>");
                        var item = new Telerik.Web.UI.RadListBoxItem();
                        item.set_text("");
                        item.set_value(args.get_item().get_dataItem().replocid);
                        rlbSelLocation.trackChanges();
                        rlbSelLocation.get_items().add(item);
                        rlbSelLocation.commitChanges();
                    }
                }

                function rgPortalUserLocation_OnRowDeselected(sender, args) {
                    if (removeSelLocationItem) {
                        var rlbSelLocation = $find("<%= rlbSelLocation.ClientID %>");
                        var removeItem = rlbSelLocation.findItemByValue(args.get_item().get_dataItem().replocid);
                        if (removeItem != null) {
                            rlbSelLocation.trackChanges();
                            rlbSelLocation.get_items().remove(removeItem);
                            rlbSelLocation.commitChanges();
                        }
                    }
                }

                function rbSave_OnClientClicking(sender, args) {
                    var RepLocId = "";
                    var LocId = "";
                    var rlbSelLocationItems = $find("<%= rlbSelLocation.ClientID %>").get_items();
                    if (rlbSelLocationItems.get_count() == 0) {
                        alert("Please select atleast one record");
                        args.set_cancel(true);
                    }
                    else {
                        for (var dataItem = 0; dataItem < rlbSelLocationItems.get_count(); dataItem++) {
                            LocId = rlbSelLocationItems.getItem(dataItem).get_value();
                            if ((RepLocId != null) && (RepLocId != "")) {
                                RepLocId += ",";
                            }
                            RepLocId += LocId;
                        }
                        document.getElementById("<%= hfPortRepLocID.ClientID %>").value = RepLocId;
                        LocationMode = "INSERT";
                        PageMethods.GetLocSave(document.getElementById("<%= hfSelPortUserID.ClientID%>").value, document.getElementById("<%= hfPortRepLocID.ClientID %>").value,
                            document.getElementById("<%= hfPortUserLocID.ClientID%>").value, LocationMode, GetLocSaveSuccess, GetLocSaveFailure);
                        $find("<%= ralpPortalUser.ClientID %>").show("<%= tblPortalUserLocations.ClientID %>");
                    }
                }

                function GetLocSaveSuccess(GetResult) {
                    if (GetResult.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblPortalUserLocations.ClientID %>");
                        $find("<%= rwPortalUserLocations.ClientID%>").close();
                        BindrgLocations();
                        return false;
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblPortalUserLocations.ClientID %>");
                        $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        alert(GetResult.split("|")[1]);
                    }
                }

                function GetLocSaveFailure(result) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblPortalUserLocations.ClientID %>");
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                    alert(result.get_message());
                }

                function rbCancel_OnClientClicked(sender, args) {
                    $find("<%= rwPortalUserLocations.ClientID %>").close();
                }

                function rwPortalUserLocations_OnClientClose(sender, args) {
                    $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgPortalUserLocation.ClientID %>").get_masterTableView().dataBind();
                }

                // ---------------------------------------------------------------Roles----------------------------------------------------

                function rgRoles_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgRoles.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgRoles.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgRoles.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgRoles.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindrgRolesEmptyGrid() {
                    var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                    rgRoles.clearSelectedItems();
                    rgRoles.set_virtualItemCount(0);
                    rgRoles.set_dataSource(new Array());
                    rgRoles.dataBind();
                    rgRoles_OnGridCreated($find("<%= rgRoles.ClientID%>"), '');
                    $find("<%= rbAssignSports.ClientID %>").get_element().style.display = "none";
                    if (onProgressFlag == "N") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    }
                    else {
                        onProgressFlag = "N";
                    }
                }

                function rgRoles_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgRolesEmptyGrid();
                        }
                        else {
                            $find("<%= rgRoles.ClientID%>").get_masterTableView().clearSelectedItems();
                            $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                            BindrgRoles();
                        }
                    }
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        document.getElementById("<%= hfPortUserRoleID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_role_id");

                        var port_role_id = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_role_id");
                        var role = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role");
                        var rcbRole = $find("<%= rcbRole.ClientID%>");
                        rcbRole.clearSelection();
                        if (role != null) {
                            rcbRole.set_text(role);
                            rcbRole.set_value(port_role_id);
                        }
                        else {
                            rcbRole.set_text("");
                            rcbRole.set_value("");
                        }
                        Page_ClientValidate("vgRole");

                        $find("<%= rwRoles.ClientID%>").set_title("Edit Role");
                        $find("<%=rwRoles.ClientID%>").show();
                        $find("<%= rcbRole.ClientID%>").get_inputDomElement().focus();
                    }
                    if (args.get_commandName() == "Delete") {
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                        if (confirm("Are you sure you want to delete the Role - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role") + "?")) {
                            PageMethods.DeleteRole(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_role_id"), GetRoleSaveSuccess, GetRoleSaveFailure);
                        }
                        else {
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                }

                function rgRoles_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPortUserRoleID.ClientID%>").value == args.get_item().get_dataItem().port_user_role_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfPortUserRoleID.ClientID%>").value = "";
                    }
                }
                function rbAssignSports_OnClientClick(sender, args) {
                    var browserWinHeight = window.innerHeight;
                    var OtherCtrlHT = 80;
                    var ListviewHt = (browserWinHeight - OtherCtrlHT) * 0.88;
                    $find("<%= rwSportList.ClientID %>").set_height(document.getElementById("<%=tblSportList.ClientID %>").clientHeight + ListviewHt + "px");

                    PageMethods.GetSports(document.getElementById("<%=hfSelPortUserID.ClientID %>").value, GetSportsSuccess, GetSportsFailure);
                }
                function GetSportsSuccess(SportsList) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblSportList.ClientID %>");
                    var UncheckedCount = "";
                    if (SportsList.length > 0) {
                        if (SportsList[0].ErrMsg == "SUCCESS") {
                            var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                            rlvSportList.set_dataSource(SportsList);
                            rlvSportList.dataBind();
                            var item;
                            var rblitems = document.getElementById("chksportList").parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                            for (item = 0; item < rlvSportList.get_dataSource().length; item++) {
                                if (rlvSportList.get_dataSource()[item].SelSport == "True") {
                                    rblitems[item].checked = true;
                                }
                                else {
                                    UncheckedCount = "Y";
                                }
                            }

                            if (UncheckedCount != "") {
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
                            alert(SportsList[0].ErrMsg);
                        }
                    }
                }

                function GetSportsFailure(result) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblSportList.ClientID %>");
                    alert(result.get_message());
                }
                function chkSelectAll_onclick(sender) {
                    var rblitems = $find(sender.id.replace("chkSelectAll", "rlvSportList")).get_element().parentNode.getElementsByTagName("input");
                    for (var item = 0; item < rblitems.length; item++) {
                        if (rblitems[item].type == "checkbox") {
                            rblitems[item].checked = sender.checked;
                        }
                    }
                }

                function chksportList_onclick(sender) {
                    var rlChk = sender.id;
                    var allitemscheck = "";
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
                        if (allitemscheck == "") {
                            chkSelectAll.checked = true;
                        }
                    }
                }

                function imgSportListBtnSave_OnClientClick(sender, args) {
                    $find("<%= ralpPortalUser.ClientID %>").show("<%= tblSportList.ClientID %>");
                    var item;
                    var l_SportListXML = "";
                    var rlvSportList = $find("<%= rlvSportList.ClientID %>");

                    var rblitems = document.getElementById("chksportList").parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.getElementsByTagName("input");
                    for (item = 0; item < rlvSportList.get_dataSource().length; item++) {
                        if (rblitems[item].checked == true) {
                            l_SportListXML = l_SportListXML + "<sport_id>" + rlvSportList.get_dataSource()[item].sport_id + "</sport_id>";
                        }
                    }
                    PageMethods.ModifySports("<Sports>" + l_SportListXML + "</Sports>", document.getElementById("<%=hfSelPortUserID.ClientID %>").value, ModifySportsSuccess, ModifySportsFailure);
                    return false;
                }

                function ModifySportsSuccess(result) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblSportList.ClientID %>");
                    var rlvSportList = $find("<%= rlvSportList.ClientID %>");
                    if (result.split("|")[0] == "ERROR") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        $find("<%= rwSportList.ClientID %>").close();
                    }
                }

                function ModifySportsFailure(result) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= tblSportList.ClientID %>");
                    alert(result.get_message());
                }

                function imgSportListBtnCancel_OnClientClick(sender) {
                    $find("<%= rwSportList.ClientID%>").close();
                    return false;
                }

                function BindrgRoles(sender, args) {
                    PageMethods.GetRoles(document.getElementById("<%= hfSelPortUserID.ClientID%>").value, $find("<%= rgRoles.ClientID%>").get_masterTableView().get_currentPageIndex(),
                        $find("<%= rgRoles.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                        $find("<%= rgRoles.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                        GetRolesSuccess, GetRolesFailure);
                    return false;
                }

                function GetRolesSuccess(GetRoles) {
                    var item = 0;
                    var rgRoles = $find("<%= rgRoles.ClientID%>").get_masterTableView();
                    if (GetRoles.length > 0) {
                        if (GetRoles[0].ErrMsg == "SUCCESS") {
                            rgRoles.set_virtualItemCount(GetRoles[0].RowCount);
                            rgRoles.set_dataSource(GetRoles);
                            rgRoles.clearSelectedItems();

                            for (item = 0; item < GetRoles.length; item++) {

                                if (GetRoles[item].role == "COVID_USER") {
                                    var Covid = "Y";
                                }
                            }
                            if (Covid == "Y") {
                                $find("<%= rbAssignSports.ClientID %>").get_element().style.display = "";

                            }
                            else {
                                $find("<%= rbAssignSports.ClientID %>").get_element().style.display = "none";
                            }
                            rgRoles.dataBind();
                            rgRoles_OnGridCreated($find("<%= rgRoles.ClientID%>"), '');
                        }
                        else {
                            alert(GetRoles[0].ErrMsg);
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>")
                        }
                    }
                    else {
                        BindrgRolesEmptyGrid();
                        return false;
                    }
                    if (onProgressFlag == "N") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    }
                    else {
                        onProgressFlag = "N";
                    }
                }

                function GetRolesFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>")
                }

                function imgRefreshRoles_OnClientClick(sender, args) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    if (rgPortalUser.get_selectedItems().length == 0) {
                        BindrgRolesEmptyGrid();
                    }
                    else {
                        BindrgRoles();
                    }
                    return false;
                }

                function lnkRolesShowFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgRoles.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesClearFilter").style.display = "";
                        rgRoles_OnGridCreated($find("<%= rgRoles.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgRoles.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesClearFilter").style.display = "none";
                        ClearFilterRoles();
                    }
                    return false;
                }

                function lnkRolesClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgPortalUser.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    }
                    ClearFilterRoles();
                    return false;
                }

                function ClearFilterRoles() {
                    var rgRoles = $find("<%= rgRoles.ClientID%>");
                    var filterRow = $telerik.$(rgRoles.get_element()).find(".rgFilterRow");
                    var role = $telerik.findElement(filterRow[0], "role");

                    rgRoles.get_masterTableView().get_filterExpressions().clear();

                    if (role.value != "") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgRolesEmptyGrid();
                        }
                        else {
                            BindrgRoles();
                        }
                    }
                    else {
                        $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                    }
                    role.value = "";
                }

                function AddRoles_OnClientClick(sender) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if (rgPortalUser.get_selectedItems().length > 0) {
                        $find("<%= rtbRole.ClientID%>").set_value("");
                        $find("<%= rtbRoledesc.ClientID%>").set_value("");
                        $find("<%= rwRolesInsert.ClientID %>").set_title("Add Roles For Username -" + $find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("username"));
                        $find("<%= rwRolesInsert.ClientID%>").show();
                        BindRolesInsert();
                        return false;
                    }
                    else {
                        alert("Please select a Portal User");
                        return false;
                    }
                }

                function rgRolesInsert_OnCommand(sender, args) { }

                function BindRolesInsEmpyGrid() {
                    $find("<%= rgRolesInsert.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgRolesInsert.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                    $find("<%= rgRolesInsert.ClientID %>").get_masterTableView().dataBind();
                    $find("<%= rgRolesInsert.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%= rwRolesInsert.ClientID %>").set_height(document.getElementById("<%= tblRolesInsert.ClientID %>").clientHeight + 50);
                    $find("<%= rtbRole.ClientID %>").set_value("");
                    $find("<%= rtbRoledesc.ClientID %>").set_value("");
                    $find("<%= rtbRole.ClientID %>").focus();
                }

                function rbPrtUserRole_OnClientClicked(sender, args) {
                    BindRolesInsert();
                }

                function BindRolesInsert() {
                    $find("<%= ralpPortalUser.ClientID %>").show("<%= rgRolesInsert.ClientID %>");
                    var filterCond = "";
                    if ($find("<%= rtbRole.ClientID%>").get_value() != "") {
                        filterCond = filterCond + " AND pr.port_role like '" + $find("<%= rtbRole.ClientID%>").get_value() + "%'";
                    }
                    if ($find("<%= rtbRoledesc.ClientID%>").get_value() != "") {
                        filterCond = filterCond + " AND pr.description like '" + $find("<%= rtbRoledesc.ClientID%>").get_value() + "%'";
                    }
                    PageMethods.InsertRoles($find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_user_id"), filterCond,
                        GetRolesInsertSuccess, GetRolesInsertFailure);
                    return false;
                }

                function GetRolesInsertSuccess(RolesIns) {
                    var rgRolesInsert = $find("<%= rgRolesInsert.ClientID %>").get_masterTableView();
                    if (RolesIns.length > 0) {
                        if (RolesIns[0].ErrMsg == "SUCCESS") {
                            rgRolesInsert.set_dataSource(RolesIns);
                            rgRolesInsert.clearSelectedItems();
                            rgRolesInsert.dataBind();
                        }
                        else {
                            alert(RolesIns[0].ErrMsg);
                        }
                    }
                    else {
                        BindRolesInsEmpyGrid();
                    }
                    $find("<%= rwRolesInsert.ClientID %>").set_height(document.getElementById("<%= tblRolesInsert.ClientID %>").clientHeight + 50);
                    $find("<%= rtbRole.ClientID%>").focus();
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= rgRolesInsert.ClientID %>");
                    return false;
                }

                function GetRolesInsertFailure(result) {
                    $find("<%= ralpPortalUser.ClientID %>").hide("<%= rgRolesInsert.ClientID %>");
                    alert(result.get_message());
                }

                function rbRoleInsSave_OnClientClicking(sender, args) {
                    var portRoleId = "";
                    var roleId = "";
                    var selectcount = $find("<%= rgRolesInsert.ClientID%>").get_masterTableView().get_selectedItems().length;

                    if (selectcount == 0) {
                        alert("Please select atleast one record");
                        args.set_cancel(true);
                    }
                    else {
                        for (var Item = 0; Item < selectcount; Item++) {
                            roleId = $find("<%= rgRolesInsert.ClientID%>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("port_role_id");
                            if (portRoleId == "") {
                                portRoleId = roleId;
                            }
                            else {
                                portRoleId = portRoleId + "," + roleId;
                            }
                        }
                        $find("<%= ralpPortalUser.ClientID%>").show("<%= tblRolesInsert.ClientID%>");
                        PageMethods.EditRole(document.getElementById("<%= hfSelPortUserID.ClientID%>").value, document.getElementById("<%= hfPortUserRoleID.ClientID%>").value,
                            portRoleId, "INSERT", GetRoleSaveSuccess, GetRoleSaveFailure);
                    }
                }

                function rbRoleInsCancel_OnClientClicking(sender, args) {
                    $find("<%= rwRolesInsert.ClientID%>").close();
                    return false;
                }

                function rwRolesInsert_OnClientClose(sender, args) {
                    $find("<%= rgRolesInsert.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgRolesInsert.ClientID %>").get_masterTableView().dataBind();
                }

                function rcbOnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function cvRole_ClientValidationFunction(sender, args) {
                    var rcbRole = $find(sender.id.replace("cvRole", "rcbRole"));
                    if (rcbRole.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function rcbRole_OnClientSelectedIndexChanged(sender, args) {
                    Page_ClientValidate("vgRole");
                }

                function rbRoleSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgRole")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID%>").show("<%= tblRoleSave.ClientID%>");
                        PageMethods.EditRole(document.getElementById("<%= hfSelPortUserID.ClientID%>").value, document.getElementById("<%= hfPortUserRoleID.ClientID%>").value,
                            $find("<%= rcbRole.ClientID%>").get_value(), "UPDATE", GetRoleSaveSuccess, GetRoleSaveFailure);
                    }
                }

                function GetRoleSaveSuccess(GetRoleSuccess) {
                    if (GetRoleSuccess.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRoleSave.ClientID%>");
                        $find("<%= rwRoles.ClientID%>").close();
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRolesInsert.ClientID%>");
                        $find("<%= rwRolesInsert.ClientID%>").close();
                        BindrgRoles();
                        return false;
                    }
                    else {
                        alert(GetRoleSuccess.split("|")[1]);
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRoleSave.ClientID%>");
                        $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRolesInsert.ClientID%>");
                    }
                }

                function GetRoleSaveFailure(GetRoleFailure) {
                    alert(GetRoleFailure.get_message());
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRoleSave.ClientID%>");
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRolesInsert.ClientID%>");
                }

                function rbRoleCancel_OnClientClicked(sender, args) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblRoleSave.ClientID%>");
                    $find("<%= rwRoles.ClientID%>").close();
                }

                // ----------------------------------------------Locations---------------------------------

                function imgFindLocation_OnClientClick(sender) {
                    var rgUsers = $find("<%= rgUsers.ClientID %>");
                    if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    else {
                        ucPortalUserLocation();
                        return false;
                    }
                }

                function ucPortalUserLocationReturn(replocid, GrpNum, locationCode, locationDesc, GrpName) {
                    document.getElementById("<%= hfRepLocationID.ClientID%>").value = replocid;
                    var groupnum = $find("<%= rcbGroup.ClientID%>").set_text(GrpNum);
                    var location = $find("<%= rtbLocation.ClientID%>").set_value(locationCode);
                    var locatname = $find("<%= rtbLocatName.ClientID%>").set_value(locationDesc);
                    var groupname = $find("<%= rtbGroupName.ClientID%>").set_value(GrpName);
                    if (groupnum != "" && location != "" && locatname != "" && groupname != "") {
                        BindrgUsers();
                    }
                }

                //---------------------------------------------------------- User -----------------------------------------------------------//

                function rgUsers_OnGridCreated(sender, args) {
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
                    var decidedHt = browserWinHeight - 90;
                    decidedHt = decidedHt * 0.43;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgUsers.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgUsers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgUsers.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgUsers.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function BindrgUsersEmptyGrid() {
                    var rgUsers = $find("<%= rgUsers.ClientID%>").get_masterTableView();
                    var rgUserChange = $find("<%= rgUsers.ClientID%>");
                    var UserGridHasChanges = rgUserChange.get_batchEditingManager().hasChanges(rgUserChange.get_masterTableView());
                    if (UserGridHasChanges == true)
                        ClearBatchEditingChanges(rgUserChange);
                    DeleteNegativeIndexItem(rgUserChange);
                    rgUsers.clearSelectedItems();
                    rgUsers.set_virtualItemCount(0);
                    rgUsers.set_dataSource(new Array());
                    rgUsers.dataBind();
                    rgUsers_OnGridCreated($find("<%= rgUsers.ClientID%>"), '');
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                }

                function lnkUsersShowFilter_OnClientClick(sender) {
                    var rgUsers = $find("<%= rgUsers.ClientID %>");
                    if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    else {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgUsers.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgUsers.ClientID%>").get_element(), "lnkUsersClearFilter").style.display = "";
                            rgUsers_OnGridCreated($find("<%= rgUsers.ClientID%>"), '');
                        }
                        else {
                            $find("<%= rgUsers.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgUsers.ClientID%>").get_element(), "lnkUsersClearFilter").style.display = "none";
                            ClearFilterUsers();
                        }
                        return false;
                    }
                }

                function lnkUsersClearFilter_OnClientClick(sender) {
                    var rgUsers = $find("<%= rgUsers.ClientID %>");
                    if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    else {
                        ClearFilterUsers();
                        return false;
                    }
                }

                function ClearFilterUsers() {
                    var rgUsers = $find("<%= rgUsers.ClientID%>");
                    var filterRow = $telerik.$(rgUsers.get_element()).find(".rgFilterRow");
                    var username = $telerik.findElement(filterRow[0], "username");
                    var rcbActiveFlag = $telerik.findControl(filterRow[0], "rcbActiveFlag");

                    rgUsers.get_masterTableView().get_filterExpressions().clear();

                    if (username.value != "") {
                        BindrgUsers();
                    }
                    username.value = "";
                    if (rcbActiveFlag.get_value() != "All") {
                        rcbActiveFlag.findItemByText("All").select();
                    }
                }

                function imgRefreshUsers_OnClientClick(sender, args) {
                    var rgUsers = $find("<%= rgUsers.ClientID %>");
                    if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        return false;
                    }
                    DeleteNegativeIndexItem(rgUsers);
                    var LocId = document.getElementById("<%=  hfRepLocationID.ClientID %>").value
                    if (LocId == "") {
                        alert("Please select Location");
                        return false;
                    }
                    else {
                        BindrgUsers();
                        return false;
                    }
                }

                function rcbUser_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbUser_OnClientItemsRequested(sender, args) {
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

                function AddUsers_OnClientClick(sender, args) {

                    var GrpNum = $find("<%= rcbGroup.ClientID %>").get_value();
                    var rtbLocation = $find("<%= rtbLocation.ClientID%>").get_value();
                    var rtbLocatName = $find("<%= rtbLocatName.ClientID%>").get_value();
                    var rtbGroupName = $find("<%= rtbGroupName.ClientID%>").get_value();
                    var rgUsers = $find("<%= rgUsers.ClientID%>");
                    if (GrpNum == "" && rtbLocation == "" && rtbLocatName == "" && rtbGroupName == "") {
                        alert("Please select Location");
                        return false;
                    }
                    else {
                        validate = "";
                        var rgUsers = $find("<%= rgUsers.ClientID%>");
                        rgUsers.get_batchEditingManager().addNewRecord(rgUsers.get_masterTableView());
                        return false;
                    }
                }

                function rgUsers_OnBatchEditOpened(sender, args) {
                    if (args.get_columnUniqueName() == "username") {
                        var unamecell = args.get_cell();
                        var rcbUsername = $telerik.findControl(unamecell, "rcbUsername");
                        if (rcbUsername != null) {
                            if (rcbUsername.get_value() == "") {
                                rcbUsername.clearItems();
                            }
                        }
                    }
                    if (args.get_columnUniqueName() == "loc_active_flag") {
                        if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                            var element = document.createElement("input");
                            element.setAttribute("type", "checkbox");
                            element.setAttribute("disabled", "true");
                            element.style.textAlign = "center";
                            args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                            args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                        }
                        rgUsers_OnGridCreated($find("<%= rgUsers.ClientID%>"), '');
                        if (args.get_row().id.split("__")[1] < 0) {
                            $telerik.findElement(args.get_cell(), "InsActiveFlag").checked = true;
                            batchMode = "INSERT";
                        }
                        else {
                            batchMode = "";
                        }
                    }
                }

                function rgUsers_OnBatchEditClosing(sender, args) {
                    if (args.get_columnUniqueName() == "username" && args.get_row().id.split("__")[1] < 0) {
                        if (validate == "") {
                            if ($telerik.findControl(args.get_cell(), "rcbUsername") != null) {
                                if ($telerik.findControl(args.get_cell(), "rcbUsername").get_value() == "") {
                                    args.set_cancel(true);
                                }
                            }
                            else {
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgUsers_OnBatchEditClosed(sender, args) {
                    if (args.get_columnUniqueName() == "username") {
                        rgUsers_OnGridCreated($find("<%= rgUsers.ClientID%>"), '');
                    }
                }

                function rcbUsername_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                            batchInsert = "Y";
                        }
                        else {
                            batchInsert = "";
                        }
                    }
                }

                function rcbUsername_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("username_rcbUsername", "port_user_id_hfEditPortUserID")).value = sender.get_value();
                        validate = document.getElementById(sender.get_id().replace("username_rcbUsername", "port_user_id_hfEditPortUserID")).value;
                        if ((batchMode == "INSERT") && (batchInsert == "Y")) {
                            var rgUsers = $find("<%= rgUsers.ClientID%>");
                            rgUsers.get_batchEditingManager().addNewRecord(rgUsers.get_masterTableView());
                            batchInsert = "";
                            return false;
                        }
                    }
                    else {
                        validate = "";
                        sender.set_text("");
                        return false;
                    }
                }

                function rgUsers_OnBatchEditCellValueChanged(sender, args) {
                    if (args.get_row().id.toString().indexOf("-") == -1) {
                        if (args.get_columnUniqueName() == "port_user_id") {
                            var rowIndex = $find("rgUsers").get_masterTableView().get_selectedItems()[0].get_itemIndex();
                            var dataItem = sender.get_masterTableView().get_dataItems()[rowIndex];
                            var port_user_loc_id = dataItem.getDataKeyValue("port_user_loc_id");
                            var old_port_user_id = dataItem.getDataKeyValue("port_user_id");
                            var port_user_id = args.get_editorValue();
                            var rlbUsers = $find("<%= rlbUsers.ClientID%>");
                            var matchItem = rlbUsers.findItemByValue(port_user_loc_id);
                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(port_user_id);
                                item.set_value(port_user_loc_id);
                                rlbUsers.trackChanges();
                                rlbUsers.get_items().add(item);
                                rlbUsers.commitChanges();
                            }
                            else {
                                if (port_user_id != old_port_user_id) {
                                    matchItem.set_text(port_user_id);
                                }
                                else {
                                    rlbUsers.trackChanges();
                                    rlbUsers.get_items().remove(matchItem);
                                    rlbUsers.commitChanges();
                                }
                            }
                        }
                    }
                }

                function DeleteUser(sender) {
                    var port_user_loc_id = sender.getAttribute("port_user_loc_id");
                    var username = sender.getAttribute("username");
                    rgUsers = $find("<%= rgUsers.ClientID%>");
                    if (confirm("Are you sure you want to delete the User - " + username + "?")) {
                        if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == false) {
                            Usersxml = "";
                            AppendUsersxml(port_user_loc_id, '', 'DELETE');
                            PageMethods.UsersUpdate("<PortalUsers>" + Usersxml + "</PortalUsers>", document.getElementById("<%= hfRepLocationID.ClientID%>").value,
                                GetUsersUpdateSuccess, GetUsersUpdateFailure);
                        }
                        else {
                            alert("Please Save or Cancel the Changes");
                        }
                    }
                    return false;
                }

                function rgUsers_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {

                        var GrpNum = $find("<%= rcbGroup.ClientID %>").get_text();
                        var rtbLocation = $find("<%= rtbLocation.ClientID%>").get_value();
                        var rtbLocatName = $find("<%= rtbLocatName.ClientID%>").get_value();
                        var rtbGroupName = $find("<%= rtbGroupName.ClientID%>").get_value();
                        if (GrpNum == "" && rtbLocation == "" && rtbLocatName == "" && rtbGroupName == "") {
                            ClearFilterUsers();
                            return false;
                        }
                        else {
                            var rgUsers = $find("<%= rgUsers.ClientID%>");
                            var GridHasChanges = rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView());
                            if (GridHasChanges == true) {
                                alert("Please Save or Cancel the Changes");
                                return false;
                            }
                            else {
                                $find("<%= rgUsers.ClientID%>").get_masterTableView().clearSelectedItems();
                                BindrgUsers();
                            }
                        }
                    }
                }

                function rgUsers_OnRowDataBound(sender, args) {
                    var loc_active_flag = args.get_dataItem()["loc_active_flag"];
                    var cbActiveFlag = args.get_item().findElement("cbActiveFlag");
                    if (cbActiveFlag != null) {
                        if (loc_active_flag == "Y") {
                            cbActiveFlag.checked = true;
                        }
                        else {
                            cbActiveFlag.checked = false;
                        }
                    }
                    if (args.get_item().findElement("DeleteCommandColumn") != null) {
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("port_user_loc_id", args.get_dataItem()["port_user_loc_id"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("username", args.get_dataItem()["username"]);
                        args.get_item().findElement("DeleteCommandColumn").setAttribute("onclick", "javascript:return DeleteUser(this);");
                    }
                }

                function BindrgUsers(sender, args) {
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    var rgUsers = $find("<%= rgUsers.ClientID%>");
                    var UserGridHasChanges = rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView());
                    if (UserGridHasChanges == true)
                        ClearBatchEditingChanges(rgUsers);
                    DeleteNegativeIndexItem(rgUsers);
                    PageMethods.GetUsers(document.getElementById("<%= hfRepLocationID.ClientID%>").value, $find("<%= rgUsers.ClientID%>").get_masterTableView().get_currentPageIndex(),
                        $find("<%= rgUsers.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                        $find("<%= rgUsers.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                        GetUserSuccess, GetUserFailure);
                    return false;
                }

                function GetUserSuccess(GetUser) {
                    var rgUsers = $find("<%= rgUsers.ClientID%>").get_masterTableView();
                    if (GetUser.length > 0) {
                        if (GetUser[0].ErrMsg == "SUCCESS") {
                            rgUsers.set_virtualItemCount(GetUser[0].RowCount);
                            rgUsers.set_dataSource(GetUser);
                            rgUsers.clearSelectedItems();
                            rgUsers.dataBind();
                            rgUsers_OnGridCreated($find("<%= rgUsers.ClientID%>"), '');
                        }
                        else {
                            alert(GetUser[0].ErrMsg);
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                    else {
                        BindrgUsersEmptyGrid();
                    }
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                }

                function GetUserFailure(result) {
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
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
                    $find("<%= rlbUsers.ClientID%>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
                    return false;
                }

                function UserSaveChanges_OnClientClick(sender, args) {
                    var l_count = 0;

                    var GrpNum = $find("<%= rcbGroup.ClientID %>").get_value();
                    var rtbLocation = $find("<%= rtbLocation.ClientID%>").get_value();
                    var rtbLocatName = $find("<%= rtbLocatName.ClientID%>").get_value();
                    var rtbGroupName = $find("<%= rtbGroupName.ClientID%>").get_value();
                    var rgUsers = $find("<%= rgUsers.ClientID%>");
                    if (GrpNum == "" && rtbLocation == "" && rtbLocatName == "" && rtbGroupName == "") {
                        alert("Please select Location");
                        return false;
                    }

                    if (rgUsers.get_masterTableView().get_dataItems().length != 0) {
                        for (var i = 0; i < rgUsers.get_masterTableView().get_dataItems().length; i++) {
                            var row = rgUsers.get_masterTableView().get_dataItems()[i];
                            var UserNameCell = row.get_cell("username");
                            var UserNameCellValue = rgUsers.get_batchEditingManager().getCellValue(UserNameCell);
                            if (UserNameCellValue == "") {
                                l_count++;
                            }
                        }
                    }
                    if (l_count > 0) {
                        return false;
                    }
                    else {
                        if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) != true) {
                            alert("No Changes to Save");
                        }
                        else {
                            var result;
                            var UserHasChanges = rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView());
                            if (UserHasChanges == true) {
                                result = FormUsersxml();
                                if (result == false) {
                                    return false;
                                }
                                PageMethods.UsersUpdate("<PortalUsers>" + Usersxml + "</PortalUsers>", document.getElementById("<%= hfRepLocationID.ClientID%>").value,
                                    GetUsersUpdateSuccess, GetUsersUpdateFailure);
                            }
                        }
                    }
                    return false;
                }

                function GetUsersUpdateSuccess(result) {
                    if (result.split("|")[0] != "SUCCESS") {
                        alert(result.split("|")[1]);
                    }
                    else {
                        BindrgUsers();
                    }
                }

                function GetUsersUpdateFailure(result) {
                    alert(result.get_message());
                }

                function FormUsersxml() {
                    var result;
                    Usersxml = "";
                    // for Update items
                    var rlbUsers = $find("<%= rlbUsers.ClientID%>");
                    var listBoxItemCount = rlbUsers.get_items().get_count();
                    for (var listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                        var item = rlbUsers.getItem(listItemIndex);
                        if (item.get_text().split("|")[0] == "") {
                            return false;
                        }
                        AppendUsersxml(item.get_value(), item.get_text().split("|")[0], 'UPDATE');
                    }
                    // for Insert items
                    var masterTableView = $find("<%= rgUsers.ClientID%>").get_masterTableView();
                    var rgUsers = $find("<%= rgUsers.ClientID%>");
                    var dataItemCount = masterTableView.get_dataItems().length;
                    for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                        var dataItem = masterTableView.get_dataItems()[itemIndex];
                        if (dataItem.get_itemIndexHierarchical() < 0) {
                            var port_user_id, port_user_id_cell;
                            port_user_id_cell = dataItem.get_cell("port_user_id");
                            port_user_id = rgUsers.get_batchEditingManager().getCellValue(port_user_id_cell);
                            AppendUsersxml("", port_user_id, "INSERT");
                        }
                        else {
                            break;
                        }
                    }
                }

                function AppendUsersxml(port_user_loc_id, port_user_id, mode) {
                    Usersxml = Usersxml + "<PortalUser><PortUsrLocID>" + port_user_loc_id + "</PortUsrLocID>";
                    Usersxml = Usersxml + "<PortUsrID>" + port_user_id + "</PortUsrID>";
                    Usersxml = Usersxml + "<Mode>" + mode + "</Mode></PortalUser>";
                }

                function UserCancelChanges_OnClientClick(sender, args) {

                    var GrpNum = $find("<%= rcbGroup.ClientID %>").get_value();
                    var rtbLocation = $find("<%= rtbLocation.ClientID%>").get_value();
                    var rtbLocatName = $find("<%= rtbLocatName.ClientID%>").get_value();
                    var rtbGroupName = $find("<%= rtbGroupName.ClientID%>").get_value();
                    if (GrpNum == "" && rtbLocation == "" && rtbLocatName == "" && rtbGroupName == "") {
                        alert("Please select Location");
                        return false;
                    }
                    else {
                        var rgUsers = $find("<%= rgUsers.ClientID%>");
                        if (rgUsers.get_masterTableView().get_dataItems().length == 0) {
                            return false;
                        }
                        var GridHasChanges = rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView());
                        if (GridHasChanges == true) {
                            if (confirm("There are unsaved changes. Are you sure you want to continue?") == false) {
                                return false;
                            }
                            else {
                                BindrgUsers();
                                return false;
                            }
                        }
                        else {
                            DeleteNegativeIndexItem(rgUsers);
                            BindrgUsers();
                            return false;
                        }
                    }
                }

                // -----------Added by Jeevitha------------------------//

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();

                }

                function rcbGroup_OnClientDropDownOpening(sender, args) {

                    var rgUsers = $find("<%= rgUsers.ClientID %>");
                    if (rgUsers.get_batchEditingManager().hasChanges(rgUsers.get_masterTableView()) == true) {
                        alert("Please save or cancel the changes.");
                        args.set_cancel(true);
                        return false;
                    }
                }

                function rcbGroup_OnClientItemsRequested(sender, args) {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }


                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbLocation.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("locationCode"));
                        $find("<%= rtbLocatName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("locDesc"));
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("GrpName"));

                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%= hfRepLocationID.ClientID%>").value = sender.get_value();
                        $find("<%= rtbLocation.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("locationCode"));
                        $find("<%= rtbLocatName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("locDesc"));
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_highlightedItem().get_attributes().getAttribute("GrpName"));
                        BindrgUsers();
                    }
                    else {
                        sender.set_text("");
                        sender.set_value("");
                        document.getElementById("<%= hfRepLocationID.ClientID%>").value = "";
                        $find("<%= rtbLocation.ClientID %>").set_value("");
                        $find("<%= rtbLocatName.ClientID %>").set_value("");
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        BindrgUsersEmptyGrid();
                    }
                }

                // ---------------------------------------------------------------TFA Contacts----------------------------------------------------

                function rgTFAContacts_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgTFAContacts.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgTFAContacts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgTFAContacts.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgTFAContacts.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function cbShowAll_onclick(sender, args) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if (rgPortalUser.get_selectedItems().length == 0) {
                        alert("Please select a Portal User");
                        BindrgTFAContactsEmptyGrid();
                        return false;
                    }
                    else if (sender.checked == true) {
                        showAllFlag = 'Y';
                    }
                    else {
                        showAllFlag = 'N';
                    }
                    BindrgTFAContacts();
                }

                function BindrgTFAContactsEmptyGrid() {
                    var rgTFAContacts = $find("<%= rgTFAContacts.ClientID%>").get_masterTableView();
                    rgTFAContacts.clearSelectedItems();
                    rgTFAContacts.set_virtualItemCount(0);
                    rgTFAContacts.set_dataSource(new Array());
                    rgTFAContacts.dataBind();
                    rgTFAContacts_OnGridCreated($find("<%= rgTFAContacts.ClientID%>"), '');
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                }

                function BindrgTFAContacts() {
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    var PortalUserPKID = document.getElementById("<%=hfSelPortUserID.ClientID %>").value;
                    PageMethods.GetTFAContacts(showAllFlag, PortalUserPKID, $find("<%= rgTFAContacts.ClientID %>").get_masterTableView().get_currentPageIndex(),
                        $find("<%= rgTFAContacts.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                        $find("<%= rgTFAContacts.ClientID%>").get_masterTableView().get_filterExpressions().toList(), GetTFAContactsSuccess, GetTFAContactsFailure);
                    return false;
                }

                function GetTFAContactsSuccess(result) {
                    var rgTFAContacts = $find("<%= rgTFAContacts.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgTFAContacts.set_virtualItemCount(result[0].rows_count);
                            rgTFAContacts.set_dataSource(result);
                            rgTFAContacts.clearSelectedItems();
                            rgTFAContacts.dataBind();
                            rgTFAContacts_OnGridCreated($find("<%= rgTFAContacts.ClientID%>"), '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                    else {
                        BindrgTFAContactsEmptyGrid();
                        return false;
                    }
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                }

                function GetTFAContactsFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>")
                }

                function lnkTFAContactsShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {

                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            alert("Please select a Portal User");
                            BindrgTFAContactsEmptyGrid();
                            return false;
                        }

                        $find("<%= rgTFAContacts.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgTFAContacts.ClientID%>").get_element(), "lnkTFAContactsClearFilter").style.display = "";
                        rgTFAContacts_OnGridCreated($find("<%= rgTFAContacts.ClientID%>"), '');
                    }
                    else {
                        $find("<%= rgTFAContacts.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgTFAContacts.ClientID%>").get_element(), "lnkTFAContactsClearFilter").style.display = "none";
                        ClearFilterTFAContacts();
                    }
                    return false;
                }

                function lnkTFAContactsClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgTFAContacts.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    }
                    ClearFilterTFAContacts();
                    return false;
                }

                function ClearFilterTFAContacts() {
                    var rgTFAContacts = $find("<%= rgTFAContacts.ClientID%>");
                    var filterRow = $telerik.$(rgTFAContacts.get_element()).find(".rgFilterRow");
                    var inf_typ_code = $telerik.findElement(filterRow[0], "inf_typ_code");
                    var info = $telerik.findElement(filterRow[0], "info");
                    var effDate = $telerik.findElement(filterRow[0], "effective_date");
                    var termDate = $telerik.findElement(filterRow[0], "termination_date");
                    rgTFAContacts.get_masterTableView().get_filterExpressions().clear();
                    if (inf_typ_code.value != "" || info.value != "" || effDate.value != "" || termDate.value != "") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgTFAContactsEmptyGrid();
                        }
                        else {
                            BindrgTFAContacts();
                        }
                    }
                    inf_typ_code.value = "";
                    info.value = "";
                    effDate.value = "";
                    termDate.value = "";
                }

                function rgTFAContacts_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfConInfId.ClientID%>").value == args.get_item().get_dataItem().con_inf_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfConInfId.ClientID%>").value = "";
                    }
                }

                function imgRefreshTFAContacts_OnClientClick(sender) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if (rgPortalUser.get_selectedItems().length == 0) {
                        alert("Please select a Portal User");
                        BindrgTFAContactsEmptyGrid();
                        return false;
                    }
                    else {
                        BindrgTFAContacts()
                    }
                    return false;
                }

                function imgAddTFAContacts_OnClientClick(sender) {
                    var rfvTFAContactsType = document.getElementById($find("<%= rcbTFAContactsTyp.ClientID%>").get_id().replace("rcbTFAContactsTyp", "rfvTFAContactsType"));
                    var rfvInfo = document.getElementById($find("<%= rtbInfo.ClientID%>").get_id().replace("rtbInfo", "rfvInfo"));

                    ValidatorEnable(rfvTFAContactsType, false);
                    ValidatorEnable(rfvInfo, false);

                    $find("<%= rcbTFAContactsTyp.ClientID%>").get_element().style.display = "";
                    document.getElementById("<%= lblTypMand.ClientID %>").style.display = "";

                    document.getElementById("<%= hfConInfId.ClientID %>").value = "";
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if (rgPortalUser.get_selectedItems().length > 0) {
                        document.getElementById("<%= lblEdContyp.ClientID %>").style.display = "none";
                        var rcbTFAContactsTyp = $find("<%= rcbTFAContactsTyp.ClientID%>");
                        rcbTFAContactsTyp.enable();
                        rcbTFAContactsTyp.set_value("");
                        rcbTFAContactsTyp.set_text("");
                        rcbTFAContactsTyp.clearSelection();
                        $find("rwTFAContactsInsert").set_title("Add TFA Contact");
                        mode = "INSERT";
                        $find("<%= rwTFAContactsInsert.ClientID%>").show();
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {

                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });
                        return false;
                    }
                    else {
                        alert("Please select a Portal User");
                        return false;
                    }
                }

                function rcbTFAContactsTyp_OnClientItemsRequested(sender, args) {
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

  function rbTFAContactSave_OnClientClicked(sender, args) {
                    var rfvTFAContactsType = document.getElementById($find("<%= rcbTFAContactsTyp.ClientID%>").get_id().replace("rcbTFAContactsTyp", "rfvTFAContactsType"));
                    var rfvInfo = document.getElementById($find("<%= rtbInfo.ClientID%>").get_id().replace("rtbInfo", "rfvInfo"));
                    if ($find("<%= rcbTFAContactsTyp.ClientID %>").get_value() == "" || $find("<%= rtbInfo.ClientID %>").get_value() == "") {
                        ValidatorEnable(rfvTFAContactsType, true);
                        ValidatorEnable(rfvInfo, true);
                        return false;
                    }
                    else {
                        ValidatorEnable(rfvTFAContactsType, false);
                        ValidatorEnable(rfvInfo, false);

                        var port_user_id = $find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_user_id");
                        var inf_typ_id = "";



                        if (document.getElementById("<%= hfConInfId.ClientID %>").value == "") {
                            mode = "INSERT";
                            inf_typ_id = $find("<%= rcbTFAContactsTyp.ClientID %>").get_value();
                        }

                        PageMethods.ManageTFAContactInfo(document.getElementById("<%= hfConInfId.ClientID%>").value, inf_typ_id, $find("<%= rtbInfo.ClientID %>").get_value(), port_user_id, mode, TFAContactSaveSuccess, TFAContactSaveFailure);
                    }
                }

                function TFAContactSaveSuccess(result) {

                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                        document.getElementById("<%= hfConInfId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwTFAContactsInsert.ClientID %>").close();
                        BindrgTFAContacts();
                       /*imgRefreshTFAContacts_OnClientClick();*/
                    }

                    else if (result == "EMAIL EXIST") {
                        alert("This email is already associated with another user. Please enter a unique email.");

                    }

                    else if (result == "CELL EXIST") {
                        alert("This mobile number is already associated with another user. Please enter a unique mobile number.");

                    }
                    else if (result == `ERROR IN BACKST_PORT_USER_PKG.MANAGE_TFA_CONTACT_INFO ORA-20002: Please enter a valid mobile_number\nORA-06512: at "ECS.TFA_CONTACT_INFO_API", line 44\nORA-04088: error during execution of trigger 'ECS.TFA_CONTACT_INFO_API'`) {
                        alert("Please enter a valid mobile number");

                    }

                    else if (result == `ERROR IN BACKST_PORT_USER_PKG.MANAGE_TFA_CONTACT_INFO ORA-20002: Please enter a valid email\nORA-06512: at "ECS.TFA_CONTACT_INFO_API", line 44\nORA-04088: error during execution of trigger 'ECS.TFA_CONTACT_INFO_API'`) {
                        alert("Please enter a valid email");

                    }

                    else {
                        $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                        alert(result.split("|")[1]);
                    }
                }

                function TFAContactSaveFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    alert(result.get_message());
                }

                function rbTFAContactCancel_OnClientClicked(sender, args) {
                    $find("<%= rwTFAContactsInsert.ClientID %>").close();
                }

                function rwTFAContactsInsert_OnClientClose(sender, args) {
                    $find("<%= rcbTFAContactsTyp.ClientID %>").clearSelection();
                    $find("<%= rcbTFAContactsTyp.ClientID %>").set_value("");
                    $find("<%= rcbTFAContactsTyp.ClientID %>").set_text("");
                    $find("<%= rtbInfo.ClientID %>").set_value("");
                    return false;
                }

                function rgTFAContacts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgTFAContactsEmptyGrid();
                        }
                        else {
                            $find("<%= rgTFAContacts.ClientID%>").get_masterTableView().clearSelectedItems();
                            BindrgTFAContacts();
                        }
                    }

                    if (args.get_commandName() == "Delete") {
                        var inf_typ_code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("inf_typ_code");
                        var info = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("info");
                        document.getElementById("<%= hfConInfId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("con_inf_id");

                        if (confirm("Are you sure want to Delete the " + inf_typ_code + "- " + info + "?")) {
                            mode = "DELETE";
                            PageMethods.ManageTFAContactInfo(document.getElementById("<%= hfConInfId.ClientID%>").value, "", "", "", mode, TFAContactSaveSuccess, TFAContactSaveFailure);
                        }
                    }
                }

                //------------------------------------Group Admin User ---------------------------//
                function rgGrpAdminUser_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgGrpAdminUser.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGrpAdminUser.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgGrpAdminUser.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGrpAdminUser.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgGrpAdminUser_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindGrpAdminUser();
                        args.set_cancel(true);
                    }
                    else if (args.get_commandName() == "Edit") {
                        Grp_ID = $find("rgGrpAdminUser").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Grp_Id"];
                        var grpname = $find("rgGrpAdminUser").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Name"];
                        var Grp_Num = $find("rgGrpAdminUser").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Grp_Num"];
                        var usertype = $find("rgGrpAdminUser").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["User_Type"];
                        var notes = $find("rgGrpAdminUser").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["notes"];
                        if (grpname != null) {
                            $find("<%= rcbGroupAdmUsr.ClientID %>").set_text(Grp_Num);
                            $find("<%= rcbGroupAdmUsr.ClientID %>").disable();
                            $find("<%= rtbAdminGroupName.ClientID%>").set_value(grpname);
                            $find("<%= rtbAdminGroupName.ClientID%>").disable();
                        }
                        else {
                            $find("<%= rcbGroupAdmUsr.ClientID %>").set_text("");
                            $find("<%= rtbAdminGroupName.ClientID%>").set_value("");
                        }
                        if (usertype != null) {
                            var userTypeVal = " ";
                            if (usertype == 'CLIENT ADMIN') {
                                userTypeVal = "GA";
                            } else if (usertype == 'CLIENT SUPERADMIN') {
                                userTypeVal = "GS";
                            } else if (usertype == 'INTERNAL ADMIN') {
                                userTypeVal = "CA";
                            } else if (usertype == 'INTERNAL SUPERADMIN') {
                                 userTypeVal = "CS";
                             }
                            $find("<%= rcbGrpAdmUserType.ClientID %>").set_text(usertype);
                            $find("<%= rcbGrpAdmUserType.ClientID %>").set_value(userTypeVal);
                            $find("<%= rcbGrpAdmUserType.ClientID %>").disable();
                        }
                        if (notes != null) {
                            $find("<%= rtbNotes.ClientID %>").set_value(notes)
                        }

                        document.getElementById("<%= hfGrpAdminId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Grp_Adm_User_Id")
                        var effectiveDate = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Effective_Date");
                        if (effectiveDate != "" || effectiveDate != null) {
                            $find("<%=rdtpEffectiveDate.ClientID %>").get_dateInput().set_value(effectiveDate);
                            $find("<%=rdtpEffectiveDate.ClientID %>").get_dateInput().disable();
                        }
                        else
                            $find("<%=rdtpEffectiveDate.ClientID %>").get_dateInput().set_value("");
                        var Termination_Date = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Termination_Date");
                        if (Termination_Date != "" || Termination_Date != null) {
                            $find("<%=rdtpTerminationDate.ClientID %>").get_dateInput().set_value(Termination_Date);
                            $find("<%=rdtpTerminationDate.ClientID %>").get_dateInput().disable();
                        }
                        else
                            $find("<%=rdtpTerminationDate.ClientID %>").get_dateInput().set_value("");
                        var ssn_disp_flag = sender.get_masterTableView().get_dataItems()[editedIndex].getDataKeyValue("ssn_disp_flag");
                        if (ssn_disp_flag == "Y") {
                            document.getElementById("<%= cbSSNDisplay.ClientID%>").checked = true;
                        }
                        else {
                            document.getElementById("<%= cbSSNDisplay.ClientID%>").checked = false;
                        }

                        if(userTypeVal=='GA'){
                                document.getElementById("rwGrpAdminUser_C_cbSSNDisplay").disabled = false;
                         }
                        else{
                           document.getElementById("rwGrpAdminUser_C_cbSSNDisplay").disabled =true;
                         }

                        $('#rwGrpAdminUser_C_rdtpTerminationDate_popupButton').css('pointer-events', 'none');
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_timePopupLink').css('pointer-events', 'none');
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_popupButton').css('opacity', '0.6');
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_timePopupLink').css('opacity', '0.6');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_popupButton').css('pointer-events', 'none');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_timePopupLink').css('pointer-events', 'none');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_popupButton').css('opacity', '0.6');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_timePopupLink').css('opacity', '0.6');
                        $find("<%= rwGrpAdminUser.ClientID %>").set_title("Edit Group Admin User - " + grpname);
                        $find("<%= rwGrpAdminUser.ClientID %>").show();
                    }
                    else if (args.get_commandName() == "Delete") {
                        mode = "DELETE";
                        var grpname = $find("rgGrpAdminUser").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Name"];
                        document.getElementById("<%= hfGrpAdminId.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("Grp_Adm_User_Id")
                        if (confirm("Are you sure you want to delete the Group Admin User  -" + grpname + " ?")) {
                            $find("<%= ralpPortalUser.ClientID%>").show("<%= tblGrpAdminUser.ClientID%>");
                            PageMethods.MngGrpAdminUser(mode, "", "", "", "", "", "", "", document.getElementById("<%= hfGrpAdminId.ClientID%>").value, MngGrpAdminUserSuccess, MngGrpAdminUserFailure);
                            args.set_cancel(true);
                        }
                    }
                }

                function cbShowGrpAdmUsr_onclick(sender, args) {
                    if ($find("<%= rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Portal User Apps");
                        return false;
                    }
                    else {
                        if (sender.checked == true) {
                            showAllAdminUserFlag = 'Y';
                        }
                        else {
                            showAllAdminUserFlag = 'N';
                        }
                        BindGrpAdminUser();
                    }
                }

                function rgGrpAdminUser_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpAdminId.ClientID%>").value == args.get_dataItem()["Grp_Adm_User_Id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    var cbSSNDisplayFlg = args.get_item().findElement("cbSSNDisplayFlg");;
                    if (cbSSNDisplayFlg != null) {
                        var ssn_disp_flag = args.get_dataItem()["ssn_disp_flag"];
                        if (ssn_disp_flag == "Y") {
                            cbSSNDisplayFlg.checked = true;
                        }
                        else {
                            cbSSNDisplayFlg.checked = false;
                        }
                    }
                    args.get_item().findElement("lnkMenuTree").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    args.get_item().findElement("lnkWidgetTree").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                }

                function lnkGrpAdmShwFiltr_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Portal User Apps");
                            return false;
                        }
                        else {
                            $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgGrpAdminUser.ClientID%>").get_element(), "lnkGrpAdmClrFiltr").style.display = "";
                            rgGrpAdminUser_OnGridCreated($find("<%= rgGrpAdminUser.ClientID%>"), '');
                        }
                    }
                    else {
                        $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGrpAdminUser.ClientID%>").get_element(), "lnkGrpAdmClrFiltr").style.display = "none";
                        clearFilterrgGrpAdminUser();
                    }
                    return false;
                }

                function lnkGrpAdmClrFiltr_OnClientClick(sender, args) {
                    clearFilterrgGrpAdminUser();
                    return false;
                }

                function clearFilterrgGrpAdminUser() {
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID %>");
                    var filterRow = $telerik.$(rgGrpAdminUser.get_element()).find(".rgFilterRow");
                    var Grp_Num = $telerik.findElement(filterRow[0], "Grp_Num").value;
                    var Name = $telerik.findElement(filterRow[0], "Name").value = "";
                    var User_Type = $telerik.findElement(filterRow[0], "User_Type").value = "";
                    var notes = $telerik.findElement(filterRow[0], "notes").value = "";
                    var effDate = $telerik.findElement(filterRow[0], "Effective_Date");
                    var termDate = $telerik.findElement(filterRow[0], "Termination_Date");
                    var termDate = $telerik.findElement(filterRow[0], "Termination_Date");
                    var flagcol = $telerik.findControl(filterRow[0], "rcbSSNDisplay");
                    if (flagcol.get_value() != "All")
                        flagcol.findItemByText("All").select();
                    effDate.value = "";
                    termDate.value = "";
                    rgGrpAdminUser.get_masterTableView().get_filterExpressions().clear();
                    if (Grp_Num.value != "" || Name.value != "" || User_Type.value != "" || notes.value != "" || effDate.value != "" || termDate.value != "") {
                        var rgPortalUserApps = $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView();
                        if (rgPortalUserApps.get_selectedItems().length == 0) {
                            BindEmptyGrpAdminUser();
                        }
                        else {
                            BindGrpAdminUser();
                        }
                    }
                    return false;
                }

                function imgRefreshAdminUsr_OnClientClick() {
                    if ($find("<%= rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Portal User Apps");
                        return false;
                    }
                    else {
                        BindGrpAdminUser();
                    }
                    return false;
                }

                function BindEmptyGrpAdminUser() {
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView();
                    rgGrpAdminUser.clearSelectedItems();
                    rgGrpAdminUser.set_virtualItemCount(0);
                    rgGrpAdminUser.set_dataSource(new Array());
                    rgGrpAdminUser.dataBind();
                    rgGrpAdminUser_OnGridCreated($find("<%= rgGrpAdminUser.ClientID%>"), '');
                    return false;
                }

                function BindGrpAdminUser() {
                    $find("<%= ralpPortalUser.ClientID%>").show("<%= tblPortalUser.ClientID%>");
                    var port_user_id = "";
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView();
                    var rgPortalUserApps = $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView();
                    port_user_id = document.getElementById("<%=hfSelPortUserID.ClientID %>").value;
                    var app_name = "";
                    if (rgPortalUserApps.get_dataItems().length > 0) {
                        app_name = $find("<%=rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_app_name");
                    }

                    PageMethods.GetGrpAdminUser(port_user_id, app_name, showAllAdminUserFlag, rgGrpAdminUser.get_currentPageIndex().toString(), rgGrpAdminUser.get_pageSize().toString(), rgGrpAdminUser.get_sortExpressions().toString(), rgGrpAdminUser.get_filterExpressions().toList(), GetGrpAdminUserSuccess, GetGrpAdminUserFailure);
                    return false;
                }

                function GetGrpAdminUserSuccess(result) {
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {

                            rgGrpAdminUser.set_virtualItemCount(result[0].RowCount);
                            rgGrpAdminUser.set_dataSource(result);
                            rgGrpAdminUser.clearSelectedItems();
                            rgGrpAdminUser.dataBind();
                            rgGrpAdminUser.get_dataItems()[0].set_selected(true);
                        }
                        else {

                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGrpAdminUser();
                        BindEmptyGrpAdmUsrDepartments();
                        BindEmptyGrpAdmUsrRoles();
                    }
                    rgGrpAdminUser_OnGridCreated($find("<%= rgGrpAdminUser.ClientID %>"), '');
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    return false;
                }

                function GetGrpAdminUserFailure(result) {

                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    alert(result.get_message());
                    return false;
                }


                function imgAddGrpAdminUser_OnClientClick() {
                    if ($find("<%= rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Portal User Apps");
                    }
                    else {
                        document.getElementById("<%= hfGrpAdminId.ClientID%>").value = "";
                        $find("<%= rcbGroupAdmUsr.ClientID %>").enable();
                        $find("<%= rtbAdminGroupName.ClientID%>").enable();
                        $find("<%= rcbGrpAdmUserType.ClientID %>").enable();
                        $find("<%= rcbGroupAdmUsr.ClientID%>").set_value("");
                        $find("<%= rcbGroupAdmUsr.ClientID %>").clearSelection();
                        $find("<%= rcbGroupAdmUsr.ClientID %>").clearItems();
                        $find("<%=rtbAdminGroupName.ClientID %>").set_value("");
                        $find("<%= rcbGrpAdmUserType.ClientID%>").set_value("");
                        $find("<%= rcbGrpAdmUserType.ClientID %>").clearSelection();
                        $find("<%=rdtpEffectiveDate.ClientID %>").set_selectedDate(new Date);
                        $find("<%=rdtpTerminationDate.ClientID %>").get_dateInput().set_value("");
                        document.getElementById("<%= cbSSNDisplay.ClientID %>").checked = true;
                        document.getElementById("rwGrpAdminUser_C_cbSSNDisplay").disabled =true;
                        $find("<%=rdtpEffectiveDate.ClientID %>").get_dateInput().enable();
                        ValidatorEnable(document.getElementById("<%= rfvGroups.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAdminGroupName.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvGrpAdmUserType.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), false);
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_popupButton').css('pointer-events', 'visible');
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_timePopupLink').css('pointer-events', 'visible');
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_popupButton').css('opacity', '10');
                        $('#rwGrpAdminUser_C_rdtpTerminationDate_timePopupLink').css('opacity', '10');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_popupButton').css('pointer-events', 'visible');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_timePopupLink').css('pointer-events', 'visible');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_popupButton').css('opacity', '10');
                        $('#rwGrpAdminUser_C_rdtpEffectiveDate_timePopupLink').css('opacity', '10');
                        $find("<%= rwGrpAdminUser.ClientID %>").set_title("Add Group Admin User");
                        $find("<%= rwGrpAdminUser.ClientID %>").show();
                    }
                    return false;
                }


                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            if (sender.get_text() != "" && sender.get_value() == "") {
                                sender.requestItems("", true);
                            }
                        }
                    }
                }


                function OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                //item.select();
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroupAdmUsr_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    var portUserId = document.getElementById("<%= hfSelPortUserID.ClientID%>").value;
                    var appName = $find("<%=rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_app_name");
                    args.get_context()["port_user_id"] = portUserId;
                    args.get_context()["app_name"] = appName;
                }

                function rcbGroupAdmUsr_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
            //document.getElementById("<%=hfGroupsAdmin.ClientID %>").value = sender.get_selectedItem().get_value();
                        //sender.set_value(sender.get_selectedItem().get_value());
                        $find("<%= rtbAdminGroupName.ClientID%>").set_value(sender.get_selectedItem().get_attributes()._data.name);
                    }
                    else {
                        $find("<%= rtbAdminGroupName.ClientID%>").set_value("");
                    }
                }

                function rcbGroupAdmUsr_OnClientDropDownClosed() {
                    if ($find("<%= rcbGroupAdmUsr.ClientID%>").get_value() == "") {
                        $find("<%= rcbGroupAdmUsr.ClientID%>").set_value("");
                        $find("<%= rcbGroupAdmUsr.ClientID%>").clearSelection();
                        $find("<%= rcbGroupAdmUsr.ClientID%>").clearItems();
                    }
                }

                function rcbGrpAdmUserType_SelectedIndexChanged(sender,args){
                        if(sender._value!='GA'){
                             document.getElementById("<%= cbSSNDisplay.ClientID %>").checked = true;
                             document.getElementById("rwGrpAdminUser_C_cbSSNDisplay").disabled =true;
                        }
                       else{
                          document.getElementById("rwGrpAdminUser_C_cbSSNDisplay").disabled = false;
                          document.getElementById("<%= cbSSNDisplay.ClientID %>").checked = false;
                        }
                }


                function rbtnGroupAdminSave_OnClientClicked(sender, args) {
                    var rtbDescription = $find("<%= rtbAdminGroupName.ClientID%>").get_value().toLocaleUpperCase().trim();
                    if ($find("<%= rcbGroupAdmUsr.ClientID%>").get_value() == "") {
                        var grp_id = Grp_ID;
                    }
                    else {
                        var grp_id = $find("<%= rcbGroupAdmUsr.ClientID%>").get_value();
                    }
                    var usertype = $find("<%= rcbGrpAdmUserType.ClientID%>").get_value();
                    if ($find("<%=rdtpEffectiveDate.ClientID %>").get_selectedDate() == null) {
                        var rdpEffectiveDate = $find("<%=rdtpEffectiveDate.ClientID %>").get_selectedDate();
                    }
                    else {
                        var rdpEffectiveDate = $find("<%=rdtpEffectiveDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH.mm.ss tt");
                    }

                    if ($find("<%=rdtpTerminationDate.ClientID %>").get_selectedDate() == null) {
                        var rdtpTerminationDate = $find("<%=rdtpTerminationDate.ClientID %>").get_selectedDate();
                    }
                    else {
                        var rdtpTerminationDate = $find("<%=rdtpTerminationDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH.mm.ss tt");
                    }
                    var cbSSNDisplay = (document.getElementById("<%=cbSSNDisplay.ClientID %>").checked == true) ? "Y" : "N";
                    var rtbNotes = $find("<%= rtbNotes.ClientID%>").get_value().trim();

                    ValidatorEnable(document.getElementById("<%= rfvGroups.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvAdminGroupName.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvGrpAdmUserType.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), true);
                    if (!Page_ClientValidate("vgGroupAdmUsr")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID%>").show("<%= tblGrpAdminUser.ClientID%>");
                        if (document.getElementById("<%= hfGrpAdminId.ClientID%>").value == "") {
                            mode = "INSERT";
                            var grp_adm_usr_id = "";
                        }
                        else {
                            mode = "UPDATE";
                            var grp_adm_usr_id = document.getElementById("<%= hfGrpAdminId.ClientID%>").value;
                        }
                        PageMethods.MngGrpAdminUser(mode, grp_id, document.getElementById("<%= hfSelPortUserID.ClientID%>").value, usertype, rdpEffectiveDate, rdtpTerminationDate, cbSSNDisplay, rtbNotes, grp_adm_usr_id, MngGrpAdminUserSuccess, MngGrpAdminUserFailure);

                        return false;
                    }
                }

                function MngGrpAdminUserSuccess(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblGrpAdminUser.ClientID%>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfGrpAdminId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwGrpAdminUser.ClientID%>").close();
                        BindGrpAdminUser();
                    }
                    else {
                        alert(result);
                    }
                    return false;
                }

                function MngGrpAdminUserFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblGrpAdminUser.ClientID%>");
                    alert(result.get_message());
                    return false;
                }



                function rbtnGroupAdminCancel_OnClientClicked(sender, args) {
                    $find("<%=rtbAdminGroupName.ClientID %>").set_value("");
                    $find("<%= rcbGroupAdmUsr.ClientID%>").set_value("");
                    $find("<%= rcbGroupAdmUsr.ClientID %>").clearSelection();
                    $find("<%= rcbGrpAdmUserType.ClientID%>").set_value("");
                    $find("<%= rcbGrpAdmUserType.ClientID %>").clearSelection();
                    ValidatorEnable(document.getElementById("<%= rfvGroups.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvAdminGroupName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvGrpAdmUserType.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), false);
                    $find("<%= rcbGroupAdmUsr.ClientID %>").hideDropDown();
                    $find("<%= rcbGrpAdmUserType.ClientID %>").hideDropDown();
                    $find("<%= rwGrpAdminUser.ClientID %>").close();
                }

                function rcbGroupAdmUsr_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                }

                function rwGrpAdminUser_OnClientClose(sender, args) {
                    $find("<%=rtbAdminGroupName.ClientID %>").set_value("");
                    $find("<%= rcbGroupAdmUsr.ClientID%>").set_value("");
                    $find("<%= rcbGroupAdmUsr.ClientID %>").clearSelection();
                    $find("<%= rcbGrpAdmUserType.ClientID%>").set_value("");
                    $find("<%= rcbGrpAdmUserType.ClientID %>").clearSelection();
                    ValidatorEnable(document.getElementById("<%= rfvGroups.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvAdminGroupName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvGrpAdmUserType.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEffectiveDate.ClientID %>"), false);
                    $find("<%= rcbGroupAdmUsr.ClientID %>").hideDropDown();
                    $find("<%= rcbGrpAdmUserType.ClientID %>").hideDropDown(); -
                        $find("<%= rwGrpAdminUser.ClientID %>").close();
                }
                function rgGrpAdminUser_OnRowSelected() {
                    var grp_adm_user_id, user_type, grp_adm_grp_id, grp_adm_grp_name, grp_adm_grp_num;
                    var rgGrpAdminUser = $find("rgGrpAdminUser").get_masterTableView();
                    if (rgGrpAdminUser.get_dataItems().length > 0) {
                        grp_adm_user_id = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Grp_Adm_User_Id");
                        user_type = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("User_Type");
                        grp_adm_grp_id = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Grp_Id");
                        grp_adm_grp_name = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Name");
                        grp_adm_grp_num = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Grp_Num");
                    }
                     if (user_type != null) {
                            if (user_type == 'CLIENT ADMIN') {
                                user_type = "GA";
                            } else if (user_type == 'CLIENT SUPERADMIN') {
                                user_type = "GS";
                            } else if (user_type == 'INTERNAL ADMIN') {
                                user_type = "CA";
                            } else if (user_type == 'INTERNAL SUPERADMIN') {
                                 user_type = "CS";
                            }
                     }
                    document.getElementById("<%=hfGrpAdmUsrId.ClientID %>").value = grp_adm_user_id;
                    document.getElementById("<%=hfGrpAdmUsrType.ClientID %>").value = user_type;
                    document.getElementById("<%=hfGrpAdmUsrGrpId.ClientID %>").value = grp_adm_grp_id;
                    document.getElementById("<%=hfGrpAdmUserGrpName.ClientID %>").value = grp_adm_grp_name;
                    document.getElementById("<%=hfGrpAdmUserGrpNum.ClientID %>").value = grp_adm_grp_num;
                    BindGrpAdmUsrRoles();
                    BindGrpAdmUsrDepartments();
                }
                // -----------------------------------End----------------------------------  //
                //------------------------------------Group Admin User Roles---------------------------//
                function rgGrpAdmUsrRoles_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgGrpAdmUsrRoles.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGrpAdmUsrRoles.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgGrpAdmUsrRoles.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGrpAdmUsrRoles.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                function rgGrpAdmUsrRoles_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpAdmUsrRole.ClientID%>").value == args.get_item().get_dataItem().Grp_Adm_User_Role_Id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfGrpAdmUsrRole.ClientID%>").value = "";
                    }
                }
                function rgGrpAdmUsrRoles_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindGrpAdmUsrRoles();
                        args.set_cancel(true);
                    }
                    else if (args.get_commandName() == "Delete") {
                        mode = "DELETE";
                        document.getElementById("<%= hfGrpAdmUsrRole.ClientID%>").value = $find("rgGrpAdmUsrRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Grp_Adm_User_Role_Id"];
                        var user_type = document.getElementById("<%=hfGrpAdmUsrType.ClientID %>").value;
                        var portal_role;
                        if (user_type == 'GA') {
                            portal_role = $find("rgGrpAdmUsrRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Group_Admin_Role"];
                        }
                        else {
                            portal_role = $find("rgGrpAdmUsrRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Portal_Role"];
                        }

                        if (confirm("Are you sure you want to delete the Group Admin User Role  - " + portal_role + " ?")) {
                            $find("<%= ralpPortalUser.ClientID%>").show("<%= tblGrpAdmUsrRoleSave.ClientID%>");
                            PageMethods.MngGrpAdmUsrRoleSave(mode, "", "", document.getElementById("<%= hfGrpAdmUsrRole.ClientID%>").value, user_type, MngGrpAdmUsrRoleSaveSuccess, MngGrpAdmUsrRoleSaveFailure);
                            args.set_cancel(true);
                        }
                    }
                }

                function lnkGrpAdmUsrRoleShwFiltr_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%=rgGrpAdminUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Group Admin User");
                            return false;
                        }
                        else {
                            $find("<%= rgGrpAdmUsrRoles.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgGrpAdmUsrRoles.ClientID%>").get_element(), "lnkGrpAdmUsrRoleClrFiltr").style.display = "";
                        }
                    }
                    else {
                        $find("<%= rgGrpAdmUsrRoles.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGrpAdmUsrRoles.ClientID%>").get_element(), "lnkGrpAdmUsrRoleClrFiltr").style.display = "none";
                        clearFilterrgGrpAdmUsrRoles();
                    }
                    return false;
                }

                function lnkGrpAdmUsrRoleClrFiltr_OnClientClick(sender, args) {
                    clearFilterrgGrpAdmUsrRoles();
                    return false;
                }

                function clearFilterrgGrpAdmUsrRoles() {
                    var rgGrpAdmUsrRoles = $find("<%= rgGrpAdmUsrRoles.ClientID %>");
                    var filterRow = $telerik.$(rgGrpAdmUsrRoles.get_element()).find(".rgFilterRow");
                    $telerik.findElement(filterRow[0], "Grp_Num").value = "";
                    $telerik.findElement(filterRow[0], "Name").value = "";
                    $telerik.findElement(filterRow[0], "Group_Admin_Role").value = "";
                    $telerik.findElement(filterRow[0], "Portal_Role").value = "";
                    rgGrpAdmUsrRoles.get_masterTableView().get_filterExpressions().clear();
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView();
                    if (rgGrpAdminUser.get_selectedItems().length == 0) {
                        BindEmptyGrpAdmUsrRoles();
                    }
                    else {
                        BindGrpAdmUsrRoles();
                    }
                    return false;
                }

                function imgRefreshGrpAdmUsrRole_OnClientClick() {
                    if ($find("<%=rgGrpAdminUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Group Admin User");
                        return false;
                    }
                    else {
                        BindGrpAdmUsrRoles();
                    }
                    return false;
                }

                function BindEmptyGrpAdmUsrRoles() {
                    var rgGrpAdmUsrRoles = $find("<%= rgGrpAdmUsrRoles.ClientID%>").get_masterTableView();
                    rgGrpAdmUsrRoles.clearSelectedItems();
                    rgGrpAdmUsrRoles.set_virtualItemCount(0);
                    rgGrpAdmUsrRoles.set_dataSource(new Array());
                    rgGrpAdmUsrRoles.dataBind();
                    rgGrpAdmUsrRoles_OnGridCreated($find("<%= rgGrpAdmUsrRoles.ClientID%>"), '');
                    return false;
                }

                function BindGrpAdmUsrRoles() {
                    $find("<%= ralpPortalUser.ClientID%>").show("<%= tblPortalUser.ClientID%>");
                    var grp_admin_user_id = "";
                    var rgGrpAdminUser = $find("rgGrpAdminUser").get_masterTableView();
                    var rgGrpAdmUsrRoles = $find("rgGrpAdmUsrRoles").get_masterTableView();
                    if (rgGrpAdminUser.get_dataItems().length > 0) {
                        grp_admin_user_id = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Grp_Adm_User_Id");
                    }
                    PageMethods.GetGrpAdmUsrRoles(grp_admin_user_id, rgGrpAdmUsrRoles.get_currentPageIndex().toString(), rgGrpAdmUsrRoles.get_pageSize().toString(), rgGrpAdmUsrRoles.get_sortExpressions().toString(), rgGrpAdmUsrRoles.get_filterExpressions().toList(), GetGrpAdmUsrRolesSuccess, GetGrpAdmUsrRolesFailure);
                    return false;
                }

                function GetGrpAdmUsrRolesSuccess(result) {
                    var rgGrpAdmUsrRoles = $find("<%= rgGrpAdmUsrRoles.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGrpAdmUsrRoles.set_virtualItemCount(result[0].RowCount);
                            rgGrpAdmUsrRoles.set_dataSource(result);
                            rgGrpAdmUsrRoles.clearSelectedItems();
                            rgGrpAdmUsrRoles.dataBind();
                            rgGrpAdmUsrRoles.get_dataItems()[0].set_selected(true);
                        }
                        else {

                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGrpAdmUsrRoles();
                    }
                    rgGrpAdmUsrRoles_OnGridCreated($find("<%= rgGrpAdmUsrRoles.ClientID %>"), '');
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    return false;
                }

                function GetGrpAdmUsrRolesFailure(result) {

                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function imgAddGrpAdmUsrRole_OnClientClick() {
                    if ($find("<%=rgGrpAdminUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Group Admin User");
                        return false;
                    }
                    else {
                        document.getElementById("<%= hfGrpAdmUsrRole.ClientID%>").value = "";
                        document.getElementById("<%= lblGrpAdmUsrGrpData.ClientID%>").innerHTML = document.getElementById("<%=hfGrpAdmUserGrpName.ClientID %>").value;
                        document.getElementById("<%= lblGrpAdmUsrGrpNumData.ClientID%>").innerHTML = document.getElementById("<%=hfGrpAdmUserGrpNum.ClientID %>").value;
                        $find("<%= rcbGrpAdmRoles.ClientID%>").set_value("");
                        $find("<%= rcbGrpAdmRoles.ClientID %>").clearSelection();
                        $find("<%= rcbGrpAdmRoles.ClientID %>").clearItems();
                        $find("<%= rtbGrpAdmRolesDesc.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvGrpAdmRoles.ClientID %>"), false);
                        $find("<%= rwGrpAdmUsrRole.ClientID %>").set_title("Add Group Admin User Roles");
                        $find("<%= rwGrpAdmUsrRole.ClientID %>").show();
                    }
                    return false;
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                    else {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            if (sender.get_text() != "" && sender.get_value() == "") {
                                sender.requestItems("", true);
                            }
                        }
                    }
                }

                function OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                //item.select();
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
                                sender.get_items().clear();
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGrpAdmUsrRole_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }


                function rcbGrpAdmRoles_OnClientItemsRequesting(sender, args) {
                    args.get_context()["userType"] = document.getElementById("<%=hfGrpAdmUsrType.ClientID %>").value;
                    args.get_context()["grpAdminGrpId"] = document.getElementById("<%=hfGrpAdmUsrGrpId.ClientID %>").value;
                    args.get_context()["grpAdminUserId"] = document.getElementById("<%=hfGrpAdmUsrId.ClientID %>").value;
                }

                function rcbGrpAdmRoles_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpAdmRolesDesc.ClientID%>").set_value(sender.get_selectedItem().get_attributes()._data.description);
                    }
                    else {
                        $find("<%= rtbGrpAdmRolesDesc.ClientID%>").set_value("");
                    }
                }

                function rcbGrpAdmRoles_OnClientDropDownClosed() {
                    if ($find("<%= rcbGrpAdmRoles.ClientID%>").get_value() == "") {
                        $find("<%= rcbGrpAdmRoles.ClientID%>").set_value("");
                        $find("<%= rcbGrpAdmRoles.ClientID%>").clearSelection();
                        $find("<%= rcbGrpAdmRoles.ClientID%>").clearItems();
                    }
                }

                function rcbGrpAdmRoles_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                }

                function rbtnGrpAdminUserRolesSave_OnClientClicked(sender, args) {
                    var grp_adm_usr_role_id = document.getElementById("<%=hfGrpAdmUsrRole.ClientID%>").value;
                    if ($find("<%=rcbGrpAdmRoles.ClientID%>").get_value() == "") {
                        var port_role_id = Port_Role_ID
                    }
                    else {
                        var port_role_id = $find("<%= rcbGrpAdmRoles.ClientID%>").get_value();
                    }
                    var grp_adm_role_id = "";
                    ValidatorEnable(document.getElementById("<%= rfvGrpAdmRoles.ClientID %>"), true);
                    if (!Page_ClientValidate("vgGroupAdmUsrRoles")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID%>").show("<%=tblGrpAdmUsrRoleSave.ClientID%>");
                        if (grp_adm_usr_role_id == "") {
                            mode = "INSERT";
                        }
                        else {
                            mode = "UPDATE";
                        }
                        var grp_adm_user_id = document.getElementById("<%=hfGrpAdmUsrId.ClientID %>").value;
                        var user_type = document.getElementById("<%=hfGrpAdmUsrType.ClientID %>").value;
                        PageMethods.MngGrpAdmUsrRoleSave(mode, grp_adm_user_id, port_role_id, grp_adm_usr_role_id, user_type, MngGrpAdmUsrRoleSaveSuccess, MngGrpAdmUsrRoleSaveFailure);
                    }
                    return false;
                }

                function MngGrpAdmUsrRoleSaveSuccess(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblGrpAdmUsrRoleSave.ClientID%>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfGrpAdmUsrRole.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwGrpAdmUsrRole.ClientID%>").close();
                        BindGrpAdmUsrRoles();
                    }
                    else {
                        alert(result);
                    }
                    return false;
                }

                function MngGrpAdmUsrRoleSaveFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblGrpAdmUsrRoleSave.ClientID%>");
                    alert(result.get_message());
                    return false;
                }
                function rbtnGrpAdminUserRoleCancel_OnClientClicked(sender, args) {
                    $find("<%= rcbGrpAdmRoles.ClientID %>").clearSelection();
                    $find("<%= rcbGrpAdmRoles.ClientID%>").set_value("");
                    ValidatorEnable(document.getElementById("<%= rfvGrpAdmRoles.ClientID %>"), false);
                    $find("<%= rcbGrpAdmRoles.ClientID %>").hideDropDown();
                    $find("<%= rwGrpAdmUsrRole.ClientID %>").close();
                }
                function rwGrpAdmUsrRole_OnClientClose(sender, args) {
                    $find("<%= rcbGrpAdmRoles.ClientID %>").clearSelection();
                    ValidatorEnable(document.getElementById("<%= rfvGrpAdmRoles.ClientID %>"), false);
                    $find("<%= rcbGrpAdmRoles.ClientID %>").hideDropDown();
                    $find("<%= rwGrpAdmUsrRole.ClientID %>").close();
                }
                // -----------------------------------End--------------------------------------------  //

                //------------------------------------Portal User Applications---------------------------//
                function rgPortalUserApps_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgPortalUserApps.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgPortalUserApps.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgPortalUserApps.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgPortalUserApps.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                function rgPortalUserApps_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfPortUserAppId.ClientID%>").value == args.get_item().get_dataItem().port_user_app_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }
                function rgPortalUserApps_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgPortalUserAppsEmptyGrid();
                        }
                        else {
                            $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView().clearSelectedItems();
                            BindrgPortalUserApps();
                        }
                    }
                    if (args.get_commandName() == "Delete") {
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                        if (confirm("Are you sure you want to delete the Application - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_app_name") + " ?")) {
                            PageMethods.MngPortalUserAppsSave("DELETE", "", "", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_app_id"), MngPortalUserAppsSaveSuccess, MngPortalUserAppsSaveSaveFailure);
                        }
                        else {
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                }

                function BindrgPortalUserAppsEmptyGrid() {
                    var rgPortalUserApps = $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView();
                    rgPortalUserApps.clearSelectedItems();
                    rgPortalUserApps.set_virtualItemCount(0);
                    rgPortalUserApps.set_dataSource(new Array());
                    rgPortalUserApps.dataBind();
                    rgPortalUserApps_OnGridCreated($find("<%= rgPortalUserApps.ClientID%>"), '');
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    BindEmptyGrpAdminUser();
                    BindEmptyGrpAdmUsrRoles();
                    BindEmptyGrpAdmUsrDepartments();
                }

                function BindrgPortalUserApps() {
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    var PortalUserPKID = document.getElementById("<%=hfSelPortUserID.ClientID %>").value;
                    PageMethods.GetPortalUserApps(PortalUserPKID, $find("<%= rgPortalUserApps.ClientID %>").get_masterTableView().get_currentPageIndex(), $find("<%= rgPortalUserApps.ClientID %>").get_masterTableView().get_pageSize().toString(),
                        $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView().get_sortExpressions().toString(),
                        $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView().get_filterExpressions().toList(),
                        GetPortalUserAppsSuccess, GetPortalUserAppsFailure);
                    return false;
                }

                function GetPortalUserAppsSuccess(result) {
                    var rgPortalUserApps = $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                            rgPortalUserApps.set_virtualItemCount(result[0].rows_count);
                            rgPortalUserApps.set_dataSource(result);
                            rgPortalUserApps.clearSelectedItems();
                            rgPortalUserApps.dataBind();
                            rgPortalUserApps.get_dataItems()[0].set_selected(true);
                            rgPortalUserApps_OnGridCreated($find("<%= rgPortalUserApps.ClientID%>"), '');
                        }
                        else {
                            alert(result[0].ErrMsg);
                            $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                        }
                    }
                    else {
                        BindrgPortalUserAppsEmptyGrid();
                        return false;
                    }
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                }

                function GetPortalUserAppsFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>")
                }

                function imgAddPortalUserApps_OnClientClick(sender) {
                    if ($find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Portal User");
                        return false;
                    }
                    else {
                        document.getElementById("<%= hfPortalUserApps.ClientID%>").value = "";
                        $find("<%= rcbPortalUserApps.ClientID%>").set_value("");
                        $find("<%= rcbPortalUserApps.ClientID %>").clearSelection();
                        $find("<%= rcbPortalUserApps.ClientID%>").clearItems();
                        $find("<%= rtbPortalUserAppsCode.ClientID%>").set_value("");
                        ValidatorEnable(document.getElementById("<%= rfvPortalUserAppsName.ClientID %>"), false);
                        $find("<%= rwPortalUserApps.ClientID %>").set_title("Add Application");
                        $find("<%= rwPortalUserApps.ClientID %>").show();
                    }
                    return false;
                }

                function lnkPortUsrAppsClearFilter_OnClientClick(sender) {
                    if ($find("<%= rgPortalUser.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        $find("<%=ralpPortalUser.ClientID %>").show("<%=tblPortalUser.ClientID %>");
                    }
                    ClearFilterPortalUserApps();
                    return false;
                }

                function ClearFilterPortalUserApps() {
                    var rgPortalUserApps = $find("<%= rgPortalUserApps.ClientID%>");
                    var filterRow = $telerik.$(rgPortalUserApps.get_element()).find(".rgFilterRow");
                    var port_app_name = $telerik.findElement(filterRow[0], "port_app_name");
                    var port_app_code = $telerik.findElement(filterRow[0], "port_app_code");
                    rgPortalUserApps.get_masterTableView().get_filterExpressions().clear();
                    if (port_app_name.value != "" || port_app_code.value != "") {
                        var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                        if (rgPortalUser.get_selectedItems().length == 0) {
                            BindrgPortalUserAppsEmptyGrid();
                        }
                        else {
                            BindrgPortalUserApps();
                        }
                    }
                    port_app_name.value = "";
                    port_app_code.value = "";
                }

                function lnkPortUsrAppsShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Portal User");
                            return false;
                        }
                        else {
                            $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgPortalUserApps.ClientID%>").get_element(), "lnkPortUsrAppsClearFilter").style.display = "";
                            rgPortalUserApps_OnGridCreated($find("<%= rgPortalUserApps.ClientID%>"), '');
                        }
                    }
                    else {
                        $find("<%= rgPortalUserApps.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgPortalUserApps.ClientID%>").get_element(), "lnkPortUsrAppsClearFilter").style.display = "none";
                        ClearFilterPortalUserApps();
                    }
                    return false;
                }

                function imgRefreshPortalUserApps_OnClientClick(sender) {
                    var rgPortalUser = $find("<%= rgPortalUser.ClientID%>").get_masterTableView();
                    if (rgPortalUser.get_selectedItems().length == 0) {
                        alert("Please select a Portal User");
                        BindrgPortalUserAppsEmptyGrid();
                        return false;
                    }
                    else {
                        BindrgPortalUserApps()
                    }
                    return false;
                }

                function rcbPortalUserApps_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    var port_user_id = $find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_user_id");
                    args.get_context()["portuserid"] = port_user_id;
                }

                function rcbPortalUserApps_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbPortalUserAppsCode.ClientID%>").set_value(sender.get_selectedItem().get_attributes()._data.appcode);
                    }
                    else {
                        $find("<%= rtbPortalUserAppsCode.ClientID%>").set_value("");
                    }
                }

                function rcbPortalUserApps_OnClientDropDownOpening(sender, args) {
                    sender.requestItems();
                }

                function rcbPortalUserApps_OnClientDropDownClosed() {
                    if ($find("<%= rcbPortalUserApps.ClientID%>").get_value() == "") {
                        $find("<%= rcbPortalUserApps.ClientID%>").set_value("");
                        $find("<%= rcbPortalUserApps.ClientID%>").clearSelection();
                        $find("<%= rcbPortalUserApps.ClientID%>").clearItems();
                    }
                }

                function rbtnPortalUserAppsSave_OnClientClicked(sender, args) {
                    var port_app_id;
                    var port_user_app_id = document.getElementById("<%=hfPortalUserApps.ClientID%>").value;
                    var port_user_id = $find("<%=rgPortalUser.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_user_id");
                    if ($find("<%=rcbPortalUserApps.ClientID%>").get_value() != "") {
                        port_app_id = $find("<%= rcbPortalUserApps.ClientID%>").get_value();
                    }
                    else {
                        port_app_id = "";
                    }
                    ValidatorEnable(document.getElementById("<%= rfvPortalUserAppsName.ClientID %>"), true);
                    if (!Page_ClientValidate("vgPortalUserAppsName")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpPortalUser.ClientID%>").show("<%=tblPortalUserAppsSave.ClientID%>");
                        if (port_user_app_id == "") {
                            mode = "INSERT";
                        }
                        else {
                            mode = "UPDATE";
                        }
                        PageMethods.MngPortalUserAppsSave(mode, port_user_id, port_app_id, port_user_app_id, MngPortalUserAppsSaveSuccess, MngPortalUserAppsSaveSaveFailure);
                    }
                    return false;
                }

                function MngPortalUserAppsSaveSuccess(result) {
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUserAppsSave.ClientID%>");
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfPortUserAppId.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwPortalUserApps.ClientID%>").close();
                        BindrgPortalUserApps();
                    }
                    else {
                        alert(result);
                    }
                    return false;
                }

                function MngPortalUserAppsSaveSaveFailure(result) {
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUserAppsSave.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function rbtnPortalUserAppsCancel_OnClientClicked(sender, args) {
                    $find("<%= rcbPortalUserApps.ClientID %>").clearSelection();
                    $find("<%= rcbPortalUserApps.ClientID%>").set_value("");
                    $find("<%= rtbPortalUserAppsCode.ClientID%>").set_value("");
                    ValidatorEnable(document.getElementById("<%= rfvPortalUserAppsName.ClientID %>"), false);
                    $find("<%= rcbPortalUserApps.ClientID %>").hideDropDown();
                    $find("<%= rwPortalUserApps.ClientID %>").close();
                }

                function rwPortalUserApps_OnClientClose(sender, args) {
                    $find("<%= rcbPortalUserApps.ClientID %>").clearSelection();
                    $find("<%= rcbPortalUserApps.ClientID%>").set_value("");
                    $find("<%= rcbPortalUserApps.ClientID %>").set_text("");
                    $find("<%= rtbPortalUserAppsCode.ClientID%>").set_value("");
                    ValidatorEnable(document.getElementById("<%= rfvPortalUserAppsName.ClientID %>"), false);
                    $find("<%= rcbPortalUserApps.ClientID %>").hideDropDown();
                    $find("<%= rwPortalUserApps.ClientID %>").close();
                }

                function rgPortalUserApps_OnRowSelected(sender, args) {
                    BindGrpAdminUser();
                }
                // -----------------------------------End--------------------------------------------  //

                //------------------------------------Group Admin User Department---------------------------//
                function rgGrpadmusrDepartment_OnGridCreated(sender, args) {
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
                    decidedHt = 120;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                            $find("<%= rgGrpadmusrDepartment.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGrpadmusrDepartment.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                            $find("<%= rgGrpadmusrDepartment.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGrpadmusrDepartment.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }
                function rgGrpadmusrDepartment_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpAdminRepLocID.ClientID%>").value == args.get_item().get_dataItem().Grp_Adm_Rep_Loc_Id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%= hfGrpAdminRepLocID.ClientID%>").value = "";
                    }
                }
                function rgGrpadmusrDepartment_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindGrpAdmUsrDepartments();
                        args.set_cancel(true);
                    }
                    else if (args.get_commandName() == "Delete") {
                        mode = "DELETE";
                        var description = portal_role = $find("rgGrpadmusrDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["description"];
                        var grp_adm_rep_loc_id = $find("rgGrpadmusrDepartment").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["Grp_Adm_Rep_Loc_Id"];
                        if (confirm("Are you sure you want to delete the Group Admin User Department  - " + description + " ?")) {
                            $find("<%= ralpPortalUser.ClientID%>").show("<%= tblPortalUser.ClientID%>");
                            PageMethods.MngGrpAdmUsrDeptSave(mode, "", "", grp_adm_rep_loc_id, MngGrpAdmUsrDeptSaveSuccess, MngGrpAdmUsrDeptSaveFailure);
                            args.set_cancel(true);
                        }
                    }
                }

                function BindEmptyGrpAdmUsrDepartments() {
                    var rgGrpadmusrDepartment = $find("<%= rgGrpadmusrDepartment.ClientID%>").get_masterTableView();
                    rgGrpadmusrDepartment.clearSelectedItems();
                    rgGrpadmusrDepartment.set_virtualItemCount(0);
                    rgGrpadmusrDepartment.set_dataSource(new Array());
                    rgGrpadmusrDepartment.dataBind();
                    rgGrpadmusrDepartment_OnGridCreated($find("<%= rgGrpadmusrDepartment.ClientID%>"), '');
                    return false;
                }


                function BindGrpAdmUsrDepartments() {
                    $find("<%= ralpPortalUser.ClientID%>").show("<%= tblPortalUser.ClientID%>");
                    var grp_admin_user_id = "";
                    var rgGrpadmusrDepartment = $find("rgGrpadmusrDepartment").get_masterTableView();
                    var rgGrpAdminUser = $find("rgGrpAdminUser").get_masterTableView();
                    if (rgGrpAdminUser.get_dataItems().length > 0) {
                        grp_admin_user_id = $find("rgGrpAdminUser").get_masterTableView().get_selectedItems()[0].getDataKeyValue("Grp_Adm_User_Id");
                    }
                    PageMethods.GetGrpAdminDepartments(grp_admin_user_id, rgGrpadmusrDepartment.get_currentPageIndex().toString(), rgGrpadmusrDepartment.get_pageSize().toString(), rgGrpadmusrDepartment.get_sortExpressions().toString(), rgGrpadmusrDepartment.get_filterExpressions().toList(), GetGrpAdmUsrDepartmentsSuccess, GetGrpAdmUsrDepartmentsFailure);
                    return false;
                }

                function GetGrpAdmUsrDepartmentsSuccess(result) {

                    var rgGrpadmusrDepartment = $find("<%= rgGrpadmusrDepartment.ClientID%>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {

                            rgGrpadmusrDepartment.set_virtualItemCount(result[0].RowCount);
                            rgGrpadmusrDepartment.set_dataSource(result);
                            rgGrpadmusrDepartment.clearSelectedItems();
                            rgGrpadmusrDepartment.dataBind();
                            rgGrpadmusrDepartment.get_dataItems()[0].set_selected(true);
                        }
                        else {

                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyGrpAdmUsrDepartments();
                    }
                    rgGrpadmusrDepartment_OnGridCreated($find("<%= rgGrpadmusrDepartment.ClientID %>"), '');
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    return false;
                }

                function GetGrpAdmUsrDepartmentsFailure(result) {

                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblPortalUser.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                function imgAddGrpadmusrDept_OnClientClick(sender) {
                    if ($find("<%=rgGrpAdminUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Group Admin User");
                        return false;
                    }
                    else {
                        document.getElementById("<%= lblGrpAdmUsrDeptGrpNameData.ClientID%>").innerHTML = document.getElementById("<%=hfGrpAdmUserGrpName.ClientID %>").value;
                        document.getElementById("<%= lblGrpAdmUsrDeptGrpNumData.ClientID%>").innerHTML = document.getElementById("<%=hfGrpAdmUserGrpNum.ClientID %>").value;
                        $find("<%=rddtBenefitLocation.ClientID %>").set_defaultMessage("SELECT");
                        ValidatorEnable(document.getElementById("<%= rfvBenefitLocation.ClientID %>"), false);
                        $find("<%=rddtClientReportingLocation.ClientID %>").set_defaultMessage("SELECT");
                        ValidatorEnable(document.getElementById("<%= rfvClientReportingLocation.ClientID %>"), false);
                        $find("<%= rwGrpAdmUsrDept.ClientID %>").set_title("Add Department");
                        $find("<%= rwGrpAdmUsrDept.ClientID %>").show();
                        var reportLocation = "";
                        var grp_adm_usr_id = document.getElementById("<%=hfGrpAdmUsrId.ClientID %>").value;
                        var grp_adm_grp_id = document.getElementById("<%=hfGrpAdmUsrGrpId.ClientID %>").value;
                        PageMethods.GetBenReportingLocation(grp_adm_grp_id, grp_adm_usr_id, reportLocation, GetBenReportingLocationSuccess);
                        PageMethods.GetClientReportingLocation(grp_adm_grp_id, grp_adm_usr_id, reportLocation, GetClientReportingLocationSuccess);

                    }
                    return false;
                }

                function GetBenReportingLocationSuccess(result) {
                    var tree = $find('<%= rddtBenefitLocation.ClientID %>').get_embeddedTree();
                    tree.get_nodes().clear();
                    var nodes = result;
                    for (var i = 0; i < nodes.length; i++) {
                        var node = new Telerik.Web.UI.RadTreeNode();
                        node.set_text(nodes[i].description);
                        node.set_value(nodes[i].rep_loc_id);
                        if (nodes[i].parent_rep_loc_id) {
                            var parent = tree.findNodeByValue(nodes[i].parent_rep_loc_id);
                            parent.get_nodes().add(node);
                            parent.expand(); //any node with 1+ children will get expanded
                        } else {
                            tree.get_nodes().add(node);
                        }
                    }
                }

                function rddtBenefitLocation_OnClientEntryAdding(sender, args) {
                    var tree = $find("<%=rddtBenefitLocation.ClientID %>");
                    var selectedNode = tree._manager._checkedNodes[0].get_value();
                    document.getElementById('<%=hfBenefitReportingLocation.ClientID %>').value = selectedNode;
                    sender.get_entries().clear();
                    sender.closeDropDown();
                }

                function rddtBenefitLocation_OnClientEntryRemoving(sender, args) {
                    var removedNode = args.get_entry().get_text();
                    if (removedNode != "") {
                        document.getElementById('<%=hfBenefitReportingLocation.ClientID %>').value = "";
                    }
                }

                function GetClientReportingLocationSuccess(result) {
                    var tree = $find('<%= rddtClientReportingLocation.ClientID %>').get_embeddedTree();
                    tree.get_nodes().clear();
                    var nodes = result;
                    for (var i = 0; i < nodes.length; i++) {
                        var node = new Telerik.Web.UI.RadTreeNode();
                        node.set_text(nodes[i].description);
                        node.set_value(nodes[i].rep_loc_id);
                        if (nodes[i].parent_rep_loc_id) {
                            var parent = tree.findNodeByValue(nodes[i].parent_rep_loc_id);
                            parent.get_nodes().add(node);
                            parent.expand(); //any node with 1+ children will get expanded
                        } else {
                            tree.get_nodes().add(node);
                        }
                    }
                }

                function rddtClientReportingLocation_OnClientEntryAdding(sender, args) {
                    var tree = $find("<%=rddtClientReportingLocation.ClientID %>");
                    var selectedNode = tree._manager._checkedNodes[0].get_value();
                    document.getElementById('<%=hfClientDeptReportingLocation.ClientID %>').value = selectedNode;
                    sender.get_entries().clear();
                    sender.closeDropDown();
                }

                function rddtClientReportingLocation_OnClientDropDownOpened(sender, args) {
                    setInterval(function () {
                        $("[id$='rddtClientReportingLocation_EmbeddedTree']").find(".rtPlus").closest("li").find(".rtChk:first").css("display", "none");
                        $("[id$='rddtClientReportingLocation_EmbeddedTree']").find('.rtMinus').closest('li').find('.rtChk:first').css('display', 'none');
                    }, 200);
                }

                function rddtClientReportingLocation_OnClientEntryRemoving(sender, args) {
                    var removedNode = args.get_entry().get_text();
                    if (removedNode != "") {
                        document.getElementById('<%=hfClientDeptReportingLocation.ClientID %>').value = "";
                    }
                }

                function lnkGrpadmusrDeptClrFiltr_OnClientClick(sender) {
                    ClearFilterGrpadmusrDepartment();
                    return false;
                }

                function ClearFilterGrpadmusrDepartment() {
                    var rgGrpadmusrDepartment = $find("<%= rgGrpadmusrDepartment.ClientID%>");
                    var filterRow = $telerik.$(rgGrpadmusrDepartment.get_element()).find(".rgFilterRow");
                    var rep_loc_code = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var description = $telerik.findElement(filterRow[0], "description");
                    rgGrpadmusrDepartment.get_masterTableView().get_filterExpressions().clear();
                    if (rep_loc_code.value != "" || description.value != "") {
                        var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView();
                        if (rgGrpAdminUser.get_selectedItems().length == 0) {
                            BindEmptyGrpAdmUsrDepartments();
                        }
                        else {
                            BindGrpAdmUsrDepartments();
                        }
                    }
                    rep_loc_code.value = "";
                    description.value = "";
                }

                function lnkGrpadmusrDeptShwFiltr_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%=rgGrpAdminUser.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select a Group Admin User");
                            return false;
                        }
                        else {
                            $find("<%= rgGrpadmusrDepartment.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgGrpadmusrDepartment.ClientID%>").get_element(), "lnkGrpadmusrDeptClrFiltr").style.display = "";
                            rgGrpadmusrDepartment_OnGridCreated($find("<%= rgGrpadmusrDepartment.ClientID%>"), '');
                        }
                    }
                    else {
                        $find("<%= rgGrpadmusrDepartment.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGrpadmusrDepartment.ClientID%>").get_element(), "lnkGrpadmusrDeptClrFiltr").style.display = "none";
                        ClearFilterGrpadmusrDepartment();
                    }
                    return false;
                }

                function imgRefreshGrpadmusrDept_OnClientClick(sender) {
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>").get_masterTableView();
                    if (rgGrpAdminUser.get_selectedItems().length == 0) {
                        alert("Please select a Group Admin User");
                        BindEmptyGrpAdmUsrDepartments();
                        return false;
                    }
                    else {
                        BindGrpAdmUsrDepartments()
                    }
                    return false;
                }

                function rbtnGrpAdminUserDeptCancel_OnClientClicked(sender, args) {
                    $find("<%=rddtBenefitLocation.ClientID %>").set_defaultMessage("SELECT");
                    ValidatorEnable(document.getElementById("<%= rfvBenefitLocation.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvClientReportingLocation.ClientID %>"), false);
                    $find("<%= rwGrpAdmUsrDept.ClientID %>").close();
                }

                function rwGrpAdmUsrDept_OnClientClose(sender, args) {
                    $find("<%=rddtBenefitLocation.ClientID %>").set_defaultMessage("SELECT");
                    ValidatorEnable(document.getElementById("<%= rfvBenefitLocation.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvClientReportingLocation.ClientID %>"), false);
                    $find("<%= rwGrpAdmUsrDept.ClientID %>").close();
                }

                function rbtnGrpAdminUserDeptSave_OnClientClicked(sender, args) {
                    var grp_adm_user_id = document.getElementById("<%=hfGrpAdmUsrId.ClientID %>").value;
                    mode = "INSERT";
                    var BenRepLocId = document.getElementById('<%=hfBenefitReportingLocation.ClientID %>').value;
                    var ClientRepLocId = document.getElementById('<%=hfClientDeptReportingLocation.ClientID %>').value;
                    if (BenRepLocId != "" && ClientRepLocId != "") {
                        alert("Please select either Benefit Location or Client Department");
                        args.set_cancel(true);
                    }
                    else if (BenRepLocId == "") {
                        replocid = ClientRepLocId;
                        ValidatorEnable(document.getElementById("<%= rfvClientReportingLocation.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvBenefitLocation.ClientID %>"), false);
                    }
                    else {
                        replocid = BenRepLocId;
                        ValidatorEnable(document.getElementById("<%= rfvClientReportingLocation.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvBenefitLocation.ClientID %>"), true);
                    }
                    if (replocid == "") {
                        alert("Please select Benefit Location or Client Department");
                        args.set_cancel(true);
                    }
                    $find("<%= ralpPortalUser.ClientID%>").show("<%=tblGrpAdmUsrDept.ClientID%>");
                    PageMethods.MngGrpAdmUsrDeptSave(mode, grp_adm_user_id, replocid, "", MngGrpAdmUsrDeptSaveSuccess, MngGrpAdmUsrDeptSaveFailure);
                    return false;
                }

                function MngGrpAdmUsrDeptSaveSuccess(result) {
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=tblPortalUser.ClientID %>");
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblGrpAdmUsrDept.ClientID%>");
                    document.getElementById('<%=hfBenefitReportingLocation.ClientID %>').value = "";
                    document.getElementById('<%=hfClientDeptReportingLocation.ClientID %>').value = "";
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfGrpAdminRepLocID.ClientID%>").value = result.split("|")[1];
                        $find("<%= rwGrpAdmUsrDept.ClientID%>").close();
                        BindGrpAdmUsrDepartments();
                    }
                    else {
                        alert(result);
                    }
                    return false;
                }

                function MngGrpAdmUsrDeptSaveFailure(result) {
                    document.getElementById('<%=hfBenefitReportingLocation.ClientID %>').value = "";
                    document.getElementById('<%=hfClientDeptReportingLocation.ClientID %>').value = "";
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= tblGrpAdmUsrDept.ClientID%>");
                    alert(result.get_message());
                    return false;
                }

                // -----------------------------------End--------------------------------------------  //

                function rgContactInfo_OnGridCreated(sender, args) {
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
                    decidedHt = decidedHt * 0.20;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgContactInfo_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        BindContactInfo();
                    }
                    args.set_cancel(true);
                }

                function lbContactClearFilter_OnClientClick(sender) {
                    clearFilterContactInfo();
                    return false;
                }

                function clearFilterContactInfo() {
                    var filterRow = $telerik.$($find("<%=rgContactInfo.ClientID %>").get_element()).find(".rgFilterRow");
                    var rgContactInfo = $find("<%= rgContactInfo.ClientID %>");
                    rgContactInfo.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "username").value = "";
                    $telerik.findElement(filterRow[0], "first_name").value = "";
                    $telerik.findElement(filterRow[0], "last_name").value = "";
                    $telerik.findElement(filterRow[0], "birth_date").value = "";
                    $telerik.findElement(filterRow[0], "fid_ssn").value = "";
                    $telerik.findElement(filterRow[0], "student_id").value = "";
                    BindContactInfo();
                    return false;
                }

                function BindContactEmptyGrid() {
                    var rgContactInfo = $find("<%= rgContactInfo.ClientID %>").get_masterTableView();
                    rgContactInfo.clearSelectedItems();
                    rgContactInfo.set_virtualItemCount(0);
                    rgContactInfo.set_dataSource(new Array());
                    rgContactInfo.dataBind();
                    rgContactInfo_OnGridCreated($find("<%= rgContactInfo.ClientID %>"), "");
                }

                function rbGetRecord_OnClientClicking(sender, args) {
                    var rtbEmailContact = $find("<%=rtbEmailContact.ClientID %>").get_value();
                    if (rtbEmailContact == "") {
                        if (!Page_ClientValidate("vgEmployee")) {
                            return false;
                        }
                    }
                    else {
                        BindContactInfo();
                    }
                }

                function BindContactInfo() {
                    var rtbEmailContact = $find("<%=rtbEmailContact.ClientID %>").get_value();
                    if (document.getElementById("<%= rblContactInfo.ClientID %>_0").checked) {
                        var ContactInfoFlag = 'E';
                    } else if (document.getElementById("<%= rblContactInfo.ClientID %>_1").checked) {
                        var ContactInfoFlag = 'C';
                    }
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=rpvPortalUserQueue.ClientID %>");
                    var masterTableView = $find("<%=rgContactInfo.ClientID%>").get_masterTableView();
                    PageMethods.GetContactInfo(rtbEmailContact.toLowerCase(), ContactInfoFlag, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetContactInfoSuccess, GetContactInfoFailure);
                    return false;
                }

                function GetContactInfoSuccess(result) {
                    var rgContactInfo = $find("<%= rgContactInfo.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgContactInfo.set_virtualItemCount(result[0].RowCount);
                            rgContactInfo.set_dataSource(result);
                            rgContactInfo.clearSelectedItems();
                            rgContactInfo.dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindContactEmptyGrid();
                    }
                    rgContactInfo_OnGridCreated($find("<%= rgContactInfo.ClientID%>"), '');
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=rpvPortalUserQueue.ClientID %>");
                    return false;
                }

                function GetContactInfoFailure() {
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=rpvPortalUserQueue.ClientID %>");
                    alert(result[0].ErrMsg);
                    return false;
                }
                //---------------------------------------------End--------------------------------------//


                function rgEmploymentRec_OnGridCreated(sender, args) {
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
                    decidedHt = decidedHt * 0.20;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            sender.GridHeaderDiv.style.marginRight = "0px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgEmploymentRec_OnCommand(sender, args) {
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        BindEmploymentRecInfo();
                    }
                    args.set_cancel(true);
                }

                function rgEmploymentRec_OnRowDataBound(sender, args) {
                    var cobra_flag = args.get_dataItem()["cobra_flag"];
                    var chkCobraFlag = args.get_item().findElement("chkCobraFlag");
                    if (chkCobraFlag != null) {
                        if (cobra_flag == "Y") {
                            chkCobraFlag.checked = true;
                        }
                        else {
                            chkCobraFlag.checked = false;
                        }
                    }
                }


                function lbClearFilterEmpRec_OnClientClick(sender) {
                    clearFilterEmploymentRecBatches();
                    return false;
                }


                function clearFilterEmploymentRecBatches() {
                    var filterRow = $telerik.$($find("<%=rgEmploymentRec.ClientID %>").get_element()).find(".rgFilterRow");
                    var rgEmploymentRec = $find("<%= rgEmploymentRec.ClientID %>");
                    rgEmploymentRec.get_masterTableView().get_filterExpressions().clear();

                    $telerik.findElement(filterRow[0], "group_num").value = "";
                    $telerik.findElement(filterRow[0], "group_name").value = "";
                    $telerik.findElement(filterRow[0], "hire_date").value = "";
                    $telerik.findElement(filterRow[0], "termination_date").value = "";
                    $telerik.findElement(filterRow[0], "student_id").value = "";
                    var rcbCobraFlag = $telerik.findControl(filterRow[0], "rcbCobraFlag");
                    if (rcbCobraFlag.get_value() != "All")
                        rcbCobraFlag.findItemByText("All").select();
                    BindEmploymentRecInfo();
                    return false;
                }

                function BindEmploymentRecEmptyGrid() {
                    var rgEmploymentRec = $find("<%= rgEmploymentRec.ClientID %>").get_masterTableView();
                    rgEmploymentRec.clearSelectedItems();
                    rgEmploymentRec.set_virtualItemCount(0);
                    rgEmploymentRec.set_dataSource(new Array());
                    rgEmploymentRec.dataBind();
                    rgEmploymentRec_OnGridCreated($find("<%= rgEmploymentRec.ClientID %>"), "");
                }

                function rbGetEmpRecord_OnClientClicking(sender, args) {
                    var rtbEmpUserName = $find("<%=rtbEmpUserName.ClientID %>").get_value();
                    if (rtbEmpUserName == "") {
                        if (!Page_ClientValidate("vgEmpUserName")) {
                            return false;
                        }
                    }
                    else {
                        BindEmploymentRecInfo();
                    }
                }

                function BindEmploymentRecInfo() {
                    var rtbEmpUserName = $find("<%=rtbEmpUserName.ClientID %>").get_value();
                    $find("<%=ralpPortalUser.ClientID %>").show("<%=rpvPortalUserQueue.ClientID %>");
                    var masterTableView = $find("<%=rgEmploymentRec.ClientID%>").get_masterTableView();
                    PageMethods.GetEmploymentRecInfo(rtbEmpUserName.toUpperCase(), masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetEmploymentRecInfoSuccess, GetEmploymentRecInfoFailure);
                    return false;
                }

                function GetEmploymentRecInfoSuccess(result) {
                    var rgEmploymentRec = $find("<%= rgEmploymentRec.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgEmploymentRec.set_virtualItemCount(result[0].RowCount);
                            rgEmploymentRec.set_dataSource(result);
                            rgEmploymentRec.clearSelectedItems();
                            rgEmploymentRec.dataBind();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmploymentRecEmptyGrid();
                    }
                    rgEmploymentRec_OnGridCreated($find("<%= rgEmploymentRec.ClientID%>"), '');
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=rpvPortalUserQueue.ClientID %>");
                    return false;
                }

                function GetEmploymentRecInfoFailure() {
                    $find("<%=ralpPortalUser.ClientID %>").hide("<%=rpvPortalUserQueue.ClientID %>");
                    alert(result[0].ErrMsg);
                    return false;
                }
                function lnkMenuTree_OnClientClick(sender) {
                    $find("<%= ralpPortalUser.ClientID%>").show("<%= rgGrpAdminUser.ClientID%>");
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>");
                    rgGrpAdminUser.get_masterTableView().clearSelectedItems();
                    rgGrpAdminUser.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                    var grpID = rgGrpAdminUser.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["Grp_Id"];
                    var prtUserID = document.getElementById("<%= hfSelPortUserID.ClientID%>").value;
                    var PortAppName = $find("<%=rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_app_name");
                    PageMethods.GetMenuTree(prtUserID, PortAppName, grpID, onGetReportingLocationsSuccess, onGetReportingLocationsFailure);
                    return false;
                }

                function onGetReportingLocationsSuccess(dataList) {
                    var treeView = $find("<%= rtvMenuTree.ClientID %>");
                    treeView.get_nodes().clear();
                    var nodeDictionary = {};
                    for (var i = 0; i < dataList.length; i++) {
                        var currentNode = new Telerik.Web.UI.RadTreeNode();
                        currentNode.set_text(dataList[i].menu_desc);
                        nodeDictionary[dataList[i].port_menu_id] = currentNode;
                    }
                    for (var i = 0; i < dataList.length; i++) {
                        var currentNode = nodeDictionary[dataList[i].port_menu_id];
                        var parentID = dataList[i].parent_port_menu_id;

                        if (parentID && nodeDictionary[parentID]) {
                            var parentNode = nodeDictionary[parentID];
                            parentNode.get_nodes().add(currentNode);
                            parentNode.expand();
                        } else {
                            treeView.get_nodes().add(currentNode);
                        }
                    }
                    $find("<%= rwShowMenu.ClientID %>").show();
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= rgGrpAdminUser.ClientID%>");
                    return false;
                }
                function onGetReportingLocationsFailure(dataList) {
                    alert(dataList.get_message());
                    return false;
                }


                function lnkWidgetTree_OnClientClick(sender) {
                    $find("<%= ralpPortalUser.ClientID%>").show("<%= rgGrpAdminUser.ClientID%>");
                    var rgGrpAdminUser = $find("<%= rgGrpAdminUser.ClientID%>");
                    rgGrpAdminUser.get_masterTableView().clearSelectedItems();
                    rgGrpAdminUser.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                    var grpID = rgGrpAdminUser.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["Grp_Id"];
                    var prtUserID = document.getElementById("<%= hfSelPortUserID.ClientID%>").value;
                    var PortAppName = $find("<%=rgPortalUserApps.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("port_app_name");
                    PageMethods.GetWidgetTree(prtUserID, PortAppName, grpID, GetWidgetTreeSuccess, GetWidgetTreeFailure);
                    return false;
                }

                function GetWidgetTreeSuccess(dataList) {
                    var treeView = $find("<%= rtvWidgetTree.ClientID %>");
                    treeView.get_nodes().clear();
                    var nodeDictionary = {};
                    var nodeParentDictionary = {};
                    for (var i = 0; i < dataList.length; i++) {
                        var currentNode = new Telerik.Web.UI.RadTreeNode();
                        currentNode.set_text(dataList[i].item_desc);
                        currentNode.set_value(dataList[i].wid_item_id);
                        nodeDictionary[dataList[i].wid_item_id] = currentNode;
                        nodeParentDictionary[dataList[i].wid_con_id] = currentNode;
                    }
                    for (var i = 0; i < dataList.length; i++) {
                        var currentNode = nodeDictionary[dataList[i].wid_item_id];
                        var parentID = dataList[i].wid_con_id;
                        var parent = treeView.findNodeByValue(parentID);
                        if (parent && nodeParentDictionary[parentID]) {
                            parent.get_nodes().add(currentNode);
                        } else {
                            var parentNode = new Telerik.Web.UI.RadTreeNode();
                            parentNode.set_text(dataList[i].cont_desc);
                            parentNode.set_value(dataList[i].wid_con_id);
                            nodeDictionary[dataList[i].wid_con_id] = parentNode;
                            var parentNode = nodeDictionary[parentID];
                            parentNode.get_nodes().add(currentNode);
                            treeView.get_nodes().add(parentNode);
                        }
                        parentNode.expand();
                    }
                    <%-- var tree = $find('<%= rtvWidgetTree.ClientID %>');
                     tree.get_nodes().clear();
                     var nodes = dataList;
                     for (var i = 0; i < nodes.length; i++) {
                         var node = new Telerik.Web.UI.RadTreeNode();
                         node.set_text(nodes[i].item_desc);
                         node.set_value(nodes[i].wid_item_id);
                         if (nodes[i].wid_con_id) {
                             var parent = tree.findNodeByValue(nodes[i].wid_con_id);
                             if (parent) {
                                 parent.get_nodes().add(node);
                             }
                             else {
                                 var parentNode = new Telerik.Web.UI.RadTreeNode();
                                 parentNode.set_text(nodes[i].cont_desc);
                                 parentNode.set_value(nodes[i].wid_con_id);
                                 tree.get_nodes().add(parentNode);
                             }                             
                             parent.expand(); //any node with 1+ children will get expanded
                         } else {
                             tree.get_nodes().add(node);
                         }
                     }--%>
                    $find("<%= rwShowWidget.ClientID %>").show();
                    $find("<%= ralpPortalUser.ClientID%>").hide("<%= rgGrpAdminUser.ClientID%>");
                    return false;
                }
                function GetWidgetTreeFailure(dataList) {
                    alert(dataList.get_message());
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblPortalUser" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadTabStrip ID="rtsPortalUser" runat="server" MultiPageID="rmpPortalUser"
                            SelectedIndex="0" Width="100%" OnClientTabSelecting="rtsPortalUser_OnClientTabSelecting">
                            <Tabs>
                                <telerik:RadTab Selected="true" Value="PORTALUSER" PageViewID="rpvPortaUser" Text="Portal Users">
                                </telerik:RadTab>
                                <telerik:RadTab runat="server" Value="LOCATION" PageViewID="rpvLocation" Text="Location">
                                </telerik:RadTab>
                                <telerik:RadTab runat="server" Value="QUERY" PageViewID="rpvPortalUserQueue" Text="Query">
                                </telerik:RadTab>
                            </Tabs>
                        </telerik:RadTabStrip>
                        <telerik:RadMultiPage ID="rmpPortalUser" Width="100%" runat="server" SelectedIndex="0">
                            <telerik:RadPageView ID="rpvPortalUser" Width="100%" runat="server">
                                <table id="tblUser" runat="server" width="100%" style="table-layout: fixed">
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadGrid ID="rgPortalUser" runat="server" GridLines="None" Width="100%" PagerStyle-PageButtonCount="10"
                                                PagerStyle-AlwaysVisible="true" AllowPaging="true" PagerStyle-Mode="NumericPages"
                                                AllowFilteringByColumn="true" AllowSorting="true" AutoGenerateColumns="false">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgPortalUser_OnGridCreated" OnCommand="rgPortalUser_OnCommand"
                                                        OnRowSelecting="rgPortalUser_OnRowSelecting" OnRowDataBound="rgPortalUser_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView CommandItemDisplay="top" AllowMultiColumnSorting="true" ClientDataKeyNames="active_flag,username,pwd,fid_ssn,UserLastName,first_name,password_type,reset_pwd_on_login,no_of_attempts,tfa_grid_no_of_attempts,internal_user,port_user_id,pty_id">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblPortal" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ToolTip="Add Portal User"
                                                                        CommandName="AddRecord" ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return AddPortalUser_OnClientClick(this);" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkPortalUser" runat="server" Text="Add Portal User" CommandName="AddRecord"
                                                                        ToolTip="Add Portal User" OnClientClick="return AddPortalUser_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px">
                                                                    <asp:LinkButton ID="lnkPortUserClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lnkPortUserClearFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px">
                                                                    <asp:LinkButton ID="lnkPortUserShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkPortUserShowFilter_OnClientClick(this);" Visible="true"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgRefreshPortalUser" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                                        OnClientClick="return imgRefreshPortalUser_OnClientClick(this);" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ServiceEdit"
                                                            HeaderStyle-Width="50px">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="active_flag" FilterControlAltText="Filter active_flag column"
                                                            HeaderText="Active?" SortExpression="active_flag" UniqueName="active_flag" AutoPostBackOnFilter="true"
                                                            FilterControlWidth="40px">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbActive" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbActive" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbActFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Middle" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="username" FilterControlAltText="Filter username column"
                                                            FilterControlWidth="87%" HeaderText="Username" SortExpression="username" UniqueName="username">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="210px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="210px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn ItemStyle-VerticalAlign="Top" UniqueName="pwd" FilterControlAltText="Filter pwd Column"
                                                            HeaderText="Password" SortExpression="pwd" AllowSorting="false" AllowFiltering="false"
                                                            DataField="pwd">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblPwd" runat="server" Text="********" SkinID="NoBold"></asp:Label>
                                                            </ItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="80px" />
                                                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="80px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                                            FilterControlWidth="75%" HeaderText="SSN" SortExpression="fid_ssn" UniqueName="fid_ssn">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="120px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="student_id" FilterControlAltText="Filter username column"
                                                            FilterControlWidth="80%" HeaderText="Student ID" SortExpression="student_id" UniqueName="student_id">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="UserLastName" FilterControlAltText="Filter UserLastName column"
                                                            FilterControlWidth="87%" HeaderText="Last Name" SortExpression="UserLastName"
                                                            UniqueName="UserLastName">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="first_name" FilterControlAltText="Filter first_name column"
                                                            FilterControlWidth="87%" HeaderText="First Name" SortExpression="first_name"
                                                            UniqueName="first_name">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="password_type" FilterControlAltText="Filter password_type column"
                                                            FilterControlWidth="75%" HeaderText="Password Type" SortExpression="password_type"
                                                            UniqueName="password_type">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="reset_pwd_on_login" FilterControlAltText="Filter reset_pwd_on_login column"
                                                            HeaderText="Reset On Login?" SortExpression="reset_pwd_on_login" UniqueName="reset_pwd_on_login"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="40px">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbResetPwd" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbResetPwd" runat="server" Width="60px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("reset_pwd_on_login").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbResetPwd_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbResetPwd" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbResetPwd_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("reset_pwd_on_login", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("reset_pwd_on_login", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Middle" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="EqualTo" DataField="no_of_attempts" FilterControlAltText="Filter no_of_attempts column"
                                                            FilterControlWidth="70%" HeaderText="PW Attempts" SortExpression="no_of_attempts"
                                                            UniqueName="no_of_attempts">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="95px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="95px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="EqualTo" DataField="tfa_grid_no_of_attempts" FilterControlAltText="Filter tfa_grid_no_of_attempts column"
                                                            FilterControlWidth="70%" HeaderText="TFA Attempts" SortExpression="tfa_grid_no_of_attempts"
                                                            UniqueName="tfa_grid_no_of_attempts">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="95px" />
                                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="95px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="internal_user" FilterControlAltText="Filter internal_user column"
                                                            HeaderText="Internal User?" SortExpression="internal_user" UniqueName="internal_user"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="40px">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbInternalUser" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbInternalUser" runat="server" Width="60px" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("internal_user").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="cbInternalUser_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbInternalUser" runat="server">
                                                                    <script type="text/javascript">
                                                                        function cbInternalUser_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("internal_user", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("internal_user", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Middle" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="50px" Wrap="false" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadWindow ID="rwPortalUserEdit" runat="server" Modal="true" CenterIfModal="true"
                                                VisibleStatusbar="false" Height="230px" Behaviors="Resize,move,close" Width="820px"
                                                KeepInScreenBounds="true">
                                                <ContentTemplate>
                                                    <table id="tblPortalSave" runat="server">
                                                        <tr>
                                                            <td>
                                                                <table style="table-layout: fixed" width="760px">
                                                                    <tr>
                                                                        <td width="120px" valign="top">
                                                                            <asp:Label ID="lblActive" runat="server" Text="Active?"></asp:Label>
                                                                        </td>
                                                                        <td width="120px" valign="top">
                                                                            <asp:CheckBox ID="cbActive" runat="server" SkinID="chkNoBold" TabIndex="1" />
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <asp:Label ID="lblUserName" runat="server" Text="Username"></asp:Label>
                                                                            <td width="160px" valign="top">
                                                                                <telerik:RadTextBox ID="rtbUserName" runat="server" Width="90%" MaxLength="40" Style="text-transform: uppercase"
                                                                                    TabIndex="2" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                </telerik:RadTextBox>
                                                                                <asp:Label ID="lblUserVal" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                <br />
                                                                                <asp:RequiredFieldValidator ID="rfvUserName" runat="server" ControlToValidate="rtbUserName"
                                                                                    ErrorMessage="Please enter User Name" ForeColor="Red" Display="Dynamic" ValidationGroup="vgPortalUser"></asp:RequiredFieldValidator>
                                                                            </td>
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <asp:Label ID="lblPwd" runat="server" Text="Password"></asp:Label>
                                                                        </td>
                                                                        <td width="160px" valign="top">
                                                                            <telerik:RadTextBox ID="rtbPwd" runat="server" TextMode="Password" Width="90%" MaxLength="40"
                                                                                ClientEvents-OnFocus="rtbPwd_OnFocus" TabIndex="3" onkeydown="PreventBackSpaceTemp(this,event);"
                                                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblPwdVal" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvPwd" runat="server" ControlToValidate="rtbPwd"
                                                                                ErrorMessage="Please enter Password" ForeColor="Red" Display="Dynamic" ValidationGroup="vgPortalUser"></asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td width="120px" valign="top">
                                                                            <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <telerik:RadComboBox ID="rcbSSN" runat="server" Height="200" Width="90%" AppendDataBoundItems="true"
                                                                                TabIndex="4" DropDownWidth="500" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                                                EnableLoadOnDemand="true" OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting"
                                                                                OnClientDropDownClosing="rcbSSN_OnClientDropDownClosing" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                                                                Filter="StartsWith" OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged"
                                                                                ItemRequestTimeout="1000" OnClientKeyPressing="rcbSSN_OnClientKeyPressing" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                                                                                <WebServiceSettings Path="PortalUser.aspx" Method="GetSSN">
                                                                                </WebServiceSettings>
                                                                                <HeaderTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td style="width: 150px; vertical-align: top; text-align: left">
                                                                                                <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                                                                            </td>
                                                                                            <td style="width: 200px; vertical-align: top; text-align: left">
                                                                                                <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                                                                                            </td>
                                                                                            <td style="vertical-align: top; text-align: left">
                                                                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width: 150px; vertical-align:top; text-align:left">
                                                                                #= Text #
                                                                            </td>
                                                                            <td style="width: 200px;vertical-align:top; text-align:left">
                                                                                #= Attributes.name #
                                                                            </td>
                                                                            <td style="vertical-align:top; text-align:left">
                                                                                #= Attributes.first_name #
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                                </ClientItemTemplate>
                                                                            </telerik:RadComboBox>
                                                                            <asp:HiddenField ID="hfPartyID" runat="server" />
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <asp:Label ID="lblLastNameText" runat="server" Text="Last Name"></asp:Label>
                                                                        </td>
                                                                        <td width="160px" valign="top">
                                                                            <telerik:RadTextBox ID="rtbLastName" runat="server" Width="90%" MaxLength="40" ReadOnly="true"
                                                                                onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                        <td width="70px" valign="top">
                                                                            <asp:Label ID="lblFirstNameText" runat="server" Text="First Name"></asp:Label>
                                                                        </td>
                                                                        <td width="160px" valign="top">
                                                                            <telerik:RadTextBox ID="rtbFirstName" runat="server" ReadOnly="true" Width="90%"
                                                                                MaxLength="40" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                            </telerik:RadTextBox>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td width="120px" valign="top">
                                                                            <asp:Label ID="lblPwdType" runat="server" Text="Password Type:"></asp:Label>
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <telerik:RadComboBox ID="rcbPwdType" runat="server" OnClientKeyPressing="rcbOnClientKeyPressing"
                                                                                Filter="StartsWith" MarkFirstMatch="true" Width="90%" TabIndex="5">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem runat="server" Value="RANDOM" Text="RANDOM" />
                                                                                    <telerik:RadComboBoxItem runat="server" Value="PERSONAL" Text="PERSONAL" Selected="true" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <asp:Label ID="lblResetLogin" runat="server" Text="Reset On Login?"></asp:Label>
                                                                        </td>
                                                                        <td width="160px" valign="top">
                                                                            <asp:CheckBox ID="cbResetLogin" runat="server" SkinID="chkNoBold" TabIndex="6" />
                                                                        </td>
                                                                        <td width="70px" valign="top">
                                                                            <asp:Label ID="lblAttempts" runat="server" Text="No Of Attempts"></asp:Label>
                                                                        </td>
                                                                        <td width="160px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rntbAttempts" runat="server" Width="50px" Type="Number"
                                                                                MaxLength="3" EnabledStyle-HorizontalAlign="Right" Style="text-align: right"
                                                                                TabIndex="7" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblAttemptsVal" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvAttempts" runat="server" ControlToValidate="rntbAttempts"
                                                                                ErrorMessage="Please Enter No Of Attempts" ForeColor="Red" Display="Dynamic"
                                                                                ValidationGroup="vgPortalUser">
                                                                            </asp:RequiredFieldValidator>
                                                                        </td>
                                                                    </tr>
                                                                    <tr>
                                                                        <td width="120px" valign="top">
                                                                            <asp:Label ID="lblTFAAttempts" runat="server" Text="No of TFA Attempts"></asp:Label>
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <telerik:RadNumericTextBox ID="rntbTFAAttempts" runat="server" Width="90%" Type="Number"
                                                                                MaxLength="3" EnabledStyle-HorizontalAlign="Right" Style="text-align: right"
                                                                                TabIndex="8" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0">
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblTFAAttemptsVal" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvTFAAttempts" runat="server" ControlToValidate="rntbTFAAttempts"
                                                                                ErrorMessage="Please Enter No Of TFA Attempts" ForeColor="Red" Display="Dynamic"
                                                                                ValidationGroup="vgPortalUser">
                                                                            </asp:RequiredFieldValidator>
                                                                        </td>
                                                                        <td width="100px" valign="top">
                                                                            <asp:Label ID="lblInternalUser" runat="server" Text="Internal User"></asp:Label>
                                                                        </td>
                                                                        <td width="160px" valign="top">
                                                                            <asp:CheckBox ID="cbInternalUser" runat="server" SkinID="chkNoBold" TabIndex="9" />
                                                                        </td>
                                                                        <td width="70px" valign="top"></td>
                                                                        <td width="160px" valign="top"></td>
                                                                    </tr>
                                                                </table>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td colspan="11">
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td align="center">
                                                                                        <telerik:RadButton ID="rbPortUserSave" runat="server" Text="Save" AutoPostBack="false"
                                                                                            TabIndex="10" OnClientClicked="rbPortUserSave_OnClientClicked" Width="100px"
                                                                                            ValidationGroup="vgPortalUser">
                                                                                        </telerik:RadButton>
                                                                                        <telerik:RadButton ID="rbPortUserCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                                                            TabIndex="11" OnClientClicked="rbPortUserCancel_OnClientClicked" Width="100px">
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
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgTFAContacts" runat="server" AllowFilteringByColumn="true" AutoGenerateColumns="false"
                                                AllowPaging="true" PagerStyle-AlwaysVisible="true" AllowSorting="true" PagerStyle-Mode="NumericPages" PageSize="10" Width="100%">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgTFAContacts_OnGridCreated" OnCommand="rgTFAContacts_OnCommand" OnRowDataBound="rgTFAContacts_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top" ClientDataKeyNames="con_inf_id, inf_typ_id, inf_typ_code,info, verified_flag, effective_date,termination_date">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblTFAContacts" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgAddTFAContacts" runat="server" ToolTip="Add TFA Contact" CommandName="AddTFAContacts"
                                                                        ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddTFAContacts_OnClientClick(this)" />
                                                                </td>

                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkTFAContacts" runat="server" Text="Add TFA Contact" CommandName="AddTFAContacts"
                                                                        ToolTip="Add TFA Contact" OnClientClick="return imgAddTFAContacts_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" colspan="3">
                                                                    <span class="cbtfa">
                                                                        <asp:CheckBox ID="cbShowTermedTFA" Text="Show All" AutoPostBack="false" runat="server" OnClick="return cbShowAll_onclick(this);" Style="vertical-align: top" />
                                                                    </span>

                                                                    <asp:LinkButton ID="lnkTFAContactsClearFilter" runat="server" Text="Clear Filter" Style="vertical-align: top" CommandName="ClearFilter"
                                                                        Visible="true" OnClientClick="return lnkTFAContactsClearFilter_OnClientClick(this);"></asp:LinkButton>


                                                                    <asp:LinkButton ID="lnkTFAContactsShowFilter" runat="server" Text="Hide Filter" Style="vertical-align: top" CommandName="ShowFilter"
                                                                        Visible="true" OnClientClick="return lnkTFAContactsShowFilter_OnClientClick(this)"></asp:LinkButton>


                                                                    <asp:ImageButton ID="imgRefreshTFAContacts" runat="server" ToolTip="Refresh" CommandName="Refresh"
                                                                        ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefreshTFAContacts_OnClientClick(this)" />


                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>

                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="inf_typ_code" FilterControlAltText="Filter inf_typ_code column"
                                                            FilterControlWidth="80%" HeaderText="Type" SortExpression="inf_typ_code"
                                                            UniqueName="inf_typ_code">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="info" FilterControlAltText="Filter info column"
                                                            FilterControlWidth="80%" HeaderText="Info" SortExpression="info"
                                                            UniqueName="info">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                                            HeaderText="Eff Date" SortExpression="effective_date" UniqueName="effective_date" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridBoundColumn>

                                                        <%-- <telerik:GridDateTimeColumn  DataField="Boardingdate" DataType="System.DateTime" DataFormatString="{0:MM/dd/yyyy}" SortExpression="Boardingdate" UniqueName="Boardingdate"
                                                        HeaderStyle-Width="10%"/>--%>
                                                        <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                                            HeaderText="Term Date" SortExpression="termination_date" UniqueName="termination_date" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" Wrap="False" Width="120px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="False" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteTFAContact">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="True" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="True" />
                                                        </telerik:GridButtonColumn>

                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgPortalUserApps" runat="server" AllowFilteringByColumn="true" AutoGenerateColumns="false"
                                                AllowPaging="true" AllowSorting="true" PagerStyle-Mode="NumericPages" PageSize="10" PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="10" Width="100%">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgPortalUserApps_OnGridCreated" OnCommand="rgPortalUserApps_OnCommand" OnRowDataBound="rgPortalUserApps_OnRowDataBound" OnRowSelected="rgPortalUserApps_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataKeyNames="port_app_id, port_user_app_id,port_app_code, port_app_name" ClientDataKeyNames="port_user_app_id,port_app_id, port_app_code, port_app_name">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblPortalUserApps" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="imgAddPortalUserApps" runat="server" ToolTip="Add Application" CommandName="AddPortalUserApps"
                                                                        ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return imgAddPortalUserApps_OnClientClick(this)" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkPortalUserApps" runat="server" Text="Add Application" CommandName="AddPortalUserApps"
                                                                        ToolTip="Add Applications" OnClientClick="return imgAddPortalUserApps_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px">
                                                                    <asp:LinkButton ID="lnkPortUsrAppsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        Visible="true" OnClientClick="return lnkPortUsrAppsClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px">
                                                                    <asp:LinkButton ID="lnkPortUsrAppsShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        Visible="true" OnClientClick="return lnkPortUsrAppsShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgRefreshPortalUserApps" runat="server" ToolTip="Refresh" CommandName="Refresh"
                                                                        ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefreshPortalUserApps_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <%-- <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PortalUserAppsEdit" HeaderStyle-Width="30px">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridEditCommandColumn>--%>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="port_app_code" FilterControlAltText="Filter port_app_code column"
                                                            FilterControlWidth="80%" HeaderText="Application Code" SortExpression="port_app_code"
                                                            UniqueName="port_app_code">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="port_app_name" FilterControlAltText="Filter port_app_name column"
                                                            FilterControlWidth="80%" HeaderText="Application Name" SortExpression="port_app_name"
                                                            UniqueName="port_app_name">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2" valign="top">
                                            <telerik:RadGrid ID="rgGrpAdminUser" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true"
                                                AllowPaging="true" AllowSorting="true" PagerStyle-AlwaysVisible="true"
                                                HeaderStyle-Font-Bold="true" ShowStatusBar="false" PageSize="10" PagerStyle-Mode="NumericPages" GridLines="None">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgGrpAdminUser_OnGridCreated" OnRowSelected="rgGrpAdminUser_OnRowSelected" OnCommand="rgGrpAdminUser_OnCommand" OnRowDataBound="rgGrpAdminUser_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true" ClientDataKeyNames="Grp_Adm_User_Id,Grp_Id,Effective_Date,Termination_Date,notes,ssn_disp_flag,User_Type,Name,Grp_Num" DataKeyNames="Grp_Adm_User_Id,Grp_Id,grp_num,name,Effective_Date,Termination_Date,notes,ssn_disp_flag,User_Type">
                                                    <NoRecordsTemplate>
                                                        <div>
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblMenuDetails" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 20px; vertical-align: text-top">
                                                                    <asp:ImageButton ID="imgAddGrpAdminUser" runat="server"
                                                                        OnClientClick=" return imgAddGrpAdminUser_OnClientClick(this);"
                                                                        ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Group Admin User" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddGrpAdminUser" runat="server"
                                                                        OnClientClick=" return imgAddGrpAdminUser_OnClientClick(this);"
                                                                        Text="Add Group Admin User" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap;" colspan="3">
                                                                    <span class="Groupadminuser">
                                                                        <asp:CheckBox ID="cbShowGrpAdmUsr" Text="Show All" AutoPostBack="false" runat="server" OnClick="return cbShowGrpAdmUsr_onclick(this);" Style="vertical-align: top" />
                                                                    </span>
                                                                    <asp:LinkButton ID="lnkGrpAdmClrFiltr" Style="vertical-align: top" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkGrpAdmClrFiltr_OnClientClick(this)"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                    <asp:LinkButton ID="lnkGrpAdmShwFiltr" Style="vertical-align: top" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkGrpAdmShwFiltr_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                    <asp:ImageButton ID="imgRefresh" Style="vertical-align: top" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshAdminUsr_OnClientClick (this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px"
                                                                Wrap="false" />
                                                            <ItemStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30px"
                                                                Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn DataField="Grp_Num" SortExpression="Grp_Num" UniqueName="Grp_Num" HeaderText="Group#"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Name" SortExpression="Name" UniqueName="Name" HeaderText="Group Name"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="220px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="220px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="User_Type" SortExpression="User_Type" UniqueName="User_Type" HeaderText="User Type"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="105px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="105px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Menu" DataField=" "
                                                            ItemStyle-HorizontalAlign="Right"
                                                            FilterControlWidth="70%">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkMenuTree" runat="server" ToolTip="Show Menu Tree" AutoPostBack="false" ForeColor="Blue" CssClass="lnkMenuTreeStyle" Text="..." OnClientClick="return lnkMenuTree_OnClientClick(this);"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="55px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="55px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn HeaderText="Widget" DataField=" "
                                                            ItemStyle-HorizontalAlign="Right"
                                                            FilterControlWidth="70%">
                                                            <ItemTemplate>
                                                                <asp:LinkButton ID="lnkWidgetTree" runat="server" ToolTip="Show Widget Tree" AutoPostBack="false" ForeColor="Blue" CssClass="lnkMenuTreeStyle" Text="..." OnClientClick="return lnkWidgetTree_OnClientClick(this);"></asp:LinkButton>
                                                            </ItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="57px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="57px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="Effective_Date" SortExpression="Effective_Date" UniqueName="Effective_Date" HeaderText="Effective Date"
                                                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="110px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Termination_Date" SortExpression="Termination_Date" UniqueName="Termination_Date"
                                                            HeaderText="Termination Date" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="110px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="110px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn HeaderText="SSN Display?" FilterControlWidth="80px" DataField="ssn_disp_flag" UniqueName="ssn_disp_flag"
                                                            SortExpression="ssn_disp_flag" CurrentFilterFunction="StartsWith" AllowFiltering="true" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbSSNDisplayFlg" runat="server" Width="5%" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbSSNDisplay" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ssn_disp_flag").CurrentFilterValue %>'
                                                                    Width="80%" OnClientSelectedIndexChanged="rcbSSNDisplay_OnClientSelectedIndexChanged"
                                                                    MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbAllowCustomizationFlg" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbSSNDisplay_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("ssn_disp_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("ssn_disp_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="notes" SortExpression="notes" UniqueName="notes" HeaderText="Notes"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>

                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgGrpAdmUsrRoles" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true"
                                                AllowPaging="true" AllowSorting="true"
                                                HeaderStyle-Font-Bold="true" PagerStyle-AlwaysVisible="true" ShowStatusBar="false" PageSize="10" PagerStyle-Mode="NumericPages" GridLines="None">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgGrpAdmUsrRoles_OnGridCreated" OnRowDataBound="rgGrpAdmUsrRoles_OnRowDataBound" OnCommand="rgGrpAdmUsrRoles_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true">
                                                    <NoRecordsTemplate>
                                                        <div>
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblMenuDetails" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 20px; vertical-align: text-top">
                                                                    <asp:ImageButton ID="imgAddGrpAdmUsrRole" runat="server"
                                                                        OnClientClick=" return imgAddGrpAdmUsrRole_OnClientClick(this);"
                                                                        ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Group Admin User Role" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddGrpAdmUsrRole" runat="server"
                                                                        OnClientClick=" return imgAddGrpAdmUsrRole_OnClientClick(this);"
                                                                        Text="Add Group Admin User Role" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkGrpAdmUsrRoleClrFiltr" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkGrpAdmUsrRoleClrFiltr_OnClientClick(this)"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                                    <asp:LinkButton ID="lnkGrpAdmUsrRoleShwFiltr" runat="server" Text="Hide Filter"
                                                                        OnClientClick="return lnkGrpAdmUsrRoleShwFiltr_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshGrpAdmUsrRole_OnClientClick (this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="Grp_Num" SortExpression="Grp_Num" UniqueName="Grp_Num" HeaderText="Group#"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Name" SortExpression="Name" UniqueName="Name" HeaderText="Group Name"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Group_Admin_Role" SortExpression="Group_Admin_Role" UniqueName="Group_Admin_Role" HeaderText="Client Role"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="Portal_Role" SortExpression="Portal_Role" UniqueName="Portal_Role" HeaderText="System Role"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgGrpadmusrDepartment" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true"
                                                AllowPaging="true" AllowSorting="true" PagerStyle-AlwaysVisible="true" PagerStyle-Mode="NumericPages"
                                                HeaderStyle-Font-Bold="true" ShowStatusBar="false" PageSize="10" GridLines="None">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgGrpadmusrDepartment_OnGridCreated" OnRowDataBound="rgGrpadmusrDepartment_OnRowDataBound" OnCommand="rgGrpadmusrDepartment_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowSorting="true" AllowMultiColumnSorting="true">
                                                    <NoRecordsTemplate>
                                                        <div>
                                                            No records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblMenuDetails" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap; width: 20px; vertical-align: text-top">
                                                                    <asp:ImageButton ID="imgAddGrpadmusrDept" runat="server"
                                                                        OnClientClick=" return imgAddGrpadmusrDept_OnClientClick(this);"
                                                                        ImageUrl="~/Picture/AddRecord.gif"
                                                                        ToolTip="Add Group Admin User Departments" />
                                                                </td>
                                                                <td style="white-space: nowrap;">
                                                                    <asp:LinkButton ID="lnkAddGrpadmusrDept" runat="server"
                                                                        OnClientClick=" return imgAddGrpadmusrDept_OnClientClick(this);"
                                                                        Text="Add Group Admin User Departments" SkinID="NoBold"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkGrpadmusrDeptClrFiltr" runat="server" Text="Clear Filter"
                                                                        OnClientClick="return lnkGrpadmusrDeptClrFiltr_OnClientClick(this)"
                                                                        CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                                    <asp:LinkButton ID="lnkGrpadmusrDeptShwFiltr" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        OnClientClick="return lnkGrpadmusrDeptShwFiltr_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefreshGrpadmusrDept_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="rep_loc_code" SortExpression="rep_loc_code" UniqueName="rep_loc_code" HeaderText="Code"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="description" SortExpression="description" UniqueName="description" HeaderText="Description"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgLocations" runat="server" Width="100%" AllowFilteringByColumn="true"
                                                PagerStyle-PageButtonCount="10" AllowSorting="true" AllowPaging="true" PagerStyle-Mode="NumericPages"
                                                PagerStyle-AlwaysVisible="true">
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgLocations_OnGridCreated" OnCommand="rgLocations_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    ClientDataKeyNames="port_user_loc_id,rep_loc_id,GrpNum,name,locCode,locDesc,port_user_id">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblLocation" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddLocation" runat="server" ToolTip="Add Location" CommandName="AddLocation"
                                                                        ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return AddLocation_OnClientClick(this)" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkLocation" runat="server" Text="Add Location" CommandName="AddLocation"
                                                                        ToolTip="Add Location" OnClientClick="return AddLocation_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px">
                                                                    <asp:LinkButton ID="lnkLocClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        Visible="true" OnClientClick="return lnkLocClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px">
                                                                    <asp:LinkButton ID="lnkLocShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        Visible="true" OnClientClick="return lnkLocShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgRefreshLocation" runat="server" ToolTip="Refresh" CommandName="Refresh"
                                                                        ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefreshLocation_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Group Num" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith" SortExpression="GrpNum"
                                                            FilterControlAltText="Filter GrpNum column" UniqueName="GrpNum" DataField="GrpNum">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="100px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Location" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith" SortExpression="locCode"
                                                            FilterControlAltText="Filter locCode column" UniqueName="locCode" DataField="locCode">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Location Description" FilterControlWidth="70%"
                                                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith"
                                                            SortExpression="locDesc" DataField="locDesc" FilterControlAltText="filter locDesc column"
                                                            UniqueName="locDesc">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Group Name" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true" AndCurrentFilterFunction="StartsWith" FilterControlAltText="filter name column"
                                                            SortExpression="name" UniqueName="name" DataField="name">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="200px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                            UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Middle" Width="5%" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadGrid ID="rgRoles" runat="server" AllowFilteringByColumn="true"
                                                AllowPaging="true" PagerStyle-AlwaysVisible="true" AllowSorting="true" PagerStyle-Mode="NumericPages"
                                                PagerStyle-PageButtonCount="10">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgRoles_OnGridCreated" OnCommand="rgRoles_OnCommand"
                                                        OnRowDataBound="rgRoles_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                    ClientDataKeyNames="port_user_role_id,port_role_id,role,port_user_id">
                                                    <NoRecordsTemplate>
                                                        No Records to Display
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblRoles" runat="server" width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddRoles" runat="server" ToolTip="Add Role" CommandName="AddRoles"
                                                                        ImageUrl="~/Picture/AddRecord.gif" OnClientClick="return AddRoles_OnClientClick(this)" />
                                                                </td>
                                                                <td style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkRoles" runat="server" Text="Add Role" CommandName="AddRoles"
                                                                        ToolTip="Add Role" OnClientClick="return AddRoles_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px">
                                                                    <asp:LinkButton ID="lnkRolesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        Visible="true" OnClientClick="return lnkRolesClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px">
                                                                    <asp:LinkButton ID="lnkRolesShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        Visible="true" OnClientClick="return lnkRolesShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap">
                                                                    <asp:ImageButton ID="imgRefreshRoles" runat="server" ToolTip="Refresh" CommandName="Refresh"
                                                                        ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefreshRoles_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="RolesEdit" HeaderStyle-Width="30px">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridBoundColumn CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                            AndCurrentFilterFunction="StartsWith" DataField="role" FilterControlAltText="Filter role column"
                                                            FilterControlWidth="75%" HeaderText="Role" SortExpression="role" UniqueName="role">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Middle" Width="480px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="480px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="center" VerticalAlign="Middle" Width="40px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Font-Bold="true" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="2">
                                            <telerik:RadWindow ID="rwPortalUserLocations" runat="server" VisibleStatusbar="false"
                                                OnClientClose="rwPortalUserLocations_OnClientClose" Width="660px" Modal="true"
                                                EnableShadow="true" Opacity="100" Behaviors="Close" KeepInScreenBounds="true">
                                                <ContentTemplate>
                                                    <table id="tblPortalUserLocations" runat="server">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num: "></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbGrpNum" runat="server" Width="145px" TabIndex="1" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblLoc" runat="server" Text="Location: "></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbLoc" runat="server" Width="145px" TabIndex="3" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblLocName" runat="server" Text="Location Name: "></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbLocName" runat="server" Width="145px" TabIndex="4" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <telerik:RadButton ID="rbPrtUserLocation" runat="server" Text="Find  " AutoPostBack="false"
                                                                    OnClientClicked="rbPrtUserLocation_OnClientClicked" TabIndex="5" Width="60px">
                                                                </telerik:RadButton>
                                                                <asp:Label ID="lbl" runat="server" Text=""></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4">
                                                                <telerik:RadGrid ID="rgPortalUserLocation" runat="server" AllowPaging="true" Width="620px"
                                                                    PageSize="50" PagerStyle-Mode="NumericPages" PagerStyle-PageButtonCount="10"
                                                                    AllowMultiRowSelection="true" AllowSorting="false">
                                                                    <ClientSettings Selecting-AllowRowSelect="true" Selecting-UseClientSelectColumnOnly="true"
                                                                        Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnCommand="rgPrtPortalUserLocation_OnCommand"
                                                                        ClientEvents-OnRowSelected="rgPortalUserLocation_OnRowSelected" ClientEvents-OnRowDeselected="rgPortalUserLocation_OnRowDeselected">
                                                                    </ClientSettings>
                                                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                        AllowMultiColumnSorting="true" CommandItemDisplay="None" ClientDataKeyNames="replocid">
                                                                        <NoRecordsTemplate>
                                                                            <center>
                                                                                No records to display.</center>
                                                                        </NoRecordsTemplate>
                                                                        <Columns>
                                                                            <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Center"
                                                                                ItemStyle-VerticalAlign="Top" CommandName="RowClick">
                                                                            </telerik:GridClientSelectColumn>
                                                                            <telerik:GridBoundColumn HeaderText="Group Num" DataField="GrpNum" HeaderStyle-Font-Bold="true"
                                                                                SortExpression="GrpNum" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                                ItemStyle-Width="80px" HeaderStyle-Width="80px" ItemStyle-HorizontalAlign="Left">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn HeaderText="Location Name" DataField="locDesc" HeaderStyle-Font-Bold="true"
                                                                                HeaderStyle-Width="160px" SortExpression="locDesc" ItemStyle-VerticalAlign="Top"
                                                                                ItemStyle-Wrap="false" ItemStyle-HorizontalAlign="Left" ItemStyle-Width="160px">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn HeaderText="Location" DataField="locCode" HeaderStyle-Font-Bold="true"
                                                                                SortExpression="locCode" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                                ItemStyle-Width="80px" HeaderStyle-Width="80px" ItemStyle-HorizontalAlign="Left">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridCheckBoxColumn HeaderText="Billable?" DataField="BillableFlag" HeaderStyle-Font-Bold="true"
                                                                                SortExpression="billable_flag" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                                ItemStyle-Width="50px" HeaderStyle-Width="50px" ItemStyle-HorizontalAlign="Center">
                                                                            </telerik:GridCheckBoxColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                                <telerik:RadListBox ID="rlbSelLocation" runat="server" Style="display: none;"></telerik:RadListBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadButton ID="rbSave" runat="server" Text="Save  " OnClientClicking="rbSave_OnClientClicking"
                                                                                AutoPostBack="false" ToolTip="Save" TabIndex="6" Width="60px">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                        <td>
                                                                            <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" OnClientClicked="rbCancel_OnClientClicked"
                                                                                AutoPostBack="false" ToolTip="Cancel" TabIndex="7" Width="60px">
                                                                            </telerik:RadButton>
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
                                    <tr>
                                        <td>
                                            <telerik:RadButton ID="rbAssignSports" runat="server" Text="Assign Sports"
                                                AutoPostBack="false" ToolTip="Assign Sports" OnClientClicking=" rbAssignSports_OnClientClick">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwRolesInsert" runat="server" VisibleStatusbar="false" OnClientClose="rwRolesInsert_OnClientClose"
                                                Width="680px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Close,Move,Resize"
                                                KeepInScreenBounds="true">
                                                <ContentTemplate>
                                                    <table id="tblRolesInsert" runat="server">
                                                        <tr>
                                                            <td style="width: 50px">
                                                                <asp:Label ID="Role" runat="server" Text="Role:"></asp:Label>
                                                            </td>
                                                            <td style="width: 250px">
                                                                <telerik:RadTextBox ID="rtbRole" runat="server" Width="150px" TabIndex="1" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td style="width: 80px">
                                                                <asp:Label ID="Roledesc" runat="server" Text="Description:"></asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbRoledesc" runat="server" Width="230px" TabIndex="2" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <telerik:RadButton ID="rbPrtUserRole" runat="server" Text="Find" AutoPostBack="false"
                                                                    OnClientClicked="rbPrtUserRole_OnClientClicked" TabIndex="3">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4">
                                                                <telerik:RadGrid ID="rgRolesInsert" runat="server" AllowPaging="false" Width="635px"
                                                                    AllowMultiRowSelection="true" AllowSorting="false">
                                                                    <ClientSettings Selecting-AllowRowSelect="true" Selecting-UseClientSelectColumnOnly="true"
                                                                        Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true" ClientEvents-OnCommand="rgRolesInsert_OnCommand">
                                                                    </ClientSettings>
                                                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                                        AllowMultiColumnSorting="true" CommandItemDisplay="None" ClientDataKeyNames="port_user_id,port_role_id">
                                                                        <NoRecordsTemplate>
                                                                            <center>
                                                                                No records to display.</center>
                                                                        </NoRecordsTemplate>
                                                                        <Columns>
                                                                            <telerik:GridClientSelectColumn ItemStyle-Width="20px" HeaderStyle-Width="20px" ItemStyle-HorizontalAlign="Center"
                                                                                ItemStyle-VerticalAlign="Top" CommandName="RowClick">
                                                                            </telerik:GridClientSelectColumn>
                                                                            <telerik:GridBoundColumn HeaderText="Role" DataField="port_role" HeaderStyle-Font-Bold="true"
                                                                                SortExpression="port_role" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                                ItemStyle-Width="30px" HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="Left">
                                                                            </telerik:GridBoundColumn>
                                                                            <telerik:GridBoundColumn HeaderText="Description" DataField="description" HeaderStyle-Font-Bold="true"
                                                                                SortExpression="description" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                                                                ItemStyle-Width="80px" HeaderStyle-Width="80px" ItemStyle-HorizontalAlign="Left">
                                                                            </telerik:GridBoundColumn>
                                                                        </Columns>
                                                                    </MasterTableView>
                                                                </telerik:RadGrid>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <table>
                                                                    <tr>
                                                                        <td>
                                                                            <telerik:RadButton ID="rbRoleInsSave" runat="server" Text="Save" AutoPostBack="false"
                                                                                TabIndex="4" ToolTip="Save" OnClientClicking="rbRoleInsSave_OnClientClicking">
                                                                            </telerik:RadButton>
                                                                        </td>
                                                                        <td>
                                                                            <telerik:RadButton ID="rbRoleInsCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                                                TabIndex="5" ToolTip="Cancel" OnClientClicking="rbRoleInsCancel_OnClientClicking">
                                                                            </telerik:RadButton>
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
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwRoles" runat="server" Height="150px" Behaviors="Resize,move,close"
                                                Modal="true" CenterIfModal="true" Width="350px" KeepInScreenBounds="true" VisibleStatusbar="false">
                                                <ContentTemplate>
                                                    <table id="tblRoleSave" runat="server">
                                                        <tr>
                                                            <td>
                                                                <table style="table-layout: fixed" width="300px">
                                                                    <tr>
                                                                        <td width="40px" valign="top">
                                                                            <asp:Label ID="lblRole" runat="server" Text="Role :"></asp:Label>
                                                                        </td>
                                                                        <td>
                                                                            <telerik:RadComboBox ID="rcbRole" runat="server" Height="200px" Width="90%" AppendDataBoundItems="true"
                                                                                DataTextField="role" TabIndex="1" DropDownWidth="450" HighlightTemplatedItems="true"
                                                                                EnableLoadOnDemand="true" DataValueField="port_role_id" MarkFirstMatch="true"
                                                                                OnClientSelectedIndexChanged="rcbRole_OnClientSelectedIndexChanged" ItemRequestTimeout="1000"
                                                                                Filter="StartsWith" OnClientKeyPressing="rcbOnClientKeyPressing">
                                                                                <WebServiceSettings Path="PortalUser.aspx" Method="GetRole">
                                                                                </WebServiceSettings>
                                                                                <HeaderTemplate>
                                                                                    <table>
                                                                                        <tr>
                                                                                            <td style="width: 150px; vertical-align: top; text-align: left">
                                                                                                <asp:Label ID="lblRole" runat="server" Text="Role"></asp:Label>
                                                                                            </td>
                                                                                            <td style="vertical-align: top; text-align: left">
                                                                                                <asp:Label ID="lblRoleDesc" runat="server" Text="Description"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>                                                                            
                                                                            <td style="width: 150px;vertical-align:top; text-align:left">
                                                                                #= Text #
                                                                            </td>
                                                                            <td style="vertical-align:top; text-align:left">
                                                                                #= Attributes.description #
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                                </ClientItemTemplate>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblRolePwd" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                            <br />
                                                                            <asp:CustomValidator ID="cvRole" runat="server" ControlToValidate="rcbRole" Display="Dynamic"
                                                                                ValidateEmptyText="true" ValidationGroup="vgRole" ErrorMessage="Please select Role"
                                                                                Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvRole_ClientValidationFunction"></asp:CustomValidator>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td colspan="11">
                                                                            <table width="100%">
                                                                                <tr>
                                                                                    <td align="center">
                                                                                        <telerik:RadButton ID="rbRoleSave" runat="server" Text="Save" AutoPostBack="false"
                                                                                            TabIndex="2" Width="80px" ValidationGroup="vgRole" OnClientClicked="rbRoleSave_OnClientClicked">
                                                                                        </telerik:RadButton>
                                                                                        <telerik:RadButton ID="rbRoleCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                                                            Width="80px" OnClientClicked="rbRoleCancel_OnClientClicked" TabIndex="3">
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
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwTFAContactsInsert" runat="server" VisibleStatusbar="false" AutoPostBack="false"
                                                Width="700px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Resize,Close" OnClientClose="rwTFAContactsInsert_OnClientClose"
                                                KeepInScreenBounds="true" Height="180px">
                                                <ContentTemplate>
                                                    <table id="TFAContactsInsert" runat="server">
                                                        <tr>
                                                            <td style="width: 60px" valign="top">
                                                                <asp:Label ID="lblType" runat="server" Text="Type : "></asp:Label>
                                                            </td>
                                                            <td style="width: 160px" valign="top">
                                                                <telerik:RadComboBox ID="rcbTFAContactsTyp" runat="server" EmptyMessage="Select" EnableLoadOnDemand="true"
                                                                    OnClientItemsRequested="rcbTFAContactsTyp_OnClientItemsRequested" AutoPostBack="false" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                                                    MarkFirstMatch="true" HighlightTemplatedItems="true" Width="120px" DataTextField="inf_typ_code" DataValueField="inf_typ_id" TabIndex="4">
                                                                    <WebServiceSettings Path="PortalUser.aspx" Method="GetContactType">
                                                                    </WebServiceSettings>
                                                                    <ClientItemTemplate>
                                                                 #= Text#
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblEdContyp" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                                <asp:Label ID="lblTypMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvTFAContactsType" runat="server" ControlToValidate="rcbTFAContactsTyp"
                                                                    ErrorMessage="Please select Type" ForeColor="Red" Display="Dynamic"
                                                                    ValidationGroup="vgTFAContactType"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td style="width: 60px" valign="top">
                                                                <asp:Label ID="lblInfo" runat="server" Text="Info : "></asp:Label>
                                                            </td>
                                                            <td style="width: 300px" valign="top" colspan="3">
                                                                <telerik:RadTextBox ID="rtbInfo" runat="server" Style="text-transform: uppercase"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Width="300px" TabIndex="5">
                                                                </telerik:RadTextBox>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvInfo" runat="server" ControlToValidate="rtbInfo"
                                                                    ErrorMessage="Please enter Info" ForeColor="Red" ValidationGroup="vgTFAContactType"
                                                                    Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblInfoImp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <%--    <tr>
                                                            <td style="width: 63px" valign="top">
                                                                <asp:Label ID="lblTFAContactEffDate" runat="server" Text="Eff Date : "></asp:Label>
                                                            </td>
                                                            <td style="width: 110px" valign="top">
                                                                <telerik:RadDateTimePicker ID="rdpTFAContactEffdate" runat="server" Width="200px" MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="6">
                                                                      <TimeView TimeFormat="HH:mm:ss" runat="server"></TimeView>
                                                                    <DateInput ID="diTFAContactEffdate" runat="server" DateFormat="MM-dd-yyyy HH:mm:ss" DisplayDateFormat="MM-dd-yyyy HH:mm:ss"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDateTimePicker>
                                                                <asp:Label ID="lblTFAEffDateImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvTFAEffDate" runat="server" ControlToValidate="rdpTFAContactEffdate"
                                                                    ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgTFAContactType"
                                                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                                            </td>
                                                           <td style="width: 70px" valign="top">
                                                                <asp:Label ID="lblTFAContactsTermDate" runat="server" Text="Term Date : " Width="100px"></asp:Label>
                                                            </td>
                                                            <td style="width: 120px" valign="top">
                                                                <telerik:RadDatePicker ID="rdpTFAContactTermDate" runat="server" Width="100px" MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="7">
                                                                    <DateInput ID="diTFAContactTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblVerified" runat="server" Text="TFA Verified? "></asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:CheckBox ID="cbVerified" runat="server" Enabled="false" Width="100px" />
                                                            </td>--%>
                                                        </tr>
                                                        <table width="100%">
                                                            <tr>
                                                                <td colspan="6" align="center">
                                                                    <table>
                                                                        <tr style="height: 10px">
                                                                        </tr>
                                                                        <tr>
                                                                            <td>
                                                                                <telerik:RadButton ID="rbTFAContactSave" runat="server" Text="Save" AutoPostBack="false"
                                                                                    ToolTip="Save" OnClientClicked="rbTFAContactSave_OnClientClicked" TabIndex="8">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                            <td>
                                                                                <telerik:RadButton ID="rbTFAContactCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                                                    ToolTip="Cancel" OnClientClicked="rbTFAContactCancel_OnClientClicked" TabIndex="9">
                                                                                </telerik:RadButton>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwGrpAdminUser" runat="server" Modal="true" VisibleStatusbar="false"
                                                Behaviors="Move, Close" OnClientClose="rwGrpAdminUser_OnClientClose" Width="700px" Height="280px" Style="justify-content: center; display: flex">
                                                <ContentTemplate>
                                                    <table id="tblGrpAdminUser" runat="server" width="100%" style="padding-left: 1%; margin-top: 2%;">
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblGroup" runat="server" Text="Group #:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadComboBox ID="rcbGroupAdmUsr" runat="server" MarkFirstMatch="true" Style="overflow: auto!important" DataTextField="grp_num" DataValueField="grp_id"
                                                                    Filter="StartsWith" TabIndex="1" Width="80%" HighlightTemplatedItems="true" DropDownWidth="400px" EnableLoadOnDemand="true"
                                                                    OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbGroupAdmUsr_OnClientItemsRequesting"
                                                                    OnClientItemsRequested="OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroupAdmUsr_OnClientSelectedIndexChanged"
                                                                    OnClientDropDownClosed="rcbGroupAdmUsr_OnClientDropDownClosed" OnClientDropDownOpening="rcbGroupAdmUsr_OnClientDropDownOpening" ChangeTextOnKeyBoardNavigation="true">
                                                                    <WebServiceSettings Path="PortalUser.aspx" Method="GetGroups">
                                                                    </WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblGorupNum" runat="server" Text="Group Num">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 300px;">
                                                                                    <asp:Label ID="lblGroupsBind" runat="server" Text="Group">
                                                                                    </asp:Label>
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
                                                                                 <td valign="top" width="300px">
                                                                                    #= Attributes.name #
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:HiddenField ID="hfGroupsAdmin" runat="server" />
                                                                <asp:Label ID="lblManGroups" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvGroups" runat="server" ControlToValidate="rcbGroupAdmUsr"
                                                                    Display="Dynamic" ErrorMessage="Please select Group" ForeColor="Red" ValidationGroup="vgGroupAdmUsr"></asp:RequiredFieldValidator>

                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblAdminGroupName" runat="server" Text="Group Name:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadTextBox ID="rtbAdminGroupName" runat="server" TabIndex="2" Style="text-transform: uppercase" ReadOnly="true"
                                                                    MaxLength="60" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblManAdminGrpName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvAdminGroupName" runat="server" ControlToValidate="rtbAdminGroupName"
                                                                    Display="Dynamic" ErrorMessage="Please enter Group" ForeColor="Red" ValidationGroup="vgGroupAdmUsr"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblUserType" runat="server" Text="User Type:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadComboBox ID="rcbGrpAdmUserType" runat="server" OnClientKeyPressing="OnClientKeyPressing" Style="overflow: auto!important"
                                                                    Filter="Contains" TabIndex="3" Width="80%" OnClientSelectedIndexChanged="rcbGrpAdmUserType_SelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Value="CS" Text="INTERNAL SUPERADMIN" />
                                                                        <telerik:RadComboBoxItem runat="server" Value="CA" Text="INTERNAL ADMIN" />
                                                                        <telerik:RadComboBoxItem runat="server" Value="GS" Text="CLIENT SUPERADMIN" />
                                                                        <telerik:RadComboBoxItem runat="server" Value="GA" Text="CLIENT ADMIN" />                                                                        
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblGrpAdmUserType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvGrpAdmUserType" runat="server" ControlToValidate="rcbGrpAdmUserType"
                                                                    Display="Dynamic" ErrorMessage="Please select User Type" ForeColor="Red" ValidationGroup="vgGroupAdmUsr"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblEffectivedate" runat="server" Text="Effective Date:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadDateTimePicker ID="rdtpEffectiveDate" runat="server" Width="80%" MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="4">
                                                                    <TimeView TimeFormat="HH:mm:ss" runat="server">
                                                                    </TimeView>
                                                                    <DateInput ID="DateInput2" runat="server" DateFormat="MM-dd-yyyy HH:mm" DisplayDateFormat="MM-dd-yyyy HH:mm"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDateTimePicker>
                                                                <asp:Label ID="lblAdminEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdtpEffectiveDate"
                                                                    Display="Dynamic" ErrorMessage="Please enter Effective Date" ForeColor="Red" ValidationGroup="vgGroupAdmUsr"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblTerminationDate" runat="server" Text="Termination Date:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadDateTimePicker ID="rdtpTerminationDate" runat="server" Width="80%" MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="4">
                                                                    <TimeView TimeFormat="HH:mm:ss" runat="server">
                                                                    </TimeView>
                                                                    <DateInput ID="DateInput1" runat="server" DateFormat="MM-dd-yyyy HH:mm" DisplayDateFormat="MM-dd-yyyy HH:mm"
                                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDateTimePicker>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblSSNDisplay" runat="server" Text="SSN Display Flag? :"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <asp:CheckBox ID="cbSSNDisplay" runat="server" Width="8%" TabIndex="5" />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblNotes" runat="server" Text="Notes:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadTextBox ID="rtbNotes" runat="server" TabIndex="2" TextMode="MultiLine" Style="text-transform: uppercase"
                                                                    MaxLength="4000" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </telerik:RadTextBox>
                                                            </td>

                                                        </tr>
                                                    </table>
                                                    <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                                        <tr align="center">
                                                            <td colspan="4" align="center" valign="top">
                                                                <telerik:RadButton ID="rbtnGroupAdminSave" runat="server" Text="Save"
                                                                    OnClientClicked="rbtnGroupAdminSave_OnClientClicked"
                                                                    TabIndex="16" ValidationGroup="vgGroupAdmUsr"
                                                                    Width="100px" AutoPostBack="false">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnGroupAdminCancel" runat="server"
                                                                    OnClientClicked="rbtnGroupAdminCancel_OnClientClicked"
                                                                    TabIndex="17" Text="Cancel"
                                                                    Width="100px" AutoPostBack="false"
                                                                    CausesValidation="false">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                            <asp:HiddenField ID="hfGroups" runat="server" />
                                            <asp:HiddenField ID="hfPortUserAppId" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdmUsrRole" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdminRepLocID" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdminId" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdmUsrId" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdmUsrType" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdmUsrGrpId" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdmUserGrpName" runat="server" />
                                            <asp:HiddenField ID="hfGrpAdmUserGrpNum" runat="server" />
                                            <asp:HiddenField ID="hfBenefitReportingLocation" runat="server" />
                                            <asp:HiddenField ID="hfClientDeptReportingLocation" runat="server" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwPortalUserApps" runat="server" Modal="true" VisibleStatusbar="false"
                                                Behaviors="Move, Close" OnClientClose="rwPortalUserApps_OnClientClose" Width="640px" Height="160px" Style="justify-content: center; display: flex">
                                                <ContentTemplate>
                                                    <table id="tblPortalUserAppsSave" runat="server" width="100%" style="padding-left: 1%; margin-top: 2%;">
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px;">
                                                                <asp:Label ID="lblRoles" runat="server" Text="Application:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadComboBox ID="rcbPortalUserApps" runat="server" MarkFirstMatch="true" Style="overflow: auto!important"
                                                                    Filter="Contains" TabIndex="4" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientItemsRequesting="rcbPortalUserApps_OnClientItemsRequesting" OnClientDropDownOpening="rcbPortalUserApps_OnClientDropDownOpening" OnClientSelectedIndexChanged="rcbPortalUserApps_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPortalUserApps_OnClientDropDownClosed"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DropDownWidth="500px" EnableLoadOnDemand="true">
                                                                    <WebServiceSettings Path="PortalUser.aspx" Method="GetPortalApplication">
                                                                    </WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 150px;">
                                                                                    <asp:Label ID="lblPortalUserAppsCode" runat="server" Text="Application Code">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 300px;">
                                                                                    <asp:Label ID="lblPortalUserAppsName" runat="server" Text="Application Name">
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                <table >
                                                                    <tr>
                                                                        <td align="left" style="width: 150px;">
                                                                            #= Attributes.appcode #
                                                                        </td> 
                                                                         <td valign="top" width="300px">                                                                           
                                                                            #= Text #
                                                                        </td>
                                                                    </tr>
                                                            </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblManPortalUserAppsName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvPortalUserAppsName" runat="server" ControlToValidate="rcbPortalUserApps"
                                                                    Display="Dynamic" ErrorMessage="Please select Application Name" ForeColor="Red" ValidationGroup="vgPortalUserAppsName"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblPortalUserAppsCode" runat="server" Text="Code:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadTextBox ID="rtbPortalUserAppsCode" runat="server" Enabled="false" Width="280px" TabIndex="2" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                                        <tr align="center">
                                                            <td colspan="4" align="center" valign="top">
                                                                <telerik:RadButton ID="rbtnPortalUserAppsSave" runat="server" Text="Save"
                                                                    OnClientClicked="rbtnPortalUserAppsSave_OnClientClicked"
                                                                    TabIndex="16" ValidationGroup="vgPortalUserAppsName"
                                                                    Width="100px" AutoPostBack="false">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnPortalUserAppsCancel" runat="server"
                                                                    OnClientClicked="rbtnPortalUserAppsCancel_OnClientClicked"
                                                                    TabIndex="17" Text="Cancel"
                                                                    Width="100px" AutoPostBack="false"
                                                                    CausesValidation="false">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                            <asp:HiddenField ID="hfPortalUserApps" runat="server" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwGrpAdmUsrRole" runat="server" Modal="true" VisibleStatusbar="false"
                                                Behaviors="Move, Close" OnClientClose="rwGrpAdmUsrRole_OnClientClose" Width="680px" Height="190px" Style="justify-content: center; display: flex">
                                                <ContentTemplate>
                                                    <table id="tblGrpAdmUsrRoleSave" runat="server" width="100%" style="padding-left: 1%; margin-top: 2%;">
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px;">
                                                                <asp:Label ID="lblGrpAdmUsrGrpname" runat="server" Text="Group Name:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <asp:Label ID="lblGrpAdmUsrGrpData" CssClass="fontNormal" runat="server" Text=""></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px;">
                                                                <asp:Label ID="lblGrpAdmUsrGrpnum" runat="server" Text="Group Num:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <asp:Label ID="lblGrpAdmUsrGrpNumData" CssClass="fontNormal" runat="server" Text=""></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px;">
                                                                <asp:Label ID="lblGrpAdmUsrRole" runat="server" Text="Roles:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadComboBox ID="rcbGrpAdmRoles" runat="server" MarkFirstMatch="true" Style="overflow: auto!important"
                                                                    Filter="Contains" TabIndex="4" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                                                    OnClientItemsRequesting="rcbGrpAdmRoles_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbGrpAdmRoles_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbGrpAdmRoles_OnClientDropDownClosed"
                                                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownOpening="rcbGrpAdmRoles_OnClientDropDownOpening" DropDownWidth="400px" EnableLoadOnDemand="true">
                                                                    <WebServiceSettings Path="PortalUser.aspx" Method="GetGroupRoles">
                                                                    </WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                    <asp:Label ID="lblAdminUserRole" runat="server" Text="Role">
                                                                                    </asp:Label>
                                                                                </td>
                                                                                <td align="left" style="width: 300px;">
                                                                                    <asp:Label ID="lblAdminUserRoleDesc" runat="server" Text="Description">
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                <table >
                                                                    <tr>
                                                                        <td align="left" style="width: 100px; word-wrap: break-word; max-width: 100px;">
                                                                            #= Text #
                                                                        </td> 
                                                                         <td valign="top" width="300px">
                                                                            #= Attributes.description #
                                                                        </td>
                                                                    </tr>
                                                            </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lblManGrpAdmRoles" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvGrpAdmRoles" runat="server" ControlToValidate="rcbGrpAdmRoles"
                                                                    Display="Dynamic" ErrorMessage="Please select Role" ForeColor="Red" ValidationGroup="vgGroupAdmUsrRoles"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%;">
                                                                <asp:Label ID="lblGrpAdmRolesDesc" runat="server" Text="Description:"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadTextBox ID="rtbGrpAdmRolesDesc" runat="server" Width="280px" Enabled="false" TabIndex="2" onkeydown="PreventBackSpaceTemp(this,event);">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                                        <tr align="center">
                                                            <td colspan="4" align="center" valign="top">
                                                                <telerik:RadButton ID="rbtnGrpAdminUserRolesSave" runat="server" Text="Save"
                                                                    OnClientClicked="rbtnGrpAdminUserRolesSave_OnClientClicked"
                                                                    TabIndex="16" ValidationGroup="vgGroupAdmUsrRoles"
                                                                    Width="100px" AutoPostBack="false">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnGrpAdminUserRoleCancel" runat="server"
                                                                    OnClientClicked="rbtnGrpAdminUserRoleCancel_OnClientClicked"
                                                                    TabIndex="17" Text="Cancel"
                                                                    Width="100px" AutoPostBack="false"
                                                                    CausesValidation="false">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <telerik:RadWindow ID="rwGrpAdmUsrDept" runat="server" Modal="true" VisibleStatusbar="false"
                                                Behaviors="Move, Close" OnClientClose="rwGrpAdmUsrDept_OnClientClose" Width="520px" Height="220px" Style="justify-content: center; display: flex">
                                                <ContentTemplate>
                                                    <table id="tblGrpAdmUsrDept" runat="server" width="100%" style="padding-left: 1%; margin-top: 2%;">
                                                        <tr>
                                                            <td colspan="2" align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px;">
                                                                <asp:Label ID="lblGrpAdmUsrDeptGrpName" runat="server" Text="Group Name:"></asp:Label>
                                                                <asp:Label ID="lblGrpAdmUsrDeptGrpNameData" CssClass="fontNormal" runat="server" Text=""></asp:Label>
                                                                <asp:Label ID="lblGrpAdmUsrDeptGrpNum" runat="server" Text="Group Num:"></asp:Label>
                                                                <asp:Label ID="lblGrpAdmUsrDeptGrpNumData" CssClass="fontNormal" runat="server" Text=""></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" valign="middle" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px; width: 23%">
                                                                <asp:Label ID="lblGrpAdmUsrBenefitLocation" runat="server" Text="Benefit Location:"></asp:Label>
                                                            </td>
                                                            <td colspan="3" align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadDropDownTree ID="rddtBenefitLocation" runat="server" DataFieldID="rep_loc_id" DataFieldParentID="parent_rep_loc_id" CheckBoxes="SingleCheck" DropDownSettings-Width="300px"
                                                                    DataTextField="description" OnClientEntryAdding="rddtBenefitLocation_OnClientEntryAdding" OnClientEntryRemoving="rddtBenefitLocation_OnClientEntryRemoving" TextMode="FullPath" CssClass="bendropdown">
                                                                </telerik:RadDropDownTree>
                                                                <%--  <asp:Label ID="lblManBenefitLocation" runat="server" ForeColor="Red" Text="*"></asp:Label>--%>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvBenefitLocation" runat="server" ControlToValidate="rddtBenefitLocation"
                                                                    Display="None" ErrorMessage="Please select Benefit Location" ForeColor="Red" ValidationGroup="vgGroupAdmUsrBenLoc"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td align="left" valign="middle" style="padding-top: 1%; padding-bottom: 1%; padding-left: 2px; width: 23%">
                                                                <asp:Label ID="lblGrpAdmUsrClientRepLocation" runat="server" Text="Client Department:"></asp:Label>
                                                            </td>
                                                            <td colspan="3" align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                                                <telerik:RadDropDownTree ID="rddtClientReportingLocation" runat="server" DataFieldID="rep_loc_id" DataFieldParentID="parent_rep_loc_id" CheckBoxes="SingleCheck" DropDownSettings-Width="300px"
                                                                    DataTextField="description" OnClientEntryAdding="rddtClientReportingLocation_OnClientEntryAdding" OnClientDropDownOpened="rddtClientReportingLocation_OnClientDropDownOpened" OnClientEntryRemoving="rddtClientReportingLocation_OnClientEntryRemoving" TextMode="FullPath" CssClass="bendropdown">
                                                                </telerik:RadDropDownTree>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvClientReportingLocation" runat="server" ControlToValidate="rddtClientReportingLocation"
                                                                    Display="None" ErrorMessage="Please select Client Department" ForeColor="Red" ValidationGroup="vgGroupAdmUsrClientDept"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                    <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                                        <tr align="center">
                                                            <td colspan="4" align="center" valign="top">
                                                                <telerik:RadButton ID="rbtnGrpAdminUserDeptSave" runat="server" Text="Save"
                                                                    OnClientClicked="rbtnGrpAdminUserDeptSave_OnClientClicked"
                                                                    TabIndex="16" ValidationGroup="vgGroupAdmUsrDept"
                                                                    Width="100px" AutoPostBack="false">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbtnGrpAdminUserDeptCancel" runat="server"
                                                                    OnClientClicked="rbtnGrpAdminUserDeptCancel_OnClientClicked"
                                                                    TabIndex="17" Text="Cancel"
                                                                    Width="100px" AutoPostBack="false"
                                                                    CausesValidation="false">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ContentTemplate>
                                            </telerik:RadWindow>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvLocation" Width="100%" runat="server">
                                <table id="tblLoc" runat="server" width="800px" style="table-layout: fixed">
                                    <tr>
                                        <td style="width: 20px" valign="top"></td>
                                        <td width="150px" valign="top">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td width="150px" valign="top">
                                            <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                        </td>
                                        <td width="200px" valign="top">
                                            <asp:Label ID="lblLocatName" runat="server" Text="Location Name"></asp:Label>
                                        </td>
                                        <td width="250px" valign="top">
                                            <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 20px" valign="top">
                                            <asp:ImageButton ID="imgFindLocation" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                Height="20px" ToolTip="Search Location" OnClientClick="return imgFindLocation_OnClientClick(this);" />
                                            <UC:ucPortalUserLocation ID="ucPortalUserLocations" runat="server" />
                                        </td>
                                        <td width="150px" valign="top">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                Width="150px" DropDownWidth="650px" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting" OnClientDropDownOpening="rcbGroup_OnClientDropDownOpening"
                                                OnClientKeyPressing="rcbGroup_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbGroup_OnClientItemsRequested"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                                <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                                </asp:Label>
                                                            </td>

                                                            <td align="left" style="width: 250px;">
                                                                <asp:Label ID="lblLocationName" runat="server" Text="Location Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblGrpName" runat="server" Text="Group Name" Visible="false">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 50px;">
                                                                <asp:Label ID="lblBillable" runat="server" Text="Billable?">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                    <table>
                                                          <tr>
                                                                <td align="left" style="width: 150px;">
                                                                    #= Text #
                                                                </td>
                                                                <td align="left" style="width: 250px;">
                                                                        #= Attributes.locDesc #     
                                                                </td>
                                                                <td align="left" style="width: 150px;" >
                                                                        #= Attributes.locCode #     
                                                               </td>
                                                                <td align="left" style="width: 100px;" >
                                                                        #= Attributes.BillableFlag #  
                                                              </td>
                                               
                                                           </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="PortalUser.aspx" Method="GetGroup">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td width="150px" valign="top">
                                            <telerik:RadTextBox ID="rtbLocation" runat="server" ReadOnly="true" MaxLength="10 "
                                                Width="150px" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="200px" valign="top">
                                            <telerik:RadTextBox ID="rtbLocatName" runat="server" Width="200px" MaxLength="60"
                                                ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td width="250px" valign="top">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="250px" ReadOnly="true"
                                                MaxLength="40" onkeydown="PreventBackSpaceTemp(this,event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table width="50%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgUsers" runat="server" GroupPanelPosition="Top" Width="540px"
                                                PagerStyle-PageButtonCount="10" AllowPaging="true" AllowFilteringByColumn="true"
                                                ResolvedRenderMode="Classic" PagerStyle-Mode="NumericPages" AllowSorting="true"
                                                PagerStyle-AlwaysVisible="true">
                                                <ValidationSettings ValidationGroup="vgusername" />
                                                <ClientSettings>
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <Selecting AllowRowSelect="true" />
                                                    <ClientEvents OnGridCreated="rgUsers_OnGridCreated" OnBatchEditOpened="rgUsers_OnBatchEditOpened"
                                                        OnBatchEditClosing="rgUsers_OnBatchEditClosing" OnBatchEditClosed="rgUsers_OnBatchEditClosed"
                                                        OnCommand="rgUsers_OnCommand" OnRowDataBound="rgUsers_OnRowDataBound" OnBatchEditCellValueChanged="rgUsers_OnBatchEditCellValueChanged" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" TableLayout="Fixed" EditMode="Batch"
                                                    DataKeyNames="port_user_loc_id" BatchEditingSettings-EditType="Row" BatchEditingSettings-OpenEditingEvent="MouseUp"
                                                    CommandItemDisplay="Top" ClientDataKeyNames="port_user_loc_id,port_user_id,username,loc_active_flag,rep_loc_id">
                                                    <CommandItemSettings AddNewRecordText="Add Users" RefreshText="" ShowSaveChangesButton="false"
                                                        ShowCancelChangesButton="false" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="AddUsers" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                        CommandName="InitInsert" OnClientClick="return AddUsers_OnClientClick(this);"
                                                                        ToolTip="Add User" />
                                                                </td>
                                                                <td style="width: 57px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkUsers" runat="server" Text="Add User" CommandName="InitInsert"
                                                                        OnClientClick="return AddUsers_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="UserSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                                                        OnClientClick="return UserSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                                                </td>
                                                                <td style="width: 75px; white-space: nowrap">
                                                                    <asp:LinkButton ID="lbUserSaveChanges" runat="server" Text="Save Changes" OnClientClick="return UserSaveChanges_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td style="width: 20px">
                                                                    <asp:ImageButton ID="UserCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                        ToolTip="Cancel changes" OnClientClick="return UserCancelChanges_OnClientClick(this);" />
                                                                </td>
                                                                <td align="left" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lbUserCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return UserCancelChanges_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                                    <asp:LinkButton ID="lnkUsersClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        Visible="true" OnClientClick="return lnkUsersClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                                    <asp:LinkButton ID="lnkUsersShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                        Visible="true" OnClientClick="return lnkUsersShowFilter_OnClientClick(this)"></asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefreshUsers" runat="server" ToolTip="Refresh" CommandName="Refresh"
                                                                        ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefreshUsers_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridTemplateColumn HeaderText="Username" DataField="username" FilterControlAltText="Filter username column"
                                                            SortExpression="username" UniqueName="username" FilterControlWidth="90%" CurrentFilterFunction="StartsWith"
                                                            AutoPostBackOnFilter="true">
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbUsername" runat="server" Height="200" Width="95%" AppendDataBoundItems="true"
                                                                    TabIndex="1" DropDownWidth="300" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                                                    DataTextField="username" OnClientDropDownClosed="rcbUsername_OnClientDropDownClosed"
                                                                    EnableLoadOnDemand="true" DataValueField="port_user_id" ItemRequestTimeout="1000"
                                                                    ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbUser_OnClientItemsRequested"
                                                                    OnClientKeyPressing="rcbUsername_OnClientKeyPressing" OnClientItemsRequesting="rcbUser_OnClientItemsRequesting">
                                                                    <WebServiceSettings Path="PortalUser.aspx" Method="GetUsername">
                                                                    </WebServiceSettings>
                                                                    <HeaderTemplate>
                                                                        <table width="200px">
                                                                            <td>
                                                                                <asp:Label ID="lblUsername" runat="server" Text="Username"></asp:Label>
                                                                            </td>
                                                                        </table>
                                                                    </HeaderTemplate>
                                                                    <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td style="width:150px; vertical-align:top; text-align:left">
                                                                                #= Text #
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                    </ClientItemTemplate>
                                                                </telerik:RadComboBox>
                                                                <asp:Label ID="lbluname" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvuname" runat="server" ControlToValidate="rcbUsername"
                                                                    ErrorMessage="Please select Username" ForeColor="Red" Display="Dynamic" ValidationGroup="vgusername">
                                                                </asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                            #= username #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="port_user_id" UniqueName="port_user_id" AllowFiltering="false">
                                                            <EditItemTemplate>
                                                                <asp:HiddenField ID="hfEditPortUserID" runat="server" />
                                                            </EditItemTemplate>
                                                            <ClientItemTemplate>
                                                        #= port_user_id #
                                                            </ClientItemTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="loc_active_flag" FilterControlAltText="Filter loc_active_flag column"
                                                            HeaderText="Active?" SortExpression="loc_active_flag" UniqueName="loc_active_flag"
                                                            AutoPostBackOnFilter="true" FilterControlWidth="40px">
                                                            <InsertItemTemplate>
                                                                <asp:CheckBox ID="InsActiveFlag" runat="server" Enabled="false" />
                                                            </InsertItemTemplate>
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="cbActiveFlag" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbActiveFlag" runat="server" Width="100%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("loc_active_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbActiveFlag_OnClientSelectedIndexChanged">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbActFlag" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("loc_active_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("loc_active_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Middle" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <telerik:RadListBox ID="rlbUsers" runat="server" Style="display: none;">
                                            </telerik:RadListBox>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                            <telerik:RadPageView ID="rpvPortalUserQueue" Width="100%" runat="server">
                                <table id="tblEmailContact" runat="server">
                                    <tr>
                                        <td valign="top" style="font-size: 12px; font-family: Segoe UI; font-style: normal;">
                                            <asp:RadioButtonList ID="rblContactInfo" runat="server" RepeatDirection="Horizontal">
                                                <asp:ListItem Text="Email" Value="E" Selected="True"></asp:ListItem>
                                                <asp:ListItem Text="CellPhone" Value="C"></asp:ListItem>
                                            </asp:RadioButtonList>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbEmailContact" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblEmailContactMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvEmailContact" runat="server" ForeColor="Red" ErrorMessage="Please enter Email / CellPhone"
                                                ControlToValidate="rtbEmailContact" Display="Dynamic" ValidationGroup="vgEmployee"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Record" AutoPostBack="false" OnClientClicking="rbGetRecord_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgContactInfo" runat="server" Width="90%" AllowSorting="true" AutoGenerateColumns="false"
                                                PagerStyle-PageButtonCount="10"
                                                PagerStyle-AlwaysVisible="true" AllowPaging="true" PagerStyle-Mode="NumericPages" AllowFilteringByColumn="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgContactInfo_OnGridCreated" OnCommand="rgContactInfo_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ClientDataKeyNames=""
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" AllowFilteringByColumn="true">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No records to display
                                                        </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblContactInfo" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap; align-content: initial" align="right">
                                                                    <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbContactClearFilter_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="username" HeaderText="Username" SortExpression="username"
                                                            ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" UniqueName="username"
                                                            FilterControlAltText="Filter username column" FilterControlWidth="130px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="90px" />
                                                            <HeaderStyle Width="90px" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="SSN" SortExpression="fid_ssn"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="fid_ssn"
                                                            FilterControlAltText="Filter fid_ssn column" FilterControlWidth="140px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="100px" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="student_id" HeaderText="Student ID" SortExpression="student_id"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="student_id"
                                                            FilterControlAltText="Filter student_id column" FilterControlWidth="170px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="130px" />
                                                            <HeaderStyle Width="130px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" SortExpression="first_name"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="first_name"
                                                            FilterControlAltText="Filter first_name column" FilterControlWidth="170px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="130px" />
                                                            <HeaderStyle Width="130px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="last_name" HeaderText="Last Name" SortExpression="last_name"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="last_name"
                                                            FilterControlAltText="Filter last_name column" FilterControlWidth="170px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="130px" />
                                                            <HeaderStyle Width="130px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="birth_date" HeaderText="DOB" SortExpression="birth_date"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="birth_date"
                                                            FilterControlAltText="Filter birth_date column" FilterControlWidth="170px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="120px" />
                                                            <HeaderStyle Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>


                                <table id="tblEmploymentRec" runat="server">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblEmpUserName" runat="server" Text="Username" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbEmpUserName" runat="server" MaxLength="60" Width="190px" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblEmpUserNameMan" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rtbEmpUserNameValidator" runat="server" ForeColor="Red" ErrorMessage="Please enter User Name"
                                                ControlToValidate="rtbEmpUserName" Display="Dynamic" ValidationGroup="vgEmpUserName"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadButton ID="rbGetEmpRecord" runat="server" Text="Get Record" AutoPostBack="false" OnClientClicking="rbGetEmpRecord_OnClientClicking">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td>

                                            <telerik:RadGrid ID="rgEmploymentRec" runat="server" Width="90%" AllowSorting="true" AutoGenerateColumns="false"
                                                PagerStyle-PageButtonCount="10" title="Employment Records"
                                                PagerStyle-AlwaysVisible="true" AllowPaging="true" PagerStyle-Mode="NumericPages" AllowFilteringByColumn="true">
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgEmploymentRec_OnGridCreated" OnCommand="rgEmploymentRec_OnCommand" OnRowDataBound="rgEmploymentRec_OnRowDataBound" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center" ClientDataKeyNames=""
                                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top" AllowFilteringByColumn="true">
                                                    <NoRecordsTemplate>
                                                        <center>
                                                            No records to display
                                                        </center>
                                                    </NoRecordsTemplate>
                                                    <CommandItemTemplate>
                                                        <table id="tblEmpUserName" runat="server" width="100%">
                                                            <tr>
                                                                <td style="white-space: nowrap">
                                                                    <asp:label ID="lblEmpRec" runat="server" Text="Employment Records">
                                                                    </asp:label>
                                                                </td>
                                                                <td style="white-space: nowrap; align-content: initial" align="right">
                                                                    <asp:LinkButton ID="lnkClrFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                        OnClientClick="return lbClearFilterEmpRec_OnClientClick(this);">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td align="right" width="20px" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="SSN" SortExpression="fid_ssn"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="fid_ssn"
                                                            FilterControlAltText="Filter fid_ssn column" FilterControlWidth="140px" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="100px" />
                                                            <HeaderStyle Width="100px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="group_num" HeaderText="Group Num" SortExpression="group_num"
                                                            ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" UniqueName="group_num"
                                                            FilterControlAltText="Filter group_num column" FilterControlWidth="85%" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Middle" Width="110px" />
                                                            <HeaderStyle Width="110px" HorizontalAlign="Center" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="group_name" HeaderText="Group Name" SortExpression="group_name"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="group_name"
                                                            FilterControlAltText="Filter group_name column" FilterControlWidth="85%" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="140px" />
                                                            <HeaderStyle Width="140px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="hire_date" HeaderText="Hire Date" SortExpression="hire_date"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="hire_date"
                                                            FilterControlAltText="Filter hire_date column" FilterControlWidth="85%" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="90px" />
                                                            <HeaderStyle Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn DataField="termination_date" HeaderText="Term Date" SortExpression="termination_date"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="termination_date"
                                                            FilterControlAltText="Filter termination_date column" FilterControlWidth="85%" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="90px" />
                                                            <HeaderStyle Width="90px" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridTemplateColumn DataField="cobra_flag" SortExpression="cobra_flag"
                                                            CurrentFilterFunction="StartsWith" FilterControlWidth="10%" AutoPostBackOnFilter="true"
                                                            UniqueName="cobra_flag" HeaderText="Cobra Flag?">
                                                            <ItemTemplate>
                                                                <asp:CheckBox ID="chkCobraFlag" runat="server" Enabled="false" />
                                                            </ItemTemplate>
                                                            <FilterTemplate>
                                                                <telerik:RadComboBox ID="rcbCobraFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("cobra_flag").CurrentFilterValue %>'
                                                                    OnClientSelectedIndexChanged="rcbCobraFlag_OnClientSelectedIndexChanged" Width="85%"
                                                                    MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcbOnClientKeyPressing">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                                <telerik:RadScriptBlock ID="rsbActiveFlg" runat="server">
                                                                    <script type="text/javascript">
                                                                        function rcbCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                            var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                            if (args.get_item().get_value() == "All")
                                                                                tableView.filter("cobra_flag", args.get_item().get_value(), "NoFilter");
                                                                            else
                                                                                tableView.filter("cobra_flag", args.get_item().get_value(), "EqualTo");
                                                                        }
                                                                    </script>
                                                                </telerik:RadScriptBlock>
                                                            </FilterTemplate>
                                                            <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="70px" />
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="true" Width="70px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridBoundColumn DataField="student_id" HeaderText="Student ID" SortExpression="student_id"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" UniqueName="student_id"
                                                            FilterControlAltText="Filter student_id column" FilterControlWidth="85%" CurrentFilterFunction="StartsWith"
                                                            AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Middle" Width="120px" />
                                                            <HeaderStyle Width="120px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                </table>
                            </telerik:RadPageView>
                        </telerik:RadMultiPage>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfSelPortUserID" runat="server" />
                        <asp:HiddenField ID="hfPortalUserID" runat="server" />
                        <asp:HiddenField ID="hfPKPortUserID" runat="server" />
                        <asp:HiddenField ID="hfPortUserLocID" runat="server" />
                        <asp:HiddenField ID="hfLocationID" runat="server" />
                        <asp:HiddenField ID="hfPortRepLocID" runat="server" />
                        <asp:HiddenField ID="hfRepLocationID" runat="server" />
                        <asp:HiddenField ID="hfPortUserRoleID" runat="server" />
                        <asp:HiddenField ID="hfConInfId" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="tblSportList" runat="server">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwSportList" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, close" Width="1100px" Height="780px">
                            <ContentTemplate>
                                <fieldset style="border-style: none">
                                    <table cellpadding="0" cellspacing="0">
                                        <tr>
                                            <td>
                                                <fieldset style="border-style: none; width: 170px;">
                                                    <table cellpadding="0" cellspacing="0" style="padding-left: 0px; padding-top: 0px; padding-bottom: 0px;">
                                                        <tr>
                                                            <td style="padding-left: 7px">
                                                                <asp:CheckBox ID="chkSelectAll" runat="server" onclick="return chkSelectAll_onclick(this)"
                                                                    AutoPostBack="false" />
                                                            </td>
                                                            <td align="left" style="white-space: nowrap">
                                                                <asp:Label ID="lblSelSport" runat="server" Text="Select All" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <telerik:RadListView ID="rlvSportList" runat="server" ClientDataKeyNames="Sport_Desc"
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
                                                                                    <fieldset style="border-style: none; float: left; width: 230px;">
                                                                                    <table style="float: left;" cellpadding="0" cellspacing="0">
                                                                                        <tr>
                                                                                            <td align="left" style="white-space: nowrap">
                                                                                                <table cellpadding="0" cellspacing="0">
                                                                                                    <tr>
                                                                                                        <td align="left">
                                                                                                            <input type="checkbox" name="chkBox" id="chksportList" onclick="return chksportList_onclick(this);"</input>    
                                                                                                        </td>   
                                                                                                        <td align="left" style="white-space: nowrap">
                                                                                                             #= Sport_Desc #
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
                                            <asp:ImageButton ID="imgSportListBtnSave" runat="server" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                                OnClientClick="return imgSportListBtnSave_OnClientClick(this);" />
                                            <asp:ImageButton ID="imgSportListBtnCancel" runat="server" ToolTip="Cancel the Changes"
                                                ImageUrl="~/Picture/Cancel.gif" OnClientClick="return imgSportListBtnCancel_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwShowMenu" runat="server" Modal="true" VisibleStatusbar="false" Title="Menu"
                Behaviors="Move, Close" Width="450px" Height="600px" Style="justify-content: center; display: flex">
                <ContentTemplate>
                    <telerik:RadTreeView RenderMode="Lightweight" runat="server" ID="rtvMenuTree"
                        DataFieldID="port_menu_id" DataTextField="menu_desc" DataFieldParentID="parent_port_menu_id" CheckBoxes="false">
                        <DataBindings>
                            <telerik:RadTreeNodeBinding TextField="menu_desc"></telerik:RadTreeNodeBinding>
                            <telerik:RadTreeNodeBinding Depth="0" Checkable="false" TextField="menu_desc" Expanded="true"
                                CssClass="rootNode"></telerik:RadTreeNodeBinding>
                        </DataBindings>
                    </telerik:RadTreeView>
                </ContentTemplate>
            </telerik:RadWindow>


            <telerik:RadWindow ID="rwShowWidget" runat="server" VisibleStatusbar="false" Title="Widget"
                Behaviors="Close,Move" Modal="true" Width="450px" Height="600px" Style="justify-content: center; display: flex">
                <ContentTemplate>
                    <telerik:RadTreeView ID="rtvWidgetTree" RenderMode="Lightweight" runat="server"
                        DataFieldID="wid_item_id" DataTextField="item_desc" DataFieldParentID="wid_con_id" CheckBoxes="false">
                        <DataBindings>
                            <telerik:RadTreeNodeBinding TextField="item_desc"></telerik:RadTreeNodeBinding>
                            <telerik:RadTreeNodeBinding Depth="0" Checkable="false" TextField="item_desc" Expanded="true"
                                CssClass="rootNode"></telerik:RadTreeNodeBinding>
                        </DataBindings>
                    </telerik:RadTreeView>
                </ContentTemplate>
            </telerik:RadWindow>


        </div>
    </form>
</body>
</html>
