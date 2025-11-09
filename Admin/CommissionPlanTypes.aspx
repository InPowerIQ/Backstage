<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionPlanTypes.aspx.vb"
    Inherits="Admin_CommissionPlanTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCommissionPlanTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCommissionPlanTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommissionPlanTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampCommissionPlanTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1CommissionPlanTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgCommissionPlanTypes" LoadingPanelID="ralpCommissionPlanTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCommissionPlanTypes" runat="server">
            <script language="javascript" type="text/javascript">

                function pageload() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function GridCreated(sender, args) {                   
                    var browserWinHeight;
                    if ($find("<%= rgCommissionPlanTypes.ClientID %>") != null) {
                        if (typeof (window.innerWidth) == 'number') {
                            browserWinHeight = window.innerHeight;
                        }
                        else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                            browserWinHeight = document.documentElement.clientHeight;
                        }
                        else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                            browserWinHeight = document.body.clientHeight;
                        }
                        var decidedHt = browserWinHeight - 115;
                        decidedHt = decidedHt * 0.95;
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (scrollArea != null) {
                            if (decidedHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                                $find("<%= rgCommissionPlanTypes.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                                $find("<%= rgCommissionPlanTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                            else {
                                scrollArea.style.height = decidedHt + "px";
                                $find("<%= rgCommissionPlanTypes.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                                $find("<%= rgCommissionPlanTypes.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                            }
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tb1CommissionPlanTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCommissionPlanTypes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        CellSpacing="0" DataSourceID="edsCommissionPlanTypes" GridLines="None" Width="80%"
                        AllowSorting="True">
                        <ValidationSettings ValidationGroup="ValCommissionPlanType" />
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_PLN_TYP_ID" DataSourceID="edsCommissionPlanTypes"
                            AllowMultiColumnSorting="True" CommandItemDisplay="Top" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Commission Plan Type " />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkCommissionPlanTypes" runat="server" Text="Add Commission Plan Type" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PlanTypeEdit">
                                    <HeaderStyle Width="5%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLN_TYP_CODE column"
                                    HeaderText="Plan Type" SortExpression="COMM_PLN_TYP_CODE" UniqueName="COMM_PLN_TYP_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="40%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCommissionPlanType" runat="server" MaxLength="10" Text='<%# Bind("COMM_PLN_TYP_CODE") %>'
                                            Width="65%" TabIndex="1" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblCommPlanTypeErrMsg" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvtype" runat="server" ControlToValidate="rtbCommissionPlanType"
                                            ErrorMessage="Please enter Plan Type" ForeColor="Red" ValidationGroup="ValCommissionPlanType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCommissionPlanCode" runat="server" Text='<%# Eval("COMM_PLN_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COMM_PLN_TYP_DESC" FilterControlAltText="Filter COMM_PLN_TYP_DESC column"
                                    FilterControlWidth="45%" AutoPostBackOnFilter="true" HeaderText="Description"
                                    SortExpression="COMM_PLN_TYP_DESC" UniqueName="COMM_PLN_TYP_DESC" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCommPlanDescription" runat="server" MaxLength="60" Text='<%# Bind("COMM_PLN_TYP_DESC") %>'
                                            Width="90%" TabIndex="2" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvdescription" runat="server" ControlToValidate="rtbCommPlanDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValCommissionPlanType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCommissionDescription" runat="server" Text='<%# Eval("COMM_PLN_TYP_DESC") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="35%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="35%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AllowFiltering="False" DataField="AUTO_GEN_RECEIVABLE_FLAG"
                                    FilterControlAltText="Filter AUTO_GEN_RECEIVABLE_FLAG column" HeaderText="Auto Receivable?"
                                    SortExpression="AUTO_GEN_RECEIVABLE_FLAG" UniqueName="AUTO_GEN_RECEIVABLE_FLAG">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAutoReceivableflag" runat="server" TabIndex="3" Checked='<%# IIF(Eval("AUTO_GEN_RECEIVABLE_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbAutoReceivableflag" Checked="true" runat="server" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAutoReceivableflag" runat="server" Checked='<%# IIF(Eval("AUTO_GEN_RECEIVABLE_FLAG")="Y","True","False")%>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="7%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int32" FilterControlAltText="Filter DISPLAY_SEQ column"
                                    HeaderText="Display Sequence" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ" FilterControlWidth="65%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSevDispSeq" MaxLength="10" TabIndex="4" Style="text-transform: uppercase;"
                                            runat="server" Width="70%" Text='<%# Bind("DISPLAY_SEQ") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblSevDispSeqStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSevDispSeq" runat="server" ErrorMessage="Please enter Sequence"
                                            ValidationGroup="ValCommissionPlanType" ForeColor="Red" ControlToValidate="rtbSevDispSeq"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDispSeq" SkinID="NoBold" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="7%" Font-Bold="false" />
                                    <HeaderStyle HorizontalAlign="Center" Width="7%" Font-Bold="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                    FilterControlWidth="40%" HeaderText="Display?" SortExpression="DISPLAY_FLAG"
                                    CurrentFilterFunction="StartsWith" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSevDisplay" Width="100%" MarkFirstMatch="true" runat="server"
                                            Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("DISPLAY_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSevDisplay_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSevDisplayFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbSevDisplay_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbSevDispFlag" runat="server" TabIndex="5" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbSevDispFlag" runat="server" Checked="True" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbSevDispFlag" runat="server" Enabled="False" Checked='<%# IIf(Eval("DISPLAY_FLAG") = "Y", "True", "False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Width="5%" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="ColumnDeletePlanType" ConfirmTextFormatString="Are you sure you want to delete the Plan Type - {0}?"
                                    ConfirmTextFields="COMM_PLN_TYP_CODE">
                                    <HeaderStyle Width="5%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="5%" Wrap="true" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsCommissionPlanTypes" runat="server" ConnectionString="name=AdminBillCommissionEntities"
                        DefaultContainerName="AdminBillCommissionEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="COMM_PLAN_TYPES" OrderBy="it.display_flag DESC,it.display_seq,it.COMM_PLN_TYP_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="AUTO_GEN_RECEIVABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="AUTO_GEN_RECEIVABLE_FLAG" DbType="String" />
                            <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
