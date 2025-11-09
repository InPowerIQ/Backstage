<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollGlobalParameters.aspx.vb"
    Inherits="Payroll_PayrollGlobalParameters" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayGlobalParam" runat="server">
    <telerik:RadScriptManager ID="rsmPayGlobalParam" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPayGlobalParam" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramPayGlobalParam" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblPayrollGlobalParameters">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblPayrollGlobalParameters" LoadingPanelID="ralpPayGlobalParam" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbSites" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgPayrollGlobalParameters_OnGridCreated(sender, args) {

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
                var otherCtrlHt = 160;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgPayrollGlobalParameters.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgPayrollGlobalParameters.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                    $find("<%= rgPayrollGlobalParameters.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgPayrollGlobalParameters.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("rgPayrollGlobalParameters").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgPayrollGlobalParameters").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            window.onresize = function () {
                rgPayrollGlobalParameters_OnGridCreated($find("<%= rgPayrollGlobalParameters.ClientID%>"), ' ');
            }


            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {

                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }



            function cvYear_ClientValidationFunction(sender, args) {
                var rntbYEAR = $find(sender.id.replace("cvYear", "rntbYEAR"));

                var count = rntbYEAR._text.length;
                if (count == 0) {
                    alert("Please enter Year");
                    args.IsValid = false;
                }
                else if (count < 4) {
                    alert("Please enter valid Year");
                    args.IsValid = false;
                }
                else if (rntbYEAR._text < 0) {
                    alert("Please enter valid Year");
                    args.IsValid = false;
                }
                else {
                    args.IsValid = true;
                }
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPayrollGlobalParameters" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPayrollGlobalParameters" runat="server" CellSpacing="-1" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowSorting="True" AllowFilteringByColumn="false"
                        AutoGenerateColumns="False" DataSourceID="edsPayrollGlobalValues" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" PageSize="8" Width="100%">
                        <ClientSettings>
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" FrozenColumnsCount="2">
                            </Scrolling>
                            <ClientEvents OnGridCreated="rgPayrollGlobalParameters_OnGridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="PayGlobParams" />
                        <MasterTableView DataSourceID="edsPayrollGlobalValues" Width="100%" EditMode="InPlace"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataKeyNames="PAY_GLOBAL_VAL_ID">
                            <CommandItemSettings AddNewRecordText="Add Payroll Global Parameters" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Payroll Global Parameters" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Payroll Global Parameters"
                                                ToolTip="Add Payroll Global Parameters" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditPayrollGlobParam">
                                    <HeaderStyle Wrap="True" Width="60px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="YEAR" DataType="System.Int16" FilterControlAltText="Filter YEAR column"
                                    FilterControlWidth="70%" HeaderText="Year" SortExpression="YEAR" UniqueName="YEAR"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbYEAR" runat="server" Text='<%# Bind("YEAR") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Width="85%" Style="text-align: right;" MaxLength="4" TabIndex="1 " NumberFormat-GroupSeparator="">
                                            <NumberFormat DecimalDigits="0" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvYEAR" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:CustomValidator ID="cvYear" runat="server" ControlToValidate="rntbYEAR" Font-Size="12px"
                                            Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="" ValidationGroup="PayGlobParams"
                                            ClientValidationFunction="cvYear_ClientValidationFunction"></asp:CustomValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblYear" runat="server" Text='<%# Eval("YEAR") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="80px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FUTA_WAGE_BASE" DataType="System.Decimal"
                                    FilterControlAltText="Filter FUTA_WAGE_BASE column" HeaderText="FUTA Wage Base"
                                    FilterControlWidth="70%" SortExpression="FUTA_WAGE_BASE" UniqueName="FUTA_WAGE_BASE"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbFuta" runat="server" Text='<%# Bind("FUTA_WAGE_BASE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MinValue="-9999999999.99" MaxValue="9999999999.99" Width="90%" Style="text-align: right;"
                                            Type="Number" MaxLength="9" NumberFormat-DecimalDigits="2" TabIndex="2">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFutaWageBase" runat="server" SkinID="NoBold" Text='<%#string.Format("{0:n2}", Eval("FUTA_WAGE_BASE")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="130px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ANNUAL_LIMIT_401K" DataType="System.Decimal"
                                    FilterControlAltText="Filter ANNUAL_LIMIT_401K column" HeaderText="401K Annual Limit"
                                    FilterControlWidth="70%" SortExpression="ANNUAL_LIMIT_401K" UniqueName="ANNUAL_LIMIT_401K"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAnnuallimit" runat="server" Text='<%# Bind("ANNUAL_LIMIT_401K") %>'
                                            MinValue="-9999999999.99" MaxValue="9999999999.99" NumberFormat-GroupSeparator=""
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="3" Width="90%" Style="text-align: right;" Type="Number" MaxLength="9"
                                            NumberFormat-DecimalDigits="2">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAnnualLimit" runat="server" SkinID="NoBold" Text='<%#string.Format("{0:n2}", Eval("ANNUAL_LIMIT_401K")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="130px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CATCHUP_LIMIT_401K" DataType="System.Decimal"
                                    FilterControlAltText="Filter CATCHUP_LIMIT_401K column" HeaderText="401K Catchup Limit"
                                    FilterControlWidth="70%" SortExpression="CATCHUP_LIMIT_401K" UniqueName="CATCHUP_LIMIT_401K"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbCatchupLimit" runat="server" Text='<%# Bind("CATCHUP_LIMIT_401K") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MinValue="-9999999999.99" MaxValue="9999999999.99" TabIndex="4" Width="90%" Style="text-align: right;"
                                            MaxLength="9" Type="Number" NumberFormat-DecimalDigits="2">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCatchUpLimit" runat="server" SkinID="NoBold" Text='<%#string.Format("{0:n2}", Eval("CATCHUP_LIMIT_401K")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="150px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DEPENDENT_CARE_LIMIT" DataType="System.Decimal"
                                    FilterControlAltText="Filter DEPENDENT_CARE_LIMIT column" HeaderText="Dep Care Limit"
                                    FilterControlWidth="70%" SortExpression="DEPENDENT_CARE_LIMIT" UniqueName="DEPENDENT_CARE_LIMIT"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbDependentCareLimit" runat="server" Text='<%# Bind("DEPENDENT_CARE_LIMIT") %>'
                                            Type="Number" NumberFormat-DecimalDigits="2" TabIndex="5" Width="90%" MaxLength="9"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MinValue="-9999999999.99" MaxValue="9999999999.99" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDependCareLimit" runat="server" SkinID="NoBold" Text='<%#string.Format("{0:n2}", Eval("DEPENDENT_CARE_LIMIT")) %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="100px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="W2_FREEZE_DATE" FilterControlAltText="Filter W2_FREEZE_DATE column"
                                    HeaderText="W2 Freeze Date" AutoPostBackOnFilter="true" SortExpression="W2_FREEZE_DATE"
                                    UniqueName="W2_FREEZE_DATE" FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpFreezeDate" runat="server" Width="90%" onkeydown="PreventBackSpaceTemp(this, event);"
                                            DateInput-ClientEvents-OnKeyPress="RestrictEnterKey" DateInput-TabIndex="6" DateInput-DateFormat="dd-MMM-yyyy"
                                            DbSelectedDate='<%# Bind("W2_FREEZE_DATE") %>' Style="text-align: right;">
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblrfvW2FreezeDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvW2FreezeDate" runat="server" ErrorMessage="Please enter W2 Freeze Date"
                                            ValidationGroup="PayGlobParams" Display="Dynamic" ControlToValidate="rdpFreezeDate"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblW2FreezeDate" runat="server" SkinID="NoBold" Text='<%# Eval("W2_FREEZE_DATE","{0:dd-MMM-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="False" Width="140px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SSA_MIN_HOUSEHOLD_WAGES" DataType="System.Decimal"
                                    FilterControlAltText="Filter SSA_MIN_HOUSEHOLD_WAGES column" HeaderText="Ssa Min Household Wages"
                                    FilterControlWidth="70%" SortExpression="SSA_MIN_HOUSEHOLD_WAGES" UniqueName="SSA_MIN_HOUSEHOLD_WAGES"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSsaMinHousehold" runat="server" Text='<%# Bind("SSA_MIN_HOUSEHOLD_WAGES") %>'
                                            NumberFormat-GroupSeparator="" Type="Number" MaxLength="14" Width="90%" TabIndex="7"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            NumberFormat-DecimalDigits="13" NumberFormat-AllowRounding="false" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSsaMinHousehold" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSsaMinHousehold" runat="server" ControlToValidate="rntbSsaMinHousehold"
                                            ValidationGroup="PayGlobParams" Display="Dynamic" ErrorMessage="Please enter Ssa Min Household Wages"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSsaMinHousehold" runat="server" SkinID="NoBold" Text='<%#Eval("SSA_MIN_HOUSEHOLD_WAGES") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="165px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="165px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SSA_MAX_TAXED_EARNINGS" DataType="System.Decimal"
                                    FilterControlAltText="Filter SSA_MAX_TAXED_EARNINGS column" HeaderText="Ssa Max Taxed Earnings"
                                    FilterControlWidth="70%" SortExpression="SSA_MAX_TAXED_EARNINGS" UniqueName="SSA_MAX_TAXED_EARNINGS"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSsaMaxTaxed" runat="server" TabIndex="8" Text='<%# Bind("SSA_MAX_TAXED_EARNINGS") %>'
                                            NumberFormat-GroupSeparator="" MinValue="-9999999999.99" MaxValue="9999999999.99"
                                            NumberFormat-DecimalDigits="13" Type="Number" NumberFormat-AllowRounding="false"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="14" Width="90%" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSsaMaxTaxed" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSsaMaxTaxed" runat="server" ErrorMessage="Please enter Ssa Max Taxed Earnings"
                                            ValidationGroup="PayGlobParams" Display="Dynamic" ControlToValidate="rntbSsaMaxTaxed"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSsaMaxTaxed" runat="server" SkinID="NoBold" Text='<%# Eval("SSA_MAX_TAXED_EARNINGS") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="150px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SSA_EE_MAX_ANNUAL_TAX" DataType="System.Decimal"
                                    FilterControlAltText="Filter SSA_EE_MAX_ANNUAL_TAX column" SortExpression="SSA_EE_MAX_ANNUAL_TAX"
                                    FilterControlWidth="70%" UniqueName="SSA_EE_MAX_ANNUAL_TAX" HeaderText="Ssa Ee Max Annual Tax"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="0" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSsaEeMaxAnnual" runat="server" Text='<%# Bind("SSA_EE_MAX_ANNUAL_TAX") %>'
                                            MinValue="-9999999999.99" MaxValue="9999999999.99" Type="Number" MaxLength="14"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            NumberFormat-AllowRounding="false" NumberFormat-DecimalDigits="13" NumberFormat-GroupSeparator=""
                                            Width="90%" TabIndex="9" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSsaEeMaxAnnual" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSsaEeMaxAnnual" runat="server" ErrorMessage="Please enter Ssa Ee Max Annual Tax"
                                            ValidationGroup="PayGlobParams" Display="Dynamic" ControlToValidate="rntbSsaEeMaxAnnual"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSsaEeMaxAnnual" runat="server" SkinID="NoBold" Text='<%# Eval("SSA_EE_MAX_ANNUAL_TAX") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="150px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SSA_EE_ER_TAX_RATE" DataType="System.Decimal"
                                    FilterControlAltText="Filter SSA_EE_ER_TAX_RATE column" HeaderText="Ssa Ee Er Tax Rate"
                                    FilterControlWidth="70%" SortExpression="SSA_EE_ER_TAX_RATE" UniqueName="SSA_EE_ER_TAX_RATE"
                                    AutoPostBackOnFilter="true" DefaultInsertValue="6.200">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbSsaEeErTaxRate" runat="server" Text='<%# Bind("SSA_EE_ER_TAX_RATE") %>'
                                            MinValue="-999.999" MaxValue="999.999" Type="Number" MaxLength="8" Width="90%"
                                            NumberFormat-AllowRounding="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="3"
                                            NumberFormat-GroupSeparator="" TabIndex="10" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvSsaEeErTaxRate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvSsaEeErTaxRate" runat="server" ErrorMessage="Please enter Ssa Ee Er Tax Rate"
                                            ValidationGroup="PayGlobParams" Display="Dynamic" ControlToValidate="rntbSsaEeErTaxRate"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSsaEeErTaxRate" runat="server" SkinID="NoBold" Text='<%# Eval("SSA_EE_ER_TAX_RATE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="120px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MEDICARE_EE_ER_TAX_RATE" DataType="System.Decimal"
                                    AutoPostBackOnFilter="true" FilterControlAltText="Filter MEDICARE_EE_ER_TAX_RATE column"
                                    HeaderText="Medicare Ee Er Tax Rate" FilterControlWidth="70%" SortExpression="MEDICARE_EE_ER_TAX_RATE"
                                    UniqueName="MEDICARE_EE_ER_TAX_RATE" DefaultInsertValue="1.450" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbMediEeErTax" runat="server" Text='<%# Bind("MEDICARE_EE_ER_TAX_RATE") %>'
                                            MinValue="-999.999" MaxValue="999.999" Type="Number" MaxLength="8" Width="90%"
                                            NumberFormat-AllowRounding="false" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="3"
                                            NumberFormat-GroupSeparator="" TabIndex="11" Style="text-align: right;">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvMediEeErTax" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvMediEeErTax" runat="server" ErrorMessage="Please enter Medicare Ee Er Tax Rate"
                                            ValidationGroup="PayGlobParams" Display="Dynamic" ControlToValidate="rntbMediEeErTax"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblMediEeErTax" runat="server" SkinID="NoBold" Text='<%# Eval("MEDICARE_EE_ER_TAX_RATE")%>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Wrap="False" Width="150px" HorizontalAlign="Center" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="150px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeletePayrollGlobParam" ConfirmTextFormatString="Are you sure you want to delete the Payroll Global Parameter Year: {0}?"
                                    ConfirmTextFields="YEAR">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" />
                                    <ItemStyle Width="50px" Wrap="False" HorizontalAlign="Center" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPayrollGlobalValues" runat="server" DefaultContainerName="AdminPayrollEntities"
                        EnableFlattening="False" EntitySetName="PAYROLL_GLOBAL_VALUES" EnableInsert="true"
                        EnableDelete="true" EnableUpdate="true" OrderBy="it.YEAR">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
