<%@ Page Language="VB" AutoEventWireup="false" CodeFile="QualifyingLifeEvents.aspx.vb"
    Inherits="Admin_QualifyingLifeEvents" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="fmQualLifeEvnts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmQualLifeEvnts" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpQualLifeEvnts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramQualLifeEvnts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgQualLifeEvnts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgQualLifeEvnts" LoadingPanelID="ralpQualLifeEvnts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbQualLifeEvnts" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }


                function rgQualLifeEvnts_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (320 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (320 * 0.67) + "px";
                    }
                    if ($find("<%= rgQualLifeEvnts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgQualLifeEvnts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rtbQleType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblQualLifeEvents" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgQualLifeEvnts" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsQualLifeEvnts"
                        GridLines="None" Width="80%" AllowFilteringByColumn="False" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgQualLifeEvents" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgQualLifeEvnts_OnGridCreated" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="QLE_ID"
                            DataSourceID="edsQualLifeEvnts" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <CommandItemSettings AddNewRecordText="Add Qualifying Life Event" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Qualifying Life Event" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap; ">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Qualifying Life Event"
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
                                        <td align="right" width="20px\" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter QualLifeEvntsEditColumn column"
                                    InsertText="Save" UpdateText="Update" UniqueName="EditCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="QLE_TYPE" FilterControlAltText="Filter QLE_TYPE column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Qle Type"
                                    SortExpression="QLE_TYPE" UniqueName="QLE_TYPE" AllowFiltering="true" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rtbQleType" runat="server" EmptyMessage="Select" SelectedValue='<%# Bind("QLE_TYPE") %>'
                                            Width="80%" TabIndex="1" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            Filter="StartsWith" OnClientKeyPressing="rtbQleType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="ENROLLMENT" Value="ENROLLMENT" />
                                                <telerik:RadComboBoxItem runat="server" Text="TERMINATION" Value="TERMINATION" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvQleType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvQleType" runat="server" ControlToValidate="rtbQleType"
                                            ErrorMessage="Please Select Qle Type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgQualLifeEvents"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblQleType" runat="server" SkinID="NoBold" Text='<%# Eval("QLE_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="QLE_CODE" FilterControlAltText="Filter QLE_CODE column"
                                    HeaderText="Qle Code" SortExpression="QLE_CODE" UniqueName="QLE_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbQleCode" runat="server" Style="text-transform: uppercase"
                                            Text='<%# Bind("QLE_CODE") %>' Width="70%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvQleCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblQleErrMsg" runat="server" ForeColor="Red" SkinID="NoBold" OnPreRender="lblQleErrMsg_OnPreRender"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvQleCode" runat="server" ControlToValidate="rtbQleCode"
                                            ErrorMessage="Please enter Qle Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgQualLifeEvents"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblQleCode" runat="server" SkinID="NoBold" Text='<%# Eval("QLE_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                            Width="80%" Text='<%# Bind("DESCRIPTION") %>' TabIndex="3">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgQualLifeEvents"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDecsription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="QLE_RULE" FilterControlAltText="Filter QLE_RULE column"
                                    HeaderText="Qle Rule" SortExpression="QLE_RULE" UniqueName="QLE_RULE" AllowFiltering="true"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rtbQleRule" runat="server" EmptyMessage="Select" SelectedValue='<%# Bind("QLE_RULE") %>'
                                            Width="80%" TabIndex="4" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            Filter="StartsWith" OnClientKeyPressing="rtbQleType_OnClientKeyPressing">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="REGULAR" Value="REGULAR" />
                                                <telerik:RadComboBoxItem runat="server" Text="IMMEDIATE" Value="IMMEDIATE" />
                                                <telerik:RadComboBoxItem runat="server" Text="FOM" Value="FOM" />
                                                <telerik:RadComboBoxItem runat="server" Text="EOM" Value="EOM" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfvQleRule" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvQleRule" runat="server" ControlToValidate="rtbQleRule"
                                            ErrorMessage="Please Select Qle Rule" ForeColor="Red" Display="Dynamic" ValidationGroup="vgQualLifeEvents"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblQleRule" runat="server" SkinID="NoBold" Text='<%# Eval("QLE_RULE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="QLE_TYPE"
                                    ConfirmTextFormatString="Are you sure want to delete the Qle Type - {0}?" FilterControlAltText="Filter DeleteCommandColumn column"
                                    UniqueName="DeleteCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="7%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsQualLifeEvnts" runat="server" DefaultContainerName="GeneralEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="QUALIFYING_LIFE_EVENTS" OrderBy="it.QLE_TYPE, it.DESCRIPTION">
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
