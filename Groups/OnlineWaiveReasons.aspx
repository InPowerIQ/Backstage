<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OnlineWaiveReasons.aspx.vb"
    Inherits="Groups_OnlineWaiveReasons" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmOnlineWaiveReasons" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpOnlineWaiveReasons" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramOnlineWaiveReasons" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgOnlineWaiveReasons">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgOnlineWaiveReasons" LoadingPanelID="ralpOnlineWaiveReasons" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbOnlineWaiveReasons" runat="server">
            <script language="javascript" type="text/javascript">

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

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgOnlineWaiveReasons_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 0.90;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function rgOnlineWaiveReasons_OnCommand(sender, args) {
                    if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                        if (!Page_ClientValidate("vgOnlineWaiveReasons")) {
                            args.set_cancel(true);
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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
            </script>
        </telerik:RadScriptBlock>
        <table width="90%" style="table-layout: fixed">
            <tr>
                <td>
                    <table id="tblOnlineWaiveReasons" runat="server" width="100%">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgOnlineWaiveReasons" DataSourceID="sdsOnlineWaiveReasons" runat="server"
                                    CellSpacing="0" Width="60%" AllowAutomaticInserts="false" AllowAutomaticUpdates="false"
                                    AllowFilteringByColumn="false" AllowSorting="True">
                                    <ValidationSettings ValidationGroup="vgOnlineWaiveReasons" EnableValidation="true" />
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgOnlineWaiveReasons_OnGridCreated" OnCommand="rgOnlineWaiveReasons_OnCommand" />
                                        <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="25px" />
                                        <Selecting AllowRowSelect="True" />
                                    </ClientSettings>
                                    <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace"
                                        DataKeyNames="onl_wav_rsn_id" AllowMultiColumnSorting="true">
                                        <NoRecordsTemplate>
                                            <div style="text-align: center">
                                                No records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <CommandItemSettings AddNewRecordText="Add Online Waive Reasons" />
                                        <CommandItemTemplate>
                                            <table id="tblOnlineWaiveReason" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" AlternateText="Add" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add" CommandName="InitInsert" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkOnlineWaiveReasons" runat="server" Text="Add Online Waive Reasons"
                                                            CommandName="InitInsert" Height="19px"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkOnlineFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            Height="19px">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkOnlineShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            Height="19px">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td runat="server" align="right" style="white-space: nowrap;" width="20px">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" ImageAlign="TextTop" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                CancelText="cancel" UniqueName="EditCommandColumn">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" Wrap="false" />
                                                <HeaderStyle Width="3%" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="Description" HeaderText="Description" UniqueName="DESCRIPTION"
                                                SortExpression="DESCRIPTION" FilterControlWidth="90%" CurrentFilterFunction="EqualTo"
                                                FilterControlAltText="Filter DESCRIPTION column" AutoPostBackOnFilter="true">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDescription" Text='<%# Bind("description") %>' SkinID="NoBold"
                                                        runat="server"></asp:Label>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbDescription" runat="server" AutoPostBack="false" Text='<%# Bind("Description") %>'
                                                        onkeydown="PreventBackSpaceTemp(this, event);" Width="100%" MaxLength="60" TabIndex="1"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </br>
                                                    <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                                        ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter description" ValidationGroup="vgOnlineWaiveReasons">
                                                    </asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" HeaderText="Display Sequence"
                                                UniqueName="DISPLAY_SEQ" SortExpression="DISPLAY_SEQ" FilterControlWidth="80%"
                                                CurrentFilterFunction="StartsWith" FilterControlAltText="Filter DISPLAY_SEQ column"
                                                AutoPostBackOnFilter="true" >
                                                <ItemTemplate>
                                                    <asp:Label ID="lblDisplaySeq" runat="server" Text='<%# Eval("display_seq") %>' SkinID="NoBold"></asp:Label>
                                                    <br />
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbDisplaySeq" runat="server" Text='<%# Bind("display_seq") %>'
                                                        Style="text-align: right" MaxLength="5" Width="90%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" NumberFormat-DecimalDigits="0"
                                                        NumberFormat-GroupSeparator="">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblDisplaySeq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                    </br>
                                                    <span style= "padding-left">
                                                    <asp:RequiredFieldValidator ID="rfvDisplaySeq" runat="server" ControlToValidate="rntbDisplaySeq"
                                                        ForeColor="Red" Display="Dynamic" ErrorMessage="Please enter display sequence" 
                                                        ValidationGroup="vgOnlineWaiveReasons" Width="30%">
                                                    </asp:RequiredFieldValidator>
                                                   </span>
                                                </EditItemTemplate>
                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="38%" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="display_flag" FilterControlAltText="Filter DISPLAY_FLAG column"
                                                FilterControlWidth="50%" HeaderText="Display?" SortExpression="DISPLAY_FLAG"
                                                CurrentFilterFunction="StartsWith" UniqueName="DISPLAY_FLAG" AutoPostBackOnFilter="true">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbDisplayFlag" Width="100%" MarkFirstMatch="true" runat="server"
                                                        Filter="StartsWith" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("display_flag").CurrentFilterValue %>'
                                                        OnClientSelectedIndexChanged="rcbDisplayFlag_OnClientSelectedIndexChanged">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                            <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                            <telerik:RadComboBoxItem Text="No" Value="N" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <telerik:RadScriptBlock ID="rsbDisplayFlag" runat="server">
                                                        <script type="text/javascript">
                                                            function rcbDisplayFlag_OnClientSelectedIndexChanged(sender, args) {
                                                                var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                if (args.get_item().get_value() == "All")
                                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "NoFilter");
                                                                else
                                                                    tableView.filter("DISPLAY_FLAG", args.get_item().get_value(), "EqualTo");
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <asp:CheckBox ID="cbDispFlag" runat="server" TabIndex="3" Checked='<%# IIF(Eval("display_flag")="Y","True","False") %>' />
                                                </EditItemTemplate>
                                                <InsertItemTemplate>
                                                    <asp:CheckBox ID="cbDispFlag" runat="server" Checked="true" />
                                                </InsertItemTemplate>
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbDispFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("display_flag")="Y","True","False") %>' />
                                                </ItemTemplate>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="3%" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="3%" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:SqlDataSource ID="sdsOnlineWaiveReasons" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
                                                                       onl_wav_rsn_id
                                                                       , description
                                                                       , display_flag
                                                                       , display_seq
                                                                  FROM
                                                                      online_waive_reasons
                                                                 ORDER BY
                                                                      description"></asp:SqlDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
