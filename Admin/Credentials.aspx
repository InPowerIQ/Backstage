<%@ Page Language="VB" AutoEventWireup="false" CodeFile="Credentials.aspx.vb" Inherits="Admin_Credentials" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCredentials" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCredentials" runat="server" EnableTheming="True">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCredentials" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCredentials" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCredentials">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCredentials" LoadingPanelID="ralpCredentials" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCredentials" runat="server">
            <script language="javascript" type="text/javascript">

                var CrenditialType
                var CredentialSelect = "Y"

                function pageLoad(sender, args) {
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (sender.get_id() == "rgCredentials") {
                        if (250 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (260 * 0.67) + "px";
                        }
                        if ($find("<%= rgCredentials.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgCredentials.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgCredentialTypes") {
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                        }
                        if ($find("<%= rgCredentialTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgCredentialTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }


                function rgCredentialTypes_OnRowSelecting(sender, args) {
                    if (CredentialSelect == "Y") {
                        if (document.getElementById("<%= hfCrenditialRow.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            CredentialSelect = "N";
                            sender.get_masterTableView().get_dataItems()[CrenditialType].set_selected(true);
                            CredentialSelect = "Y"
                        }
                    }
                }

                function rgCredentialTypes_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        if (document.getElementById("<%= hfCrenditialRow.clientID %>").value == "YES") {
                            // if (($find("<%= rgCredentials.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgCredentials.ClientID %>").get_editItems().length > 0)) {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgCredenType")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }
                function rgCredentialTypes_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        CrenditialType = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }
                function CredentialTypeInsert_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCrenditialRow.clientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }
                function CrenditalInsert_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCrenditialRow.clientID %>").value == "YES") {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    if ($find('<%= rgCredentialTypes.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Credential Type before adding Credential");
                        return false;
                    }
                }

                function showHideClearFilter_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfCrenditialRow.ClientID%>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }
                function rgCredentials_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "RebindGrid") {
                        if (document.getElementById("<%= hfCrenditialRow.clientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgCredentials")) {
                            args.set_cancel(true);
                        }
                    }
                    else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                        Page_BlockSubmit = false;
                    }
                }

                function rgCredentialTypes_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbCredentials.click();
                    }
                }
               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCredentials" runat="server" width="900px" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="100%">
                        <telerik:RadButton ID="rbCredentials" runat="server" Text="Credential Types(F8)">
                        </telerik:RadButton>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCredentialTypes" runat="server" DataSourceID="edsCredentialTypes"
                        CellSpacing="0" GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowSorting="True" AllowFilteringByColumn="false" OnKeyDown="rgCredentialTypes_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="vgCredenType" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnRowSelecting="rgCredentialTypes_OnRowSelecting"
                                OnCommand="rgCredentialTypes_OnCommand" OnRowClick="rgCredentialTypes_OnRowClick" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="edsCredentialTypes" AutoGenerateColumns="False" DataKeyNames="CT_ID"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Credential Type" />
                            <CommandItemTemplate>
                                <table id="tblObjCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Credential Type" CommandName="InitInsert" OnClientClick="return CredentialTypeInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkCredentialType" runat="server" CommandName="InitInsert" ToolTip="Add Credential Type"
                                                Text="Add Credential Type" SkinID="NoBold" OnClientClick="return CredentialTypeInsert_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkCredTypClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkCredTypShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)" Width="18px" Height="18px"
                                                ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="CT_CODE" FilterControlAltText="Filter CT_CODE column"
                                    HeaderText="Code" SortExpression="CT_CODE" UniqueName="CT_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Text='<%# Bind("CT_CODE") %>' MaxLength="10"
                                            TabIndex="1" Width="75%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCodeImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgCredenType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" Text='<%# Eval("CT_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="75%" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgCredenType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="44%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="44%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="CT_CODE" ConfirmTextFormatString="Are you sure you want to delete this Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsCredentialTypes" runat="server" DefaultContainerName="AdmPartiesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CREDENTIAL_TYPES" Include="CREDENTIALS" OrderBy="it.CT_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCredentials" runat="server" DataSourceID="edsCredentials"
                        CellSpacing="0" GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" AllowFilteringByColumn="false"
                        Width="100%">
                        <ValidationSettings ValidationGroup="vgCredentials" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnRowSelecting="rgCredentialTypes_OnRowSelecting"
                                OnRowClick="rgCredentialTypes_OnRowClick" OnCommand="rgCredentials_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="CRE_ID" DataSourceID="edsCredentials"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Credential" />
                            <CommandItemTemplate>
                                <table id="tblObjCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Credentials" CommandName="InitInsert" OnClientClick="return CrenditalInsert_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkCredential" runat="server" CommandName="InitInsert" ToolTip="Add Credentials"
                                                Text="Add Credentials" SkinID="NoBold" OnClientClick="return CrenditalInsert_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkCredentialClearFilter" runat="server" Text="Clear Filter"
                                                CommandName="ClearFilter" OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkCredentiaShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)"> 
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefreshCredential" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)" Width="18px" Height="18px"
                                                ToolTip="Refresh" CommandName="RebindGrid"/>
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' MaxLength="40"
                                            TabIndex="1" Width="70%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="vgCredentials"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="70%" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescimportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCredenDesc" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgCredentials"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="44%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="44%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="NAME" ConfirmTextFormatString="Are you sure want you to delete this Name - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsCredentials" runat="server" DefaultContainerName="AdmPartiesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CREDENTIALS" OrderBy="it.NAME">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="rgCredentialTypes" Name="CT_ID" PropertyName="SelectedValue"
                                DbType="Int32" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfCrenditialRow" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
