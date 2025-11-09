<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupGroupAdminRoles.aspx.vb" Inherits="Admin_SetupGroupAdminRoles" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
     <style type="text/css">
        .rootNode {
            font-size: 13px;
            font-weight: bold;
        }
    </style>
</head>

<body>
    <form id="frmSetupGroupAdminRoles" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmSetupGroupAdminRoles" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpSetupGroupAdminRoles" runat="server">
            </telerik:RadAjaxLoadingPanel>           
            <telerik:RadScriptBlock ID="rsbSetupGroupAdminRoles" runat="server">
                <script lang="javascript" type="text/javascript">
                    var alertFlag = "YES";
                  
                    function pageLoad() {

                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                        if ($find("<%= rgGroupAdminRoles.ClientID%>") != null) {

                            if ($telerik.findElement($find("<%= rgGroupAdminRoles.ClientID %>").get_element(), "lnkGrpAdmRoleShwFiltr").innerHTML == "Hide Filter") {
                                $telerik.findElement($find("<%= rgGroupAdminRoles.ClientID %>").get_element(), "lnkGrpAdmRoleShwFiltr").click();
                            }
                        }
                    }

                    // Group Combobox starts

                    function rcbGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grpUniversity"] = "N";
                        args.get_context()["Corporate"] = "N";
                    }

                    function rcbGroup_OnClientSelectedIndexChanging(sender, args) {
                        if (args.get_item() != null) {
                            args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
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

                    function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                        document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = sender.get_value();
                        document.getElementById("<%= hfGroups.ClientID %>").value = sender.get_text();
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value > 0) {
                            BindGrpAdminRolesGrid();
                        }
                        else {
                            BindEmptyGrpAdminRoles();
                        }
                    }

                    function rcbGroup_OnClientDropDownClosed(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            $find("<%= rcbGroupNum.ClientID%>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").clearSelection();
                            $find("<%= rcbGroupNum.ClientID%>").clearItems();
                            document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                            BindEmptyGrpAdminRoles();
                        }
                    }

                    function rcbGroupNum_OnClientDropDownOpening(sender, args) {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            $find("<%= rcbGroupNum.ClientID%>").set_value("");
                            $find("<%= rcbGroupNum.ClientID%>").clearSelection();
                            $find("<%= rcbGroupNum.ClientID%>").clearItems();
                            document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                            BindEmptyGrpAdminRoles();
                        }
                    }


                    function BindEmptyGrpAdminRoles() {
                        var rgGroupAdminRoles = $find("<%= rgGroupAdminRoles.ClientID%>").get_masterTableView();
                        rgGroupAdminRoles.clearSelectedItems();
                        rgGroupAdminRoles.set_virtualItemCount(0);
                        rgGroupAdminRoles.set_dataSource(new Array());
                        rgGroupAdminRoles.dataBind();
                        rgGroupAdminRoles_OnGridCreated($find("<%= rgGroupAdminRoles.ClientID %>"), '');
                        return false;
                    }

                    function rgGroupAdminRoles_OnGridCreated(sender, args) {
                        var browserWinHeight;
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        if (sender.get_id() == "rgGroupAdminRoles") {
                            if ($find("<%= rgGroupAdminRoles.ClientID %>") != null) {
                                var rgGroupAdminRoles = $find("<%= rgGroupAdminRoles.ClientID %>");
                                var scrollArea = rgGroupAdminRoles.GridDataDiv;
                                var provdecidedHt = browserWinHeight - 148;
                                if (scrollArea != null) {
                                    var dataHeight = rgGroupAdminRoles.get_masterTableView().get_element().clientHeight;
                                    if (provdecidedHt > dataHeight) {
                                        scrollArea.style.height = dataHeight + 17 + "px";
                                        rgGroupAdminRoles.GridHeaderDiv.style.marginRight = "0px";
                                        rgGroupAdminRoles.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                    else {
                                        scrollArea.style.height = provdecidedHt + "px";
                                        rgGroupAdminRoles.GridHeaderDiv.style.marginRight = "17px";
                                        rgGroupAdminRoles.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                                    }
                                }
                            }
                        }
                    }

                    function lnkGrpAdmRoleShwFiltr_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                                alert("Please select a Group");
                                return false;
                            }
                            else {
                                $find("<%= rgGroupAdminRoles.ClientID%>").get_masterTableView().showFilterItem();
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgGroupAdminRoles.ClientID%>").get_element(), "lnkGrpAdmRoleClrFiltr").style.display = "";
                            }
                        }
                        else {
                            $find("<%= rgGroupAdminRoles.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgGroupAdminRoles.ClientID%>").get_element(), "lnkGrpAdmRoleClrFiltr").style.display = "none";
                            clearFilterGrpAdminRoles();
                        }
                        return false;
                    }

                    function lnkGrpAdmRoleClrFiltr_OnClientClick() {
                        clearFilterGrpAdminRoles();
                        return false;
                    }

                    function clearFilterGrpAdminRoles() {
                        var rgGroupAdminRoles = $find("<%= rgGroupAdminRoles.ClientID %>");
                        var filterRow = $telerik.$(rgGroupAdminRoles.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "role_code").value = "";
                        $telerik.findElement(filterRow[0], "role_name").value = "";
                        var rcbRolesActiveFlag = $telerik.findControl(filterRow[0], "rcbRolesActiveFlag");
                        if (rcbRolesActiveFlag.get_value() != "All")
                            rcbRolesActiveFlag.findItemByText("All").select();
                        rgGroupAdminRoles.get_masterTableView().get_filterExpressions().clear();
                        BindGrpAdminRolesGrid();
                        return false;
                    }

                    function imgRefresh_OnClientClick() {
                        if ($find("<%= rcbGroupNum.ClientID%>").get_value() == "") {
                            alert("Please select a Group");
                        }
                        else {
                            BindGrpAdminRolesGrid();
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                            args.set_cancel(true);
                        }
                    }

                    function CheckBox_OnKeyDown(sender, args) {
                        return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                    }


                    function BindGrpAdminRolesGrid() {
                        $find("<%= ralpSetupGroupAdminRoles.ClientID%>").show("<%= tblGrpAdminRoles.ClientID%>");
                        var masterTableView = $find("<%= rgGroupAdminRoles.ClientID %>").get_masterTableView();
                        PageMethods.GetGrpAdminRoles(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), document.getElementById("<%= hfSelectedGrpId.ClientID %>").value, GetGrpAdminRolesSuccess, GetGrpAdminRolesFailure);
                        return false;
                    }

                    function GetGrpAdminRolesSuccess(result) {
                        var rgGroupAdminRoles = $find("<%= rgGroupAdminRoles.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgGroupAdminRoles.set_dataSource(result);
                                rgGroupAdminRoles.set_virtualItemCount(result[0].RowsCount);
                                rgGroupAdminRoles.clearSelectedItems();
                                rgGroupAdminRoles.dataBind();
                            }
                            else {
                                BindEmptyGrpAdminRoles();
                                $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");
                            }
                        }
                        else {
                            BindEmptyGrpAdminRoles();
                            $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");

                        }
                        rgGroupAdminRoles_OnGridCreated($find("<%= rgGroupAdminRoles.ClientID %>"), '');
                        $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");
                        return false;
                    }

                    function GetGrpAdminRolesFailure(result) {
                        BindEmptyGrpAdminRoles();
                        $find("<%= ralpSetupGroupAdminRoles.ClientID %>").hide("<%= tblGrpAdminRoles.ClientID%>");
                        currentUpdatedControl = "";
                        alert(result.get_message());
                        return false;
                    }

                    function imgAddGroupAdminRoles_OnClientClick(sender, args) {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == 0) {
                            alert("Please select a Group");
                            return false;
                        }
                        $find("<%=rtbRoleCode.ClientID %>").set_value("");
                        $find("<%=rtbRoleName.ClientID %>").set_value("");
                        document.getElementById("<%= cbActiveFlag.ClientID%>").checked = true;
                        ValidatorEnable(document.getElementById("<%= rfvRoleCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRoleDescription.ClientID %>"), false);
                        var GrpNum = document.getElementById("<%= hfGroups.ClientID %>").value;
                        $find("<%= rwGrpAdmRole.ClientID %>").set_title("Add Admin Roles - " + GrpNum);
                        $find("<%= rwGrpAdmRole.ClientID %>").show();
                        return false;
                    }

                    function rgGroupAdminRoles_OnRowDataBound(sender, args) {
                        var active_flag = args.get_dataItem()["active_flag"];
                        var chkAdminRolesActiveFlag = args.get_item().findElement("chkAdminRolesActiveFlag");
                        if (chkAdminRolesActiveFlag != null) {
                            if (active_flag == "Y") {
                                chkAdminRolesActiveFlag.checked = true;
                            }
                            else {
                                chkAdminRolesActiveFlag.checked = false;
                            }
                        }
                    }

                    function rgGroupAdminRoles_OnCommand(sender, args) {
                        args.set_cancel(true);
                        var editedIndex = args.get_commandArgument();
                        ValidatorEnable(document.getElementById("<%= rfvRoleCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRoleDescription.ClientID %>"), false);
                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindGrpAdminRolesGrid();
                            args.set_cancel(true);
                        }
                        else if (args.get_commandName() == "Edit") {

                            document.getElementById("<%= hfGrpAdminRolesId.ClientID %>").value = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["grp_adm_role_id"];
                                var grpadminroleid = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["grp_adm_role_id"];
                                var role_code = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["role_code"];
                                var role_name = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["role_name"];
                                var activeFlag = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["active_flag"];
                                var GrpNum = document.getElementById("<%= hfGroups.ClientID %>").value;
                            if (activeFlag == "Y") {
                                    document.getElementById("<%= cbActiveFlag.ClientID %>").checked = true;
                                }
                                else {
                                    document.getElementById("<%= cbActiveFlag.ClientID %>").checked = false;
                                 }
                                $find("<%= rtbRoleCode.ClientID %>").set_value(role_code);
                                $find("<%= rtbRoleName.ClientID %>").set_value(role_name);
                                $find("<%= rwGrpAdmRole.ClientID %>").set_title("Edit Admin Roles - " + GrpNum);
                                $find("<%= rwGrpAdmRole.ClientID %>").show();
                            }
                            else if (args.get_commandName() == "Delete") {
                                var grpadminroleid = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["grp_adm_role_id"];
                                var rolecode = $find("rgGroupAdminRoles").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["role_code"];
                            if (confirm("Are you sure you want to delete the Group Admin Role - " + rolecode + "?")) {
                                $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");
                                mode = "DELETE";
                                PageMethods.MngGrpAdminRoles(mode, "", "", "", "", grpadminroleid, MngGrpAdminRolesSuccess, MngGrpAdminRolesFailure);
                                args.set_cancel(true);
                            }
                        }
                    }

                    function rbtnGrpAdminRolesSave_OnClientClicked(sender, args) {
                        var rtbRoleCode = $find("<%= rtbRoleCode.ClientID%>").get_value().toLocaleUpperCase().trim();
                        var rtbRoleName = $find("<%= rtbRoleName.ClientID%>").get_value().toLocaleUpperCase().trim();
                        var grpid = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                        var grpadminroleid = document.getElementById("<%= hfGrpAdminRolesId.ClientID %>").value;
                       
                        ValidatorEnable(document.getElementById("<%= rfvRoleCode.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvRoleDescription.ClientID %>"), true);
                        if (!Page_ClientValidate("vgGroupAdminRole")) {
                            args.set_cancel(true);
                        }
                        else {
                            var cbActiveFlag = (document.getElementById("<%= cbActiveFlag.ClientID%>").checked == true) ? "Y" : "N";
                            $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");
                            if (grpadminroleid == "") {
                                var mode = "INSERT";
                            }
                            else {
                                var mode = "UPDATE";
                            }
                            PageMethods.MngGrpAdminRoles(mode, rtbRoleCode, rtbRoleName, cbActiveFlag, grpid, grpadminroleid, MngGrpAdminRolesSuccess, MngGrpAdminRolesFailure);
                        }
                        return false;
                    }

                    function MngGrpAdminRolesSuccess(result) {
                        $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");
                        if (result.split("|")[0] == "SUCCESS") {
                            $find("<%= rwGrpAdmRole.ClientID%>").close();
                            document.getElementById("<%= hfGrpAdminRolesId.ClientID %>").value = "";
                            BindGrpAdminRolesGrid();
                        }
                        else {
                            alert(result);
                        }
                        return false;
                    }

                    function MngGrpAdminRolesFailure(result) {
                        $find("<%= ralpSetupGroupAdminRoles.ClientID%>").hide("<%= tblGrpAdminRoles.ClientID%>");
                        alert(result.get_message());
                        return false;
                    }

                    function rbtnGrpAdminRolesCancel_OnClientClicked(sender, args) {
                        $find("<%=rtbRoleCode.ClientID %>").set_value("");
                        $find("<%=rtbRoleName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpAdminRolesId.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvRoleCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRoleDescription.ClientID %>"), false);
                        $find("<%= rwGrpAdmRole.ClientID %>").close();
                    }

                    function rwGrpAdmRole_OnClientClose(sender, args) {
                        $find("<%=rtbRoleCode.ClientID %>").set_value("");
                        $find("<%=rtbRoleName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpAdminRolesId.ClientID %>").value = "";
                        ValidatorEnable(document.getElementById("<%= rfvRoleCode.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvRoleDescription.ClientID %>"), false);
                        $find("<%= rwGrpAdmRole.ClientID %>").close();
                    }


                </script>
            </telerik:RadScriptBlock>
            <table id="tblGrpAdminRoles" runat="server" width="100%">
                <tr>
                    <td>
                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num:"></asp:Label>
                        <telerik:RadComboBox ID="rcbGroupNum" runat="server" Width="200px" DropDownWidth="400px" OnClientKeyPressing="OnClientKeyPressing"
                            OnClientSelectedIndexChanging="rcbGroup_OnClientSelectedIndexChanging" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                            OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientDropDownOpening="rcbGroupNum_OnClientDropDownOpening"
                            OnClientItemsRequested="OnClientItemsRequested" EnableTextSelection="true" TabIndex="1" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged"
                            AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true" MarkFirstMatch="true"
                            Filter="StartsWith">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                            </asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                                    <table >
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            #= Text #
                                        </td>
                                        <td align="left">
                                            #= Attributes.name #     
                                        </td>
                                    </tr>
                                </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                        <asp:Label ID="lblGroupMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                           
                    </td>
                    <td>
                      
                    </td>
                    <td></td>
                </tr>
                <tr>
                    <td></td>
                </tr>
                <tr>
                    <td>
                        <table id="tblGroupAdminRoles" runat="server" style="table-layout: fixed;">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgGroupAdminRoles" runat="server" AutoGenerateColumns="false" AllowPaging="true" AllowSorting="true"
                                        AllowFilteringByColumn="true" HeaderStyle-Font-Bold="true" PagerStyle-AlwaysVisible="true" Width="98%"  PageSize="50" GridLines="None">
                                           <ClientSettings>
                                            <Selecting AllowRowSelect="true" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            <ClientEvents OnGridCreated="rgGroupAdminRoles_OnGridCreated" OnCommand="rgGroupAdminRoles_OnCommand" OnRowDataBound="rgGroupAdminRoles_OnRowDataBound" />
                                        </ClientSettings>
                                        <MasterTableView AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top">
                                            <NoRecordsTemplate>
                                                <div style="text-align: center">
                                                    No records to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemTemplate>
                                                <table id="tblMenuDetails" runat="server" width="100%">
                                                    <tr>
                                                        <td style="white-space: nowrap; width: 20px; vertical-align: text-top">
                                                            <asp:ImageButton ID="imgAddGroupAdminRoles" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                OnClientClick=" return imgAddGroupAdminRoles_OnClientClick(this);" ToolTip="Add Group Admin Roles" />
                                                        </td>
                                                        <td style="white-space: nowrap;">
                                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddGroupAdminRoles_OnClientClick(this);"
                                                                Text="Add Group Admin Roles" SkinID="NoBold"></asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                                            <asp:LinkButton ID="lnkGrpAdmRoleClrFiltr" runat="server" Text="Clear Filter"
                                                                OnClientClick="return lnkGrpAdmRoleClrFiltr_OnClientClick(this)"
                                                                CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                            <asp:LinkButton ID="lnkGrpAdmRoleShwFiltr" runat="server" Text="Hide Filter"
                                                                OnClientClick="return lnkGrpAdmRoleShwFiltr_OnClientClick(this);">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td align="right" width="20px" style="white-space: nowrap;">
                                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgRefresh_OnClientClick (this)" />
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
                                                <telerik:GridBoundColumn DataField="role_code" SortExpression="role_code"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="90%" AutoPostBackOnFilter="true"
                                                    UniqueName="role_code" HeaderText="Role Code">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridBoundColumn DataField="role_name" SortExpression="role_name"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="90%" AutoPostBackOnFilter="true"
                                                    UniqueName="role_name" HeaderText="Role Name">
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="190px" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                </telerik:GridBoundColumn>
                                                <telerik:GridTemplateColumn DataField="active_flag" SortExpression="active_flag"
                                                    CurrentFilterFunction="StartsWith" FilterControlWidth="10%" AutoPostBackOnFilter="true"
                                                    UniqueName="active_flag" HeaderText="Active Flag">
                                                    <ItemTemplate>
                                                        <asp:CheckBox ID="chkAdminRolesActiveFlag" runat="server" Enabled="false" />
                                                    </ItemTemplate>
                                                     <FilterTemplate>
                                                        <telerik:RadComboBox ID="rcbRolesActiveFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("active_flag").CurrentFilterValue %>'
                                                            Width="100%" OnClientSelectedIndexChanged="rcbRolesActiveFlag_OnClientSelectedIndexChanged"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                        <telerik:RadScriptBlock ID="rsbRolesActiveFlag" runat="server">
                                                            <script type="text/javascript">
                                                                function rcbRolesActiveFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                    if (args.get_item().get_value() == "All")
                                                                        tableView.filter("active_flag", args.get_item().get_value(), "NoFilter");
                                                                    else
                                                                        tableView.filter("active_flag", args.get_item().get_value(), "EqualTo");
                                                                }
                                                            </script>
                                                        </telerik:RadScriptBlock>
                                                    </FilterTemplate>
                                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="top" Wrap="true" Width="100px" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" UniqueName="Delete" CommandName="Delete">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                </td>
                            </tr>
                        </table>
                        <asp:HiddenField ID="hfSelectedGrpId" runat="server" />
                    </td>
                </tr>
            </table>
            <table id="tblGrpAdmRolecWind" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwGrpAdmRole" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="450px" Height="275px" OnClientClose="rwGrpAdmRole_OnClientClose" Style="justify-content: center; display: flex">
                            <ContentTemplate>
                                <table width="100%" style="padding-left: 1%; margin-top: 2%;">
                                    <tr>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 10%">
                                            <asp:Label ID="lblRoleCode" runat="server" Text="Role Code:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                            <telerik:RadTextBox ID="rtbRoleCode" runat="server" TabIndex="1" Style="text-transform: uppercase"
                                                MaxLength="10" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManRoleCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRoleCode" runat="server" ControlToValidate="rtbRoleCode"
                                                Display="Dynamic" ErrorMessage="Please enter Role Code" ForeColor="Red" ValidationGroup="vgGroupAdminRole"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 10%">
                                            <asp:Label ID="lblRoleName" runat="server" Text="Role Name:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                            <telerik:RadTextBox ID="rtbRoleName" runat="server" TabIndex="2" Style="text-transform: uppercase"
                                                MaxLength="60" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManRoleName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRoleDescription" runat="server" ControlToValidate="rtbRoleName"
                                                Display="Dynamic" ErrorMessage="Please enter Role Name" ForeColor="Red" ValidationGroup="vgGroupAdminRole"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%; padding-left: 10%">
                                            <asp:Label ID="lblActiveFlag" runat="server" Text="Active Flag:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="padding-top: 1%; padding-bottom: 1%">
                                           <asp:CheckBox ID="cbActiveFlag" runat="server" Width="8%" TabIndex="5" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                    </tr>
                                </table>
                                <table width="70%" style="margin-left: 13%; margin-top: 2%">
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rbtnGrpAdminRolesSave" runat="server" Text="Save" TabIndex="16" ValidationGroup="vgGroupAdminRole"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbtnGrpAdminRolesSave_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbtnGrpAdminRolesCancel" runat="server" TabIndex="17" Text="Cancel"
                                                Width="100px" OnClientClicked="rbtnGrpAdminRolesCancel_OnClientClicked" AutoPostBack="false"
                                                CausesValidation="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <asp:HiddenField ID="hfGroups" runat="server" />
                        <asp:HiddenField ID="hfGrpAdminRolesId" runat="server" />
                    </td>
                </tr>
            </table>          
        </div>
    </form>
</body>
</html>







