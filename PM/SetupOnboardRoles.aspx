<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupOnboardRoles.aspx.vb"
    Inherits="PM_SetupOnboardRoles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmRoles" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmRoles" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpRoles" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbRoles" runat="server">
                <script type="text/javascript" language="javascript">
                    var mode;
                  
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
                        $find("<%= rgRoles.ClientID %>").get_masterTableView().hideFilterItem();
                        $telerik.findElement($find("<%= rgRoles.ClientID %>").get_element(), "lnkRolesClearFilter").style.display = "none";
                        BindRoles();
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

                    function BindRoles() {
                        $find("<%= ralpRoles.ClientID  %>").show("<%= tblRoles.ClientID %>");
                        var rgRoles = $find("<%= rgRoles.ClientID %>").get_masterTableView();
                        PageMethods.GetRoles(rgRoles.get_currentPageIndex().toString(), rgRoles.get_pageSize().toString(), rgRoles.get_sortExpressions().toString(), rgRoles.get_filterExpressions().toList(), GetRolesSuccess, GetRolesFailure);
                        return false;
                    }

                    function GetRolesSuccess(result) {
                        var rgRoles = $find("<%= rgRoles.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgRoles.set_virtualItemCount(result[0].RowCount);
                                rgRoles.set_dataSource(result);
                                rgRoles.clearSelectedItems();
                                rgRoles.dataBind();
                                rgRoles_OnGridCreated($find("<%= rgRoles.ClientID %>"), '');
                                if (rgRoles.get_selectedItems().length == 0)
                                    rgRoles.selectItem(rgRoles.get_dataItems()[0].get_element());
                                document.getElementById("<%= hfRoleId.ClientID %>").value = "";
                            }
                            else {
                                $find("<%= ralpRoles.ClientID %>").hide("<%= tblRoles.ClientID %>");
                                alert(result[0].ErrMsg);
                            }
                        }
                        else {
                            BindEmptyRoles();
                            $find("<%= ralpRoles.ClientID %>").hide("<%= tblRoles.ClientID %>");
                            return false;
                        }
                        $find("<%= ralpRoles.ClientID %>").hide("<%= tblRoles.ClientID %>");
                    }

                    function GetRolesFailure(result) {
                        $find("<%= ralpRoles.ClientID %>").hide("<%= tblRoles.ClientID %>");
                        alert(result.get_message());
                    }

                    function BindEmptyRoles() {
                        var rgRoles = $find("<%= rgRoles.ClientID %>").get_masterTableView();
                        rgRoles.set_virtualItemCount(0);
                        rgRoles.set_dataSource(new Array());
                        rgRoles.dataBind();
                        rgRoles_OnGridCreated($find("<%= rgRoles.ClientID%>"), '');
                        $find("<%= ralpRoles.ClientID%>").hide("<%= tblRoles.ClientID%>");
                    }

                    function rgRoles_OnGridCreated(sender, args) {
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

                        if ($telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesShowFilter").innerHTML == "Show Filter") {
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

                    function rgRoles_OnCommand(sender, args) {
                        args.set_cancel(true);
                        if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                            BindRoles();
                            return false;
                        }
                        if (args.get_commandName() == "Edit") {
                            mode = "UPDATE";
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfRoleId.ClientID %>").value = $find("<%= rgRoles.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["wf_role_id"];
                            $find("<%= rtbRoleName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role_name"));
                            $find("<%= rtbRoleDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role_description"));
                            $find("<%= rwRoles.ClientID %>").set_title("Edit Role: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role_name"));
                            $find("<%= rtbRoleName.ClientID %>")._textBoxElement.readOnly = true;
                            $find("<%= rwRoles.ClientID %>").show();
                            $find("<%= rwRoles.ClientID %>").set_height(document.getElementById("<%= tblRolesGrid.ClientID %>").clientHeight + 60);
                            $find("<%= rtbRoleDesc.ClientID %>").focus();
                        }
                        if (args.get_commandName() == "Delete") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            var rtbRoleName = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("role_name");
                            var RoleID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_role_id");
                            mode = "DELETE";
                            if (confirm("Are you sure you want to delete the Role - " + rtbRoleName + "?")) {
                                $find("<%= ralpRoles.ClientID%>").show("<%= tblRolesGrid.ClientID%>");
                                PageMethods.RolesSave(mode, "", "", RoleID, RolesSaveSuccess, RolesSaveFailure);
                            }
                        }
                    }

                    function rgRoles_OnRowDataBound(sender, args) {
                        if (document.getElementById("<%= hfRoleId.ClientID %>").value == args.get_item().get_dataItem().wf_role_id)
                            sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                    function imgAddNewRoles_OnClientClick(sender, args) {
                        var rfvRolesCode = document.getElementById($find("<%= rtbRoleName.ClientID%>").get_id().replace("rtbRoleName", "rfvRolesCode"));
                        var rfvRolesDesc = document.getElementById($find("<%= rtbRoleDesc.ClientID%>").get_id().replace("rtbRoleDesc", "rfvRolesDesc"));
                        $find("<%= rtbRoleName.ClientID %>")._textBoxElement.readOnly = false;
                        ValidatorEnable(rfvRolesCode, false);
                        ValidatorEnable(rfvRolesDesc, false);
                        $find("<%= rwRoles.ClientID %>").show();
                        $find("<%= rwRoles.ClientID %>").set_title("Add Role");
                        $find("<%= rwRoles.ClientID %>").set_height(document.getElementById("<%= tblRolesGrid.ClientID %>").clientHeight + 60);
                        $find("<%= rtbRoleName.ClientID %>").focus();
                        mode = "INSERT";
                        return false;
                    }

                    function lnkRolesShowFilter_OnClientClick(sender, args) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgRoles.ClientID%>").get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesClearFilter").style.display = "";
                        }
                        else {
                            $find("<%= rgRoles.ClientID%>").get_masterTableView().hideFilterItem();
                            sender.innerHTML = "Show Filter";
                            $telerik.findElement($find("<%= rgRoles.ClientID%>").get_element(), "lnkRolesClearFilter").style.display = "none";
                            ClearRoles();
                        }
                        return false;
                    }

                    function lnkRolesClearFilter_OnClientClick(sender, args) {
                        ClearRoles();
                        return false;
                    }

                    function ClearRoles() {
                        var rgRoles = $find("<%= rgRoles.ClientID%>");
                        var filterRow = $telerik.$(rgRoles.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "role_name").value = "";
                        $telerik.findElement(filterRow[0], "role_description").value = "";
                        rgRoles.get_masterTableView().get_filterExpressions().clear();
                        BindRoles();
                    }

                    function imgRolesRefresh_OnClientClick(sender, args) {
                        BindRoles();
                        return false;
                    }

                    function rwRoles_OnClientClose(sender, args) {
                        mode = "";
                        $find("<%= rtbRoleName.ClientID %>").set_value("");
                        $find("<%= rtbRoleDesc.ClientID %>").set_value("");
                        return false;
                    }

                    function rbRolesCancel_OnClientClicked(sender, args) {
                        document.getElementById("<%= hfRoleId.ClientID %>").value = "";
                        $find("<%= rwRoles.ClientID %>").close();
                    }

                    function rbRolesSave_OnClientClicked(sender, args) {
                        var Wf_role_id = "";
                        var rfvRolesCode = document.getElementById($find("<%= rtbRoleName.ClientID%>").get_id().replace("rtbRoleName", "rfvRolesCode"));
                        var rfvRolesDesc = document.getElementById($find("<%= rtbRoleDesc.ClientID%>").get_id().replace("rtbRoleDesc", "rfvRolesDesc"));
                        if ($find("<%= rtbRoleName.ClientID %>").get_value() == "" || $find("<%= rtbRoleDesc.ClientID %>").get_value() == "") {
                            ValidatorEnable(rfvRolesCode, true);
                            ValidatorEnable(rfvRolesDesc, true);
                            return false;
                        }
                        else {
                            ValidatorEnable(rfvRolesCode, false);
                            ValidatorEnable(rfvRolesDesc, false);
                            $find("<%= ralpRoles.ClientID%>").show("<%= tblRolesGrid.ClientID%>");
                            if (mode != "INSERT") {
                                Wf_role_id = $find("<%=rgRoles.ClientID %>").get_masterTableView().get_selectedItems(0)[0].get_dataItem().wf_role_id;
                            }
                            PageMethods.RolesSave(mode, $find("<%= rtbRoleName.ClientID %>").get_value().trim(), $find("<%= rtbRoleDesc.ClientID %>").get_value().trim(), Wf_role_id, RolesSaveSuccess, RolesSaveFailure);
                        }
                    }

                    function RolesSaveSuccess(result) {
                        if (result.split("|")[0] == "SUCCESS") {

                            $find("<%= ralpRoles.ClientID%>").hide("<%= tblRolesGrid.ClientID%>");
                            if (mode != "DELETE")
                                document.getElementById("<%= hfRoleId.ClientID %>").value = result.split("|")[1];
                            else
                                document.getElementById("<%= hfRoleId.ClientID %>").value = "";

                            $find("<%= rwRoles.ClientID %>").close();
                            BindRoles();
                        }
                        else {
                            if (result.split("|")[1] == "CANNOT_INSERT_ROLE") {
                                alert(" Cannot Insert Role ACCOUNT_MANAGER. ");
                            }
                            if (result.split("|")[1] == "ROLE_EXISTS") {
                                alert(" Role Name already exists. ");
                            }
                            else if (result.split("|")[1] == "CANNOT_DELETE_ROLE") {
                                alert("Role Name cannot be deleted since it is assigned. ");
                            }

                            $find("<%= rtbRoleName.ClientID %>").focus();
                            $find("<%= ralpRoles.ClientID%>").hide("<%= tblRolesGrid.ClientID%>");
                            return false;
                        }
                    }

                    function RolesSaveFailure(result) {
                        $find("<%= ralpRoles.ClientID%>").hide("<%= tblRolesGrid.ClientID%>");
                        $find("<%= rwRoles.ClientID %>").close();
                        alert(result.get_message());
                    }

                </script>
            </telerik:RadScriptBlock>
            <table id="tblRoles" runat="server">
                <tr>
                    <td valign="top">
                        <telerik:RadGrid ID="rgRoles" runat="server" AutoGenerateColumns="false" AllowSorting="true"
                            AllowFilteringByColumn="true" PageSize="50" AllowPaging="true" GridLines="None" Width="700px" PagerStyle-AlwaysVisible="true">
                            <ClientSettings>
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <Selecting AllowRowSelect="true" />
                                <ClientEvents OnGridCreated="rgRoles_OnGridCreated" OnCommand="rgRoles_OnCommand"
                                    OnRowDataBound="rgRoles_OnRowDataBound" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="false" AllowSorting="true" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                ClientDataKeyNames="role_name,role_description,wf_role_id">
                                <NoRecordsTemplate>
                                    No records to display
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblCmdItmRoles" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px" valign="top">
                                                <asp:ImageButton ID="imgAddNewRoles" runat="server" ToolTip="Add Role" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick="return imgAddNewRoles_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap" valign="top">
                                                <asp:LinkButton ID="lnkAddNewRoles" runat="server" Text="Add Role" OnClientClick="return imgAddNewRoles_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px" valign="top">
                                                <asp:LinkButton ID="lnkRolesClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkRolesClearFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px" valign="top">
                                                <asp:LinkButton ID="lnkRolesShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkRolesShowFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap" valign="top">
                                                <asp:ImageButton ID="imgRolesRefresh" runat="server" ToolTip="Refresh" ImageUrl="~/Picture/Refresh.png"
                                                    OnClientClick="return imgRolesRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AddEditCmdClmn">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn DataField="role_name" FilterControlAltText="Filter role_name column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Role Name"
                                        SortExpression="role_name" UniqueName="role_name" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="role_description" FilterControlAltText="Filter role_description column"
                                        FilterControlWidth="75%" CurrentFilterFunction="StartsWith" AllowSorting="true" HeaderText="Description"
                                        SortExpression="role_description" UniqueName="role_description" AutoPostBackOnFilter="true">
                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" VerticalAlign="top"
                                            Wrap="False" />
                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="True" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                        UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:HiddenField ID="hfRoleId" runat="server" />
                    </td>
                </tr>
            </table>
            <telerik:RadWindow ID="rwRoles" runat="server" Modal="true" VisibleStatusbar="false"
                Behaviors="move,Close" Width="640px" KeepInScreenBounds="true" OnClientClose="rwRoles_OnClientClose">
                <ContentTemplate>
                    <table id="tblRolesGrid" runat="server">
                        <tr>
                            <td valign="top" style="width: 80px">
                                <asp:Label ID="lblCode" runat="server" Text="Role Name: ">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 160px">
                                <telerik:RadTextBox ID="rtbRoleName" runat="server" Width="150px" Style="text-transform: uppercase"
                                    TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    MaxLength="20">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                            <asp:RequiredFieldValidator ID="rfvRolesCode" runat="server" Display="Dynamic" ControlToValidate="rtbRoleName"
                                ErrorMessage="Please enter Role Name" ForeColor="Red" ValidationGroup="vgRoles"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 70px">
                                <asp:Label ID="lblDesc" runat="server" Text="Description: " Width="70px">
                                </asp:Label>
                            </td>
                            <td valign="top" style="width: 260px">
                                <telerik:RadTextBox ID="rtbRoleDesc" runat="server" Width="250px" Style="text-transform: uppercase" 
                                    TabIndex="2"  ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="60">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblMandDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                </br>
                            <asp:RequiredFieldValidator ID="rfvRolesDesc" runat="server" Display="Dynamic" ControlToValidate="rtbRoleDesc"
                                ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgRoles"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="4" align="center" valign="top">
                                <telerik:RadButton ID="rbRolesSave" runat="server" Text="Save" ValidationGroup="vgRoles"
                                    text-align="center" AutoPostBack="false" TabIndex="3" ToolTip="Save" Width="70px"
                                    OnClientClicked="rbRolesSave_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbRolesCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                    Width="70px" text-align="center" ToolTip="Cancel" TabIndex="4" OnClientClicked="rbRolesCancel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </div>
    </form>
</body>
</html>
