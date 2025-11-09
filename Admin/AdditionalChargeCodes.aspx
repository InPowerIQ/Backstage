<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdditionalChargeCodes.aspx.vb"
    Inherits="Admin_AdditionalChargeCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAdditionalChargeCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAdditionalChargeCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdditionalChargeCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAdditionalChargeCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAdditionalChargeCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAdditionalChargeCodes" LoadingPanelID="ralpAdditionalChargeCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbAdditionalChargeCodes" runat="server">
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

                function rgAdditionalChargeCodes_OnGridCreated(sender, args) {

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

                    if ($find("rgAdditionalChargeCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgAdditionalChargeCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgAdditionalChargeCodes_OnGridCreated($find("<%= rgAdditionalChargeCodes.ClientID%>"), ' ');
                }

                function rcbGL_OnClientSelectedIndexChanged(sender, eventArgs) {
                    if (sender.get_selectedItem() != null) {
                        var lblGLDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblDescription").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbGL", "lblGLDescription")).innerHTML = lblGLDescription;
                    }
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }   
                             
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAdditionalChargeCodes" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAdditionalChargeCodes" runat="server" DataSourceID="edsAdditionalChargeCodes"
                        AllowSorting="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowFilteringByColumn="false" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valAdditionalChargeCodes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgAdditionalChargeCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_ADDL_CHG_CODE_ID"
                            DataSourceID="edsAdditionalChargeCodes" CommandItemDisplay="Top" EditMode="InPlace"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Additional Charge Code" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Additional Charge Code" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Additional Charge Code"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditAdditionalChargeCodes"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PAY_ADDL_CHG_CODE" FilterControlAltText="Filter PAY_ADDL_CHG_CODE column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Charge Code"
                                    SortExpression="PAY_ADDL_CHG_CODE" UniqueName="PAY_ADDL_CHG_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbChargeCode" runat="server" MaxLength="10" TabIndex="1"
                                            Text='<%# Bind("PAY_ADDL_CHG_CODE") %>' Width="80%" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandChargeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvChargeCode" runat="server" ControlToValidate="rtbChargeCode"
                                            Display="Dynamic" ErrorMessage="Please enter Charge Code" ForeColor="Red" ValidationGroup="valAdditionalChargeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblChargeCode" runat="server" Text='<%# Eval("PAY_ADDL_CHG_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Font-Bold="True" />
                                    <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="Description"
                                    SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="2"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" Width="70%"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valAdditionalChargeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="350px" Font-Bold="True" />
                                    <ItemStyle Width="350px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNT column"
                                    HeaderText="GL" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGL" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGL_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            MarkFirstMatch="true" DataValueField="PAY_INT_GL_ID" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            HighlightTemplatedItems="true" DataTextField="GL_ACCOUNT" TabIndex="3" DropDownWidth="400px"
                                            EmptyMessage="Select" AppendDataBoundItems="true" DataSourceID="edsPayrollInterfaceGL"
                                            Height="200px" Width="80%">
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
                                                        <td valign="top" style="width: 100px;">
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
                                        <asp:Label ID="lblMandGL" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGL" runat="server" ControlToValidate="rcbGL" Display="Dynamic"
                                            ErrorMessage="Please select GL" ForeColor="red" InitialValue="" ValidationGroup="valAdditionalChargeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="160px" Font-Bold="True" />
                                    <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                               <telerik:GridTemplateColumn DataField="MASTER_TAX_FLAG" FilterControlAltText="Filter MASTER_TAX_FLAG column"
                                   HeaderText="Tax?" SortExpression="MASTER_TAX_FLAG" UniqueName="MASTER_TAX_FLAG" Visible="false">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTaxFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("MASTER_TAX_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbTaxFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbMaster" runat="server">
                                            <script type="text/javascript">
                                                function rcbTaxFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("MASTER_TAX_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("MASTER_TAX_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbMasterTaxFlag" runat="server" Checked='<%# IIF(Eval("MASTER_TAX_FLAG") = "Y", "True", "False") %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbMasterTaxFlag" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbMasterTaxFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("MASTER_TAX_FLAG")="Y","True","False") %>'
                                            SkinID="NoBold" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Font-Bold="True" />
                                    <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TXN_CATEGORY" FilterControlAltText="Filter TXN_CATEGORY column"
                                    HeaderText="Txn Category" SortExpression="TXN_CATEGORY" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" UniqueName="TXN_CATEGORY">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbTxnCategory" MaxLength="10" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("TXN_CATEGORY").CurrentFilterValue %>'
                                            Width="90%" OnClientSelectedIndexChanged="rcbTxnCategory_OnClientSelectedIndexChanged" >
                                            <Items>
                                                 <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="FEES" Value="FEES"  />
                                                <telerik:RadComboBoxItem runat="server" Text="TAX" Value="TAX" />
                                                <telerik:RadComboBoxItem runat="server" Text="FLEX" Value="FLEX" />
                                                <telerik:RadComboBoxItem runat="server" Text="PREMIUM" Value="PREMIUM" />
                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                <telerik:RadComboBoxItem runat="server" Text="INVOLUNTARY" Value="INVOLUNTARY" />
                                                <telerik:RadComboBoxItem runat="server" Text="OTHERS" Value="OTHERS" />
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
                                            TabIndex="4" Width="90%" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                            MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing">
                                           <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="FEES" Value="FEES" />
                                                <telerik:RadComboBoxItem runat="server" Text="TAX" Value="TAX" />
                                                <telerik:RadComboBoxItem runat="server" Text="FLEX" Value="FLEX" />
                                                <telerik:RadComboBoxItem runat="server" Text="PREMIUM" Value="PREMIUM" />
                                                <telerik:RadComboBoxItem runat="server" Text="PAYROLL" Value="PAYROLL" />
                                                <telerik:RadComboBoxItem runat="server" Text="INVOLUNTARY" Value="INVOLUNTARY" />
                                                <telerik:RadComboBoxItem runat="server" Text="OTHERS" Value="OTHERS" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblTxnCategory" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvTxnCategory" runat="server" ControlToValidate="rcbTxnCategory"
                                            Display="Dynamic" ErrorMessage="Please select Txn Category" ForeColor="Red" ValidationGroup="valAdditionalChargeCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTxnCategory" runat="server" Text='<%# Eval("TXN_CATEGORY") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column"
                                    HeaderText="GL Description" SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="400px" Font-Bold="true" />
                                    <ItemStyle Width="400px" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="WIRE_TRANSFER_FLAG" FilterControlAltText="Filter WIRE_TRANSFER_FLAG column" HeaderText="Wire Transfer Flag?" 
                                    UniqueName="WIRE_TRANSFER_FLAG" AutoPostBackOnFilter="true" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                                    FilterControlWidth="56%">
                                    <FilterTemplate>
                                           <telerik:RadComboBox ID="rcbWireTransferFlag" runat="server" OnClientKeyPressing="OnClientKeyPressing"
                                                            SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("WIRE_TRANSFER_FLAG").CurrentFilterValue %>'
                                                            OnClientSelectedIndexChanged="rcbWireTransferFlag_OnClientSelectedIndexChanged"
                                                            Width="70px" MarkFirstMatch="true" Filter="StartsWith">
                                                  <Items>
                                                      <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                      <telerik:RadComboBoxItem runat="server" Text="Yes" Value="Y" />
                                                      <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                                  </Items>
                                           </telerik:RadComboBox>
                                           <telerik:RadScriptBlock ID="rsbWireTransferFlag" runat="server">
                                                  <script type="text/javascript">
                                                      function rcbWireTransferFlag_OnClientSelectedIndexChanged(sender, args) {
                                                          var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                          if (args.get_item().get_value() == "All") {
                                                              tableView.filter("WIRE_TRANSFER_FLAG", args.get_item().get_value(), "NoFilter");
                                                          }
                                                          else {
                                                              tableView.filter("WIRE_TRANSFER_FLAG", args.get_item().get_value(), "EqualTo");
                                                          }
                                                      }
                                                  </script>
                                           </telerik:RadScriptBlock>
                                         </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbWireTransferFlag" runat="server" Checked='<%# IIf(Eval("WIRE_TRANSFER_FLAG") = "Y", "True", "False") %>' 
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbWireTransferFlag" runat="server" Checked='<%# IIf(Eval("WIRE_TRANSFER_FLAG") = "Y", "True", "False") %>'
                                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbWireTransferFlag" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Wrap="false"
                                                        Width="120px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteAdditionalChargeCodes"
                                    ConfirmTextFormatString="Are you sure you want to delete the Additional Charge Code -{0}?"
                                    ConfirmTextFields="PAY_ADDL_CHG_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsAdditionalChargeCodes" runat="server" DefaultContainerName="AdminPayrollCycleEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PAY_ADDL_CHARGE_CODES" Include="PAYROLL_INTERFACE_GL" OrderBy="it.PAY_ADDL_CHG_CODE">
                        <InsertParameters>                            
                            <asp:Parameter Name="MASTER_TAX_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="MASTER_TAX_FLAG" DbType="String" />
                        </UpdateParameters>
                         <InsertParameters>                            
                            <asp:Parameter Name="WIRE_TRANSFER_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="WIRE_TRANSFER_FLAG" DbType="String" />
                        </UpdateParameters>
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
