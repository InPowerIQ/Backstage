<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReportFormats.aspx.vb" Inherits="Admin_ReportFormats" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReportFormats" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReportFormat" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReportFormat" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampReportFormat" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tb1ReportFormat">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgReportFormat" LoadingPanelID="ralpReportFormat" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReportFormat" runat="server">
            <script language="javascript" type="text/javascript">

                function pageload() {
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
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tb1ReportFormat" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReportFormat" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" Width="60%" AllowSorting="True"
                        CellSpacing="0" DataSourceID="edsReportFormats" GridLines="None" AllowFilteringByColumn="False">
                        <ValidationSettings ValidationGroup="valReportFormat" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="FMT_ID"
                            DataSourceID="edsReportFormats" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Report Format" RefreshText="" />
                            <RowIndicatorColumn Visible="false">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="true">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Report Format"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ReportTypeEdit">
                                    <HeaderStyle Width="10%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="FMT_CODE" FilterControlAltText="Filter FMT_CODE column"
                                    HeaderText="Type" SortExpression="FMT_CODE" UniqueName="FMT_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbType" runat="server" Text='<%# Bind("FMT_CODE") %>' Width="80%"
                                            MaxLength="10" Style="text-transform: uppercase" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValtype" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblReportErrMsg" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvtype" runat="server" ControlToValidate="rtbType"
                                            ErrorMessage="Please enter Type" ForeColor="Red" ValidationGroup="valReportFormat"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblType" runat="server" Text='<%# Eval("FMT_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="30%" />
                                    <ItemStyle Wrap="true" VerticalAlign="Top" HorizontalAlign="Left" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="96%" MaxLength="60" Style="text-transform: uppercase" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ErrorMessage="Please enter Description"
                                            ControlToValidate="rtbDescription" ValidationGroup="valReportFormat" Display="Dynamic"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="50%" />
                                    <ItemStyle Wrap="true" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="columnDeleteFormat" ConfirmTextFormatString="Are you sure you want to delete the Type - {0}?"
                                    ConfirmTextFields="FMT_CODE">
                                    <HeaderStyle Width="5%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="5%" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="ReportTypeEdit" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                            <ItemStyle Wrap="false" />
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsReportFormats" runat="server" ConnectionString="name=AdminScheduleEntities"
                        DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="REPORT_OUTPUT_FORMATS"
                        OrderBy="it.FMT_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
