<%@ Page Language="VB" AutoEventWireup="false" CodeFile="COBRACoverageTypes.aspx.vb"
    Inherits="Admin_COBRA_Coverage_Types" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="fmCobraCoverageTypes" runat="server">
    <telerik:RadScriptManager ID="rsmCobraCoverageTypes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCobraCoverageTypes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCobraCoverageTypes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgCobraCoverageTypes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgCobraCoverageTypes" LoadingPanelID="ralpCobraCoverageTypes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCobCvgTyp" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (320 > dataHeight) {

                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (320 * 0.67) + "px";
                }
                if ($find("<%= rgCobraCoverageTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgCobraCoverageTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function rcbCoverage_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }


        </script>
    </telerik:RadScriptBlock>
    <table id="tblCobraCoverageTypes" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgCobraCoverageTypes" runat="server" AllowSorting="True" CellSpacing="0"
                    DataSourceID="edsCobraCoverageTypes" GridLines="None" AllowAutomaticDeletes="True"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="60%" AllowFilteringByColumn="False">
                    <ValidationSettings ValidationGroup="vgCobraCoverageTypes" />
                    <ClientSettings>
                        <Selecting AllowRowSelect="true" />
                        <ClientEvents OnGridCreated="GridCreated" />
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CBR_GRP_CVG_TYP_ID"
                        DataSourceID="edsCobraCoverageTypes" EditMode="InPlace" AllowMultiColumnSorting="True">
                        <CommandItemSettings AddNewRecordText="Add COBRA Coverage Type" />
                        <RowIndicatorColumn Visible="False">
                        </RowIndicatorColumn>
                        <ExpandCollapseColumn Created="True">
                        </ExpandCollapseColumn>
                        <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add COBRA Coverage Type" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap; ">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add COBRA Coverage Type"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="70px">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 63px; white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter CobraCoverageEditColumn column"
                                InsertText="Save" UpdateText="Update" UniqueName="EditCommandColumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn FilterControlAltText="Filter COVERAGE_TYPES.CVG_TYP_CODE column"
                                HeaderText="Coverage" DataType="System.String" UniqueName="COVERAGE_TYPES.CVG_TYP_CODE"
                                DataField="COVERAGE_TYPES.CVG_TYP_CODE" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbCoverage" runat="server" DataSourceID="edsCoverageTypes"
                                        DataTextField="CVG_TYP_CODE" DataValueField="CVG_TYP_ID" SelectedValue='<%# Bind("CVG_TYP_ID") %>'
                                        DropDownWidth="400px" Width="80%" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                        EmptyMessage="Select" TabIndex="1" OnClientKeyPressing="rcbCoverage_OnClientKeyPressing"
                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px;" align="left">
                                                        <asp:Label ID="lblHdrCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                    <td style="width: 120px;" align="left">
                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px;">
                                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Width="100px" Text='<%# Eval("CVG_TYP_CODE") %>'></asp:Label>
                                                    </td>
                                                    <td style="width: 120px;">
                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Width="260px" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvCoverage" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCoverage" runat="server" ControlToValidate="rcbCoverage"
                                        ErrorMessage="Please select Coverage" ForeColor="Red" Display="Dynamic" ValidationGroup="vgCobraCoverageTypes"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCoverage" runat="server" SkinID="NoBold" Text='<%# Eval("COVERAGE_TYPES.CVG_TYP_CODE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="15%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="CVG_DISP_ORDER" DataType="System.Int16" FilterControlAltText="Filter CVG_DISP_ORDER column"
                                HeaderText="Cvg Disp Order" SortExpression="CVG_DISP_ORDER" UniqueName="CVG_DISP_ORDER"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                <EditItemTemplate>
                                    <telerik:RadNumericTextBox ID="rntbxCvgDispOrder" runat="server" MaxLength="2" text='<%# Bind("CVG_DISP_ORDER") %>'
                                        Width="60px" TabIndex="2">
                                        <NegativeStyle Resize="None" />
                                        <NumberFormat DecimalDigits="0" ZeroPattern="n" />
                                    </telerik:RadNumericTextBox>
                                    <asp:Label ID="lblrfvCvgDispOrder" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCvgDispOrder" runat="server" Display="Dynamic"
                                        ControlToValidate="rntbxCvgDispOrder" ErrorMessage="Please enter Cvg Disp Order"
                                        ForeColor="Red" ValidationGroup="vgCobraCoverageTypes"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblCvgDispOrder" runat="server" SkinID="NoBold" Text='<%# Eval("CVG_DISP_ORDER") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                    Wrap="false" />
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="15%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn FilterControlAltText="Filter COVERAGE_TYPES1.CVG_TYP_CODE column"
                                HeaderText="Subset" DataField="COVERAGE_TYPES1.CVG_TYP_CODE" DataType="System.String"
                                UniqueName="COVERAGE_TYPES1.CVG_TYP_CODE" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadComboBox ID="rcbSubset" runat="server" DataSourceID="edsCoverageTypes"
                                        DataTextField="CVG_TYP_CODE" DataValueField="CVG_TYP_ID" SelectedValue='<%# Bind("CVG_TYP_ID_SUBSET_OF") %>'
                                        DropDownWidth="400px" Width="80%" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                        EmptyMessage="Select" TabIndex="3" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientKeyPressing="rcbCoverage_OnClientKeyPressing">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px;" align="left">
                                                        <asp:Label ID="lblHdrCode" runat="server" Text="Code"></asp:Label>
                                                    </td>
                                                    <td style="width: 120px;" align="left">
                                                        <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px;">
                                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Width="100px" Text='<%# Eval("CVG_TYP_CODE") %>'></asp:Label>
                                                    </td>
                                                    <td style="width: 120px;">
                                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Width="260px" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:Label ID="lblrfvSubset" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvSubset" runat="server" ControlToValidate="rcbSubset"
                                        ErrorMessage="Please select Subset" ForeColor="Red" Display="Dynamic" ValidationGroup="vgCobraCoverageTypes"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblSubset" runat="server" SkinID="NoBold" Text='<%# Eval("COVERAGE_TYPES1.CVG_TYP_CODE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="15%" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="15%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete the Coverage - {0}?"
                                FilterControlAltText="Filter column column" ConfirmTextFields="COVERAGE_TYPES.CVG_TYP_CODE"
                                UniqueName="DeleteCommandColumn">
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                            </telerik:GridButtonColumn>
                        </Columns>
                        <EditFormSettings>
                            <EditColumn UniqueName="CobraCoverageEditColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                            </EditColumn>
                        </EditFormSettings>
                    </MasterTableView>
                </telerik:RadGrid>
            </td>
        </tr>
    </table>
    <asp:EntityDataSource ID="edsCobraCoverageTypes" runat="server" ConnectionString="name=GeneralEntities"
        DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
        EnableInsert="True" EnableUpdate="True" EntitySetName="COBRA_GROUP_CVG_TYPES"
        Include="COVERAGE_TYPES, COVERAGE_TYPES1" OnInserting="edsCobraCoverageTypes_CUDFunction"
        OnUpdating="edsCobraCoverageTypes_CUDFunction">
    </asp:EntityDataSource>
    <asp:EntityDataSource ID="edsCoverageTypes" runat="server" ConnectionString="name=GeneralEntities"
        DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
        EnableInsert="True" EnableUpdate="True" EntitySetName="COVERAGE_TYPES" OrderBy="it.CVG_TYP_CODE">
    </asp:EntityDataSource>
    </form>
</body>
</html>
