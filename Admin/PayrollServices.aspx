<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollServices.aspx.vb"
    Inherits="Admin_PayrollServices" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollServices" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayrollServices" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollServices" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayrollServices" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayrollServices">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollServices" LoadingPanelID="ralpPayrollServices" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayrollServices" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rgPayrollServices_OnGridCreated(sender, args) {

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
                    var otherCtrlHt = 200;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgPayrollServices").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPayrollServices").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgPayrollServices_OnGridCreated($find("<%= rgPayrollServices.ClientID%>"), ' ');
                }

                function rcbGlAccount_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        var lblGLDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblDescription").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbGlAccount", "lblInsGLDescription")).innerHTML = lblGLDescription;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }                
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayrollServices" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPayrollServices" runat="server" DataSourceID="edsPayrollServices"
                        AllowSorting="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowFilteringByColumn="false" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valPayrollServices" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="3">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgPayrollServices_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_SRV_ID" DataSourceID="edsPayrollServices"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Payroll Service" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Payroll Service" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Payroll Service" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPayrollServices"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" DataType="System.Decimal"
                                    CurrentFilterFunction="EqualTo" DataField="DISPLAY_ORDER" FilterControlAltText="Filter DISPLAY_ORDER column"
                                    HeaderText="Seq" SortExpression="DISPLAY_ORDER" UniqueName="DISPLAY_ORDER" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSeq" runat="server" NumberFormat-DecimalDigits="0"
                                            Text='<%# Bind("DISPLAY_ORDER") %>' TabIndex="1" Type="Number" Width="80%" NumberFormat-GroupSeparator=""
                                            Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblMandSeq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSeq" runat="server" ControlToValidate="rntbSeq"
                                            Display="Dynamic" ErrorMessage="Please enter Seq" ForeColor="Red" ValidationGroup="valPayrollServices"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSeq" runat="server" Text='<%# Eval("DISPLAY_ORDER") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                    <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAY_SRV_CODE" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlAltText="Filter PAY_SRV_CODE column"
                                    HeaderText="Service" SortExpression="PAY_SRV_CODE" UniqueName="PAY_SRV_CODE"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbService" runat="server" MaxLength="10" TabIndex="2" Text='<%# Bind("PAY_SRV_CODE") %>'
                                            Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandService" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvService" runat="server" ControlToValidate="rtbService"
                                            Display="Dynamic" ErrorMessage="Please enter Service" ForeColor="Red" ValidationGroup="valPayrollServices"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblService" runat="server" Text='<%# Eval("PAY_SRV_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter DESCRIPTION column" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescriptions" runat="server" MaxLength="60" TabIndex="3"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" Width="80%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescriptions" runat="server" ControlToValidate="rtbDescriptions"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPayrollServices"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescriptions" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="400px" Font-Bold="true" />
                                    <ItemStyle Width="400px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FEE_SCHEDULE_TYPE" FilterControlAltText="Filter FEE_SCHEDULE_TYPE column"
                                    HeaderText="Type" SortExpression="FEE_SCHEDULE_TYPE" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" UniqueName="FEE_SCHEDULE_TYPE">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbType" MaxLength="10" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FEE_SCHEDULE_TYPE").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbType_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="HEADCOUNT" Value="HEADCOUNT" />
                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                <telerik:RadComboBoxItem runat="server" Text="ONETIME" Value="ONETIME" />
                                                <telerik:RadComboBoxItem runat="server" Text="PERMONTH" Value="PERMONTH" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbType" runat="server">
                                            <script type="text/javascript">
                                                function rcbType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("FEE_SCHEDULE_TYPE", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("FEE_SCHEDULE_TYPE", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbType" runat="server" SelectedValue='<%# Bind("FEE_SCHEDULE_TYPE") %>'
                                            TabIndex="4" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="HEADCOUNT" Value="HEADCOUNT" />
                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                <telerik:RadComboBoxItem runat="server" Text="ONETIME" Value="ONETIME" />
                                                <telerik:RadComboBoxItem runat="server" Text="PERMONTH" Value="PERMONTH" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvType" runat="server" ControlToValidate="rcbType"
                                            Display="Dynamic" ErrorMessage="Please select Type" ForeColor="Red" ValidationGroup="valPayrollServices"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblType" runat="server" Text='<%# Eval("FEE_SCHEDULE_TYPE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TXN_CATEGORY" FilterControlAltText="Filter TXN_CATEGORY column"
                                    HeaderText="Txn Category" SortExpression="TXN_CATEGORY" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" UniqueName="TXN_CATEGORY">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTxnCategory" MaxLength="10" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("TXN_CATEGORY").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbTxnCategory_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="FEES" Value="FEES"  />
                                                <telerik:RadComboBoxItem runat="server" Text="TAX" Value="TAX" />
                                                <telerik:RadComboBoxItem runat="server" Text="FLEX" Value="FLEX" />
                                                <telerik:RadComboBoxItem runat="server" Text="PREMIUM" Value="PREMIUM" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbTxnCategory" runat="server">
                                            <script type="text/javascript">
                                                function rcbTxnCategory_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() != "All")
                                                        tableView.filter("TXN_CATEGORY", args.get_item().get_value(), "EqualTo");
                                                    else
                                                        tableView.filter("TXN_CATEGORY", args.get_item().get_value(), "NoFilter");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbTxnCategory" runat="server" SelectedValue='<%# Bind("TXN_CATEGORY") %>'
                                            TabIndex="5" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                           <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="FEES" Value="FEES" />
                                                <telerik:RadComboBoxItem runat="server" Text="TAX" Value="TAX" />
                                                <telerik:RadComboBoxItem runat="server" Text="FLEX" Value="FLEX" />
                                                <telerik:RadComboBoxItem runat="server" Text="PREMIUM" Value="PREMIUM" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblTxnCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvTxnCategory" runat="server" ControlToValidate="rcbTxnCategory"
                                            Display="Dynamic" ErrorMessage="Please select Txn Category" ForeColor="Red" ValidationGroup="valPayrollServices"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTxnCategory" runat="server" Text='<%# Eval("TXN_CATEGORY") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNT column"
                                    HeaderText="Gl Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%"><EditItemTemplate>
                                        <asp:Label ID="lblEditGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGlAccount" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGlAccount_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            DataValueField="PAY_INT_GL_ID" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" DataTextField="GL_ACCOUNT"
                                            TabIndex="6" DropDownWidth="400px" EmptyMessage="Select" AppendDataBoundItems="true"
                                            DataSourceID="edsPayrollInterfaceGL" Height="200px" Width="80%">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" align="left" valign="top">
                                                            <asp:Label ID="lblHdrGLAccount" runat="server" Text="GL Account"></asp:Label>
                                                        </td>
                                                        <td align="left" valign="top">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 100px;" valign="top">
                                                            <asp:Label ID="lblGLAccount" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top">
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
                                            Display="Dynamic" ErrorMessage="Please select Gl Account" ForeColor="red" InitialValue=""
                                            ValidationGroup="valPayrollServices"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="180px" Font-Bold="True" />
                                    <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column"
                                    HeaderText="GL Description" SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblEditGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblInsGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" Font-Bold="true" />
                                    <ItemStyle Width="350px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeletePayrollServices"
                                    ConfirmTextFormatString="Are you sure you want to delete the Payroll Service -{0}?"
                                    ConfirmTextFields="PAY_SRV_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPayrollServices" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PAYROLL_SERVICES" Include="PAYROLL_INTERFACE_GL" OrderBy="it.DISPLAY_ORDER">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPayrollInterfaceGL" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableFlattening="False" EntitySetName="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
