<%@ Page Language="VB" AutoEventWireup="false" CodeFile="DestinationTypes.aspx.vb"
    Inherits="Admin_DestinationTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
      <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmDesType" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmDestinationTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbDestinationTypes" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgDestinationTypes_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (sender.get_id() == "rgDestinationTypes") {
                        if (430 > dataHeight) {
                            scrollArea.style.height = dataHeight + 0 + "px";
                        }
                        else {
                            scrollArea.style.height = (430 * 0.67) + "px";
                        }
                    }
                    if ($find("<%= rgDestinationTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = $find("<%= rgDestinationTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                    }
                }

             


            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpDestinationTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramDestinationTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblDesTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblDesTypes" LoadingPanelID="ralpDestinationTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblDesTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgDestinationTypes" runat="server" AllowFilteringByColumn="False"
                        AllowSorting="True" DataSourceID="edsDestinationTypes" GridLines="None" HeaderStyle-Font-Bold="true"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="50%">
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgDestinationTypes_GridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgDestinationType" />
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="DES_ID" DataSourceID="edsDestinationTypes" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Destination Type" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Destination Type"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter DestTypeEditColumn column"
                                    UniqueName="DestTypeEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="DES_CODE" FilterControlAltText="Filter DES_CODE column"
                                    HeaderText="Type" SortExpression="DES_CODE" UniqueName="DES_CODE" FilterControlWidth="60%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Style="text-transform: uppercase"
                                            MaxLength="10" Resize="None" Text='<%# Bind("DES_CODE") %>' Width="90%" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            Display="Dynamic" ErrorMessage="Please enter Type" ForeColor="Red" ValidationGroup="vgDestinationType"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblCode" runat="server" SkinID="NoBold" Text='<%# Eval("DES_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Style="text-transform: uppercase"
                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' Width="85%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDeesc" runat="server" ControlToValidate="rtbDesc"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgDestinationType"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DestTypeDeletecolumn column"
                                    UniqueName="DestTypeDeletecolumn" ConfirmTextFormatString="Are you sure you want to delete the Type - {0}?"
                                    ConfirmTextFields="DES_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsDestinationTypes" runat="server" ConnectionString="name=AdminScheduleEntities"
                        DefaultContainerName="AdminScheduleEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="REPORT_DESTINATION_TYPES"
                        OrderBy="it.DES_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
