<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VivMiscChrgTypes.aspx.vb"
    Inherits="Account_VivMiscChrgTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmVivMiscCharge" runat="server">
    <telerik:RadScriptManager ID="rsmVivMiscCharge" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpVivMiscCharge" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramMiscChargeTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblVivMiscChrg">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblVivMiscChrg" LoadingPanelID="ralpVivMiscCharge" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbVivMiscCharge" runat="server">
            <script type="text/javascript" language="javascript">
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rgVivMiscCharge_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 250;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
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

                function rcbGLAccount_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblVivMiscChrg" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgVivMiscCharge" runat="server" AllowSorting="True" DataSourceID="edsVivMiscChargeTypes"
                        GroupPanelPosition="Top" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                        AllowAutomaticDeletes="true" AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgVivMiscCharge_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_MISC_CHRG_TYP_ID" AllowMultiColumnSorting="true"
                            CommandItemDisplay="Top" AllowSorting="true" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Vivature Miscellaneous Charge Type" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Vivature Miscellaneous Charge Type" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkVivMiscCharge" runat="server" Text="Add Vivature Miscellaneous Charge Type"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditVivMisccharge"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="22px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="22px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="MISC_CHARGE_TYPE" FilterControlAltText="Filter MISC_CHARGE_TYPE column"
                                    HeaderText="Misc Charge Type" SortExpression="MISC_CHARGE_TYPE" UniqueName="MISC_CHARGE_TYPE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbMISC_CHARGE_TYPE" runat="server" Text='<%# Bind("MISC_CHARGE_TYPE") %>'
                                            TabIndex="1" Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" MaxLength="30">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfMISC_CHARGE_TYPE" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvMISC_CHARGE_TYPE" runat="server" ControlToValidate="rtbMISC_CHARGE_TYPE"
                                            Display="Dynamic" ErrorMessage="Please enter Misc Charge Type" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblrfMISC_CHARGE_TYPE" runat="server" SkinID="NoBold" Text='<%# Bind("MISC_CHARGE_TYPE") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMISC_CHARGE_TYPE" runat="server" SkinID="NoBold" Text='<%# Eval("MISC_CHARGE_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="150px"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="80%" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="80%" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="60">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescriptionViv" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescriptionViv" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="170px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="INTERFACE_ACCOUNTS.GL_ACCOUNT" DataType="System.String"
                                    FilterControlAltText="Filter INTERFACE_ACCOUNTS.GL_ACCOUNT column" HeaderText="GL Account"
                                    SortExpression="INTERFACE_ACCOUNTS.GL_ACCOUNT" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                    UniqueName="INTERFACE_ACCOUNTS.GL_ACCOUNT">                               
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGLAccount" runat="server" Width="50%" DataSourceID="sdsGLAccMisc"
                                            ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("INT_ACC_ID") %>'
                                            AllowCustomText="false" MarkFirstMatch="true" Filter="StartsWith" DataTextField="gl_account"
                                            DataValueField="int_acc_id" EmptyMessage="Select" DropDownWidth="150px" HighlightTemplatedItems="true"
                                            TabIndex="3" OnClientKeyPressing="rcbGLAccount_OnClientKeyPressing" EnableLoadOnDemand="true">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 100px">
                                                            <asp:Label ID="lblGlAccountHdr" runat="server" Text="GL Account"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 100px">
                                                            <asp:Label ID="lblGlAcc" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblGLStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvGLAccount" runat="server" ControlToValidate="rcbGLAccount"
                                            Display="Dynamic" InitialValue="" ErrorMessage="Please select GL Account" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" SkinID="NoBold" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" FilterControlAltText="Filter DISPLAY_SEQ column"
                                    DataType="System.Int32" HeaderText="Display Seq" SortExpression="DISPLAY_SEQ"
                                    UniqueName="DISPLAY_SEQ" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDisplayseq" runat="server" Width="80%" MaxLength="3"
                                            Text='<%# Bind("DISPLAY_SEQ") %>' TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MinValue="0" onkeydown="PreventBackSpaceTemp(this, event);" EnabledStyle-HorizontalAlign="Right"
                                            NumberFormat-DecimalDigits="0">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblDisplayseqViv" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDisplayseq" runat="server" ControlToValidate="rntbDisplayseq"
                                            Display="Dynamic" ErrorMessage="Please enter Display Seq" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" Width="70px" />
                                    <HeaderStyle Font-Bold="true" VerticalAlign="Top" HorizontalAlign="Center" Width="70px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EXCLUDE_FLAG" FilterControlAltText="Filter EXCLUDE_FLAG column"
                                    HeaderText="Exclude in Check Calculation?" SortExpression="EXCLUDE_FLAG" UniqueName="EXCLUDE_FLAG"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbExcludeFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EXCLUDE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbExcludeFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="rcbGLAccount_OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbExcludeFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbExcludeFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EXCLUDE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EXCLUDE_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkExcludeFlag" runat="server" TabIndex="5" Checked='<%# IIF(Eval("EXCLUDE_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkIExcludeFlag" runat="server" Checked='<%# IIF(Eval("EXCLUDE_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkExcludeFlag" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn FilterControlAltText="Filter column column" CommandName="Delete"
                                    ButtonType="ImageButton" UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Vivature Miscellaneous Charge Type - {0}?"
                                    ConfirmTextFields="MISC_CHARGE_TYPE">
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="center" Width="20px" />
                                    <HeaderStyle VerticalAlign="Top" Font-Bold="true" HorizontalAlign="Center" Width="20px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsVivMiscChargeTypes" runat="server" EnableInsert="true"
                        EnableDelete="true" EnableUpdate="true" DefaultContainerName="PMContractSetup"
                        EnableFlattening="False" EntitySetName="PM_MISC_CHARGE_TYPES" Include="INTERFACE_ACCOUNTS"
                        OrderBy="it.DISPLAY_SEQ">
                        <InsertParameters>
                            <asp:Parameter Name="EXCLUDE_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="EXCLUDE_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsGLAccMisc" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	gl_account
	, description
    , int_acc_id
FROM
	interface_accounts
ORDER BY
    gl_account
"></asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
