<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UsersObjectLst.aspx.vb" Inherits="Admin_UsersObjectLst" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head id="UsersObjectList" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>

<body>
    <form id="frmUsersObjLst" runat="server">

        <telerik:RadAjaxLoadingPanel ID="ralpUsersObjLst" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmUsersObjLst" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramUsersObjLst" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUsersObjList">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUsersObjList" LoadingPanelID="ralpUsersObjLst" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUsersObjLst" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    BindrgUsersObjLst();
                    if ($find("<%= rgUsersObjLst.ClientID %>") != null) {
                        if ($telerik.findElement($find("<%= rgUsersObjLst.ClientID %>").get_element(), "lnkUserShowHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgUsersObjLst.ClientID %>").get_element(), "lnkUserShowHideFilter").click();
                        }
                    }
                }

                function rgUsersObjLst_OnGridCreated(sender, args) {
                    var browserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = $find("<%= rgUsersObjLst.ClientID %>").GridDataDiv;
                    var Height = browserWinHeight - 120;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgUsersObjLst.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (Height > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgUsersObjLst.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgUsersObjLst.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = Height + "px";
                            $find("<%= rgUsersObjLst.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgUsersObjLst.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                window.onresize = function () {
                    rgUsersObjLst_OnGridCreated($find("<%= rgUsersObjLst.ClientID %>"), '');
                }


                function rgUsersObjLst_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Sort" || (args.get_commandName() == "Filter" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page")) {
                        BindrgUsersObjLst();
                        args.set_cancel(true);
                    }
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var ObjName = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("obj_name");
                        var ObjType = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("obj_type");
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var ECS_OBJ_LIST_ID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ecs_obj_list_id");
                        if (confirm(" Are you sure you want to delete the Object  Name - " + ObjName + " (" + ObjType + ")" + "?")) {
                            PageMethods.UserInsertDel("DELETE", ECS_OBJ_LIST_ID, "", "", "", "", "", GetUsrObjLstSaveSuccess, GetGetUsrObjLstSaveFailure);
                        }
                    }
                    return false;
                }

                function rgUsersObjLst_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%=hfUsersObjLstID.ClientID%>").value == args.get_dataItem()["ecs_obj_list_id"]) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        document.getElementById("<%=hfUsersObjLstID.ClientID%>").value = "";
                    }
                    return false;
                }

                function AddUsersObjLst_OnclientClick(sender) {
                    var masterTableView = $find("<%=rgUsersObjLst.ClientID %>").get_masterTableView();
                    document.getElementById("rwUsersObjLst_C_rtbObjType").value = "";
                    document.getElementById("rwUsersObjLst_C_rtbObjName").value = "";
                    document.getElementById("rwUsersObjLst_C_rdpEffDate_dateInput").value = "";
                    document.getElementById("rwUsersObjLst_C_rdpTermDate_dateInput").value = "";
                    document.getElementById("rwUsersObjLst_C_rtbComments").value = "";
                    ValidatorEnable(document.getElementById("<%= rfvObjType.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvObjName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                    
                    $find("<%= rwUsersObjLst.ClientID %>").show();
                    document.getElementById("rwUsersObjLst_C_rtbObjType").focus();
                    return false;
                }

                function lnkUserClearFilter_OnClientClick(Sender) {
                    clearFilter();
                    return false;
                }

                //for clear filter
                function clearFilter() {
                    var rgUsersObjLst = $find("<%=rgUsersObjLst.ClientID %>");
                    var filterRow = $telerik.$(rgUsersObjLst.get_element()).find(".rgFilterRow");
                    var objName = $telerik.findElement(filterRow[0], "obj_name");
                    var objType = $telerik.findElement(filterRow[0], "obj_type");
                    var effDate = $telerik.findElement(filterRow[0], "effective_date");
                    var termDate = $telerik.findElement(filterRow[0], "termination_date");
                    var comments = $telerik.findElement(filterRow[0], "comments");
                    rgUsersObjLst.get_masterTableView().get_filterExpressions().clear();
                    if (objName.value != "" || objType.value != "" || effDate.value != "" || termDate.value != "" || comments.value != "") {
                        BindrgUsersObjLst()
                    }
                    objName.value = "";
                    objType.value = "";
                    effDate.value = "";
                    termDate.value = "";
                    comments.value = "";
                    return false;
                }

                function lnkUserShowHideFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        $find("<%= rgUsersObjLst.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgUsersObjLst.ClientID%>").get_element(), "lnkUserClearFilter").style.display = "";
                    }
                    else {
                        $find("<%=rgUsersObjLst.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%=rgUsersObjLst.ClientID%>").get_element(), "lnkUserClearFilter").style.display = "none";
                        clearFilter();
                    }
                    return false;
                }

                function imgRefresh_OnClientClick(sender, args) {
                    BindrgUsersObjLst();
                    return false;
                }

                function BindrgUsersObjLst() {
                    $find("<%=ralpUsersObjLst.ClientID %>").show("<%=tblUsersObjLst.ClientID %>");
                    var rgUsrObjLst = $find("<%=rgUsersObjLst.ClientID %>").get_masterTableView();
                    PageMethods.GetUserList(rgUsrObjLst.get_currentPageIndex(), rgUsrObjLst.get_pageSize(), rgUsrObjLst.get_sortExpressions().toString(), rgUsrObjLst.get_filterExpressions().toList(), GetUsrObjLstSuccess, GetUsrObjLstSaveFailure);
                    return false;
                }

                function rbSaveCaption_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvObjType.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvObjName.ClientID %>"), true);
                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), true);
                   
                    if (!Page_ClientValidate("vgUsersObjLst")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%=ralpUsersObjLst.ClientID %>").show("<%=rwUsersObjLst.ClientID %>");
                        var objType = $find("<%=rtbObjType.ClientID %>").get_value();
                        var objName = $find("<%=rtbObjName.ClientID %>").get_value();
                        var effDate = document.getElementById("rwUsersObjLst_C_rdpEffDate_dateInput").value;
                        var termDate = document.getElementById("rwUsersObjLst_C_rdpTermDate_dateInput").value;
                        var comments = $find("<%=rtbComments.ClientID %>").get_value();
                        PageMethods.UserInsertDel("INSERT", 0, objType, objName, effDate, termDate, comments, GetUsrObjLstSaveSuccess, GetGetUsrObjLstSaveFailure);
                    }
                }

                //success event for save
                function GetUsrObjLstSaveSuccess(result) {
                    $find("<%=ralpUsersObjLst.ClientID %>").hide("<%=rwUsersObjLst.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwUsersObjLst.ClientID%>").close();
                        BindrgUsersObjLst();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                //failure event for save
                function GetGetUsrObjLstSaveFailure(result) {
                    $find("<%=ralpUsersObjLst.ClientID %>").hide("<%=rwUsersObjLst.ClientID %>");
                    alert(result.get_message());
                }

                function rbCancelCaption_OnClientClicked(sender, args) {
                    $find("<%=rwUsersObjLst.ClientID %>").close();
                    return false;
                }

                function GetUsrObjLstSuccess(result) {
                    var rgUsersObjLst = $find("<%=rgUsersObjLst.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgUsersObjLst.set_virtualItemCount(result[0].RowCount);
                            rgUsersObjLst.set_dataSource(result);
                            rgUsersObjLst.clearSelectedItems();
                            rgUsersObjLst.dataBind();
                            rgUsersObjLst_OnGridCreated($find("<%= rgUsersObjLst.ClientID%>"), '');
                            $find("<%=ralpUsersObjLst.ClientID %>").hide("<%=tblUsersObjLst.ClientID %>");
                            if (rgUsersObjLst.get_selectedItems().length == 0) {
                                rgUsersObjLst.selectItem(rgUsersObjLst.get_dataItems()[0].get_element());
                            }
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyrgUsersObjLstUpdate();

                    }
                    $find("<%=ralpUsersObjLst.ClientID %>").hide("<%=tblUsersObjLst.ClientID %>");
                    return false;
                }
                function GetUsrObjLstSaveFailure() {

                    $find('<%= ralpUsersObjLst.ClientID %>').hide('<%= tblEdit.ClientID %>');
                    alert(result.get_message());
                }

                function EmptyrgUsersObjLstUpdate() {
                    var rgUsersObjList = $find("<%= rgUsersObjLst.ClientID %>").get_masterTableView();
                    rgUsersObjList.clearSelectedItems();
                    rgUsersObjList.set_virtualItemCount(0);
                    rgUsersObjList.set_dataSource(new Array());
                    rgUsersObjList.dataBind();
                    rgUsersObjLst_OnGridCreated($find("<%= rgUsersObjLst.ClientID %>"), '');
                    return false;
                }

                function rwUsersObjLst_OnClientClose() {
                    $find("<%=rtbObjType.ClientID %>").set_value("");
                    $find("<%=rtbObjName.ClientID %>").set_value("");
                    $find("<%=rdpEffDate.ClientID %>").set_selectedDate(null);
                    $find("<%=rdpTermDate.ClientID %>").set_selectedDate(null);
                    $find("<%=rtbComments.ClientID %>").set_value("");
                    ValidatorEnable(document.getElementById("<%= rfvObjType.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvObjName.ClientID %>"), false);
                    ValidatorEnable(document.getElementById("<%= rfvEffDate.ClientID %>"), false);
                   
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


            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblUsersObjLst" runat="server">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfUsersObjLstID" runat="server" />
                        <telerik:RadGrid ID="rgUsersObjLst" runat="server" AllowFilteringByColumn="true" AllowPaging="true" PageSize="10"
                            AllowSorting="true" AutoGenerateColumns="false" Width="800px" onkeydown="PreventBackSpaceTemp(this, event);"
                            PagerStyle-AlwaysVisible="true">
                            <ClientSettings>
                                <ClientEvents OnGridCreated="rgUsersObjLst_OnGridCreated" OnCommand="rgUsersObjLst_OnCommand"
                                    OnRowDataBound="rgUsersObjLst_OnRowDataBound" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                                <Selecting AllowRowSelect="true" />
                            </ClientSettings>
                            <ValidationSettings ValidationGroup="vgUsersObjLst" />
                            <MasterTableView AllowSorting="true" AutoGenerateColumns="false" CommandItemDisplay="Top"
                                AllowMultiColumnSorting="true" ClientDataKeyNames="obj_type,obj_name,effective_date,termination_date,comments,ecs_obj_list_id">
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px; margin-top: 11px;">
                                                <asp:ImageButton ID="imgAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" SkinID="noBold" ToolTip="Add Object"
                                                    OnClientClick="return AddUsersObjLst_OnclientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddAppVersionUpdate" runat="server" CommandName="InitInsert"
                                                    Text="Add Object" ToolTip="Add Object" SkinID="NoBold" OnClientClick="return AddUsersObjLst_OnclientClick(this);" Style="margin-top: -2px; display: flex;"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 10px; vertical-align: top">
                                                <asp:LinkButton ID="lnkUserClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkUserClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 58px; vertical-align: top">
                                                <asp:LinkButton ID="lnkUserShowHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkUserShowHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    ToolTip="Refresh" OnClientClick="imgRefresh_OnClientClick" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <NoRecordsTemplate>
                                    <div style="text-align: center">
                                        No Records to Display.
                                    </div>
                                </NoRecordsTemplate>
                                <Columns>
                                    <telerik:GridBoundColumn DataField="ecs_obj_list_id" FilterControlAltText="Filter ecs_obj_list_id column"
                                        HeaderText="Obj Id" UniqueName="ecs_obj_list_id" SortExpression="ecs_obj_list_id" FilterControlWidth="60%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" Visible="false">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="155px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="155px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="obj_type" FilterControlAltText="Filter obj_type column"
                                        HeaderText="Obj Type" UniqueName="obj_type" SortExpression="obj_type" FilterControlWidth="60%"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="125px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="125px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="obj_name" FilterControlAltText="Filter obj_name column"
                                        HeaderText="Obj Name" UniqueName="obj_name" SortExpression="obj_name"
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="190px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="190px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date column"
                                        HeaderText="Eff Date" UniqueName="effective_date" SortExpression="effective_date" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date column"
                                        HeaderText="Term Date" UniqueName="termination_date" SortExpression="termination_date" DataFormatString="{0:MM-dd-yyyy}"
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="comments" FilterControlAltText="Filter comments column"
                                        HeaderText="Comments" UniqueName="comments" SortExpression="comments"
                                        FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                            Width="120px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="120px" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Width="30px" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>


            <table id="tblEdit" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwUsersObjLst" runat="server" Modal="true" VisibleOnPageLoad="false"
                            Behaviors="Move,Close" Width="650px" Height="240px" KeepInScreenBounds="true" Title="Add Object"
                            VisibleStatusbar="false" OnClientClose="rwUsersObjLst_OnClientClose">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td valign="top">
                                                        <asp:Label ID="lblObjType" runat="server" Text="Object Type" Width="100px"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbObjType" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="1" Style="text-transform: uppercase; width: 550px">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblObjTypeVal" runat="server" ForeColor="Red" Text="*">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvObjType" runat="server" Display="Dynamic" ErrorMessage="Please enter Obj Type"
                                                            ForeColor="red" ValidationGroup="vgUsersObjLst" ControlToValidate="rtbObjType">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="padding-left: 8px">
                                                        <asp:Label ID="lblObjName" runat="server" Text="Object Name"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-left: 3px">
                                                        <telerik:RadTextBox ID="rtbObjName" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            onkeydown="PreventBackSpaceTemp(this, event);" TabIndex="2" Style="text-transform: uppercase; width: 550px">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblObjNameVal" runat="server" ForeColor="Red" Text="*">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvObjName" runat="server" Display="Dynamic" ErrorMessage="Please enter Obj Name"
                                                            ForeColor="red" ValidationGroup="vgUsersObjLst" ControlToValidate="rtbObjName">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>

                                                <tr>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Effective Date" Width="100px"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px">

                                                        <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px" AutoPostBack="false" TabIndex="3"
                                                            MinDate="01-01-1000" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadDatePicker>

                                                        <asp:Label ID="lblEffDateVal" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" Display="Dynamic"
                                                            ErrorMessage="Please enter Effective Date" ForeColor="red" ValidationGroup="vgUsersObjLst"
                                                            ControlToValidate="rdpEffDate">
                                                        </asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px; padding-left: 8px;">
                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date" Width="100px"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px; padding-left: 3px">
                                                        <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" AutoPostBack="false" TabIndex="4"
                                                            MinDate="01-01-1000" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </telerik:RadDatePicker>
                                                    </td>
                                                </tr>

                                                <tr>
                                                    <td valign="top" style="padding-top: 5px">
                                                        <asp:Label ID="lblComments" runat="server" Text="Comments" Width="100px"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="padding-top: 5px" colspan="3">
                                                        <telerik:RadTextBox ID="rtbComments" runat="server" TabIndex="5" onkeydown="PreventBackSpaceTemp(this, event);"
                                                            Style="text-transform: uppercase;" ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine" Rows="2"
                                                            Width="450px">
                                                        </telerik:RadTextBox>
                                                        
                                                    </td>
                                                </tr>
                                            </table>
                                            <table width="100%">
                                                <tr align="center">
                                                    <td style="padding-top: 10px; padding-left: 50px;">
                                                        <telerik:RadButton ID="rbSaveCaption" runat="server" Text="Save" AutoPostBack="false"
                                                            TabIndex="6" CausesValidation="true" ValidationGroup="vgUsersObjLst" ToolTip="Save" OnClientClicking="rbSaveCaption_OnClientClicking">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbCancelCaption" runat="server" Text="Cancel" AutoPostBack="false"
                                                            TabIndex="7" ToolTip="Cancel" OnClientClicked="rbCancelCaption_OnClientClicked">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td>
                                            <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red" Text="">
                                            </asp:Label>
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
