<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollCycles.aspx.vb" Inherits="Admin_PayrollCycles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayroll" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayrollCycles" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollCycles" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayrollCycles" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgPayrollCycles">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgPayrollCycles" LoadingPanelID="ralpPayrollCycles" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayrollCode" runat="server">
            <script type="text/javascript">
               
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgPayrollCycles_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgPayrollCycles").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPayrollCycles").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgPayrollCycles_OnGridCreated($find("<%= rgPayrollCycles.ClientID%>"), ' ');
                }

                function rgPayrollCycles_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valPayrollCycles")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayrollCycles" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPayrollCycles" runat="server" AllowFilteringByColumn="False"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="70%" AutoGenerateColumns="False" DataSourceID="edsPayrollCycles" GroupPanelPosition="Top"
                        AllowSorting="True">
                        <ValidationSettings ValidationGroup="valPayrollCycles" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPayrollCycles_OnGridCreated" OnCommand="rgPayrollCycles_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="PRC_ID" CommandItemDisplay="Top"
                            EditMode="InPlace" DataKeyNames="PRC_ID" DataSourceID="edsPayrollCycles" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Payroll Cycles" />
                            <CommandItemTemplate>
                                <table id="tblPayCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkPayrollCycles" runat="server" Text="Add Payroll Cycles" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPayrollCycles">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PRC_CODE" FilterControlAltText="Filter PRC_CODE column"
                                    AutoPostBackOnFilter="true" HeaderText="Payroll Code" SortExpression="PRC_CODE"
                                    UniqueName="PRC_CODE" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPayrollCycles" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="10" Style="text-transform: uppercase" Text='<%# Bind ("PRC_CODE") %>'
                                            Width="80%" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPayrollCycles" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayrollCycle" runat="server" ControlToValidate="rtbPayrollCycles"
                                            Display="Dynamic" ErrorMessage="Please enter Payroll Code" ForeColor="Red" ValidationGroup="valPayrollCycles"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayroll_Code" runat="server" Text='<%# Eval("PRC_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Style="text-transform: uppercase" MaxLength="60" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="90%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPayrollCycles"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PAY_PERIODS_PER_YEAR" DataType="System.Int16"
                                    FilterControlAltText="Filter PAY_PERIODS_PER_YEAR column" HeaderText="No. of Periods/Year"
                                    SortExpression="PAY_PERIODS_PER_YEAR" UniqueName="PAY_PERIODS_PER_YEAR" FilterControlWidth="30%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbPayPeriodsPerYear" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            EnabledStyle-HorizontalAlign="Right" MaxLength="3" Width="60%" Text='<%# Bind("PAY_PERIODS_PER_YEAR") %>'
                                            NumberFormat-DecimalDigits="0" TabIndex="3">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblPayPeriodPerYear" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPayPeriodsPerYear" runat="server" ControlToValidate="rntbPayPeriodsPerYear"
                                            Display="Dynamic" ErrorMessage="Please enter No. of Periods/Year" ForeColor="Red"
                                            ValidationGroup="valPayrollCycles"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPayPeriodsPerYear" runat="server" Text='<%# Eval("PAY_PERIODS_PER_YEAR") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Payroll Code - {0}?"
                                    ConfirmTextFields="PRC_CODE" UniqueName="DeletePayrollCycles">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsPayrollCycles" runat="server" ConnectionString="name=AdminPayrollCycleEntities"
            DefaultContainerName="AdminPayrollCycleEntities" EnableDelete="True" EnableFlattening="False"
            EnableInsert="True" EnableUpdate="True" EntitySetName="PAYROLL_CYCLES" EntityTypeFilter="PAYROLL_CYCLES"
            OrderBy="it.PRC_CODE">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
