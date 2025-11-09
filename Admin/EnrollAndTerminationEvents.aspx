<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EnrollAndTerminationEvents.aspx.vb"
    Inherits="Admin_EnrollAndTerminationEvents" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="fmEnrlTermEvnts" runat="server">
    <telerik:RadScriptManager ID="rsmEnrlTermEvnts" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadScriptBlock ID="rsbEnrlTermEvnts" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rcbCobraLetter_OnClientSelectedIndexChanged(sender, eventArgs) {
                var rcbCobra = sender.get_id();
                var senderID = sender.get_element().id;
                var lblDesValue = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                document.getElementById(senderID.replace("rcbCobraLetter", "lblCobraDesc")).innerHTML = lblDesValue;
            }


            function rgEnrlTermEvnts_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (320 > dataHeight) {

                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (320 * 0.67) + "px";
                }

                if ($find("<%= rgEnrlTermEvnts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgEnrlTermEvnts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <telerik:RadAjaxLoadingPanel ID="ralpEnrlTermEvnts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramEnrlTermEvnts" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rgEnrlTermEvnts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgEnrlTermEvnts" LoadingPanelID="ralpEnrlTermEvnts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <table id="tblEnrlTermEvnts" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEnrlTermEvnts" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsEnrlTermEvnts"
                        GridLines="None" Width="100%" AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgEnrlTermEvnts" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <ClientEvents OnGridCreated="rgEnrlTermEvnts_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="ENR_TRM_EVT_ID"
                            DataSourceID="edsEnrlTermEvnts" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <CommandItemSettings AddNewRecordText="Add Enroll and Term Event" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Enroll and Term Event" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap; ">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Enroll and Term Event"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EnrlTermEvntsEditColumn column"
                                    UniqueName="EditCommandColumn" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="EVENT_CODE" FilterControlAltText="Filter EVENT_CODE column"
                                    HeaderText="Event Code" SortExpression="EVENT_CODE" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith" UniqueName="EVENT_CODE" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEvntCode" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("EVENT_CODE") %>' MaxLength="10" Width="98px" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvEvntCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEvntCode" runat="server" ControlToValidate="rtbEvntCode"
                                            ErrorMessage="Please enter Event Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEnrlTermEvnts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEvntCode" runat="server" SkinID="NoBold" Text='<%# Eval("EVENT_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="135px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="135px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_FLAG" FilterControlAltText="Filter SHOW_USER_FLAG column"
                                    HeaderText="Show ?" SortExpression="SHOW_USER_FLAG" UniqueName="SHOW_USER_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_FLAG")="Y","True","False") %>'
                                            TabIndex="2" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbFlag" runat="server" TabIndex="2" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_EMP_FLAG" FilterControlAltText="Filter SHOW_USER_EMP_FLAG column"
                                    HeaderText="Show Emp?" SortExpression="SHOW_USER_EMP_FLAG" UniqueName="SHOW_USER_EMP_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbEmpFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_EMP_FLAG")="Y","True","False") %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbEmpFlag" runat="server" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbEmpFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_EMP_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_PLN_FLAG" FilterControlAltText="Filter SHOW_USER_PLN_FLAG column"
                                    HeaderText="Show Plan?" SortExpression="SHOW_USER_PLN_FLAG" UniqueName="SHOW_USER_PLN_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbPlnFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_PLN_FLAG")="Y","True","False") %>'
                                            TabIndex="4" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbPlnFlag" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbPlnFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_PLN_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_DEP_FLAG" FilterControlAltText="Filter SHOW_USER_DEP_FLAG column"
                                    HeaderText="Show Dep?" SortExpression="SHOW_USER_DEP_FLAG" UniqueName="SHOW_USER_DEP_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" AllowFiltering="true"
                                    FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbDepFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_DEP_FLAG")="Y","True","False") %>'
                                            TabIndex="5" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbDepFlag" runat="server" TabIndex="5" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbDepFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_DEP_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_CBR_FLAG" FilterControlAltText="Filter SHOW_USER_CBR_FLAG column"
                                    HeaderText="Show CBR?" SortExpression="SHOW_USER_CBR_FLAG" UniqueName="SHOW_USER_CBR_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCbrFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_CBR_FLAG")="Y","True","False") %>'
                                            TabIndex="6" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbCbrFlag" runat="server" TabIndex="6" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCbrFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_CBR_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_PLN_CBR_FLAG" FilterControlAltText="Filter SHOW_USER_PLN_CBR_FLAG column"
                                    HeaderText="Show CBR Plan?" SortExpression="SHOW_USER_PLN_CBR_FLAG" UniqueName="SHOW_USER_PLN_CBR_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbPlnCbrFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_PLN_CBR_FLAG")="Y","True","False") %>'
                                            TabIndex="7" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbPlnCbrFlag" runat="server" TabIndex="7" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbPlnCbrFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_PLN_CBR_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_USER_DEP_CBR_FLAG" FilterControlAltText="Filter SHOW_USER_DEP_CBR_FLAG column"
                                    HeaderText="Show CBR Dep?" SortExpression="SHOW_USER_DEP_CBR_FLAG" UniqueName="SHOW_USER_DEP_CBR_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCbrDepFlag" runat="server" Checked='<%# IIF(Eval("SHOW_USER_DEP_CBR_FLAG")="Y","True","False") %>'
                                            TabIndex="8" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbCbrDepFlag" runat="server" TabIndex="8" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCbrDepFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_USER_DEP_CBR_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="REQUIRED_LETTER_FLAG" FilterControlAltText="Filter REQUIRED_LETTER_FLAG column"
                                    HeaderText="Require Letter?" SortExpression="REQUIRED_LETTER_FLAG" UniqueName="REQUIRED_LETTER_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbReqLetterFlag" runat="server" Checked='<%# IIF(Eval("REQUIRED_LETTER_FLAG")="Y","True","False") %>'
                                            TabIndex="9" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbReqLetterFlag" runat="server" TabIndex="9" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbReqLetterFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("REQUIRED_LETTER_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MANDATE_TERM_DATE_FLAG" FilterControlAltText="Filter MANDATE_TERM_DATE_FLAG column"
                                    HeaderText="Mandate Term Date?" SortExpression="MANDATE_TERM_DATE_FLAG" UniqueName="MANDATE_TERM_DATE_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbMandateFlag" runat="server" Checked='<%# IIF(Eval("MANDATE_TERM_DATE_FLAG")="Y","True","False") %>'
                                            TabIndex="10" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbMandateFlag" runat="server" TabIndex="10" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbMandateFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("MANDATE_TERM_DATE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Event" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION" FilterControlWidth="90%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("DESCRIPTION") %>' MaxLength="60" Width="261px" TabIndex="11">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lbldescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="300px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="OFFER_MONTHS" DataType="System.Int16" FilterControlAltText="Filter OFFER_MONTHS column"
                                    HeaderText="Offer Months" SortExpression="OFFER_MONTHS" UniqueName="OFFER_MONTHS"  FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbOfferMonths" runat="server" Text='<%# Bind("OFFER_MONTHS") %>'
                                            Width="50px" MaxLength="2" TabIndex="12">
                                            <NegativeStyle Resize="None" />
                                            <NumberFormat DecimalDigits="0" ZeroPattern="n" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvOfferMonths" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvOfferMonths" runat="server" ControlToValidate="rtbOfferMonths"
                                            ErrorMessage="Please enter Offer Months" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEnrlTermEvnts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblOfferMonths" runat="server" SkinID="NoBold" Text='<%# Eval("OFFER_MONTHS") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COBRA_ELECTION_DUE_DAYS" DataType="System.Int16"
                                    FilterControlAltText="Filter COBRA_ELECTION_DUE_DAYS column" HeaderText="Cobra Election Due Days"
                                    SortExpression="COBRA_ELECTION_DUE_DAYS" UniqueName="COBRA_ELECTION_DUE_DAYS"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbDueDays" runat="server" Text='<%# Bind("COBRA_ELECTION_DUE_DAYS") %>'
                                            MaxLength="3" Width="50px" TabIndex="13">
                                            <NegativeStyle Resize="None" />
                                            <NumberFormat DecimalDigits="0" ZeroPattern="n" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvDueDays" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDueDays" runat="server" ControlToValidate="rtbDueDays"
                                            ErrorMessage="Please enter CObra Election Due Days" Display="Dynamic" ForeColor="Red"
                                            ValidationGroup="vgEnrlTermEvnts"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDueDays" SkinID="NoBold" runat="server" Text='<%# Eval("COBRA_ELECTION_DUE_DAYS") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="False" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MAIL_EMPLOYEE_FLAG" FilterControlAltText="Filter MAIL_EMPLOYEE_FLAG column"
                                    HeaderText="Mail Emp?" SortExpression="MAIL_EMPLOYEE_FLAG" UniqueName="MAIL_EMPLOYEE_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbMailEmpFlag" runat="server" Checked='<%# IIF(Eval("MAIL_EMPLOYEE_FLAG")="Y","True","False") %>'
                                            TabIndex="14" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbMailEmpFlag" runat="server" TabIndex="14" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbMailEmpFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("MAIL_EMPLOYEE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MAIL_SPOUSE_FLAG" FilterControlAltText="Filter MAIL_SPOUSE_FLAG column"
                                    HeaderText="Mail Spouse?" SortExpression="MAIL_SPOUSE_FLAG" UniqueName="MAIL_SPOUSE_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbMailSpouseFlag" runat="server" Checked='<%# IIF(Eval("MAIL_SPOUSE_FLAG")="Y","True","False") %>'
                                            TabIndex="15" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbMailSpouseFlag" runat="server" TabIndex="15" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbMailSpouseFlag" runat="server" Enabled="false" SkinID="chkNoBold"
                                            Checked='<%# IIF(Eval("MAIL_SPOUSE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="90px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="MAIL_DEPENDANT_FLAG" FilterControlAltText="Filter MAIL_DEPENDANT_FLAG column"
                                    HeaderText="Mail Dep?" SortExpression="MAIL_DEPENDANT_FLAG" UniqueName="MAIL_DEPENDANT_FLAG"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbMailDepFlag" runat="server" Checked='<%# IIF(Eval("MAIL_DEPENDANT_FLAG")="Y","True","False") %>'
                                            TabIndex="16" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbMailDepFlag" runat="server" TabIndex="16" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbMailDepFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("MAIL_DEPENDANT_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="False" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlAltText="Filter COBRA_LETTER_TYPES.CBR_LET_CODE  column"
                                    HeaderText="Letter" UniqueName="COBRA_LETTER_TYPES.CBR_LET_CODE" DataField="COBRA_LETTER_TYPES.CBR_LET_CODE"
                                    DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbCobraLetter" runat="server" DataSourceID="edsCobraLetterTypes"
                                            Filter="Contains" MarkFirstMatch="true" HighlightTemplatedItems="true" DataTextField="CBR_LET_CODE"
                                            DataValueField="CBR_LET_ID" SelectedValue='<%# Bind("CBR_LET_ID") %>' EmptyMessage="Select"
                                            DropDownWidth="550px" Width="120px" OnClientSelectedIndexChanged="rcbCobraLetter_OnClientSelectedIndexChanged"
                                            TabIndex="17">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="center" style="width: 100px">
                                                            <asp:Label ID="lblHdrCode" runat="server" Text="Cbr Let Code"></asp:Label>
                                                        </td>
                                                        <td align="center" style="width: 300px">
                                                            <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 100px">
                                                            <asp:Label ID="lblCbrCodeValue" runat="server" SkinID="NoBold" Text='<%# Eval("CBR_LET_CODE") %>'></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 300px">
                                                            <asp:Label ID="lblDesValue" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCbrletter" runat="server" SkinID="NoBold" Text='<%# Eval("COBRA_LETTER_TYPES.CBR_LET_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="129px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="129px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn FilterControlAltText="Filter COBRA_LETTER_TYPES.DESCRIPTION column"
                                    HeaderText="Letter desc" UniqueName="COBRA_LETTER_TYPES.DESCRIPTION" FilterControlWidth="90%"
                                    DataField="COBRA_LETTER_TYPES.DESCRIPTION" DataType="System.String" SortExpression="COBRA_LETTER_TYPES.DESCRIPTION"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <asp:Label ID="lblCobraDesc" runat="server" SkinID="NoBold" TabIndex="18"></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblcbrltrDesc" runat="server" SkinID="NoBold" Text='<%# Eval("COBRA_LETTER_TYPES.DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="EVENT_CODE"
                                    ConfirmTextFormatString="Are you sure want to delete the Event Code - {0}?" FilterControlAltText="Filter EnrlTermEvntsDeletecolumn column"
                                    UniqueName="DeleteCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Wrap="false"
                                        Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsEnrlTermEvnts" runat="server" ConnectionString="name=GeneralEntities"
            DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
            EnableInsert="True" EnableUpdate="True" EntitySetName="ENROLL_TERM_EVENTS" OnUpdating="edsEnrlTermEvnts_CUDFunction"
            OnInserting="edsEnrlTermEvnts_CUDFunction" OrderBy="it.EVENT_CODE" Include="COBRA_LETTER_TYPES">
            <InsertParameters>
                <asp:Parameter DbType="String" Name="SHOW_USER_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_EMP_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_PLN_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_DEP_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_CBR_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_PLN_CBR_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_DEP_CBR_FLAG" />
                <asp:Parameter DbType="String" Name="REQUIRED_LETTER_FLAG" />
                <asp:Parameter DbType="String" Name="MAIL_EMPLOYEE_FLAG" />
                <asp:Parameter DbType="String" Name="MAIL_SPOUSE_FLAG" />
                <asp:Parameter DbType="String" Name="MAIL_DEPENDANT_FLAG" />
                <asp:Parameter DbType="String" Name="MANDATE_TERM_DATE_FLAG" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter DbType="String" Name="SHOW_USER_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_EMP_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_PLN_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_DEP_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_CBR_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_PLN_CBR_FLAG" />
                <asp:Parameter DbType="String" Name="SHOW_USER_DEP_CBR_FLAG" />
                <asp:Parameter DbType="String" Name="REQUIRED_LETTER_FLAG" />
                <asp:Parameter DbType="String" Name="MAIL_EMPLOYEE_FLAG" />
                <asp:Parameter DbType="String" Name="MAIL_SPOUSE_FLAG" />
                <asp:Parameter DbType="String" Name="MAIL_DEPENDANT_FLAG" />
                <asp:Parameter DbType="String" Name="MANDATE_TERM_DATE_FLAG" />
            </UpdateParameters>
        </asp:EntityDataSource>
        <asp:EntityDataSource ID="edsCobraLetterTypes" runat="server" ConnectionString="name=GeneralEntities"
            DefaultContainerName="GeneralEntities" EnableDelete="True" EnableFlattening="False"
            EnableInsert="True" EnableUpdate="True" EntitySetName="COBRA_LETTER_TYPES">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
