<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReleaseNotes.aspx.vb" Inherits="Support_ReleaseNotes" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReleaseNotes" runat="server">
    <telerik:RadScriptManager ID="rsmReleaseNotes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpReleaseNotes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramReleaseNotes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblReleaseNotes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblReleaseNotes" LoadingPanelID="ralpReleaseNotes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="imgbtnAttach">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblReleaseNotes" LoadingPanelID="ralpReleaseNotes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpReleaseNotes" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbReleaseNotes" runat="server">
        <script type="text/javascript" language="javascript">

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgReleaseNotes_OnGridCreated(sender, args) {
                var scrollArea = $find("<%= rgReleaseNotes.ClientID %>").GridDataDiv;
                if (scrollArea != null) {
                    var dataHeight = $find("<%= rgReleaseNotes.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (550 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = "550px";
                    }
                }
                if ($find("rgReleaseNotes").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("rgReleaseNotes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            // Validation for Attachment Window
            function imgbtnAttach_OnClientClick(sender, selectIndex) {
                if ($find("rgReleaseNotes").get_masterTableView().get_selectedItems().length > 0) {
                    $find("rgReleaseNotes").clearSelectedItems();
                    $find("<%= rgReleaseNotes.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfReleaseNotId").value = document.getElementById(sender.id.replace("imgbtnAttach", "hfReleaseNote")).value;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "RELEASE_NOTE_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = "Attachments - Release Date: " + new Date($find("rgReleaseNotes").get_masterTableView().get_dataItems()[selectIndex].getDataKeyValue("RELEASE_DATE")).format("MM-dd-yyyy") + "/ Description:" + $find("rgReleaseNotes").get_masterTableView().get_dataItems()[selectIndex].getDataKeyValue("DESCRIPTION");
                    GetBindAttachments();
                    return false;
                }
                else {
                    alert("Please select a release note or save if this is a new release note");
                    return false;
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }
            // Redirect to WelcomeScreen.aspx
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblReleaseNotes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReleaseNotes" runat="server" DataSourceID="edsReleaseNotes"
                        AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        Width="100%">
                        <ValidationSettings ValidationGroup="ValidateReleaseNotes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="RELEASE_NOTE_ID,RELEASE_DATE,DESCRIPTION"
                            ClientDataKeyNames="RELEASE_DATE,DESCRIPTION" AllowMultiColumnSorting="true"
                            DataSourceID="edsReleaseNotes" EditMode="InPlace" CommandItemDisplay="Top">
                            <CommandItemTemplate>
                                <table id="tbldocs" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Release Notes" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddfillindocs" runat="server" Text="Add Release Notes" CommandName="InitInsert"
                                                SkinID="NoBold" ToolTip="Add Release Notes"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="50px"
                                        Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="50px" VerticalAlign="Top"
                                        Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgbtnAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                            Width="18px" Height="18px" OnClientClick="return imgbtnAttach_OnClientClick(this);"
                                            ToolTip="Attachment" />
                                        <asp:HiddenField ID="hfReleaseNote" runat="server" Value='<%# Eval("RELEASE_NOTE_ID") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Width="30px" />
                                    <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RELEASE_DATE" DataType="System.DateTime" FilterControlAltText="Filter RELEASE_DATE column"
                                    HeaderText="Release Date" SortExpression="RELEASE_DATE" UniqueName="RELEASE_DATE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpReleaseDate" runat="server" SkinID="NoBold" DbSelectedDate='<%# Bind("RELEASE_DATE","{0:MM-dd-yyyy}") %>'
                                            Width="100px">
                                            <DateInput ID="diReleaseDate" runat="server" TabIndex="1" DateFormat="MM-dd-yyyy"
                                                DisplayDateFormat="MM-dd-yyyy">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblDateStar" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpReleaseDate"
                                            EnableClientScript="true" ValidationGroup="ValidateReleaseNotes" SkinID="clserror"
                                            ErrorMessage="<br>Please select Release Date" ForeColor="Red" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblReleaseDate" runat="server" SkinID="NoBold" Text='<%# Eval("RELEASE_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="12%" VerticalAlign="Top"
                                        Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="12%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescStar" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                            EnableClientScript="true" ValidationGroup="ValidateReleaseNotes" SkinID="clserror"
                                            ForeColor="Red" ErrorMessage="<br>Please enter description" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="18%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="18%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CORPORATE_FLAG" FilterControlAltText="Filter CORPORATE_FLAG column"
                                    HeaderText="Corp?" SortExpression="CORPORATE_FLAG" UniqueName="CORPORATE_FLAG"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCorporateFlag" runat="server" SkinID="NoBold" TabIndex="3" Checked='<%# IF(Eval("CORPORATE_FLAG") Is DBNull.Value, "False", IIF(Eval("CORPORATE_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCorporateFlag" runat="server" SkinID="NoBold" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("CORPORATE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCorporateFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CORPORATE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCorporateFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Width="60px" Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCorporateFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbCorporateFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("CORPORATE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("CORPORATE_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="8%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ADS_FLAG" FilterControlAltText="Filter ADS_FLAG column"
                                    HeaderText="Ads?" SortExpression="ADS_FLAG" UniqueName="ADS_FLAG" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbADSFlag" runat="server" SkinID="NoBold" TabIndex="4" Checked='<%# IF(Eval("ADS_FLAG") Is DBNull.Value, "False", IIF(Eval("ADS_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbADSFlag" runat="server" SkinID="NoBold" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("ADS_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbADSFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ADS_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbADSFlag_OnClientSelectedIndexChanged" Width="60px"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbADSFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbADSFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ADS_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ADS_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="8%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EMR_FLAG" FilterControlAltText="Filter EMR_FLAG column"
                                    HeaderText="Emr?" SortExpression="EMR_FLAG" UniqueName="EMR_FLAG" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbEMRFlag" runat="server" SkinID="NoBold" TabIndex="5" Checked='<%# IF(Eval("EMR_FLAG") Is DBNull.Value, "False", IIF(Eval("EMR_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbEMRFlag" runat="server" SkinID="NoBold" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("EMR_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbEMRFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMR_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbEMRFlag_OnClientSelectedIndexChanged" Width="60px"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbEMRFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbEMRFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("EMR_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("EMR_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="8%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COUNSEL_FLAG" FilterControlAltText="Filter COUNSEL_FLAG column"
                                    HeaderText="Counsel?" SortExpression="COUNSEL_FLAG" UniqueName="COUNSEL_FLAG"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbCounselFlag" runat="server" SkinID="NoBold" TabIndex="6" Checked='<%# IF(Eval("COUNSEL_FLAG") Is DBNull.Value, "False", IIF(Eval("COUNSEL_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbCounselFlag" runat="server" SkinID="NoBold" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("COUNSEL_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbCounselFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("COUNSEL_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbCounselFlag_OnClientSelectedIndexChanged" Width="60px"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbCounselFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbCounselFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("COUNSEL_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("COUNSEL_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="8%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CONFIDENTIAL_FLAG" FilterControlAltText="Filter CONFIDENTIAL_FLAG column"
                                    HeaderText="Confidential?" SortExpression="CONFIDENTIAL_FLAG" UniqueName="CONFIDENTIAL_FLAG"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbConfidentialFlag" runat="server" SkinID="NoBold" TabIndex="7"
                                            Checked='<%# IF(Eval("CONFIDENTIAL_FLAG") Is DBNull.Value, "False", IIF(Eval("CONFIDENTIAL_FLAG")="Y","True","False")) %>' />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbConfidentialFlag" runat="server" SkinID="NoBold" Onclick="javascript:return false;"
                                            Style="cursor: default;" Checked='<%# IIF(Eval("CONFIDENTIAL_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbConfidentialFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CONFIDENTIAL_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbConfidentialFlag_OnClientSelectedIndexChanged"
                                            OnClientKeyPressing="OnClientKeyPressing" Width="60px" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbConfidentialFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbConfidentialFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("CONFIDENTIAL_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("CONFIDENTIAL_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" Width="8%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="8%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="LONG_DESCRIPTION" FilterControlAltText="Filter LONG_DESCRIPTION column"
                                    HeaderText="Notes" SortExpression="LONG_DESCRIPTION" UniqueName="LONG_DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbLongDesc" runat="server" SkinID="NoBold" Text='<%# Bind("LONG_DESCRIPTION") %>'
                                            TabIndex="8" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblLongDescStar" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvLongDesc" runat="server" ControlToValidate="rtbLongDesc"
                                            EnableClientScript="true" ValidationGroup="ValidateReleaseNotes" SkinID="clserror"
                                            ForeColor="Red" ErrorMessage="<br>Please enter Notes" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblLongDesc" runat="server" SkinID="NoBold" Text='<%# Eval("LONG_DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="left" Width="35%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="35%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteCommand" ConfirmTextFormatString="Are you sure you want to delete Release Note - {0}"
                                    ConfirmTextFields="DESCRIPTION">
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsReleaseNotes" runat="server" DefaultContainerName="EntitiesSupports"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="RELEASE_NOTES" OrderBy="it.RELEASE_DATE desc">
                        <InsertParameters>
                            <asp:Parameter Name="CORPORATE_FLAG" DbType="String" />
                            <asp:Parameter Name="ADS_FLAG" DbType="String" />
                            <asp:Parameter Name="EMR_FLAG" DbType="String" />
                            <asp:Parameter Name="COUNSEL_FLAG" DbType="String" />
                            <asp:Parameter Name="CONFIDENTIAL_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="CORPORATE_FLAG" DbType="String" />
                            <asp:Parameter Name="ADS_FLAG" DbType="String" />
                            <asp:Parameter Name="EMR_FLAG" DbType="String" />
                            <asp:Parameter Name="COUNSEL_FLAG" DbType="String" />
                            <asp:Parameter Name="CONFIDENTIAL_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
        <table>
            <tr>
                <td>
                    <%-- <asp:Button ID="btnAttachment" runat="server" Style="display: none" />--%>
                    <div id="divAttachment" runat="server">
                        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
                    </div>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
