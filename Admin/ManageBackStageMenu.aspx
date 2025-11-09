<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManageBackStageMenu.aspx.vb"
    Inherits="Backmenus" %>

<%--<%@ Register Src="~/Tools/ucAttachment.ascx" TagName="ucAttachment" TagPrefix="uc" %>--%>
<%@ Register Src ="~/Tools/ucClientAttachments.ascx" TagName ="ucClientAttachments" TagPrefix ="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<style type="text/css">
</style>
<body>
    <form id="fmMenu" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmManageMenu" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpManageMenu" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampManageMenu" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblMenu">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMenu" LoadingPanelID="ralpManageMenu" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <%--<AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="btnAttach">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMenu" LoadingPanelID="ralpManageMenu" />
                        <telerik:AjaxUpdatedControl ControlID="divAttch" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>--%>
            <%--<AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachments" LoadingPanelID="ralpManageMenu" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>--%>
            <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpManageMenu" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbManageMenu" runat="server">
            <script language="javascript" type="text/javascript">
                var RowselectFlag = "Y"
                var SelectIndex

                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (sender.get_id() == "rgMasterMenu") {
                        if (400 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (400 * 0.67) + "px";
                        }
                        if ($find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    if (sender.get_id() == "rgMenuAccess") {
                        if (140 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "150px";
                        }
                        if ($find("<%= rgMenuAccess.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgMenuAccess.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }

                    }

                }

                function rgMasterMenu_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }

                function rgMasterMenu_OnRowSelecting(sender, args) {
                    if (RowselectFlag == "Y") {
                        if (document.getElementById("<%= hfRoleEdit.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            RowselectFlag = "N";
                            sender.get_masterTableView().get_dataItems()[SelectIndex].set_selected(true);
                            RowselectFlag = "Y"
                        }
                    }
                }

                function rgMasterMenu_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfRoleEdit.clientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("ValidateMenu")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function MenuInsert_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfRoleEdit.clientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }

                function RoleInsert_OnClientClick(sender, args) {
                    if ($find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Menu before adding Role.");
                        return false;
                    }
                }

                function rcbMenus_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

                function imgMenuAttach_OnClientClick(sender) {

                    var RowIndex = sender.parentElement.parentElement.rowIndex - 1
                    var Bac_Men_id = $find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("BAC_MEN_ID");
//                    document.getElementById("<= ucAttachment.ClientID %>" + "_hfBacMenId").value = Bac_Men_id;
//                    document.getElementById("<= ucAttachment.ClientID %>" + "_hfCurrentContextAttchmtId").value = "BAC_MEN_ID"
//                    document.getElementById("<= ucAttachment.ClientID %>_hfShowHierarchy").value = "Y";
//                    document.getElementById("<= btnAttach.ClientID %>").click();

                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfBacMenId").value = Bac_Men_id;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "BAC_MEN_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "Y";
                    $find("<%=  ucClientAttachments.ClientID %>_rwAttachment").show();
                    document.getElementById("<%=ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = "Attachment For Menu: " + $find("<%= rgMasterMenu.ClientID %>").get_masterTableView().get_dataItems()[RowIndex].getDataKeyValue("DESCRIPTION");
                    GetBindAttachments();
                    return false;
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblMenu" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgMasterMenu" runat="server" DataSourceID="edsMenu" Width="100%"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="ValidateMenu"></ValidationSettings>
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnRowClick="rgMasterMenu_OnRowClick" OnRowSelecting="rgMasterMenu_OnRowSelecting"
                                OnCommand="rgMasterMenu_OnCommand" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BAC_MEN_ID,DESCRIPTION"
                            ClientDataKeyNames="BAC_MEN_ID,DESCRIPTION" DataSourceID="edsMenu" CommandItemDisplay="Top"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Menus" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 1%">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return MenuInsert_OnClientClick(this);" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap; width: 85%;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return MenuInsert_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Menu" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 6%;">
                                            <asp:LinkButton ID="lnkMenuClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 6%;">
                                            <asp:LinkButton ID="lnkMenuShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="2%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn UniqueName="MenuEditCommandColumn" ButtonType="ImageButton"
                                    ItemStyle-Wrap="false" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle VerticalAlign="Top" Width="50px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px">
                                    </ItemStyle>
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="" UniqueName="MenuAttach" AllowFiltering="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgMenuAttach" runat="server" Height="18px" Width="18px" ToolTip="Attachments"
                                            Visible='<%# IIf((TypeOf(Container) is GridDataInsertItem), "False", "True")%>'
                                            OnClientClick="return imgMenuAttach_OnClientClick(this);" ImageUrl="~/Picture/paper_clip.png" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MENU_NAME" FilterControlAltText="Filter MENU_NAME column"
                                    HeaderText="Menu Name" SortExpression="MENU_NAME" UniqueName="MENU_NAME" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBsMenuName" runat="server" Text='<%# Bind("MENU_NAME") %>'
                                            TabIndex="1" CssClass="clsRtbUpper" MaxLength="40" Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblImptMenuName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBsMenuName" runat="server" ControlToValidate="rtbBsMenuName"
                                            ErrorMessage="Please enter Menu Name" ForeColor="Red" ValidationGroup="ValidateMenu"
                                            Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBsMenuName" runat="server" Text='<%# Eval("MENU_NAME") %>' SkinID="NoBold">
                                        </asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="260px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="260px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBsDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" ValidationGroup="ValidateMenu" MaxLength="60" Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblImptDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBsDescription" runat="server" ControlToValidate="rtbBsDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValidateMenu"
                                            Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBsDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MENU_ACTION" FilterControlAltText="Filter MENU_ACTION column"
                                    HeaderText="Menu Action" SortExpression="MENU_ACTION" UniqueName="MENU_ACTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBsMenuAction" runat="server" Text='<%# Bind("MENU_ACTION") %>'
                                            TabIndex="3" ValidationGroup="ValidateMenu" MaxLength="60" Width="90%">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBsMenuAction" runat="server" Text='<%# Eval("MENU_ACTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                                    <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Wrap="false" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BACKSTAGE_MENUS2.menu_name" SortExpression="it.BACKSTAGE_MENUS2.menu_name"
                                    HeaderStyle-HorizontalAlign="Center" DataType="System.String" UniqueName="BACKSTAGE_MENUS2.menu_name"
                                    HeaderText="Parent Menu" FilterControlAltText="Filter BACKSTAGE_MENUS2.menu_name column"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <ItemTemplate>
                                        <asp:Label ID="lblParentMenu" runat="server" SkinID="NoBold" Text='<%#Eval("BACKSTAGE_MENUS2.menu_name")%>'></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbMenus" runat="server" DataSourceID="edsParentMenu" DataValueField="BAC_MEN_ID"
                                            TabIndex="4" ValidationGroup="ValidateMenu" DataTextField="MENU_NAME" SelectedValue='<%# Bind("PARENT_BAC_MEN_ID") %>'
                                            MaxLength="128" MarkFirstMatch="true" DropDownWidth="260px" EmptyMessage="select"
                                            HighlightTemplatedItems="true" Filter="StartsWith" Width="135px" ChangeTextOnKeyBoardNavigation="true"
                                            OnClientKeyPressing="rcbMenus_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="Select" Selected="true" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px">
                                    </HeaderStyle>
                                    <ItemStyle VerticalAlign="Top" Font-Bold="False" HorizontalAlign="Left" Width="150px">
                                    </ItemStyle>
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_RPT_TYP_SEL_OPT_FLAG" FilterControlAltText="Filter SHOW_RPT_TYP_SEL_OPT_FLAG column"
                                    HeaderText="Show Report Sel Button?" SortExpression="SHOW_RPT_TYP_SEL_OPT_FLAG" UniqueName="SHOW_RPT_TYP_SEL_OPT_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="65%">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ChkShowRptTypSelOptFlag" runat="server" Checked='<%# IIf(Eval("SHOW_RPT_TYP_SEL_OPT_FLAG") = "Y", "True", "False") %>'
                                            Enabled="false" /> 
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="ChkShowRptTypSelOptFlag" runat="server" TabIndex="5" Checked='<%# IIf(Eval("SHOW_RPT_TYP_SEL_OPT_FLAG") = "Y", "True", "False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="ChkShowRptTypSelOptFlag" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEFAULT_TO_TRDX" FilterControlAltText="Filter DEFAULT_TO_TRDX column"
                                    HeaderText="Default to Trdx?" SortExpression="DEFAULT_TO_TRDX" UniqueName="DEFAULT_TO_TRDX"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="65%">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ChkDefaultToTrdx" runat="server" Checked='<%# IIf(Eval("DEFAULT_TO_TRDX") = "Y", "True", "False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="ChkDefaultToTrdx" runat="server" TabIndex="6" Checked='<%# IIf(Eval("DEFAULT_TO_TRDX") = "Y", "True", "False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="ChkDefaultToTrdx" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NEED_SEPERATOR_BEFORE_FLAG" FilterControlAltText="Filter NEED_SEPERATOR_BEFORE_FLAG column"
                                    HeaderText="Separator?" SortExpression="NEED_SEPERATOR_BEFORE_FLAG" UniqueName="NEED_SEPERATOR_BEFORE_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="65%">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ChkNeedSepFlag" runat="server" Checked='<%# IIF(Eval("NEED_SEPERATOR_BEFORE_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="ChkNeedSepFlag" runat="server" TabIndex="7" Checked='<%# IIF(Eval("NEED_SEPERATOR_BEFORE_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="ChkNeedSepFlag" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int32" FilterControlAltText="Filter DISPLAY_SEQ column"
                                    HeaderText="Display Seq" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbBsDisplaySeq" runat="server" Text='<%# Bind("DISPLAY_SEQ") %>'
                                            TabIndex="8" ValidationGroup="ValidateMenu" MaxLength="6" Width="60px" MinValue="0"
                                            NumberFormat-DecimalDigits="0" Type="Number" NumberFormat-GroupSeparator="" EnabledStyle-HorizontalAlign="Right">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblImptDisplaySeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvBsDisplaySequence" runat="server" ControlToValidate="rtbBsDisplaySeq"
                                            ErrorMessage="Please enter Display Sequence" ForeColor="Red" ValidationGroup="ValidateMenu"
                                            Display="Dynamic">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblBsDisplaySeq" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VIEW_FLAG" FilterControlAltText="Filter VIEW_FLAG column"
                                    CurrentFilterFunction="StartsWith" HeaderText="View?" SortExpression="VIEW_FLAG"
                                    AutoPostBackOnFilter="true" UniqueName="VIEW_FLAG" FilterControlWidth="65%">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ChkViewFlag" runat="server" Checked='<%# IIF(Eval("VIEW_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="ChkViewFlag" runat="server" TabIndex="9" Checked='<%# IIF(Eval("VIEW_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="ChkViewFlag" runat="server" TabIndex="9" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn Text="Delete" CommandName="Delete" ButtonType="ImageButton"
                                    UniqueName="MenuDeleteColumn" ConfirmTextFields="MENU_NAME" ConfirmTextFormatString="Are you sure want to delete the Menu - {0}">
                                    <HeaderStyle Width="40px"></HeaderStyle>
                                    <ItemStyle Width="40px" HorizontalAlign="Center" VerticalAlign="Top"></ItemStyle>
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsMenu" runat="server" ConnectionString="name=MenuEntities"
                        DefaultContainerName="MenuEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="BACKSTAGE_MENUS" Include="BACKSTAGE_MENUS2"
                        OrderBy="it.DISPLAY_SEQ">
                        <InsertParameters>
                            <asp:Parameter Name="NEED_SEPERATOR_BEFORE_FLAG" DbType="String" />
                            <asp:Parameter Name="VIEW_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_RPT_TYP_SEL_OPT_FLAG" DbType="String" />
                            <asp:Parameter Name="DEFAULT_TO_TRDX" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="NEED_SEPERATOR_BEFORE_FLAG" DbType="String" />
                            <asp:Parameter Name="VIEW_FLAG" DbType="String" />
                            <asp:Parameter Name="SHOW_RPT_TYP_SEL_OPT_FLAG" DbType="String" />
                            <asp:Parameter Name="DEFAULT_TO_TRDX" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsParentMenu" runat="server" ConnectionString="name=MenuEntities"
                        DefaultContainerName="MenuEntities" EnableFlattening="False" EntitySetName="BACKSTAGE_MENUS"
                        OrderBy="it.DISPLAY_SEQ" Select="it.[BAC_MEN_ID], it.[MENU_NAME], it.[DISPLAY_SEQ]">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgMenuAccess" runat="server" CellSpacing="0" DataSourceID="edsRole"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgRoleAccess" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="BAC_MEN_ACC_ID,BAC_MEN_ID"
                            DataSourceID="edsRole" ClientDataKeyNames="BAC_MEN_ACC_ID,BAC_MEN_ID" CommandItemDisplay="Top"
                            EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Roles" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 1%">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return RoleInsert_OnClientClick(this);" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap; width: 80%;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return RoleInsert_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Role" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 5%;">
                                            <asp:LinkButton ID="lnkRoleClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 5%;">
                                            <asp:LinkButton ID="lnkRoleShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="2%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn UniqueName="RoleEditCommandColumn" ButtonType="ImageButton"
                                    InsertText="Save" UpdateText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GRANTED_ROLE" FilterControlAltText="Filter GRANTED_ROLE column"
                                    HeaderText="Role" SortExpression="GRANTED_ROLE" UniqueName="GRANTED_ROLE" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbRole" runat="server" DataSourceID="sdsRoles" DataTextField="ROLE"
                                            DataValueField="ROLE" ValidationGroup="vgRoleAccess" Width="270px" SelectedValue='<%# Bind("GRANTED_ROLE") %>'
                                            EmptyMessage="Select" AppendDataBoundItems="true" AutoPostBack="false" MarkFirstMatch="true"
                                            Height="300px" AllowCustomText="true" ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith"
                                            OnClientKeyPressing="rcbMenus_OnClientKeyPressing">
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="rcbRole"
                                            ErrorMessage="Please select role" ForeColor="Red" ValidationGroup="vgRoleAccess"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRole" runat="server" Text='<%# Eval("GRANTED_ROLE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="80%" />
                                    <ItemStyle VerticalAlign="Top" Width="80%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                    UniqueName="RoleDeleteColumn" ConfirmTextFields="GRANTED_ROLE" ConfirmTextFormatString="Are you sure want to delete the Role - {0}?">
                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsRole" runat="server" ConnectionString="name=MenuEntities"
                        DefaultContainerName="MenuEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="BACKSTAGE_MENU_ACCESS"
                        OrderBy="it.GRANTED_ROLE">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgMasterMenu" DbType="Int32" Name="BAC_MEN_ID" PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsRoles" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT role FROM dba_roles WHERE role like'ECS_%' ORDER BY role ASC">
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfRoleEdit" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    <div id="divAttch" runat="server">
    <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
        <%--<uc:ucAttachment ID="ucAttachment" runat="server" />--%>
    </div>
    <%--<asp:Button ID="btnAttach" runat="server" Style="display: none" />--%>
    </form>
</body>
</html>
