<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PaymentTerms.aspx.vb" Inherits="Admin_PaymentTerms" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPaymentTerms" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPaymentTerms" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPaymentTerms" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPaymentTerms" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPaymentTerms">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPaymentTerms" LoadingPanelID="ralpPaymentTerms" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPaymentTerm" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgPaymentTerms_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;

                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }
                    if ($find("<%= rgPaymentTerms.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgPaymentTerms.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPaymentTerms" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPaymentTerms" runat="server" CellSpacing="0" DataSourceID="edsPaymentTerms"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="60%" AllowFilteringByColumn="False" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgPaymentTerms" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgPaymentTerms_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PAY_TRM_ID"
                            DataSourceID="edsPaymentTerms" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Payment Terms" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkFeeType" runat="server" Text="Add Payment Term" CommandName="InitInsert"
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
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PAY_TRM_CODE" FilterControlAltText="Filter PAY_TRM_CODE column"
                                    HeaderText="Code" SortExpression="PAY_TRM_CODE" UniqueName="PAY_TRM_CODE" FilterControlWidth="68%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Text='<%# Bind("PAY_TRM_CODE") %>'
                                            TabIndex="1" MaxLength="10" Style="text-transform: uppercase" Width="75%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCodeimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgPaymentTerms"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" Text='<%# Eval("PAY_TRM_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="68%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" MaxLength="60" Style="text-transform: uppercase" Width="75%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgPaymentTerms"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAY_TRM_DAYS" DataType="System.Int16" FilterControlAltText="Filter PAY_TRM_DAYS column"
                                    HeaderText="Term Days" SortExpression="PAY_TRM_DAYS" UniqueName="PAY_TRM_DAYS"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbTermDays" runat="server" Text='<%# Bind("PAY_TRM_DAYS") %>'
                                            TabIndex="3" Type="Number" NumberFormat-DecimalDigits="0" NumberFormat-GroupSeparator="0"
                                            MaxLength="3" EnabledStyle-HorizontalAlign="Right" LabelWidth="" Width="50%">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblTermimportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvTermDays" runat="server" ControlToValidate="rntbTermDays"
                                            ErrorMessage="Please enter Term Days" ForeColor="Red" ValidationGroup="vgPaymentTerms"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTermDays" runat="server" Text='<%# Eval("PAY_TRM_DAYS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="PAY_TRM_CODE" ConfirmTextFormatString="Are you sure want to delete the Payment Term - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPaymentTerms" runat="server" ConnectionString="name=AdminBillCommissionEntities"
                        DefaultContainerName="AdminBillCommissionEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PAYMENT_TERMS" OnInserting="edsPaymentTerms_CUDFunction"
                        OnUpdating="edsPaymentTerms_CUDFunction" OrderBy="it.PAY_TRM_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
