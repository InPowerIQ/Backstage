<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FeeTypes.aspx.vb" Inherits="Admin_FeeTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        div.RadGrid .rgSelectedRow
        {
            background-color: rgb(151, 184, 232) !important;
        }
    </style>
</head>
<body>
    <form id="frmFeeTypes" runat="server">
    <div>
        <telerik:RadScriptBlock ID="rsbPlans" runat="server">
            <script type="text/javascript">
                function rgFeeTypes_OnGridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = browserWinHeight;
                    if (compareHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (compareHt - 155) + "px";
                    }
                    if ($find("rgFeeTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgFeeTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgFeeTypes_OnGridCreated($find("<%= rgFeeTypes.ClientID %>"), '');
                }
            </script>
        </telerik:RadScriptBlock>
        <telerik:RadScriptManager ID="rsmFeeTypes" runat="server">
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFeeTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampFeeTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFeeTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFeeTypes" LoadingPanelID="ralpFeeTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table runat="server" width="100%" style="table-layout: fixed;" id="tblFeeTypes">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFeeTypes" runat="server" DataSourceID="edsFeeTypes" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="100%" AllowSorting="True"
                        AllowFilteringByColumn="False" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgFeeTypes_OnGridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="valFeeTypes" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="FEE_TYP_ID" DataSourceID="edsFeeTypes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Fee Type" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkFeeType" runat="server" Text="Add Fee Type" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="FeeTypesEdit">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="FEE_CODE" FilterControlAltText="Filter FEE_CODE column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Code"
                                    SortExpression="FEE_CODE" UniqueName="FEE_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFeeCode" runat="server" Text='<%# Bind("FEE_CODE") %>'
                                            TabIndex="1" MaxLength="10" Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvFeeCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvFeeCode" runat="server" ControlToValidate="rtbFeeCode"
                                            Display="Dynamic" ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valFeeTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFeeCode" runat="server" Text='<%# Eval("FEE_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Style="text-transform: uppercase" MaxLength="60" Width="80%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valFeeTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="APPLY_PER" FilterControlAltText="Filter APPLY_PER column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Apply Per"
                                    SortExpression="APPLY_PER" UniqueName="APPLY_PER" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbApllyPer" runat="server" SelectedValue='<%# Bind("APPLY_PER") %>'
                                            Width="90%" TabIndex="3">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="EMPLOYEE" Value="E" />
                                                <telerik:RadComboBoxItem runat="server" Text="PLAN" Value="P" />
                                                <telerik:RadComboBoxItem runat="server" Text="MEMBER" Value="M" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblApllyPer" runat="server" Text='<%# IIF(EVAL("APPLY_PER")="E","EMPLOYEE",IIF(EVAL("APPLY_PER")="P","PLAN","MEMBER")) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbApplyPerFilter" runat="server" Width="90px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("APPLY_PER").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbApplyPerFilter_OnClientSelectedIndexChanged">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="EMPLOYEE" Value="E" />
                                                <telerik:RadComboBoxItem runat="server" Text="PLAN" Value="P" />
                                                <telerik:RadComboBoxItem runat="server" Text="MEMBER" Value="M" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbApplyPer" runat="server">
                                            <script type="text/javascript">
                                                function rcbApplyPerFilter_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("APPLY_PER", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("APPLY_PER", args.get_item().get_value(), "EqualTo");
                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DETAIL_BY_PARTICIPANT" FilterControlAltText="Filter DETAIL_BY_PARTICIPANT column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Detail by Participant?"
                                    SortExpression="DETAIL_BY_PARTICIPANT" UniqueName="DETAIL_BY_PARTICIPANT" FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkParticipant" runat="server" Checked='<%# If(Eval("DETAIL_BY_PARTICIPANT") Is DBNull.Value, "False", IIF(Eval("DETAIL_BY_PARTICIPANT")="Y","True","False")) %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkParticipant" runat="server" Checked='<%# IIF(Eval("DETAIL_BY_PARTICIPANT")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkParticipant" runat="server" Checked="true" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REPORT_TO_IRS_FLAG" FilterControlAltText="Filter REPORT_TO_IRS_FLAG column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Report to IRS ?"
                                    SortExpression="REPORT_TO_IRS_FLAG" UniqueName="REPORT_TO_IRS_FLAG" FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkReport" runat="server" Checked='<%# If(Eval("REPORT_TO_IRS_FLAG") Is DBNull.Value, "False", IIF(Eval("REPORT_TO_IRS_FLAG")="Y","True","False")) %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkitReport" runat="server" Checked='<%# IIF(Eval("REPORT_TO_IRS_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="FeeTypesDelete" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?"
                                    ConfirmTextFields="FEE_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsFeeTypes" runat="server" ConnectionString="name=AdminBillCommissionEntities"
                        DefaultContainerName="AdminBillCommissionEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="FEE_TYPES" OrderBy="it.fee_code">
                        <InsertParameters>
                            <asp:Parameter Name="DETAIL_BY_PARTICIPANT" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="DETAIL_BY_PARTICIPANT" DbType="String" />
                        </UpdateParameters>
                        <InsertParameters>
                            <asp:Parameter Name="REPORT_TO_IRS_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="REPORT_TO_IRS_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
