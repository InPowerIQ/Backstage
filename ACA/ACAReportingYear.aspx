<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ACAReportingYear.aspx.vb"
    Inherits="ACA_ACAReportingYear" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmACAReportingYear" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmACAReportingYear" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpACAReportingYear" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rjmACAReportingYear" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblACAReportingYear">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblACAReportingYear" LoadingPanelID="ralpACAReportingYear" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbACAReportingYear" runat="server">
            <script type="text/javascript">
                var l_mode = "";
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
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function ACA_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function ACA_OnGridCreated(sender, args) {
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

                    var decidedHt = browserWinHeight * 0.7;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (scrollArea != null) {
                        if (decidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decidedHt + "px";
                        }
                    }
                }

                function rgACAReportingYear_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgACAReportYear")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

                function rtsACA_OnClientTabSelected(sender, args) {
                    if (sender.get_selectedTab().get_value() == "ACAReportingYear") {
                        ACA_OnGridCreated($find("<%= rgACAReportingYear.ClientID %>"), '')
                    }
                    else if (sender.get_selectedTab().get_value() == "TCCInfo") {
                        ACA_OnGridCreated($find("<%= rgACAUploadInfo.ClientID %>"), '')
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblACAReportingYear" runat="server" style="table-layout: fixed;" width="100%">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsACA" runat="server" MultiPageID="rmpACA" Width="100%"
                        OnClientTabSelected="rtsACA_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="ACA Reporting Year" Value="ACAReportingYear" Selected="true"
                                PageViewID="rpvACReportingYear">
                            </telerik:RadTab>
                            <telerik:RadTab Text="TCC Info" Value="TCCInfo" PageViewID="rpvTCCInfo">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpACA" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvACReportingYear" runat="server">
                            <table id="tblACARepYear" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgACAReportingYear" runat="server" DataSourceID="edsACAReportingYear"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false"
                                            GroupPanelPosition="Top" AllowSorting="True" Width="700px">
                                            <ValidationSettings ValidationGroup="vgACAReportYear" />
                                            <ClientSettings>
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                                                <ClientEvents OnGridCreated="ACA_OnGridCreated" OnCommand="rgACAReportingYear_OnCommand" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="ACA_REP_YEAR_ID" CommandItemDisplay="top"
                                                EditMode="InPlace" AllowMultiColumnSorting="true">
                                                <CommandItemSettings RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmdItmTmplate" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add ACA Reporting Year" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add ACA Reporting Year" CommandName="InitInsert"
                                                                    ToolTip="Add ACA Reporting Year" SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRecRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACAReportingYear"
                                                        HeaderStyle-Width="50px">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="REPORT_YEAR" FilterControlAltText="Filter REPORT_YEAR column"
                                                        HeaderText="Report Year" SortExpression="REPORT_YEAR" UniqueName="REPORT_YEAR"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblreport_year" runat="server" Text='<%# Eval("REPORT_YEAR") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbReportYear" NumberFormat-DecimalDigits="0" runat="server"
                                                                TabIndex="1" Text='<%# Bind("REPORT_YEAR") %>' IncrementSettings-InterceptArrowKeys="false"
                                                                NumberFormat-GroupSeparator="" IncrementSettings-InterceptMouseWheel="false"
                                                                EnabledStyle-HorizontalAlign="Right" Width="90%" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                            <asp:Label ID="lblManReportYear" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvReportYear" runat="server" ControlToValidate="rntbReportYear"
                                                                ErrorMessage="Please enter<br/> Report Year" ForeColor="Red" ValidationGroup="vgACAReportYear"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Right" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SUBMISSION_BEGIN_DATE" HeaderText="Submission Begin Date"
                                                        SortExpression="SUBMISSION_BEGIN_DATE" UniqueName="SUBMISSION_BEGIN_DATE" HeaderStyle-Width="150px"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpSubmissionBeginDate" runat="server" DbSelectedDate='<%# Bind("SUBMISSION_BEGIN_DATE")%>'
                                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                                                <DateInput ID="diSubmissionBeginDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                                    TabIndex="2">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblManSubmissionBeginDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvSubmissionBeginDate" runat="server" ControlToValidate="rdpSubmissionBeginDate"
                                                                ErrorMessage="Please enter <br/>Submission Begin Date" ForeColor="Red" ValidationGroup="vgACAReportYear"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("SUBMISSION_BEGIN_DATE", "{0:MM-dd-yyyy}") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SUBMISSION_END_DATE" DataType="System.DateTime"
                                                        FilterControlAltText="Filter SUBMISSION_END_DATE column" HeaderText="Submission End Date"
                                                        SortExpression="SUBMISSION_END_DATE" UniqueName="SUBMISSION_END_DATE" HeaderStyle-Width="150px"
                                                        AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpSubmissionEndDate" runat="server" DbSelectedDate='<%# Bind("SUBMISSION_END_DATE")%>'
                                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                                                <DateInput ID="diSubmissionEndDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblManSubmissionEndDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvSubmissionEndDate" runat="server" ControlToValidate="rdpSubmissionEndDate"
                                                                ErrorMessage="Please enter <br/>Submission End Date" ForeColor="Red" ValidationGroup="vgACAReportYear"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSubmissionEndDate" runat="server" Text='<%# Eval("SUBMISSION_END_DATE", "{0:MM-dd-yyyy}") %>'
                                                                SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CURRENT_YEAR_FLAG" UniqueName="CURRENT_YEAR_FLAG"
                                                        SortExpression="CURRENT_YEAR_FLAG" HeaderText="Current Year?" FilterControlWidth="50%">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbCurrentYear" Width="100%" runat="server" MarkFirstMatch="true"
                                                                OnClientKeyPressing="ACA_OnClientKeyPressing" Filter="StartsWith" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CURRENT_YEAR_FLAG").CurrentFilterValue %>'
                                                                OnClientSelectedIndexChanged="rcbCurrentYear_OnClientSelectedIndexChanged">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbCurrentYear" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbCurrentYear_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() == "All")
                                                                            tableView.filter("CURRENT_YEAR_FLAG", args.get_item().get_value(), "NoFilter");
                                                                        else
                                                                            tableView.filter("CURRENT_YEAR_FLAG", args.get_item().get_value(), "EqualTo");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:CheckBox ID="cbCurrentYearFlag" runat="server" Checked='<%# IF(Eval("CURRENT_YEAR_FLAG") Is DBNull.Value, "False", IF(Eval("CURRENT_YEAR_FLAG") = "Y", "True", "False")) %>'
                                                                Enabled="false" />
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <asp:CheckBox ID="cbCurrentYearFlag" runat="server" TabIndex="4" Checked='<%# IF(Eval("CURRENT_YEAR_FLAG") Is DBNull.Value, "False", IF(Eval("CURRENT_YEAR_FLAG") = "Y", "True", "False")) %>' />
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvTCCInfo" runat="server">
                            <table id="tblTCCInfo" runat="server" width="100%" style="table-layout: fixed">
                                <tr>
                                    <td>
                                        <telerik:RadGrid ID="rgACAUploadInfo" runat="server" Width="100%" DataSourceID="edsACAUploadInfo"
                                            AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowFilteringByColumn="false"
                                            GroupPanelPosition="Top" AllowSorting="True" AutoGenerateColumns="false">
                                            <ValidationSettings ValidationGroup="vgACAUploadInfo" />
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <Selecting AllowRowSelect="true" />
                                                <ClientEvents OnGridCreated="ACA_OnGridCreated" />
                                            </ClientSettings>
                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                DataKeyNames="ACA_UPD_INFO_ID" EditMode="InPlace">
                                                <CommandItemSettings AddNewRecordText="Add ACA Upload Info" RefreshText="" />
                                                <CommandItemTemplate>
                                                    <table id="tblCmdItmTmplate" runat="server" width="100%">
                                                        <tr>
                                                            <td style="width: 20px;">
                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                    ToolTip="Add ACA Upload Info" CommandName="InitInsert" />
                                                            </td>
                                                            <td style="white-space: nowrap;">
                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add ACA Upload Info" CommandName="InitInsert"
                                                                    ToolTip="Add ACA Upload Info" SkinID="NoBold"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                </asp:LinkButton>
                                                            </td>
                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                <asp:ImageButton ID="imgRecRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditACAUploadInfo"
                                                        HeaderStyle-Width="70px">
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="FORM_TYPE_CODE" FilterControlAltText="Filter FORM_TYPE_CODE column"
                                                        HeaderText="Form" SortExpression="FORM_TYPE_CODE" UniqueName="FORM_TYPE_CODE"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbFrmTyp" runat="server" Width="100%" OnClientKeyPressing="ACA_OnClientKeyPressing"
                                                                Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("FORM_TYPE_CODE").CurrentFilterValue %>'
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbFrmTyp_OnClientSelectedIndexChanged"
                                                                ChangeTextOnKeyBoardNavigation="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="1094/1095B" Value="B_FORMS" />
                                                                    <telerik:RadComboBoxItem Text="1094/1095C" Value="C_FORMS" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbFrmtyp" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbFrmTyp_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() != "All")
                                                                            tableView.filter("FORM_TYPE_CODE", args.get_item().get_value(), "EqualTo");
                                                                        else
                                                                            tableView.filter("FORM_TYPE_CODE", args.get_item().get_value(), "NoFilter");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblForm" runat="server" Text='<%# If(Eval("FORM_TYPE_CODE") = "B_FORMS", "1094/1095B", "1094/1095C") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbACAForm" runat="server" Width="90%" TabIndex="1" SelectedValue='<%# Bind("FORM_TYPE_CODE") %>'
                                                                Filter="StartsWith" MarkFirstMatch="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem runat="server" Value="0" Text="" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="B_FORMS" Text="1094/1095B" />
                                                                    <telerik:RadComboBoxItem runat="server" Value="C_FORMS" Text="1094/1095C" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <asp:Label ID="lblManACAForm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvACAForm" runat="server" ControlToValidate="rcbACAForm"
                                                                ErrorMessage="Please select <br/> Form" ForeColor="Red" ValidationGroup="vgACAUploadInfo"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TCC_ID" FilterControlAltText="Filter TCC_ID column"
                                                        HeaderText="TCC ID" SortExpression="TCC_ID" UniqueName="TCC_ID" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTCCID" runat="server" Text='<%# Eval("TCC_ID") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbTCCID" runat="server" Width="90%" Text='<%# Bind("TCC_ID") %>'
                                                                TabIndex="2">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblManTCCID" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvTCCID" runat="server" ControlToValidate="rtbTCCID"
                                                                ErrorMessage="Please enter <br/> TCC ID" ForeColor="Red" ValidationGroup="vgACAUploadInfo"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TCC_PWD" FilterControlAltText="Filter TCC_PWD column"
                                                        HeaderText="TCC Password" SortExpression="TCC_PWD" UniqueName="TCC_PWD" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTCCPwd" runat="server" Text='<%# Eval("TCC_PWD") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbTCCPwd" runat="server" Width="90%" Text='<%# Bind("TCC_PWD") %>'
                                                                TabIndex="3">
                                                            </telerik:RadTextBox>
                                                            <asp:Label ID="lblManTCCPwd" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvTCCPwd" runat="server" ControlToValidate="rtbTCCPwd"
                                                                ErrorMessage="Please enter <br/> TCC Password" ForeColor="Red" ValidationGroup="vgACAUploadInfo"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="SOFTWARE_ID" FilterControlAltText="Filter SOFTWARE_ID column"
                                                        HeaderText="Software ID" SortExpression="SOFTWARE_ID" UniqueName="SOFTWARE_ID"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblSoftwareID" runat="server" Text='<%# Eval("SOFTWARE_ID") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbSoftwareID" runat="server" Text='<%# Bind("SOFTWARE_ID") %>'
                                                                TabIndex="4" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EIN" FilterControlAltText="Filter EIN column"
                                                        HeaderText="EIN" SortExpression="EIN" UniqueName="EIN" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEIN" runat="server" Text='<%# Eval("EIN") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbEIN" runat="server" Width="100%" Style="text-transform: uppercase"
                                                                Text='<%# Bind("EIN") %>' TabIndex="5">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="BUSINESS_NAME" FilterControlAltText="Filter BUSINESS_NAME column"
                                                        HeaderText="Business Name" SortExpression="BUSINESS_NAME" UniqueName="BUSINESS_NAME"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblBusinessName" runat="server" Text='<%# Eval("BUSINESS_NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbBusinessName" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("BUSINESS_NAME") %>' TabIndex="6" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="LEGAL_NAME" FilterControlAltText="Filter LEGAL_NAME column"
                                                        HeaderText="Legal Name" SortExpression="LEGAL_NAME" UniqueName="LEGAL_NAME" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblLegalName" runat="server" Text='<%# Eval("LEGAL_NAME") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbLegalName" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("LEGAL_NAME") %>' TabIndex="7" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                                        HeaderText="Address 1" SortExpression="ADDRESS_1" UniqueName="ADDRESS_1" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAddress1" runat="server" Text='<%# Eval("ADDRESS_1") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbAddress1" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("ADDRESS_1") %>' TabIndex="8" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                                        HeaderText="Address 2" SortExpression="ADDRESS_2" UniqueName="ADDRESS_2" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblAddress2" runat="server" Text='<%# Eval("ADDRESS_2") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbAddress2" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("ADDRESS_2") %>' TabIndex="9" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                                        HeaderText="City" SortExpression="CITY" UniqueName="CITY" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbCity" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("CITY") %>' TabIndex="10" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                                        HeaderText="State" SortExpression="STATE" UniqueName="STATE" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblstate" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbstate" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("STATE") %>' TabIndex="11" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                                        HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" FilterControlWidth="60%"
                                                        AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbZip" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("ZIP") %>' TabIndex="12" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CON_PER_FIRST_NAME" FilterControlAltText="Filter CON_PER_FIRST_NAME column"
                                                        HeaderText="Contact Person First Name" SortExpression="CON_PER_FIRST_NAME" UniqueName="CON_PER_FIRST_NAME"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblContactPersonFirstName" runat="server" Text='<%# Eval("CON_PER_FIRST_NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbContactPersonFirstName" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("CON_PER_FIRST_NAME") %>' Width="100%" TabIndex="13">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CON_PER_MIDDLE_INITIAL" FilterControlAltText="Filter CON_PER_MIDDLE_INITIAL column"
                                                        HeaderText="Contact Person MI" SortExpression="CON_PER_MIDDLE_INITIAL" UniqueName="CON_PER_MIDDLE_INITIAL"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblContactPersonMI" runat="server" Text='<%# Eval("CON_PER_MIDDLE_INITIAL") %>'
                                                                Width="50px" SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbConPersonMI" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("CON_PER_MIDDLE_INITIAL") %>' Width="70px" TabIndex="14">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CON_PER_LAST_NAME" FilterControlAltText="Filter CON_PER_LAST_NAME column"
                                                        HeaderText="Contact Person Last Name" SortExpression="CON_PER_LAST_NAME" UniqueName="CON_PER_LAST_NAME"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblContactPersonLastName" runat="server" Text='<%# Eval("CON_PER_LAST_NAME") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbContactPersonLastName" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("CON_PER_LAST_NAME") %>' TabIndex="15" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CON_PER_SUFFIX" FilterControlAltText="Filter CON_PER_SUFFIX column"
                                                        HeaderText="Contact Person Suffix" SortExpression="CON_PER_SUFFIX" UniqueName="CON_PER_SUFFIX"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbConPerSuff" runat="server" Width="100%" OnClientKeyPressing="ACA_OnClientKeyPressing"
                                                                Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CON_PER_SUFFIX").CurrentFilterValue %>'
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbConPerSuff_OnClientSelectedIndexChanged"
                                                                ChangeTextOnKeyBoardNavigation="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                    <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbConSuff" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbConPerSuff_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() != "All")
                                                                            tableView.filter("CON_PER_SUFFIX", args.get_item().get_value(), "EqualTo");
                                                                        else
                                                                            tableView.filter("CON_PER_SUFFIX", args.get_item().get_value(), "NoFilter");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblContactPersonSuffix" runat="server" Text='<%# Eval("CON_PER_SUFFIX") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbConSuffix" runat="server" Width="100%" TabIndex="16"
                                                                SelectedValue='<%# Bind("CON_PER_SUFFIX") %>' MarkFirstMatch="true" Filter="StartsWith">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                    <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                    <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="CONTACT_NUMBER" FilterControlAltText="Filter CONTACT_NUMBER column"
                                                        HeaderText="Contact Number" SortExpression="CONTACT_NUMBER" UniqueName="CONTACT_NUMBER"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblContactNumber" runat="server" Text='<%# Eval("CONTACT_NUMBER") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rtbContactNumber" NumberFormat-DecimalDigits="0" runat="server"
                                                                NumberFormat-GroupSeparator="" Text='<%# Bind("CONTACT_NUMBER") %>' TabIndex="17"
                                                                IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                EnabledStyle-HorizontalAlign="Right" Width="100%" MaxLength="15" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="VENDOR_CON_PER_FIRST_NM" FilterControlAltText="Filter VENDOR_CON_PER_FIRST_NM column"
                                                        HeaderText="Vendor Contact Person First Name" SortExpression="VENDOR_CON_PER_FIRST_NM"
                                                        UniqueName="VENDOR_CON_PER_FIRST_NM" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVenContactPersonFirstName" runat="server" Text='<%# Eval("VENDOR_CON_PER_FIRST_NM") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbVenContactPersonFirstName" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("VENDOR_CON_PER_FIRST_NM") %>' TabIndex="18" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="VENDOR_CON_PER_MI" FilterControlAltText="Filter VENDOR_CON_PER_MI column"
                                                        HeaderText="Vendor Contact Person MI" SortExpression="VENDOR_CON_PER_MI" UniqueName="VENDOR_CON_PER_MI"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVenContactPersonMI" runat="server" Text='<%# Eval("VENDOR_CON_PER_MI") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbvenConPersonMI" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("VENDOR_CON_PER_MI") %>' TabIndex="19" Width="70px">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="VENDOR_CON_PER_LAST_NM" FilterControlAltText="Filter VENDOR_CON_PER_LAST_NM column"
                                                        HeaderText="Vendor Contact Person Last Name" SortExpression="VENDOR_CON_PER_LAST_NM"
                                                        UniqueName="VENDOR_CON_PER_LAST_NM" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVenContactPersonLastName" runat="server" Text='<%# Eval("VENDOR_CON_PER_LAST_NM") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbVenContactPersonLastName" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("VENDOR_CON_PER_LAST_NM") %>' TabIndex="20" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="VENDOR_CON_PER_SUFFIX" FilterControlAltText="Filter VENDOR_CON_PER_SUFFIX column"
                                                        HeaderText="Vendor Contact Person Suffix" SortExpression="VENDOR_CON_PER_SUFFIX"
                                                        UniqueName="VENDOR_CON_PER_SUFFIX" FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <FilterTemplate>
                                                            <telerik:RadComboBox ID="rcbVenConPerSuff" runat="server" Width="100%" OnClientKeyPressing="ACA_OnClientKeyPressing"
                                                                Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("VENDOR_CON_PER_SUFFIX").CurrentFilterValue %>'
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" OnClientSelectedIndexChanged="rcbVenConPerSuff_OnClientSelectedIndexChanged"
                                                                ChangeTextOnKeyBoardNavigation="true">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                    <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                    <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                            <telerik:RadScriptBlock ID="rsbVenConSuff" runat="server">
                                                                <script type="text/javascript">
                                                                    function rcbVenConPerSuff_OnClientSelectedIndexChanged(sender, args) {
                                                                        var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                        if (args.get_item().get_value() != "All")
                                                                            tableView.filter("VENDOR_CON_PER_SUFFIX", args.get_item().get_value(), "EqualTo");
                                                                        else
                                                                            tableView.filter("VENDOR_CON_PER_SUFFIX", args.get_item().get_value(), "NoFilter");
                                                                    }
                                                                </script>
                                                            </telerik:RadScriptBlock>
                                                        </FilterTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVenContactPersonSuffix" runat="server" Text='<%# Eval("VENDOR_CON_PER_SUFFIX") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbVenConSuffix" runat="server" Width="100%" MarkFirstMatch="true"
                                                                SelectedValue='<%# Bind("VENDOR_CON_PER_SUFFIX") %>' TabIndex="21" Filter="StartsWith">
                                                                <Items>
                                                                    <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                    <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                    <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                    <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                    <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                    <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                    <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                </Items>
                                                            </telerik:RadComboBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="VENDOR_CONTACT_NUMBER" FilterControlAltText="Filter VENDOR_CONTACT_NUMBER column"
                                                        HeaderText="Vendor Contact Number" SortExpression="VENDOR_CONTACT_NUMBER" UniqueName="VENDOR_CONTACT_NUMBER"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblVenContactNumber" runat="server" Text='<%# Eval("VENDOR_CONTACT_NUMBER") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rtbVenContactNumber" NumberFormat-DecimalDigits="0"
                                                                runat="server" NumberFormat-GroupSeparator="" Text='<%# Bind("VENDOR_CONTACT_NUMBER") %>'
                                                                TabIndex="22" IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                                                EnabledStyle-HorizontalAlign="Right" Width="100%" MaxLength="15" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                            </telerik:RadNumericTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="FILE_INDICATOR" FilterControlAltText="Filter FILE_INDICATOR column"
                                                        HeaderText="File Indicator" SortExpression="FILE_INDICATOR" UniqueName="FILE_INDICATOR"
                                                        FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblFileIndicator" runat="server" Text='<%# Eval("FILE_INDICATOR") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <EditItemTemplate>
                                                            <telerik:RadTextBox ID="rtbFileIndicator" runat="server" Style="text-transform: uppercase"
                                                                Text='<%# Bind("FILE_INDICATOR") %>' TabIndex="23" Width="100%">
                                                            </telerik:RadTextBox>
                                                        </EditItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                                        UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                                                <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="24" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblManLocation" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                                ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red" ValidationGroup="vgACAUploadInfo"
                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                        FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                        SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true">
                                                        <EditItemTemplate>
                                                            <telerik:RadDatePicker ID="rdpTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="25" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                                SkinID="NoBold">
                                                            </asp:Label>
                                                        </ItemTemplate>
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                                    </telerik:GridTemplateColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsACAReportingYear" runat="server" ConnectionString="name=AdminACAEntities"
            DefaultContainerName="AdminACAEntities" EnableFlattening="False" EnableInsert="True"
            EnableUpdate="True" EntitySetName="ACA_REPORTING_YEAR" OrderBy="it.CURRENT_YEAR_FLAG DESC,it.REPORT_YEAR DESC">
            <InsertParameters>
                <asp:Parameter Name="CURRENT_YEAR_FLAG" DbType="String" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="CURRENT_YEAR_FLAG" DbType="String" />
            </UpdateParameters>
        </asp:EntityDataSource>
        <asp:EntityDataSource ID="edsACAUploadInfo" runat="server" ConnectionString="name=AdminACAEntities"
            DefaultContainerName="AdminACAEntities" EnableFlattening="False" EnableInsert="True"
            EnableUpdate="True" EntitySetName="ACA_UPLOAD_INFO" OrderBy="it.EFFECTIVE_DATE DESC,it.TERMINATION_DATE DESC">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
