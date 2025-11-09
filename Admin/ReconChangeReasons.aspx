<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReconChangeReasons.aspx.vb"
    Inherits="Admin_ReconChangeReasons" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
    </div>
    <telerik:RadScriptManager ID="RadScriptManager1" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpReconChgCodes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampReconChgCodes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgReconChangeReasons">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgReconChangeReasons" LoadingPanelID="ralpReconChgCodes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPlanTypes" runat="server">
        <script language="javascript" type="text/javascript">
            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (500 > dataHeight) {

                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (500 * 0.67) + "px";
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <br />
    <table id="tblReconChgReason" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgReconChangeReasons" runat="server" AllowAutomaticDeletes="True"
                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                    AllowSorting="True" DataSourceID="edsReconChangeReasons" GridLines="None" Width="60%">
                    <ValidationSettings ValidationGroup="valRecon" />
                    <ClientSettings>
                        <ClientEvents OnGridCreated="GridCreated" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="BIL_REC_CHG_ID"
                        DataSourceID="edsReconChangeReasons" EditMode="InPlace" AllowMultiColumnSorting="True">
                        <CommandItemSettings RefreshText="" />
                        <RowIndicatorColumn Visible="False">
                        </RowIndicatorColumn>
                        <ExpandCollapseColumn Created="True">
                        </ExpandCollapseColumn>
                        <CommandItemTemplate>
                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap;">
                                        <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Reconciliation Reason"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ReconEdit" InsertText="Save"
                                UpdateText="Update">
                                <HeaderStyle Width="50px" Wrap="False" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="false" VerticalAlign="Top" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="BIL_REC_CHG_CODE" FilterControlAltText="Filter BIL_REC_CHG_CODE column"
                                HeaderText="Change Code" SortExpression="BIL_REC_CHG_CODE" UniqueName="BIL_REC_CHG_CODE"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbReconCode" runat="server" Width="75%" Text='<%# Bind("BIL_REC_CHG_CODE") %>'
                                        MaxLength="10" Style="text-transform: uppercase" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvReconCode" runat="server" ControlToValidate="rtbReconCode"
                                        ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valRecon" Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblReconCode" runat="server" Text='<%# Eval("BIL_REC_CHG_CODE") %>'
                                        SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="20%" />
                                <ItemStyle HorizontalAlign="Left" Wrap="True" Width="20%" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                HeaderText="Change reason" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbReconReason" runat="server" Width="96%" Text='<%# Bind("DESCRIPTION") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="60" Style="text-transform: uppercase"
                                        TabIndex="2">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblReason" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvReconReason" runat="server" ControlToValidate="rtbReconReason"
                                        ErrorMessage="Please enter Reason" ForeColor="Red" ValidationGroup="valRecon"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblReconReason" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" />
                                <ItemStyle HorizontalAlign="Left" Wrap="True" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="ReconDeletecolumn" ConfirmTextFields="BIL_REC_CHG_CODE" ConfirmTextFormatString="Are you sure you want to delete this ReconciliationReason - {0}?">
                                <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                        <EditFormSettings>
                            <EditColumn UniqueName="ReconEdit" FilterControlAltText="Filter EditCommandColumn1 column">
                            </EditColumn>
                        </EditFormSettings>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsReconChangeReasons" runat="server" DefaultContainerName="AdmGeneralEntities"
                    EnableDelete="True" EnableFlattening="False" OrderBy="it.BIL_REC_CHG_CODE" EnableInsert="True"
                    EnableUpdate="True" EntitySetName="BILL_RECON_CHANGE_CODES">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
