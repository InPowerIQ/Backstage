<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAReportingSetup.aspx.vb"
    Inherits="Admin_ACAReportingSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<style type="text/css">
</style>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmACARepStaus" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpACARepStatus" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramACARepStatus" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAReportStatus">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAReportStatus" LoadingPanelID="ralpACARepStatus" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACARepStatus" runat="server">
            <script type="text/javascript" language="jscript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgACARepStatus_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }

                    //while scrolling row click
                    if ($find("<%= rgACARepStatus.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgACARepStatus.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                }

                function rgACACoverages_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }

                    //while scrolling row click
                    if ($find("<%= rgACACoverages.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgACACoverages.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }


                }

                function rgACARepStatus_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgACAReport")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }

                function rtsACAReport_OnClientTabSelected(sender, args) {
                    if (sender.findTabByText("ACA Report Status").get_selected()) {
                        rgACARepStatus_OnGridCreated($find("<%= rgACARepStatus.ClientID %>"), '')
                    }

                    if (sender.findTabByText("ACA Coverages").get_selected()) {
                        rgACACoverages_OnGridCreated($find("<%= rgACACoverages.ClientID %>"), '');

                    }
                }




                function rgACACoverages_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert") {
                        if (!Page_ClientValidate("vgACACoverage")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert") {
                        Page_BlockSubmit = false;
                    }
                }


                function imgACAReporting_onClientClick(sender) {
                    if (($find("<%= rgACARepStatus.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgACARepStatus.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel Module Changes");
                        return false;
                    }

                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAReportStatus" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsACAReport" runat="server" MultiPageID="rmpACAReport"
                        SelectedIndex="0" AutoPostBack="false" OnClientTabSelected="rtsACAReport_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="ACA Report Status" runat="server" PageViewID="rpvACAReportingSetup">
                            </telerik:RadTab>
                            <telerik:RadTab Text="ACA Coverages" runat="server" PageViewID="rpvACACoverages">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpACAReport" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvACAReportingSetup" runat="server" Width="100%">
                            <table width="100%" style="table-layout: fixed" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgACARepStatus" runat="server" DataSourceID="edsACAReport" AllowAutomaticDeletes="true"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowSorting="true"
                                            AllowFilteringByColumn="false" Width="70%">
                                            <ValidationSettings ValidationGroup="vgACAReport" />
                                            <ClientSettings Scrolling-AllowScroll="true" Scrolling-UseStaticHeaders="true">
                                                <ClientEvents OnCommand="rgACARepStatus_OnCommand" OnGridCreated="rgACARepStatus_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True"></Scrolling>
                                            </ClientSettings>
                                            <MasterTableView DataSourceID="edsACAReport" AutoGenerateColumns="False" DataKeyNames="ACA_REP_STA_ID"
                                                CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                <CommandItemSettings AddNewRecordText="Add ACA Report Setup" />
                                                <CommandItemTemplate>
                                                    <table id="tblACAReportTmplte" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 1%">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add ACA Report Setup" OnClientClick="return imgACAReporting_onClientClick(this);"
                                                                    CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 5%;">
                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgACAReporting_onClientClick(this);"
                                                                    CommandName="InitInsert" Text="Add ACA Report Setup"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="80%">
                                                                <asp:LinkButton ID="lnkACAReportClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="width: 70%">
                                                                <asp:LinkButton ID="lnkACAReportShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="5%">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                        UniqueName="ACAReportEdit">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="8%" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="STATUS_CODE" FilterControlAltText="Filter STATUS_CODE column"
                                                        HeaderText="Status Code" SortExpression="STATUS_CODE" UniqueName="STATUS_CODE"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="80%">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbStatusCode" Width="90%" Style="text-transform: uppercase"
                                                                runat="server" TabIndex="1" Text='<%# Bind("STATUS_CODE") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvStatusCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <asp:RequiredFieldValidator ID="rfvStatusCode" runat="server" ControlToValidate="rtbStatusCode"
                                                                ErrorMessage="Please enter StatusCode" ForeColor="Red" ValidationGroup="vgACAReport"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblStatusCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="21%" VerticalAlign="Top" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" Width="21%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="90%">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" TabIndex="2" Width="90%" Style="text-transform: uppercase"
                                                                runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                            <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                                ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgACAReport"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="33%" VerticalAlign="Top" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" Width="33%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        HeaderText="Display ?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="15%" CurrentFilterFunction="StartsWith">
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="chinsDisplayFlag" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="chbDisplayFlag" TabIndex="3" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chitmDisplayFlag" Font-Bold="false" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","Flase") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Width="15%" HorizontalAlign="Center" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EXCLUDE_REPORT_FLAG" FilterControlAltText="Filter EXCLUDE_REPORT_FLAG column"
                                                        HeaderText="Exclude ?" SortExpression="EXCLUDE_REPORT_FLAG" UniqueName="EXCLUDE_REPORT_FLAG"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="15%" CurrentFilterFunction="StartsWith">
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="chinsExcludeRepFlg" runat="server" TabIndex="4" />
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="chExcludeRepFlg" runat="server" TabIndex="4" Checked='<%# IIF(Eval("EXCLUDE_REPORT_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chitmExcludeRepFlg" runat="server" Checked='<%# IIF(Eval("EXCLUDE_REPORT_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Width="15%" HorizontalAlign="Center" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteExclude"
                                                        ConfirmTextFormatString="Are you sure want to delete this ACAReportingSetup - {0}?"
                                                        ConfirmTextFields="STATUS_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsACAReport" runat="server" ConnectionString="name=GeneralEntities"
                                            DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="ACA_REPORT_STATUS" OrderBy="it.STATUS_CODE">
                                            <InsertParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                <asp:Parameter Name="EXCLUDE_REPORT_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                <asp:Parameter Name="EXCLUDE_REPORT_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvACACoverages" runat="server" Width="100%">
                            <table width="100%" style="table-layout: fixed" runat="server">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgACACoverages" runat="server" AllowSorting="true" Width="70%"
                                            AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                            DataSourceID="edsACACoverage" GroupPanelPosition="Top" AllowFilteringByColumn="false"
                                            ResolvedRenderMode="Classic">
                                            <ValidationSettings ValidationGroup="vgACACoverage" />
                                            <ClientSettings>
                                                <ClientEvents OnCommand="rgACACoverages_OnCommand" OnGridCreated="rgACACoverages_OnGridCreated" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                            </ClientSettings>
                                            <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                                AutoGenerateColumns="False" DataKeyNames="ACA_COV_ID" DataSourceID="edsACACoverage"
                                                CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                                <CommandItemSettings AddNewRecordText="Add ACACoverage" />
                                                <CommandItemTemplate>
                                                    <table id="tblACACoverage" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 1%">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    CommandName="InitInsert" ToolTip="Add ACACoverage" />
                                                            </td>
                                                            <td style="white-space: nowrap; width: 5%;">
                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add ACACoverage"
                                                                    SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="80%">
                                                                <asp:LinkButton ID="lnkACACoverageClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="width: 80%">
                                                                <asp:LinkButton ID="lnkACACoverageShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                                    Visible="true">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="5%">
                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                        UniqueName="EditACACoverage">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="8%" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="ACA_CVG_TYP_CODE" FilterControlAltText="Filter ACA_CVG_TYP_CODE column"
                                                        HeaderText="Code" SortExpression="ACA_CVG_TYP_CODE" UniqueName="ACA_CVG_TYP_CODE"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="70%">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCode" runat="server" TabIndex="1" Width="80%" Style="text-transform: uppercase"
                                                                Text='<%# Bind("ACA_CVG_TYP_CODE") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                                                ErrorMessage="Please ender Code" ForeColor="Red" ValidationGroup="vgACACoverage"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("ACA_CVG_TYP_CODE") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="15%" VerticalAlign="Top" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" Width="15%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                                        HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                        FilterControlWidth="90%">
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbDescription" TabIndex="2" Width="90%" Style="text-transform: uppercase"
                                                                runat="server" Text='<%# Bind("DESCRIPTION") %>'>
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvDescription" ForeColor="Red" runat="server" ControlToValidate="rtbDescription"
                                                                ErrorMessage="Please enter Description" ValidationGroup="vgACACoverage" Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle HorizontalAlign="Center" Width="39%" VerticalAlign="Top" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Left" Width="39%" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="DISPLAY_FLAG" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                        HeaderText="Display ?" SortExpression="DISPLAY_FLAG" UniqueName="DISPLAY_FLAG"
                                                        AllowFiltering="true" CurrentFilterFunction="StartsWith" FilterControlWidth="15%"
                                                        AutoPostBackOnFilter="true">
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="chinsDisplay" runat="server" Checked="true" TabIndex="3" />
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="chDisplay" runat="server" TabIndex="3" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chDescription" runat="server" Checked='<%# IIF(Eval("DISPLAY_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Width="15%" HorizontalAlign="Center" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EXCLUDE_REPORT_FLAG" FilterControlAltText="Filter EXCLUDE_REPORT_FLAG column"
                                                        HeaderText="Exclude ?" SortExpression="EXCLUDE_REPORT_FLAG" UniqueName="EXCLUDE_REPORT_FLAG"
                                                        AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="15%" CurrentFilterFunction="StartsWith">
                                                        <InsertItemTemplate>
                                                            <asp:CheckBox ID="chinsExcludeRepFlg" runat="server" TabIndex="4" />
                                                        </InsertItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="chExclude" runat="server" TabIndex="4" Checked='<%# IIF(Eval("EXCLUDE_REPORT_FLAG")="Y","True","False") %>' />
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="chitmExclude" runat="server" Checked='<%# IIF(Eval("EXCLUDE_REPORT_FLAG")="Y","True","False") %>' />
                                                        </ItemTemplate>
                                                        <HeaderStyle Width="15%" HorizontalAlign="Center" Font-Bold="true" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete this ACACoverage - {0}?"
                                                        UniqueName="DeleteACACoverage" ConfirmTextFields="ACA_CVG_TYP_CODE">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="8%" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsACACoverage" runat="server" ConnectionString="name=GeneralEntities"
                                            DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
                                            EnableInsert="True" EnableUpdate="True" EntitySetName="ACA_COVERAGES" OrderBy="it.ACA_CVG_TYP_CODE">
                                            <InsertParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                <asp:Parameter Name="EXCLUDE_REPORT_FLAG" DbType="String" />
                                            </InsertParameters>
                                            <UpdateParameters>
                                                <asp:Parameter Name="DISPLAY_FLAG" DbType="String" />
                                                <asp:Parameter Name="EXCLUDE_REPORT_FLAG" DbType="String" />
                                            </UpdateParameters>
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
