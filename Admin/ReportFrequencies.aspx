<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReportFrequencies.aspx.vb"
    Inherits="Admin_ReportFrequencies" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmREportFrequency" runat="server">
    <telerik:RadScriptManager ID="rsmReportFrequncy" runat="server">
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
        <telerik:RadScriptBlock ID="rsbReportFrequencies" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgReportFrequencies_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (320 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (320 * 0.67) + "px";
                    }
                    if ($find("<%= rgReportFrequencies.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgReportFrequencies.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpReportFrequencies" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReportFrequencies" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgReportFrequencies">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgReportFrequencies" LoadingPanelID="ralpReportFrequencies" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblReportFrequencies" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReportFrequencies" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="False"
                        AllowSorting="True" DataSourceID="edsReportFrequencies" Width="60%" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="valReportFrequencies" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgReportFrequencies_GridCreated" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" DataKeyNames="SCH_RPT_FRQ_ID"
                            DataSourceID="edsReportFrequencies" EditMode="InPlace" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Report Frequency" RefreshText="" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Report Frequency"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditRepFrequencies column"
                                    UniqueName="EditRepFrequencies" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="FREQUENCY" FilterControlAltText="Filter FREQUENCY column" HeaderText="Frequency"
                                    SortExpression="FREQUENCY" UniqueName="FREQUENCY" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFrequency" runat="server" MaxLength="20" TabIndex="1"
                                            Text='<%# Bind("FREQUENCY") %>' Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandFrequency" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblDupErrMsg" runat="server" ForeColor="Red" OnPreRender="lblDupErrMsg_PreRender"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvFrequency" runat="server" ControlToValidate="rtbFrequency"
                                            Display="Dynamic" ErrorMessage="Please enter Frequency" ForeColor="Red" ValidationGroup="valReportFrequencies"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFrequency" runat="server" SkinID="NoBold" Text='<%# Eval("FREQUENCY") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column" HeaderText="Description"
                                    SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="90%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="2"
                                            Text='<%# Bind("DESCRIPTION") %>' Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valReportFrequencies"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="38%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="38%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteRepFrequencies column"
                                    UniqueName="DeleteRepFrequencies" ConfirmTextFields="FREQUENCY" ConfirmTextFormatString="Are you sure want to delete the Frequency - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsReportFrequencies" runat="server" ConnectionString="name=AdminScheduleEntities"
                        DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="SCH_RPT_FREQUENCIES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
