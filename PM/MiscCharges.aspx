<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MiscCharges.aspx.vb" Inherits="PM_MiscCharges" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmMiscCharges" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpMiscCharges" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramMiscCharges" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblMiscCharges">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMiscCharges" LoadingPanelID="ralpMiscCharges" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbMiscCharges" runat="server">
            <script type="text/javascript" language="javascript">

                function rgMiscCharges_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 170;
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

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgMiscCharges_OnGridCreated($find("<%= rgMiscCharges.ClientID %>"), '');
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
                
                function rcbChargeType_OnClientKeyPressing(sender, args) {

                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }
                }

                // Added By Vignesh Babu.S.S on 11-23-2016 
                function rcbDisFlag_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());

                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblMiscCharges" runat="server" width="80%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgMiscCharges" runat="server" DataSourceID="edsMiscCharges"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                        AllowMultiColumnSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        AllowFilteringByColumn="false" AllowSorting="True">
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgMiscCharges_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_MISC_CHARGE_ID" DataSourceID="edsMiscCharges"
                            EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top" AllowSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Miscellaneous Charge" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif" ToolTip="Add Miscellaneous Charge"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkMiscCharge" runat="server" Text="Add Miscellaneous Charge"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="MiscChargesEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PM_MISC_CHARGE_CODE" FilterControlAltText="Filter PM_MISC_CHARGE_CODE column"
                                    HeaderText="Code" SortExpression="PM_MISC_CHARGE_CODE" FilterControlWidth="60%"
                                    AllowFiltering="true" AllowSorting="true" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" UniqueName="PM_MISC_CHARGE_CODE">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbPM_MISC_CHARGE_CODE" runat="server" MaxLength="20" Text='<%# Bind("PM_MISC_CHARGE_CODE") %>'
                                            TabIndex="1" Width="80%" Style="text-transform: uppercase" AllowSorting="true"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfPM_MISC_CHARGE_CODE" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPM_MISC_CHARGE_CODE" runat="server" ControlToValidate="rtbPM_MISC_CHARGE_CODE"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblrfPM_MISC_CHARGE_CODE" runat="server" SkinID="NoBold" Text='<%# Bind("PM_MISC_CHARGE_CODE") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPM_MISC_CHARGE_CODE" runat="server" SkinID="NoBold" Text='<%# Eval("PM_MISC_CHARGE_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="170px"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Description" FilterControlAltText="Filter Description column"
                                    HeaderText="Description" SortExpression="Description" FilterControlWidth="80%"
                                    AllowSorting="true" AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    UniqueName="Description">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="80%" MaxLength="60"
                                            AllowSorting="true" Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="330px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="330px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PM_MISC_CHARGE_TYPES.DESCRIPTION" DataType="System.String" CurrentFilterFunction="StartsWith"
                                    FilterControlAltText="Filter PM_MISC_CHARGE_TYPES.DESCRIPTION column" HeaderText="Charge Type"  
                                    SortExpression="PM_MISC_CHARGE_TYPES.DESCRIPTION" FilterControlWidth="80%" AllowSorting="true"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" UniqueName="PM_MISC_CHARGE_TYPES.DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbChargeType" runat="server" Width="80%" DataSourceID="sdsChargeType"
                                            ChangeTextOnKeyBoardNavigation="true" SelectedValue='<%# Bind("PM_MISC_CHRG_TYP_ID") %>'
                                            EnableLoadOnDemand="true" MarkFirstMatch="true" OnClientKeyPressing="rcbChargeType_OnClientKeyPressing"
                                            Filter="StartsWith" DataTextField="description" DataValueField="pm_misc_chrg_typ_id" onkeydown="PreventBackSpaceTemp(this, event);"
                                            EmptyMessage="Select" DropDownWidth="550px" HighlightTemplatedItems="true" Style="text-transform: uppercase" 
                                            TabIndex="3">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 150px" valign="top">
                                                            <asp:Label ID="lblGlChargeTypeHdr" runat="server" Text="Charge Type"></asp:Label>
                                                        </td>
                                                        <td style="width: 150px" valign="top">
                                                            <asp:Label ID="lblGLDescHdr" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                        <td style="width: 100px" valign="top">
                                                            <asp:Label ID="lblGLAccHdr" runat="server" Text="GL Account"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td valign="top" style="width: 150px">
                                                            <asp:Label ID="lblGlChargeType" runat="server" SkinID="NoBold" Text='<%# Eval("MISC_CHARGE_TYPE") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 150px">
                                                            <asp:Label ID="lblGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                        <td valign="top" style="width: 100px">
                                                            <asp:Label ID="lblGLAcc" runat="server" SkinID="NoBold" Text='<%# Eval("GL_ACCOUNT") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblChargeTypeStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvChargeType" runat="server" ControlToValidate="rcbChargeType"
                                            Display="Dynamic" InitialValue="" ErrorMessage="Please select Charge type" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblChargeTypeItem" runat="server" SkinID="NoBold" Text='<%# Eval("PM_MISC_CHARGE_TYPES.DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px"
                                        Wrap="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column" 
                                    AllowFiltering="true" SortExpression="DISPLAY_FLAG" AllowSorting="true" HeaderText="Display?" UniqueName="DISPLAY_FLAG" FilterControlWidth="56%">
                                      <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbDisFlag" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbDisFlag_OnClientKeyPressing"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            Width="50px" OnClientSelectedIndexChanged="rcbDisFlag_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbBillThroughAmdFlag" runat="server">
                                        <script type="text/javascript">
                                            function rcbDisFlag_OnClientSelectedIndexChanged(sender, args) {
                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                if (args.get_item().get_value() == "All")
                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                else
                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                            }
                                        </script>
                                    </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbDisFlagEdit" runat="server" Checked="true" TabIndex="4"/>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbDisFlagEdit" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbDisFlagItem" runat="server" Enabled="false" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" FilterControlAltText="Filter DISPLAY_SEQ column" DataType="System.Int32"
                                    AllowFiltering="false" AllowSorting="true" SortExpression="DISPLAY_SEQ" HeaderText="Display Seq" UniqueName="DISPLAY_SEQ" FilterControlWidth="56%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox runat="server" ID="rntbDisSeqEdit" Width="80%" Text='<%# Bind("DISPLAY_SEQ") %>' EnabledStyle-HorizontalAlign="Right"
                                            MaxLength="3" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="0"/>
                                        <asp:Label ID="lbldDisSeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDisSeq" runat="server" ControlToValidate="rntbDisSeqEdit"
                                            Display="Dynamic" ErrorMessage="Please enter <br/>Display Seq" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label runat="server" ID="lblDisSeqItem" Width="60px" SkinID="NoBold" Text='<%# Eval("DISPLAY_SEQ") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="90px" VerticalAlign="Top" Font-Bold="true"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Right" Width="90px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="MiscChargesDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Miscellaneous Charge - {0}?"
                                    ConfirmTextFields="PM_MISC_CHARGE_CODE" FilterControlAltText="Filter DelCmdClmn column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="EdsMiscCharges" runat="server" DefaultContainerName="PMAdminEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PM_MISC_CHARGES" Include="PM_MISC_CHARGE_TYPES" OrderBy="it.display_flag desc, it.display_seq">
                        <InsertParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsChargeType" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
                                            pmct.misc_charge_type
                                            , pmct.pm_misc_chrg_typ_id
	                                        , pmct.description
                                            , ia.gl_account  
                                       FROM
	                                        pm_misc_charge_types pmct
                                            JOIN interface_accounts ia ON ( pmct.int_acc_id = ia.int_acc_id )
                                       ORDER BY
                                             pmct.display_seq "></asp:SqlDataSource>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
