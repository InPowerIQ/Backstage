<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReportParameters.aspx.vb"
    Inherits="Admin_ReportParameters" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReportParameters" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReportParameters" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReportParameters" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReportManagers" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblReportParameters">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblReportParameters" LoadingPanelID="ralpReportParameters" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbParameters" runat="server">
            <script type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                var schScrollPos;
                var AllowRowSelect = "Y";
                var SelectedIndex;

                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (sender.get_id() == "rgScheduledReports") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "120px";
                        }
                        if ($find("rgScheduledReports").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgScheduledReports").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                    if (sender.get_id() == "rgReportParameters") {
                        if (130 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "130px";
                        }
                    }
                }

                function rgScheduledReports_OnRowClick(sender, args) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }

                function rgScheduledReports_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfSelectRow.ClientID%>").value == "Parameter") {
                            alert("Please save or cancel the changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y";
                        }
                    }
                }

                function AddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelectRow.ClientID%>").value == "Parameter") {
                        alert("Please save or cancel Parameter changes");
                        return false;
                    }
                }                               
                               
            </script>
        </telerik:RadScriptBlock>
        <table id="tblReportParameters" runat="server" width="100%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgScheduledReports" runat="server" CellSpacing="0" DataSourceID="edsSchduledReports"
                                    GridLines="None" AllowFilteringByColumn="false" AllowSorting="True" Width="100%">
                                    <ValidationSettings ValidationGroup="vgReports" />
                                    <ClientSettings EnablePostBackOnRowClick="true">
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="GridCreated" OnRowSelecting="rgScheduledReports_OnRowSelecting"
                                            OnRowClick="rgScheduledReports_OnRowClick" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="REPORT_ID" DataSourceID="edsSchduledReports"
                                        AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                        <CommandItemTemplate>
                                            <table id="tblCmItmTmpl" runat="server" width="100%">
                                                <tr>
                                                    <td align="right" width="95%">
                                                        <asp:LinkButton ID="lnkSchRepClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 95%; white-space: nowrap">
                                                        <asp:LinkButton ID="lnkSchRepShowFilter" runat="server" ext="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridTemplateColumn DataField="REPORT_CODE" FilterControlAltText="Filter REPORT_CODE column"
                                                HeaderText="Report Code" SortExpression="REPORT_CODE" UniqueName="REPORT_CODE"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="85%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRepCode" runat="server" Text='<%# Bind("REPORT_CODE") %>'
                                                        Width="80%" Style="text-transform: uppercase" MaxLength="20">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImpRepCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvRepCode" runat="server" ControlToValidate="rtbRepCode"
                                                        Display="Dynamic" ErrorMessage="Please enter Report Code" ForeColor="Red" ValidationGroup="vgReports"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRepCode" runat="server" SkinID="NoBold" Text='<%# Eval("REPORT_CODE") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="REPORT_NAME" FilterControlAltText="Filter REPORT_NAME column"
                                                HeaderText="Report Name" SortExpression="REPORT_NAME" UniqueName="REPORT_NAME"
                                                AutoPostBackOnFilter="True" FilterControlWidth="85%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbRepName" runat="server" Text='<%# Bind("REPORT_NAME") %>'
                                                        Width="80%" MaxLength="60" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImpRepName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvRepName" runat="server" ControlToValidate="rtbRepName"
                                                        Display="Dynamic" ErrorMessage="Please enter Report Name" ForeColor="Red" ValidationGroup="vgReports"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRepName" runat="server" Text='<%# Eval("REPORT_NAME") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FAILURE_MESSAGE" FilterControlAltText="Filter FAILURE_MESSAGE column"
                                                HeaderText="Failure Message" SortExpression="FAILURE_MESSAGE" UniqueName="FAILURE_MESSAGE"
                                                AutoPostBackOnFilter="True" FilterControlWidth="85%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbFailure" runat="server" Text='<%# Bind("FAILURE_MESSAGE") %>'
                                                        Width="90%" MaxLength="256" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFailure" runat="server" Text='<%# Eval("FAILURE_MESSAGE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="35%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="35%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="FAILURE_EMAIL_TO" FilterControlAltText="Filter FAILURE_EMAIL_TO column"
                                                HeaderText="Failure Email To" SortExpression="FAILURE_EMAIL_TO" UniqueName="FAILURE_EMAIL_TO"
                                                AutoPostBackOnFilter="True" FilterControlWidth="85%" CurrentFilterFunction="StartsWith">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbFailureEmail" runat="server" Text='<%# Bind("FAILURE_EMAIL_TO") %>'
                                                        Width="90%" MaxLength="60" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblFailureEmail" runat="server" Text='<%# Eval("FAILURE_EMAIL_TO") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" />
                                            </telerik:GridTemplateColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsSchduledReports" runat="server" ConnectionString="name=AdminScheduleEntities"
                                    DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                                    EnableInsert="True" EnableUpdate="True" EntitySetName="SCHEDULED_REPORTS" Include="REPORT_PARAMETERS"
                                    OrderBy="it.REPORT_CODE">
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgReportParameters" runat="server" DataSourceID="edsReportParameters"
                                    AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                                    CellSpacing="0" GridLines="None" AllowFilteringByColumn="false" AllowSorting="True"
                                    Width="100%">
                                    <ValidationSettings ValidationGroup="vgParameters" />
                                    <ClientSettings>
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="GridCreated" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="PARAM_ID" DataSourceID="edsReportParameters"
                                        CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                                        <CommandItemSettings AddNewRecordText="Add Parameter" />
                                        <CommandItemTemplate>
                                            <table id="tblCmItmTmpl" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 1%">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Parameter" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap; width: 5%;">
                                                        <asp:LinkButton ID="InitInsertButton" runat="server" OnClientClick="return" CommandName="InitInsert"
                                                            Text="Add Parameter" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%">
                                                        <asp:LinkButton ID="ParaClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="width: 95%; white-space: nowrap">
                                                        <asp:LinkButton ID="ParaShowFilter" runat="server" ext="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" width="95%" style="white-space: nowrap;">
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
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                UniqueName="EditParameter">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="False" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="PARAM_NAME" FilterControlAltText="Filter PARAM_NAME column"
                                                HeaderText="Parameter Name" SortExpression="PARAM_NAME" UniqueName="PARAM_NAME"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="85%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbParameterName" runat="server" Text='<%# Bind("PARAM_NAME") %>'
                                                        MaxLength="30" TabIndex="1" Width="80%" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblImpParamName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvParamName" runat="server" ControlToValidate="rtbParameterName"
                                                        Display="Dynamic" ErrorMessage="Please enter Parameter Name" ForeColor="Red"
                                                        ValidationGroup="vgParameters"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblParameterName" runat="server" Text='<%# Eval("PARAM_NAME") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARAM_VALUE" FilterControlAltText="Filter PARAM_VALUE column"
                                                HeaderText="Parameter Value" SortExpression="PARAM_VALUE" UniqueName="PARAM_VALUE"
                                                AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="85%">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbParameterValue" runat="server" Text='<%# Bind("PARAM_VALUE") %>'
                                                        MaxLength="200" TabIndex="2" Width="90%" Style="text-transform: uppercase">
                                                    </telerik:RadTextBox>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblParameterValue" runat="server" Text='<%# Eval("PARAM_VALUE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PARAM_ID" FilterControlAltText="Filter PARAM_ID column"
                                                HeaderText="Param Id" SortExpression="PARAM_ID" UniqueName="PARAM_ID" AutoPostBackOnFilter="true"
                                                CurrentFilterFunction="StartsWith" FilterControlWidth="80%" AllowFiltering="false">
                                                <EditItemTemplate>
                                                    <asp:Label ID="lblParamId" runat="server" Text='<%# Eval("PARAM_ID") %>' SkinID="NoBold"></asp:Label>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblParamId" runat="server" Text='<%# Eval("PARAM_ID") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="25%" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="25%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteParameter column"
                                                UniqueName="DeleteParameter" ConfirmTextFields="PARAM_NAME" ConfirmTextFormatString="Are you sure want to delete the Parameter - {0}?">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                        <EditFormSettings>
                                            <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                                            </EditColumn>
                                        </EditFormSettings>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsReportParameters" runat="server" ConnectionString="name=AdminScheduleEntities"
                                    DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                                    EnableInsert="True" EnableUpdate="True" EntitySetName="REPORT_PARAMETERS" OrderBy="it.PARAM_ID">
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgScheduledReports" DbType="Int32" Name="REPORT_ID"
                                            PropertyName="SelectedValue" />
                                    </InsertParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfSelectRow" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
