<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AttachmentFolders.aspx.vb" Inherits="Admin_AttachmentFolders" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAttachmentFolders" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmAttachmentFolders" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbAttachmentFolders" runat="server">
                <script language="javascript" type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                        if ($find("<%= rgAttachmentFolders.ClientID %>") != null) {
                        if ($telerik.findElement($find("<%= rgAttachmentFolders.ClientID %>").get_element(), "lnkImgHideFilter").innerHTML == "Hide Filter") {
                            $telerik.findElement($find("<%= rgAttachmentFolders.ClientID %>").get_element(), "lnkImgHideFilter").click();
                            }
                        }
                    }

                    function BindEmptyAttachTypeGrid() {
                        var rgAttachmentFolders = $find("<%= rgAttachmentFolders.ClientID %>").get_masterTableView();
                        rgAttachmentFolders.clearSelectedItems();
                        rgAttachmentFolders.set_virtualItemCount(0);
                        rgAttachmentFolders.set_dataSource(new Array());
                        rgAttachmentFolders.dataBind();
                        rgAttachmentFolders_OnGridCreated($find("<%= rgAttachmentFolders.ClientID%>"), '');
                        $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= rgAttachmentFolders.ClientID %>");
                        return false;
                    }

                    function rgAttachmentFolders_OnGridCreated(sender, args) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        var compareHt = window.innerHeight;
                        if (500 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (500 * 0.67) + "px";
                        }
                        if ($find("<%= rgAttachmentFolders.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgAttachmentFolders.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgAttachmentFolders_OnCommand(sender, args) {
                        var rgAttachmentFolders = $find("<%= rgAttachmentFolders.ClientID %>").get_masterTableView();
                        args.set_cancel(true);

                        if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                            BindAttachmentTypeGrid();
                        }

                        if (args.get_commandName() == "Edit") {
                            sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                            document.getElementById("<%= hfAttFolderHdrID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_fol_hdr_id");
                            var rcbAttFolders = $find("<%=rcbAttFolders.ClientID %>");
                            $find("<%=rcbAttFolders.ClientID %>").set_enabled(false);
                            $find("<%=rcbAttFolders.ClientID %>").get_inputDomElement().style.pointerEvents  = "none";
                            var rcbAttachmentTypes = $find("<%=rcbAttachmentTypes.ClientID %>");
                            $find("<%=rcbAttachmentTypes.ClientID %>").set_enabled(false);
                            $find("<%=rcbAttachmentTypes.ClientID %>").get_inputDomElement().readOnly = true;
                            rcbAttFolders.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("folder_desc"));
                            rcbAttFolders.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_fol_hdr_id"));
                            rcbAttachmentTypes.set_text(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_typ_code"));
                            rcbAttachmentTypes.set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_typ_id"));
                            $find("<%= rtbAttachDesc.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_desc"));
                            if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("employee_view_flag") == false) {
                                document.getElementById("<%=chkEmpView.ClientID%>").checked = false;
                            } else {
                                document.getElementById("<%=chkEmpView.ClientID%>").checked = true;
                            }
                            $find("<%= rwAttachmentFolder.ClientID %>").set_title("Edit Attachment Folder: " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("folder_desc"), sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_typ_code"), sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_desc"));
                            $find("<%= rwAttachmentFolder.ClientID %>").show();
                        }

                        if (args.get_commandName() == "Delete") {
                            if (confirm("Are you sure you want to delete this Attachment Code - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_typ_code") + "?")) {
                                var attTypId = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("att_typ_id");
                                PageMethods.InsertDelAttachType("DELETE", "", attTypId,"", InsertDelAttachTypeSuccess, InsertDelAttachTypeFailure);
                            }
                        }
                    }

                    function BindAttachmentTypeGrid(sender, args) {
                        var masterTableView = $find("<%= rgAttachmentFolders.ClientID %>").get_masterTableView();
                        $find("<%=ralpAttachmentFolders.ClientID %>").show("<%= rgAttachmentFolders.ClientID %>");
                        PageMethods.GetAttahcmentFolder(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetAttahcmentFolderSuccess, GetAttahcmentFolderFailure);
                    }

                    function GetAttahcmentFolderSuccess(result) {
                        var rgAttachmentFolders = $find("<%= rgAttachmentFolders.ClientID %>").get_masterTableView();
                        if (result.length > 0) {
                            if (result[0].ErrMsg == "SUCCESS") {
                                rgAttachmentFolders.set_dataSource(result);
                                rgAttachmentFolders.set_virtualItemCount(result[0].RowCount);
                                rgAttachmentFolders.clearSelectedItems();
                                rgAttachmentFolders.dataBind();
                                rgAttachmentFolders_OnGridCreated($find("<%= rgAttachmentFolders.ClientID%>"), '');
                                    rgAttachmentFolders.get_dataItems()[0].set_selected(true);
                                }
                                else {
                                    $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= rgAttachmentFolders.ClientID %>");
                                    alert(result[0].ErrMsg);
                                }
                            }
                            else {
                                BindEmptyAttachTypeGrid();
                                $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= rgAttachmentFolders.ClientID %>");
                            return false;
                        }
                        $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= rgAttachmentFolders.ClientID %>");
                    }

                    function GetAttahcmentFolderFailure(result) {
                        $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= tblAttachmentFolders.ClientID %>");
                        alert(result.get_message());
                        return false;
                    }

                    function lnkImgHideFilter_OnClientClick(sender) {
                        if (sender.innerHTML == "Show Filter") {
                            $find("<%= rgAttachmentFolders.ClientID%>").get_masterTableView().showFilterItem();
                        sender.innerHTML = "Hide Filter";
                        $telerik.findElement($find("<%= rgAttachmentFolders.ClientID%>").get_element(), "lnkImgClearFilter").style.display = "";
                    }
                    else {
                        $find("<%= rgAttachmentFolders.ClientID%>").get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAttachmentFolders.ClientID%>").get_element(), "lnkImgClearFilter").style.display = "none";
                            clearFilterAttahchTypeConfig();
                        }
                        return false;
                    }

                    function lnkImgClearFilter_OnClientClick(sender) {
                        clearFilterAttahchTypeConfig();
                        return false;
                    }

                    function clearFilterAttahchTypeConfig() {
                        var rgAttachmentFolders = $find("<%= rgAttachmentFolders.ClientID %>");
                        var filterRow = $telerik.$(rgAttachmentFolders.get_element()).find(".rgFilterRow");
                        $telerik.findElement(filterRow[0], "folder_desc").value = "";
                        $telerik.findElement(filterRow[0], "att_typ_code").value = "";
                        $telerik.findElement(filterRow[0], "att_desc").value = "";
                        $telerik.findElement(filterRow[0], "list_type").value = "";
                        $telerik.findElement(filterRow[0], "last_updated_by").value = "";
                        $telerik.findElement(filterRow[0], "last_update_date").value = "";
                        var EmpViewFlg = $telerik.findControl(filterRow[0], "rcbEmpViewFlg");
                        if (EmpViewFlg.get_value() != "All")
                            EmpViewFlg.findItemByText("All").select();
                        rgAttachmentFolders.get_masterTableView().get_filterExpressions().clear();
                        BindAttachmentTypeGrid();
                        return false;
                    }

                    function imgRefresh_OnClientClick(sender) {
                        BindAttachmentTypeGrid();
                        return false;
                    }

                    function ibAddNewAttachType_OnClientClick(sender) {
                        $find("<%= rcbAttFolders.ClientID %>").clearSelection();
                        $find("<%= rcbAttFolders.ClientID %>").set_value("");
                        $find("<%= rcbAttachmentTypes.ClientID %>").clearSelection();
                        $find("<%= rcbAttachmentTypes.ClientID %>").set_value("");
                        $find("<%= rtbAttachDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfAttFolderHdrID.ClientID%>").value = "";
                        document.getElementById("<%= chkEmpView.ClientID %>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvAttachFolder.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAttachType.ClientID %>"), false);
                        $find("<%=rcbAttFolders.ClientID %>").set_enabled(true);
                        $find("<%=rcbAttFolders.ClientID %>").get_inputDomElement().style.pointerEvents = '';
                        $find("<%=rcbAttachmentTypes.ClientID %>").set_enabled(true);
                        $find("<%=rcbAttachmentTypes.ClientID %>").get_inputDomElement().readOnly = false;

                        $find("<%= rwAttachmentFolder.ClientID %>").set_title("Add Attachment Folder");
                        $find("<%= rwAttachmentFolder.ClientID %>").show();
                        return false;
                    }


                    function rwAttachmentFolder_OnClientClose(sender, args) {
                         $find("<%= rcbAttFolders.ClientID %>").set_value("");
                        $find("<%= rcbAttachmentTypes.ClientID %>").set_value("");
                        $find("<%= rtbAttachDesc.ClientID %>").set_value("");
                        document.getElementById("<%= chkEmpView.ClientID %>").checked = false;
                        ValidatorEnable(document.getElementById("<%= rfvAttachFolder.ClientID %>"), false);
                        ValidatorEnable(document.getElementById("<%= rfvAttachType.ClientID %>"), false);
                    }

                    function rbAttachTypeSave_OnClientClick() {
                        ValidatorEnable(document.getElementById("<%= rfvAttachFolder.ClientID %>"), true);
                        ValidatorEnable(document.getElementById("<%= rfvAttachType.ClientID %>"), true);
                        if (!Page_ClientValidate("vgAttachmentFolders")) {
                            return false;
                        }
                        else {
                            var mode = "";
                            if (document.getElementById("<%= hfAttFolderHdrID.ClientID%>").value == "") {
                                mode = "INSERT";
                            } else {
                                mode = "UPDATE";
                            }
                            var AttFoldersId = $find("<%= rcbAttFolders.ClientID %>").get_value();
                            var attTypeId = $find("<%= rcbAttachmentTypes.ClientID %>").get_value();
                            var empViewFlag = document.getElementById("<%= chkEmpView.ClientID %>").checked;
                            PageMethods.InsertDelAttachType(mode, AttFoldersId, attTypeId, empViewFlag, InsertDelAttachTypeSuccess, InsertDelAttachTypeFailure);
                            $find("<%= ralpAttachmentFolders.ClientID %>").show("<%=rgAttachmentFolders.ClientID %>");
                            return false;
                        }
                    }

                    function InsertDelAttachTypeSuccess(result) {
                        $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= rgAttachmentFolders.ClientID %>");
                        if (result.split("|")[0] == "SUCCESS") {
                             $find("<%= rwAttachmentFolder.ClientID %>").close();
                             BindAttachmentTypeGrid();
                             return false;
                         }
                         else {
                             alert(result);
                         }
                     }

                    function InsertDelAttachTypeFailure(result) {
                        $find("<%=ralpAttachmentFolders.ClientID %>").hide("<%= tblAttachmentFolders.ClientID %>");
                         alert(result.get_message());
                         return false;
                     }

                    function rbAttachTypeCancel_OnClientClick() {
                        $find("<%= rwAttachmentFolder.ClientID %>").close();
                    }

                    function rcbAttTypes_OnClientSelectedIndexChanged(sender, args) {
                        var AttTypeCode = sender._text;
                        var description = sender.get_selectedItem().get_attributes().getAttribute("description");
                        var rtbAttachDesc = $find("<%= rtbAttachDesc.ClientID %>");
                        if (AttTypeCode != "") {
                            rtbAttachDesc.set_value(description);
                        } else {
                            rtbAttachDesc.set_value("");
                        }
                    }

                    function rcbAttachmentTypes_OnClientBlur(sender, args) {
                        var rtbAttachDesc = $find("<%= rtbAttachDesc.ClientID %>");
                        if (sender.get_text() == "") {
                            rtbAttachDesc.set_value("");
                        }
                    }

                    function rcbAttTypes_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                    }

                    function rcbAttachmentTypes_OnClientDropDownOpening(sender, args) {
                        sender.requestItems();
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
                </script>
            </telerik:RadScriptBlock>
            <telerik:RadAjaxLoadingPanel ID="ralpAttachmentFolders" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramAttachmentFolders" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="tblAttachmentFolders">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="tblAttachmentFolders" LoadingPanelID="ralpAttachmentFolders" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <table id="tblAttachmentFolders" runat="server" width="100%">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgAttachmentFolders" runat="server" AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true" Width="100%" AllowSorting="true" PageSize="10" AllowPaging="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ValidationSettings ValidationGroup="vgAttachmentFolders" />
                            <ClientSettings>
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" />
                                <ClientEvents OnGridCreated="rgAttachmentFolders_OnGridCreated" OnCommand="rgAttachmentFolders_OnCommand" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" TableLayout="Fixed"
                                AllowMultiColumnSorting="True" ClientDataKeyNames="att_fol_hdr_id, att_typ_id, att_typ_code,folder_desc,att_desc,employee_view_flag" DataKeyNames="att_fol_hdr_id, att_typ_id, att_typ_code,folder_desc,att_desc,employee_view_flag">
                                <NoRecordsTemplate>
                                    <center>
                                        No Records to Display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table id="tblCmItmTmplteAttFolder" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    CommandName="InitInsert" OnClientClick="return ibAddNewAttachType_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Attachment Folder"
                                                    SkinID="NoBold" OnClientClick="return ibAddNewAttachType_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter" OnClientClick="return lnkImgClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkImgHideFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkImgHideFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png" OnClientClick="return imgRefresh_OnClientClick(this);"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                     <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAttFolder">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridBoundColumn HeaderText="Folder Name" DataField="folder_desc" UniqueName="folder_desc"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="70%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="List Type" DataField="list_type" UniqueName="list_type"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="60%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="30%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Attachment Code" DataField="att_typ_code" UniqueName="att_typ_code"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="70%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="60%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Attachment Description" DataField="att_desc" UniqueName="att_desc"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="90%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridCheckBoxColumn DataField="employee_view_flag"
                                        CurrentFilterFunction="StartsWith" HeaderText="Can Employee View?" SortExpression="employee_view_flag"
                                        AutoPostBackOnFilter="true" UniqueName="employee_view_flag">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbEmpViewFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("employee_view_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbEmpViewFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbEmpViewFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbEmpViewFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("employee_view_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("employee_view_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridBoundColumn HeaderText="Last Updated BY" DataField="last_updated_by" UniqueName="last_updated_by"
                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                        FilterControlWidth="60%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="30%" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="30%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn HeaderText="Last Updated Date" DataField="last_update_date" UniqueName="last_update_date"
                                        CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                        FilterControlWidth="80%">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="50%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50%" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
            </table>
        </div>
        <table id="tblAttachTypes" runat="server" style="display: none;">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwAttachmentFolder" runat="server" Behaviors="Move,Close"
                        Modal="true" Width="700px" Height="250px" OnClientClose="rwAttachmentFolder_OnClientClose" VisibleStatusbar="false">
                        <ContentTemplate>
                            <table style="padding: 1% 5%;">
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 380px;">
                                        <asp:Label ID="lblFolderName" runat="server" Text="Folder Name : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;width:200px">
                                        <telerik:RadComboBox ID="rcbAttFolders" EmptyMessage="Select" runat="server" Width="150px" DropDownWidth="150px"
                                            DataValueField="att_fol_hdr_id" DataTextField="att_fol_desc" DataSourceID="sdsAttFolders"
                                            ChangeTextOnKeyBoardNavigation="true" AppendDataBoundItems="true" TabIndex="1">
                                         </telerik:RadComboBox>
                                        <asp:Label ID="lblAttachFolder" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAttachFolder" runat="server" ErrorMessage="Please select Folder Name"
                                            ForeColor="Red" ValidationGroup="vgAttachmentFolders" Font-Size="8px" Display="Dynamic" ControlToValidate="rcbAttFolders"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr style="vertical-align: top;">
                                    <td style="padding-top: 10px; width: 380px;">
                                        <asp:Label ID="lblAttachmentType" runat="server" Text="Attachment Type : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                       <telerik:RadComboBox ID="rcbAttachmentTypes" runat="server" Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbAttTypes_OnClientSelectedIndexChanged"
                                                DataValueField="att_typ_id" EmptyMessage="Select" DataTextField="att_typ_code" AutoPostBack="false" OnClientItemsRequesting="rcbAttTypes_OnClientItemsRequesting"
                                                ChangeTextOnKeyBoardNavigation="true" OnClientBlur="rcbAttachmentTypes_OnClientBlur" AppendDataBoundItems="true" OnClientItemsRequested="OnClientItemsRequested" OnClientDropDownOpening="rcbAttachmentTypes_OnClientDropDownOpening" EnableLoadOnDemand="true" MarkFirstMatch="true" TabIndex="2">
                                                <HeaderTemplate>
                                                     <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px; vertical-align: top">
                                                                <asp:Label ID="lblAttachCodeHdr" runat="server" Text="Code">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 200px; vertical-align: top">
                                                                <asp:Label ID="lblAttachDescHdr" runat="server" Text="Description">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                     </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                       <table>
                                                           <tr>
                                                               <td align="left" style="width: 100px; vertical-align: top">
                                                                   #= Text #
                                                               </td>
                                                               <td align="left" style="width: 200px; vertical-align: top">
                                                                   #= Attributes.description #
                                                               </td>
                                                           </tr>
                                                       </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="AttachmentFolders.aspx" Method="GetAttTypes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>                                                                               
                                            <asp:Label ID="lblAttachType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAttachType" runat="server" ErrorMessage="Please select Attachment Type"
                                            ForeColor="Red" ValidationGroup="vgAttachmentFolders" Font-Size="8px" Display="Dynamic" ControlToValidate="rcbAttachmentTypes"></asp:RequiredFieldValidator>
                                    </td>
                                    <td align="left" style="padding-top: 10px;">
                                        <telerik:RadTextBox ID="rtbAttachDesc" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            ReadOnly="true">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr style="vertical-align: top;">
                                     <td align="left" style="padding-top: 10px;width: 380px;">
                                        <asp:Label ID="lblEmpView" runat="server" Text="Can Employee View : "></asp:Label>
                                    </td>
                                    <td style="padding-top: 10px;">
                                         <asp:CheckBox ID="chkEmpView" runat="server" TabIndex="3" />
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="3" align="center" style="width: 500px; padding-top: 25px; padding-left: 20px;">
                                        <telerik:RadButton ID="rbAttachTypeSave" runat="server" Text="Save" OnClientClicked="rbAttachTypeSave_OnClientClick"
                                            Width="80px" AutoPostBack="false" TabIndex="5">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbAttachTypeCancel" runat="server" Text="Cancel" TabIndex="6" AutoPostBack="false"
                                            Width="80px" OnClientClicked="rbAttachTypeCancel_OnClientClick">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                    <asp:HiddenField ID="hfAttFolderHdrID" runat="server" Value="" />
                </td>
            </tr>
        </table> 
        <asp:SqlDataSource ID="sdsAttFolders" runat="server" ProviderName="System.Data.OracleClient" 
                     SelectCommand=" SELECT
                                        ah.att_fol_hdr_id     
                                        , ah.att_fol_desc
                                    FROM
                                       att_folder_hdrs ah 
                                    ORDER BY
                                       ah.att_fol_desc ">
       </asp:SqlDataSource>
    </form>
</body>
</html>
