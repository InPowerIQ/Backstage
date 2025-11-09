<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PlanTypes.aspx.vb" Inherits="Admin_PlanTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPlanTypes" runat="server">
        <telerik:RadScriptManager ID="rsmPlanTypes" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPlanTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPlanTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgPlanTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgPlanTypes" LoadingPanelID="ralpPlanTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPlanTypes" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad(sender, args) {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rgPlanTypes_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 155;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgPlanTypes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPlanTypes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgPlanTypes_OnGridCreated($find("<%= rgPlanTypes.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPlanTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPlanTypes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" CellSpacing="0" DataSourceID="edsPlanTypes"
                        GridLines="None" AllowFilteringByColumn="false" Width="60%">
                        <ValidationSettings ValidationGroup="valPlanTypes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgPlanTypes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="PLN_TYP_ID"
                            DataSourceID="edsPlanTypes" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <CommandItemSettings AddNewRecordText="" />
                            <CommandItemTemplate>
                                <table id="tblCommandtemplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Plan Type" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Plan Type" ForeColor="White"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PlanTypeEdit"
                                    InsertText="Save" UpdateText="Update">
                                    <HeaderStyle Width="50px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" Wrap="false" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PLN_TYP_CODE" FilterControlAltText="Filter PLN_TYP_CODE column"
                                    HeaderText="Code" SortExpression="PLN_TYP_CODE" UniqueName="PLN_TYP_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPlanCode" runat="server" Width="75%" Text='<%# Bind("PLN_TYP_CODE") %>'
                                            Style="text-transform: uppercase" MaxLength="10" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPlanCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPlanCode" runat="server" ControlToValidate="rtbPlanCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valPlanTypes"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlanCode" runat="server" Text='<%# Eval("PLN_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" />
                                    <ItemStyle Wrap="True" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbplanDescription" runat="server" MaxLength="60" Width="96%"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPlanDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvPlanDescription" runat="server" ControlToValidate="rtbPlanDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPlanTypes"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPlanDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" />
                                    <ItemStyle Wrap="True" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DISPLAY_SEQ" DataType="System.Int32" FilterControlAltText="Filter DISPLAY_SEQ column"
                                    HeaderText="Display Sequence" SortExpression="DISPLAY_SEQ" UniqueName="DISPLAY_SEQ" FilterControlWidth="75%"
                                    CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rtbDispSeq" MaxLength="10" TabIndex="4" Style="text-transform: uppercase;" NumberFormat-DecimalDigits="0"
                                            runat="server" Width="70%" Text='<%# Bind("DISPLAY_SEQ") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblDispSeqStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDispSeq" runat="server" ErrorMessage="Please enter Sequence"
                                            ValidationGroup="valPlanTypes" ForeColor="Red" ControlToValidate="rtbDispSeq"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDispSeq" SkinID="NoBold" runat="server" Text='<%# Eval("DISPLAY_SEQ") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="True" Width="12%" />
                                    <ItemStyle Wrap="True" HorizontalAlign="Right" VerticalAlign="Top" Width="12%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOW_DIGITAL_ID_CARD_FLAG" FilterControlAltText="Filter  ALLOW_DIGITAL_ID_CARD_FLAG column" HeaderText="Allow Digital ID cards?" SortExpression="ALLOW_DIGITAL_ID_CARD_FLAG" UniqueName="ALLOW_DIGITAL_ID_CARD_FLAG" Visible="false">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbIdcardFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ALLOW_DIGITAL_ID_CARD_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbIdcardFlag_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                            Width="80px">
                                            <Items>
                                                <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                <telerik:RadComboBoxItem Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbIdCardFlag" runat="server">
                                            <script type="text/javascript">
                                                function rcbIdcardFlag_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ALLOW_DIGITAL_ID_CARD_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ALLOW_DIGITAL_ID_CARD_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbIdcardFlag" TabIndex="3" runat="server" Checked='<%# IIf(Eval("ALLOW_DIGITAL_ID_CARD_FLAG") = "Y", "True", "False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbIdcardFlag" TabIndex="3" runat="server" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbIdcardFlag" runat="server" Enabled="false" Checked='<%#IIf(Eval("ALLOW_DIGITAL_ID_CARD_FLAG") = "Y", "True", "False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" Wrap="true" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="100px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="PlanDeletecolumn" ConfirmTextFields="PLN_TYP_CODE" ConfirmTextFormatString="Are you sure you want to delete this Plan Type - {0}?">
                                    <HeaderStyle Width="40px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="40px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPlanTypes" runat="server" DefaultContainerName="AdmGeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PLAN_TYPES" OrderBy="it.PLN_TYP_CODE">
                        <InsertParameters>
                            <asp:Parameter DbType="String" Name="ALLOW_DIGITAL_ID_CARD_FLAG" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter DbType="String" Name="ALLOW_DIGITAL_ID_CARD_FLAG" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </form>
</body>
</html>
