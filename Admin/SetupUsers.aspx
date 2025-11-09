<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupUsers.aspx.vb" Inherits="Admin_SetupUsers" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        #lblDropUser {
                    padding-top: 50px;
                    position: absolute;
                    font-size:16px !important;
                    margin: auto;
                    left: 0;
                    right: 0;
                }

        #lblCreateUser{
                    padding-top: 50px;
                    position: absolute;
                    font-size:16px !important;
                    margin: auto;
                    left: 0;
                    right: 0;
        }
    </style>
</head>
<body>
    <form id="fmSetupuser" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmSetUpUsers" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpSetupuser" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramSetupuser" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblsetupuser">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblsetupuser" LoadingPanelID="ralpSetupuser" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="btnHidden">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblsetupuser" LoadingPanelID="ralpSetupuser" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
           
            <telerik:RadScriptBlock ID="rsbSetupusers" runat="server">
                <script type="text/javascript" language="javascript">

                    var SelectRowIndex
                    var RowSelectFlag = "Y"
                    function pageLoad() {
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

                    function WindowResize() {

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
                    }
                    var browserWinHeight = "";
                    function GridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        WindowResize();
                        var decideHt = browserWinHeight - 350;

                        if (sender.get_id() == "rgOrgusers") {
                            if (270 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = decideHt + "px";
                            }
                            if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }


                    }

                    function rgRoles_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        WindowResize();

                        var RoleHdt = browserWinHeight - 470;

                        if (sender.get_id() == "rgRoles") {
                            if (140 > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = RoleHdt + "px";
                            }
                            if ($find("<%= rgRoles.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgRoles.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                    var InsertFlag = "Y";
                    var UpdateFlag = "Y";

                    function rgOrgusers_OnCommand(sender, args) {

                        if (args.get_commandName() == "Edit") {
                            if (document.getElementById("<%= hfRoleInsert.clientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }


                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter")) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                                alert("Please save or cancel the Changes");
                                args.set_cancel(true);
                            }
                        }

                        if (args.get_commandName() == "PerformInsert") {
                            if (!Page_ClientValidate("vgUserName")) {
                                args.set_cancel(true);
                            }
                            else {
                                EmpRowIndex = sender.get_masterTableView().get_editItems()[0];
                                var OrgUser = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbUsername")).get_value().toString().toUpperCase()
                                var PortalUser = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbPortalUser")).get_text();
                                var PortalValue = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbPortalUser")).get_value();
                                if (InsertFlag == "Y") {
                                    args.set_cancel(true);
                                    PageMethods.ValidateUser(OrgUser, ValidateUserSuccess, ValidateUserFailure)
                                    function ValidateUserSuccess(Result) {
                                        if (Result.split("|")[0] == "SUCCESS") {
                                            InsertFlag = "N";
                                            sender.get_masterTableView().fireCommand("PerformInsert", "")
                                        }
                                        else {
                                            if (Result.split("|")[1] == "DUP_EXISTS") {
                                                alert("User already exists")
                                            }
                                        }
                                    }

                                    function ValidateUserFailure(Result) {
                                        alert(Result.get_message());
                                    }
                                }
                                if (PortalValue != "") {
                                    if (OrgUser != PortalUser) {
                                        if (confirm("Single Sign On username do not match. Are you sure want to continue?")) {

                                        }
                                        else {
                                            args.set_cancel(true);
                                        }

                                    }
                                }
                            }


                        }
                        else if (args.get_commandName() == "CancelInsert") {
                            Page_BlockSubmit = false;
                        }
                        if (args.get_commandName() == "Update") {
                            if (!Page_ClientValidate("vgUserName")) {
                                args.set_cancel(true);
                            }
                            else {
                                var PortalUser
                                EmpRowIndex = sender.get_masterTableView().get_editItems()[0];
                                var OrgUser = document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "lblEditUser")).innerHTML.toString().toUpperCase()
                                if ($find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbPortalUser")).get_value() != "") {
                                    PortalUser = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbPortalUser")).get_text();
                                }
                                else {
                                    PortalUser = ""
                                }

                                if (PortalUser != "") {
                                    if (OrgUser != PortalUser) {
                                        if (confirm("Single Sign On username do not match. Are you sure want to continue?")) {

                                        }
                                        else {
                                            args.set_cancel(true);
                                        }

                                    }
                                }
                            }

                        }
                        else if (args.get_commandName() == "CancelUpdate") {
                            Page_BlockSubmit = false;
                        }
                    }



                    function RoleInsert_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        var Username = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("OrgUserName");
                    }

                    if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_editItems().length > 0) {
                        alert("Please save or cancel the Changes");
                        return false;
                    }

                    if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Users before adding Role.");

                    }
                    else if (Username != "") {
                        if ($find("<%= rgRoles.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                                GetAllRoles();
                            }
                            else {
                                PageMethods.VerifyUser(Username, VerifyUserSuccess, VerifyUserFailure)
                                function VerifyUserSuccess(Result) {
                                    if (Result.split("|")[0] == "SUCCESS") {
                                        GetAllRoles();
                                        return false;
                                    }
                                    else {
                                        if (Result.split("|")[1] == "NO_USER") {
                                            alert("Role Assignment failed. Please Create User First.")
                                        }
                                        else {
                                            alert(Result.split("|")[1])
                                        }
                                    }
                                }

                                function VerifyUserFailure(Result) {
                                    alert(Result.get_message());
                                }

                            }
                        }
                        return false;
                    }

                    function rgOrgusers_OnRowClick(sender, args) {
                        if (sender.get_masterTableView().get_selectedItems().length > 0) {
                            SelectRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }
                    }
                    function rgOrgusers_OnRowSelecting(sender, args) {
                        if (RowSelectFlag == "Y") {
                            if (document.getElementById("<%= hfRoleInsert.ClientID %>").value == "YES") {
                                alert("Please save or cancel the Changes");
                                sender.ClientSettings.EnablePostBackOnRowClick = false;
                                args.set_cancel(true);
                                RowSelectFlag = "N";
                                sender.get_masterTableView().get_dataItems()[SelectRowIndex].set_selected(true);
                                RowSelectFlag = "Y"
                            }
                        }
                    }
                    function UserInsert_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfRoleInsert.clientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function imgRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }


                    function imgOrgRefresh_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function lnkUserFilter_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function lnkUsersClearFilter_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }

                    function lnkRoleClearFilter_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }
                    function lnkRoleFilter_OnClientClick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            return false;
                        }
                    }




                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());

                            }
                        }

                    }

                    function cbSetupuser_onclick(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    else {
                        document.getElementById("<%=btnHidden.ClientID %>").click();
                        }
                    }

                    function rbCreateUser_OnClientClicking(sender, args) {
                        //    btnCreateUser
                        if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                    var Inserted = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_insertItem();
                    if (Inserted == null) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select or Add user before Create User");
                            args.set_cancel(true);
                        }
                        else {
                            document.getElementById("<%= btnCreateUser.clientID %>").click();
                            document.getElementById("<%= lblCreateUser.ClientID %>").innerHTML = "Please wait while the create user is being processed..."
                        }
                    }
                    else {
                        //                        if (Inserted == null) {
                        //                            document.getElementById("<%= btnCreateUser.clientID %>").click();
                        //                        }
                        //                        else {
                        if (Inserted != null) {
                            if (!Page_ClientValidate("vgUserName")) {
                                args.set_cancel(true);
                            }
                            else {

                                var OrgUser = $find($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbUsername")).get_value().toString().toUpperCase();
                                PageMethods.ValidateUser(OrgUser, ValidateUserSuccess, ValidateUserFailure)
                                function ValidateUserSuccess(Result) {
                                    if (Result.split("|")[0] == "SUCCESS") {
                                        document.getElementById("<%= btnInsertCrtUser.clientID %>").click();
                                        }
                                        else {
                                            if (Result.split("|")[1] == "DUP_EXISTS") {
                                                alert("User already exists")
                                            }
                                        }
                                    }

                                    function ValidateUserFailure(Result) {
                                        alert(Result.get_message());
                                    }

                                }
                            }
                        }
                        //                    }

                    }

                    function rbReSetPwd_OnClientClicking(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select user before Reset Pwd.");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    function rbdropUser_OnClientClicking(sender, args) {
                        if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select user before Drop User");
                            args.set_cancel(true);
                            return false;
                        }
                    if ($find("<%= rgOrgusers.ClientID %>").get_editItems().length > 0) {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                         return false;
                      }
                     document.getElementById("<%= lblDropUser.ClientID %>").innerHTML = "Please wait while the drop user is being processed..."
                    }

                    function rcbRoleInset_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rgRoles_OnCommand(sender, args) {
                        if (args.get_commandName() == "PerformInsert") {
                            var rcbRoleInset = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbRoleInset"));
                            var ChkLength = rcbRoleInset.get_checkedItems().length;
                            var CheckedValue = "";
                            for (var item = 0; item < ChkLength; item++) {
                                if (CheckedValue == "") {
                                    CheckedValue = rcbRoleInset.get_checkedItems()[item].get_value();
                                }
                                else {
                                    CheckedValue = CheckedValue + "," + rcbRoleInset.get_checkedItems()[item].get_value();
                                }
                            }
                            document.getElementById("<%= hfUserRoles.clientID %>").value = CheckedValue;

                        }
                    }

                    function rgSaveRole_OnCommand(sender, args) {
                        if (args.get_commandName() == "Sort") {
                            GetAllRoles();
                            args.set_cancel(true);
                        }
                    }


                    function GetAllRoles() {
                        var Username = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("OrgUserName");
                    var SortExpresion = $find("<%= rwRoles.ClientID %>" + "_C_rgSaveRole").get_masterTableView().get_sortExpressions().toString()
                        PageMethods.GetUserRole(SortExpresion, Username, GetUserRoleSuccess, GetUserRoleFailure);
                    }

                    function GetUserRoleSuccess(UserRole) {
                        var rgSaveRole = $find("<%= rwRoles.ClientID %>" + "_C_rgSaveRole").get_masterTableView();
                    if (UserRole.length > 0) {
                        if (UserRole[0].ErrMsg == "SUCCESS") {
                            rgSaveRole.set_virtualItemCount(UserRole[0].RowCount);
                            rgSaveRole.set_dataSource(UserRole);
                            rgSaveRole.dataBind();

                        }
                        else {
                            alert(UserRole[0].ErrMsg);
                        }
                    }
                    else {
                        UserRoleEmptyGrid();
                    }

                    var dataHeight = rgSaveRole.get_element().clientHeight;
                    var TermDate = "";
                    var Username = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("OrgUserName");
                    var EffDate = new Date($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("effective_date")).format("MM-dd-yyyy");
                    if ($find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("termination_date") != "") {
                        TermDate = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("termination_date");
                    }
                    else {
                        TermDate = ""
                    }
                    if (TermDate != "") {
                        $find("<%= rwRoles.ClientID %>").set_title("Roles Assigned for Username : " + Username + " / Eff Date: " + EffDate + " / TermDate: " + TermDate);
                    }
                    else {
                        $find("<%= rwRoles.ClientID %>").set_title("Roles Assigned for Username : " + Username + " / Eff Date: " + EffDate);
                    }
                    $find("<%= rwRoles.ClientID %>").show();


                        return false;
                    }

                    function GetUserRoleFailure(result) {
                        alert(result.get_message());
                    }

                    function UserRoleEmptyGrid() {

                        var rgSaveRole = $find("<%= rwRoles.ClientID %>" + "_C_rgSaveRole").get_masterTableView();
                        rgSaveRole.clearSelectedItems();
                        rgSaveRole.set_dataSource(new Array());
                        rgSaveRole.set_virtualItemCount(0);
                        rgSaveRole.dataBind();

                    }


                    function rwRoles_OnClientShow(sender, args) {
                        rgSaveRole_OnGridCreated($find("<%= rwRoles.ClientID %>" + "_C_rgSaveRole"), '')
                    }

                    function rgSaveRole_OnRowDataBound(sender, args) {
                        var CurrentRow = args.get_item().get_itemIndexHierarchical()
                        if (args.get_dataItem().RoleValue == "TRUE") {
                            sender.get_masterTableView().get_dataItems()[CurrentRow].set_selected(true);
                        }
                        var Row = sender.get_masterTableView().get_dataItems()[args.get_item().get_itemIndexHierarchical()];
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "SelectColumn").style.textAlign = "center";
                        sender.get_masterTableView().getCellByColumnUniqueName(Row, "role").style.verticalAlign = "top";
                        $telerik.findElement(sender.GridHeaderDiv, "SelectColumnSelectCheckBox").style.display = "none";
                    }


                    function rgSaveRole_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    }

                    function imgBtnSave_OnClientClick(sender) {

                        var rgSaveRole = $find("<%= rwRoles.ClientID %>" + "_C_rgSaveRole").get_masterTableView();
                    var SelectLength = rgSaveRole.get_selectedItems().length;
                    var SelectValue = "";
                    var CheckedValue = "";

                    for (var item = 0; item < SelectLength; item++) {
                        if (CheckedValue == "") {
                            CheckedValue = "'" + rgSaveRole.get_selectedItems()[item].getDataKeyValue("role") + "'";
                        }
                        else {
                            CheckedValue = CheckedValue + "," + "'" + rgSaveRole.get_selectedItems()[item].getDataKeyValue("role") + "'";
                        }
                    }
                    document.getElementById("<%= hfUserRoles.clientID %>").value = CheckedValue;
                    var Username = $find("<%= rgOrgusers.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("OrgUserName");
                    PageMethods.ModifyRoles(document.getElementById("<%= hfUserRoles.clientID %>").value, Username, ModifyRolesSuucess, ModifyRolesFailure)

                    function ModifyRolesSuucess(Result) {
                        if (Result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwRoles.ClientID %>").close();
                            document.getElementById("<%= btnSample.clientID %>").click();
                            }
                            else {
                                if (Result.split("|")[0] == "ERROR") {
                                    alert(Result.split("|")[1])
                                }
                            }

                        }
                        function ModifyRolesFailure(Result) {
                            alert(Result.get_message());
                        }
                        return false;
                    }

                    function imgBtnCancel_OnClientClick(sender) {
                        document.getElementById("<%= hfUserRoles.clientID %>").value = "";
                    UserRoleEmptyGrid();
                    $find("<%= rwRoles.ClientID %>").close();
                        return false;
                    }

                    function rwRoles_OnClientClose(sender, args) {
                        UserRoleEmptyGrid()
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

                    function lnklock_OnClientClick(sender, Index) {
                        $find("<%= rgOrgusers.ClientID %>").clearSelectedItems();
                    $find("<%= rgOrgusers.ClientID%>").get_masterTableView().get_dataItems()[Index].set_selected(true);
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblsetupuser" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgOrgusers" runat="server" CellSpacing="0" AllowFilteringByColumn="true"
                            AllowAutomaticInserts="false" AllowAutomaticUpdates="false" EnableLinqExpressions="false"
                            DataSourceID="sdsOrgusers" AllowSorting="True" Width="100%">
                            <ValidationSettings ValidationGroup="vgUserName" />
                            <GroupingSettings CaseSensitive="false" />
                            <ClientSettings EnablePostBackOnRowClick="true">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="4" />
                                <ClientEvents OnGridCreated="GridCreated" OnCommand="rgOrgusers_OnCommand" OnRowClick="rgOrgusers_OnRowClick"
                                    OnRowSelecting="rgOrgusers_OnRowSelecting" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="org_usr_id, OrgUserName"
                                ClientDataKeyNames="OrgUserName,effective_date,termination_date" CommandItemDisplay="Top"
                                EditMode="InPlace" AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="Add User" />
                                <CommandItemTemplate>
                                    <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                        <tr>
                                            <td style="width: 20px; white-space: nowrap;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add User" CommandName="InitInsert" OnClientClick="return UserInsert_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" OnClientClick="return UserInsert_OnClientClick(this);"
                                                    CommandName="InitInsert" ToolTip="Add User" runat="server" Text="Add User" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="70px" style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkUsersClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkUsersClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 63px; white-space: nowrap;">
                                                <asp:LinkButton ID="lnkUserFilter" runat="server" Text="Show Filter" Visible="true"
                                                    OnClientClick="return lnkUserFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgOrgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgOrgRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="is_user_locked" HeaderText="Lock?" SortExpression="is_user_locked"
                                        UniqueName="is_user_locked" AllowFiltering="false">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="lnklock" runat="server" ForeColor="Blue" Visible="false" Text="Unlock"
                                                CommandName="Unlock" ToolTip="Unlock User"></asp:LinkButton>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="OrgUserName" FilterControlAltText="Filter OrgUserName column"
                                        HeaderText="Username" SortExpression="OrgUserName" UniqueName="OrgUserName" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <asp:Label ID="lblEditUser" runat="server" SkinID="NoBold" Text='<%# Eval("OrgUserName") %>'></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadTextBox ID="rtbUsername" runat="server" Text='<%# Bind("OrgUserName") %>'
                                                MaxLength="40" Width="80%" TabIndex="1" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblUsrimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvUserName" runat="server" ControlToValidate="rtbUsername"
                                                ErrorMessage="Please enter Username" ForeColor="Red" ValidationGroup="vgUserName"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblUsername" runat="server" SkinID="NoBold" Text='<%# Eval("OrgUserName") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                        HeaderText="First Name" SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" FilterControlWidth="75%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Text='<%# Bind("FIRST_NAME") %>'
                                                MaxLength="40" Width="85%" TabIndex="2" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblFNimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvFirstname" runat="server" ControlToValidate="rtbFirstName"
                                                ErrorMessage="Please enter First Name" ForeColor="Red" ValidationGroup="vgUserName"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("FIRST_NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MIDDLE_INITIAL" FilterControlAltText="Filter MIDDLE_INITIAL column"
                                        HeaderText="MI" SortExpression="MIDDLE_INITIAL" UniqueName="MIDDLE_INITIAL" FilterControlWidth="65%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbMI" runat="server" Text='<%# Bind("MIDDLE_INITIAL") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" MaxLength="40" Width="80%"
                                                Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblMI" runat="server" SkinID="NoBold" Text='<%# Eval("MIDDLE_INITIAL") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="last_name" FilterControlAltText="Filter last_name column"
                                        DataType="System.String" HeaderText="Last Name" SortExpression="last_name" UniqueName="last_name"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbLastName" runat="server" Text='<%# Bind("last_name") %>'
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4" Width="80%" MaxLength="40"
                                                Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblLNimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvLastname" runat="server" ControlToValidate="rtbLastName"
                                                ErrorMessage="Please enter Last Name" ForeColor="Red" ValidationGroup="vgUserName"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("last_name") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                        UniqueName="EFFECTIVE_DATE" FilterControlWidth="75%" CurrentFilterFunction="EqualTo"
                                        AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpEffdate" runat="server" Culture="en-US" MinDate="01-01-1800"
                                                MaxDate="01-01-3000" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="110px">
                                                <DateInput ID="dieffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5" LabelWidth="40%">
                                                </DateInput>
                                                <Calendar ID="cdEffDate" runat="server">
                                                    <SpecialDays>
                                                        <telerik:RadCalendarDay Repeatable="Today" ItemStyle-BackColor="Red">
                                                        </telerik:RadCalendarDay>
                                                    </SpecialDays>
                                                </Calendar>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="Important" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfveffdate" runat="server" ControlToValidate="rdpEffdate"
                                                ErrorMessage="Please select Eff Date" ForeColor="Red" ValidationGroup="vgUserName"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                        SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="75%"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpTermdate" runat="server" Culture="en-US" MinDate="01-01-1800"
                                                MaxDate="01-01-3000" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="110px">
                                                <DateInput ID="diTermDae" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                                </DateInput>
                                                <Calendar ID="cdTermDate" runat="server">
                                                    <SpecialDays>
                                                        <telerik:RadCalendarDay Repeatable="Today" ItemStyle-BackColor="Red">
                                                        </telerik:RadCalendarDay>
                                                    </SpecialDays>
                                                </Calendar>
                                            </telerik:RadDatePicker>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                        HeaderText="Organization" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbOrgname" runat="server" SelectedValue='<%# Bind("ORG_ID") %>'
                                                TabIndex="7" DataSourceID="sdsOrgname" DataValueField="ORG_ID" DataTextField="NAME"
                                                AppendDataBoundItems="True" EmptyMessage="Select" Width="175px" HighlightTemplatedItems="true">
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblNameImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rcbOrgname"
                                                ErrorMessage="Please select organization" ForeColor="Red" ValidationGroup="vgUserName"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblOrgName" runat="server" SkinID="NoBold" Text='<%# Eval("NAME") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="195px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="195px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="SSO_ACTIVE_FLAG" FilterControlAltText="Filter SSO_ACTIVE_FLAG column"
                                        HeaderText="Allow SSO?" SortExpression="SSO_ACTIVE_FLAG" UniqueName="SSO_ACTIVE_FLAG"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                        <EditItemTemplate>
                                            <asp:CheckBox ID="cbSSO" runat="server" Checked='<%# IIF(Eval("SSO_ACTIVE_FLAG")="Y","True","False") %>'
                                                AutoPostBack="false" TabIndex="8" />
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:CheckBox ID="cbSSO" runat="server" TabIndex="8" AutoPostBack="false" />
                                        </InsertItemTemplate>
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbSSO" runat="server" Checked='<%# IIF(Eval("SSO_ACTIVE_FLAG")="Y","True","False") %>'
                                                Enabled="false" />
                                        </ItemTemplate>
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="PortuserName" FilterControlAltText="Filter PortuserName column"
                                        HeaderText="Portal User" SortExpression="PortuserName" UniqueName="PortuserName"
                                        FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadComboBox ID="rcbPortalUser" runat="server" DataSourceID="sdsPortalUser"
                                                AllowCustomText="true" TabIndex="9" EmptyMessage="Select" MarkFirstMatch="true"
                                                Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" HighlightTemplatedItems="true"
                                                SelectedValue='<%# Bind("SSO_PORT_USER_ID") %>' DataTextField="username" DataValueField="port_user_id"
                                                Width="130px" DropDownWidth="200px" OnItemDataBound="rcbPortalUser_ItemDataBound">
                                            </telerik:RadComboBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblPortalName" runat="server" SkinID="NoBold" Text='<%# Eval("PortuserName") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                            Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                        HeaderText="Comment" SortExpression="MEMO" UniqueName="MEMO" FilterControlWidth="80%"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbComment" runat="server" Text='<%# Bind("MEMO") %>' MaxLength="80"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="10" Width="90%">
                                            </telerik:RadTextBox>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblComment" runat="server" SkinID="NoBold" Text='<%# Eval("MEMO") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                            Wrap="false" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                        UniqueName="DeleteCommandColumn">
                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                                <EditFormSettings>
                                    <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                    </EditColumn>
                                </EditFormSettings>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsOrgusers" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                             ou.org_usr_id
                                              ,ou.username  OrgUserName
                                              ,ou.first_name
                                              ,ou.last_name
                                              ,ou.middle_initial
                                              ,ou.effective_date
                                              ,ou.termination_date
                                              ,ou.memo
                                              ,org.name
                                              , NVL((SELECT DECODE(account_status,'LOCKED','Y','N') FROM dba_users WHERE username = ou.username), 'N') is_user_locked
                                              ,ou.org_id
                                              ,ou.sso_active_flag
                                              ,ou.sso_port_user_id
                                              ,pu.username  PortuserName
                                              ,pu.port_user_id
                                        FROM
                                              organization_users    ou 
                                             JOIN organizations org ON ( org.org_id = ou.org_id)
                                             LEFT JOIN portal_users pu ON (pu.port_user_id = ou.sso_port_user_id)
                                        WHERE 
                                             :P_RUN_QUERY = 'Y' AND (ou.org_usr_id = :P_ORG_USR_ID or 0 = :P_ORG_USR_ID) 
                                             AND 
                                             (
                                                (
	                                                TRUNC(sysdate) BETWEEN TRUNC(effective_date) AND TRUNC(NVL(termination_date, ecs_pkg.infinite_date)) 
                                                AND 
	                                                :P_SHOW_IN_ACTIVE = 'N'
                                                ) 
                                            OR  
                                                :P_SHOW_IN_ACTIVE = 'Y'
                                            )
                                        ORDER BY
                                               OrgUserName">
                            <SelectParameters>
                                <asp:Parameter Name="P_SHOW_IN_ACTIVE" DefaultValue="N" />
                                <asp:Parameter Name="P_RUN_QUERY" DefaultValue="N" />
                                <asp:Parameter Name="P_ORG_USR_ID" DefaultValue="0" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsOrgname" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT 
                                            og.org_id
                                            ,og.name
                                    FROM    organizations og ORDER BY og.name"></asp:SqlDataSource>
                        <asp:SqlDataSource ID="sdsPortalUser" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <asp:Label ID="lblError" runat="server" ForeColor="Red"></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <fieldset>
                            <table width="100%">
                                <tr>
                                    <td>
                                        <asp:CheckBox ID="cbSetupuser" runat="server" Text="Show Inactive users?" AutoPostBack="true"
                                            onclick="return cbSetupuser_onclick(this);" />
                                        <telerik:RadButton ID="rbCreateUser" runat="server" Text="Create User" AutoPostBack="false"
                                            ToolTip="Create User" OnClientClicking="rbCreateUser_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbReSetPwd" runat="server" Text="Reset Pwd" AutoPostBack="true"
                                            ToolTip="Reset Pwd" OnClientClicking="rbReSetPwd_OnClientClicking">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbdropUser" runat="server" Text="Drop User" AutoPostBack="true"
                                            ToolTip="Drop User" OnClientClicking="rbdropUser_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </fieldset>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgRoles" runat="server" CellSpacing="0" GridLines="None" AutoGenerateColumns="False"
                            DataSourceID="sdsRoles" Width="50%" AllowFilteringByColumn="true">
                            <ValidationSettings ValidationGroup="vgRoles" />
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgRoles_OnGridCreated" OnCommand="rgRoles_OnCommand" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <GroupingSettings CaseSensitive="false" />
                            <MasterTableView CommandItemDisplay="Top" EditMode="InPlace" DataSourceID="sdsRoles"
                                DataKeyNames="GRANTED_ROLE">
                                <CommandItemSettings AddNewRecordText="Add Role" />
                                <CommandItemTemplate>
                                    <table id="tblEmpCmdItem" runat="server" width="100%" style="white-space: nowrap">
                                        <tr>
                                            <td style="width: 20px; white-space: nowrap;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add / Delete Roles" CommandName="InitInsert" OnClientClick="return RoleInsert_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="InitInsertButton" CommandName="InitInsert" ToolTip="Add / Delete Roles"
                                                    runat="server" Text="Add / Delete Roles" SkinID="NoBold" OnClientClick="return RoleInsert_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 70px; white-space: nowrap;">
                                                <asp:LinkButton ID="lnkRoleClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkRoleClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="width: 63px; white-space: nowrap;">
                                                <asp:LinkButton ID="lnkRoleFilter" runat="server" Text="Show Filter" Visible="true"
                                                    CommandName="ShowFilter" OnClientClick="return lnkRoleFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridTemplateColumn DataField="GRANTED_ROLE" FilterControlAltText="Filter GRANTED_ROLE column"
                                        HeaderText="Role Name" SortExpression="GRANTED_ROLE" UniqueName="GRANTED_ROLE"
                                        DataType="System.String" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                        AutoPostBackOnFilter="true">
                                        <ItemTemplate>
                                            <asp:Label ID="lblrole" runat="server" SkinID="NoBold" Text='<%# Eval("GRANTED_ROLE") %>'></asp:Label>
                                        </ItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90%" />
                                    </telerik:GridTemplateColumn>
                                </Columns>
                                <EditFormSettings>
                                    <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                    </EditColumn>
                                </EditFormSettings>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsRoles" runat="server" ProviderName="System.Data.OracleClient"
                            SelectCommand="SELECT
                                            dr.role
                                            , drp.granted_role
                                    FROM
                                            dba_roles               dr
                                            JOIN dba_role_privs     drp ON (drp.granted_role = dr.role)
                                    WHERE
                                            drp.grantee = :P_USERNAME
                                            AND dr.role like'ECS_%'
                                    ORDER BY
                                            dr.role">
                            <SelectParameters>
                                <asp:ControlParameter ControlID="rgOrgusers" DbType="String" Name="P_USERNAME" PropertyName="SelectedValues['OrgUserName']"
                                    ConvertEmptyStringToNull="false" DefaultValue="" />
                            </SelectParameters>
                        </asp:SqlDataSource>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfRoleInsert" runat="server" />
                        <asp:HiddenField ID="hfInsertuser" runat="server" />
                        <asp:HiddenField ID="hfUserRoles" runat="server" />
                        <asp:Button ID="btnSample" runat="server" Style="display: none" />
                        <asp:Button ID="btnCreateUser" runat="server" Style="display: none" />
                        <asp:Button ID="btnInsertCrtUser" runat="server" Style="display: none" />
                        <asp:Button ID="btnHidden" runat="server" Style="display: none" />
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <asp:Label ID="lblDropUser" runat="server" ForeColor="Red" ></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td align="center">
                        <asp:Label ID="lblCreateUser" runat="server" ForeColor="Red" ></asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRoles" runat="server" Title="Roles" Height="500px" Width="600px"
                            Modal="true" VisibleStatusbar="false" Behaviors="Close,Move" KeepInScreenBounds="true"
                            OnClientShow="rwRoles_OnClientShow" OnClientClose="rwRoles_OnClientClose">
                            <ContentTemplate>
                                <table id="tblUserRole" runat="server">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgSaveRole" runat="server" Width="570px" AllowMultiRowSelection="true"
                                                AllowSorting="true" Height="410px">
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="rgSaveRole_OnCommand" OnRowDataBound="rgSaveRole_OnRowDataBound"
                                                        OnGridCreated="rgSaveRole_OnGridCreated" />
                                                    <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <DataBinding ShowEmptyRowsOnLoad="false">
                                                    </DataBinding>
                                                </ClientSettings>
                                                <MasterTableView DataKeyNames="role,RoleValue" ClientDataKeyNames="RoleValue,role">
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="SelectColumn" HeaderText="">
                                                            <HeaderStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                            <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn DataField="role" FilterControlAltText="Filter role column"
                                                            HeaderText="Role Name" SortExpression="role" UniqueName="role" DataType="System.String"
                                                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="center">
                                            <asp:ImageButton ID="imgBtnSave" runat="server" ToolTip="Save" ImageUrl="~/Picture/Update.gif"
                                                OnClientClick="return imgBtnSave_OnClientClick(this);" />
                                            <asp:ImageButton ID="imgBtnCancel" runat="server" ToolTip="Cancel the Changes" ImageUrl="~/Picture/Cancel.gif"
                                                OnClientClick="return imgBtnCancel_OnClientClick(this);" />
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
