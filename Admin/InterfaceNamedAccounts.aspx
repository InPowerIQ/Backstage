<%@ Page Language="VB" AutoEventWireup="false" CodeFile="InterfaceNamedAccounts.aspx.vb"
    Inherits="Admin_InterfaceNamedAccounts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <style type="text/css">
        div.RadGrid .rgSelectedRow
        {
            background-color: rgb(151, 184, 232) !important;
        }
    </style>
</head>
<body>
    <form id="frmInterfaceNamedAccounts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmInterfaceNamedAccounts" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpInterfaceNamedAccounts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramInterfaceNamedAccounts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblInterfaceNamedAccounts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblInterfaceNamedAccounts" LoadingPanelID="ralpInterfaceNamedAccounts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbInterfaceNamedAccounts" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }

                function rgNamedAccounts_OnGridCreated(sender, args) {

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
                    var otherCtrlHt = 160;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }

                    if ($find("rgNamedAccounts").get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = $find("rgNamedAccounts").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                    }

                }

                window.onresize = function () {
                    rgNamedAccounts_OnGridCreated($find("<%= rgNamedAccounts.ClientID%>"), ' ');
                }

                function rcbGlAccount_OnClientSelectedIndexChanged(sender, eventArgs) {
                    var rcbGlAccount = sender.get_id();
                    var senderID = sender.get_element().id;
                    var lblIntId = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;
                    document.getElementById("<%= hfIntId.ClientID %>").value = lblIntId;
                    var lblDescription = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                    $find(sender.get_id().replace("rcbGlAccount", "rtbDescription")).set_value(lblDescription);
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }
                function imgAddRecord_OnClientClick(sender) {
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblInterfaceNamedAccounts" runat="server" width="80%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgNamedAccounts" runat="server" DataSourceID="edsInterfaceNamedAccounts"
                        AllowSorting="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowFilteringByColumn="false" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valInterfaceNamedAccounts" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgNamedAccounts_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_INT_NAMED_ACC_ID"
                            DataSourceID="edsInterfaceNamedAccounts" CommandItemDisplay="Top" EditMode="InPlace"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Interface Named Accounts" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                OnClientClick=" return imgAddRecord_OnClientClick(this);" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecord_OnClientClick(this);"
                                                CommandName="InitInsert" Text="Add Interface Named Accounts" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter InterfaceNamedAccountscolumn"
                                    UniqueName="EditInterfaceNamedAccounts">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="10" TabIndex="1" Text='<%# Bind("NAME") %>'
                                            Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="valInterfaceNamedAccounts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="true" />
                                    <ItemStyle Width="20%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" AndCurrentFilterFunction="EqualTo"
                                    CurrentFilterFunction="EqualTo" DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNT column"
                                    HeaderText="Gl Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGlAccount" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGlAccount_OnClientSelectedIndexChanged" EnableItemCaching="true"
                                            EnableVirtualScrolling="true" DataValueField="PAY_INT_GL_ID" DataTextField="GL_ACCOUNT"
                                            TabIndex="2" DropDownWidth="350px" EmptyMessage="Select" AppendDataBoundItems="true"
                                            ResolvedRenderMode="Classic" DataSourceID="edsPayrollInterfaceGL" Height="200px"
                                            Width="80%" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left">
                                                            <asp:Label ID="lblHdrGLAccount" runat="server" Text="GLAccount"></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;" align="left">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;">
                                                            <asp:Label ID="lblGLAccount" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                        <td style="width: 250px;">
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td style="display: none;">
                                                            <asp:Label ID="lblIntId" runat="server" Text='<%# Eval("PAY_INT_GL_ID") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandGlAccount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGlAccount" runat="server" ControlToValidate="rcbGlAccount"
                                            Display="Dynamic" ErrorMessage="Please Select Gl Account" ForeColor="red" InitialValue=""
                                            ValidationGroup="valInterfaceNamedAccounts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="True" />
                                    <ItemStyle Width="15%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" DataType="System.String"
                                    FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column" HeaderText="Description"
                                    SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION" UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="3"
                                            Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Style="text-transform: uppercase"
                                            Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valInterfaceNamedAccounts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="3"
                                            ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Style="text-transform: uppercase" Width="90%">
                                        </telerik:RadTextBox>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="58%" Font-Bold="true" />
                                    <ItemStyle Width="58%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteInterfaceNamedAccounts"
                                    ConfirmTextFormatString="Are you sure want to delete the Interface Named Accounts -{0}?"
                                    ConfirmTextFields="NAME">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsInterfaceNamedAccounts" runat="server" ConnectionString="name=AdminPayrollCycleEntities"
                        DefaultContainerName="AdminPayrollCycleEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PAY_INT_NAMED_ACCOUNTS"
                        Include="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPayrollInterfaceGL" runat="server" ConnectionString="name=AdminPayrollCycleEntities"
                        DefaultContainerName="AdminPayrollCycleEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                </td>
                <td>
                    <asp:HiddenField ID="hfIntId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
