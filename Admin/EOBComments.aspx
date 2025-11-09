<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EOBComments.aspx.vb" Inherits="Admin_EOBComments" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmEOBComments" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEOBComments" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEOBComments" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampEOBComments" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblEOBComments">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblEOBComments" LoadingPanelID="ralpEOBComments" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEOBComments" runat="server">
            <script language="javascript" type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                //  Redirect To WelcomeScreen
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

                function rgEOBComments_OnGridCreated(sender, args) {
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
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgEOBComments").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEOBComments").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgEOBComments_OnGridCreated($find("<%= rgEOBComments.ClientID%>"), ' ');
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblEOBComments" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEOBComments" runat="server" CellSpacing="0" DataSourceID="edsEOBComments"
                        Width="100%" AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="valEOBComments" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEOBComments_OnGridCreated" />
                            <Selecting AllowRowSelect="True" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="EOB_ID" DataSourceID="edsEOBComments"
                            EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add EOB Comments" />
                            <CommandItemTemplate>
                                <table id="tblCommandtemplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add EOB Comment" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add EOB Comment" ForeColor="White"
                                                CommandName="InitInsert"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EOBCommentsEdit"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="EOB_CODE" FilterControlAltText="Filter EOB_CODE column"
                                    HeaderText="Code" SortExpression="EOB_CODE" UniqueName="EOB_CODE" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEOBCode" runat="server" Text='<%# Bind("EOB_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="10" Style="text-transform: uppercase" Width="80%" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvEOBCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvEOBCode" runat="server" ControlToValidate="rtbEOBCode"
                                            Display="Dynamic" ErrorMessage="Please enter EOB Code" ForeColor="Red" ValidationGroup="valEOBComments"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEOBCode" runat="server" Text='<%# Eval("EOB_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="EOB_COMMENT" FilterControlAltText="Filter EOB_COMMENT column"
                                    HeaderText="Comments" SortExpression="EOB_COMMENT" UniqueName="EOB_COMMENT" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEOBComments" runat="server" Text='<%# Bind("EOB_COMMENT") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            MaxLength="255" Width="90%" Style="text-transform: uppercase" TabIndex="2" TextMode="MultiLine">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvEOBComments" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvEOBComments" runat="server" ControlToValidate="rtbEOBComments"
                                            Display="Dynamic" ErrorMessage="Please enter Comments" ForeColor="Red" ValidationGroup="valEOBComments"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEOBComments" runat="server" Text='<%# Eval("EOB_COMMENT") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="55%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SEND_EOB_FLAG" FilterControlAltText="Filter SEND_EOB_FLAG column"
                                    HeaderText="Send EOB?" SortExpression="SEND_EOB_FLAG" UniqueName="SEND_EOB_FLAG"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbSendEOB" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SEND_EOB_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbSendEOB_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbSendEOB" runat="server">
                                            <script type="text/javascript">
                                                function rcbSendEOB_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("SEND_EOB_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("SEND_EOB_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="chkFlag" runat="server" Checked='<%# IIF(Eval("SEND_EOB_FLAG")="Y","True","False") %>'
                                            TabIndex="3" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="chkFlag" runat="server" Checked='<%# IIF(Eval("SEND_EOB_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="chkFlag" runat="server" Checked="true" TabIndex="3" />
                                    </InsertItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="EOBCommentsDelete" ConfirmTextFormatString="Are you sure you want to delete this EOB Comment Code - {0:d} ?"
                                    ConfirmTextFields="EOB_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsEOBComments" runat="server" DefaultContainerName="ClaimCodesEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="EOB_COMMENTS" OrderBy="it.EOB_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="SEND_EOB_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="SEND_EOB_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
