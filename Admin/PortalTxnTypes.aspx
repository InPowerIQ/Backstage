<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PortalTxnTypes.aspx.vb"
    Inherits="Admin_PortalTxnTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPortalTxnTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPortalTxnTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPortalTxnTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPortalTxnTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPortalTxnType">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgPortalTxnTypes" LoadingPanelID="ralpPortalTxnTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbASOServiceStatus" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }


                function GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (420 > dataHeight) {

                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (420 * 0.67) + "px";
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }

                function imgAddPortalTxnTypes_onClientClick(sender) {
                    if (($find("<%= rgPortalTxnTypes.ClientID %>").get_masterTableView().get_insertItem() != null) || ($find("<%= rgPortalTxnTypes.ClientID %>").get_editItems().length > 0)) {
                        alert("Please save or cancel Module Changes");
                        return false;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblPortalTxnType" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPortalTxnTypes" runat="server" CellSpacing="0" DataSourceID="edsPortalTxnTypes"
                        GridLines="None" Width="60%" AllowFilteringByColumn="false" AllowAutomaticInserts="true"
                        AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowSorting="true">
                        <ValidationSettings ValidationGroup="ValPortalTxnType" EnableValidation="true" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" />
                            <Scrolling AllowScroll="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PORT_TXN_TYPE_ID" DataSourceID="edsPortalTxnTypes"
                            EditMode="InPlace" CommandItemDisplay="Top" Width="100%">
                            <CommandItemSettings AddNewRecordText="Add Portal Txn Type" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblPortalTxnTyp" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Portal Txn Type" OnClientClick="return imgAddPortalTxnTypes_onClientClick(this);"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddPortalTxnTypes_onClientClick(this);"
                                                CommandName="InitInsert" Text="Add Portal Txn Type"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkAdmPortalClrFiltr" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkAdmPortalShwFiltr" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditTxnType">
                                    <HeaderStyle Width="10%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PORT_TXN_TYPE_CODE" FilterControlAltText="Filter PORT_TXN_TYPE_CODE column"
                                    HeaderText="Txn Type" SortExpression="PORT_TXN_TYPE_CODE" UniqueName="PORT_TXN_TYPE_CODE"
                                    FilterControlWidth="40%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    AllowFiltering="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbcodetype" runat="server" Text='<%# Bind("PORT_TXN_TYPE_CODE") %>'
                                            MaxLength="10" TabIndex="1" Width="50%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValCode" runat="server" ForeColor="Red" Text="*"></asp:Label></br>
                                        <asp:Label ID="lblPortalErrMsg" runat="server" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbcodetype"
                                            ForeColor="Red" ErrorMessage="Please enter Txn Type" ValidationGroup="ValPortalTxnType"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lbltxncode" runat="server" Text='<%# Eval("PORT_TXN_TYPE_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" HorizontalAlign="Left" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            MaxLength="60" TabIndex="2" Width="60%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValDescription" runat="server" ForeColor="Red" Text="*"></asp:Label></br>
                                        <asp:RequiredFieldValidator ID="rfvTxnDesc" runat="server" ControlToValidate="rtbDescription"
                                            ForeColor="Red" ValidationGroup="ValPortalTxnType" ErrorMessage="Please enter Description"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                    <ItemStyle Wrap="true" HorizontalAlign="Left" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="columnDeleteType" ConfirmTextFormatString="Are you sure you want to delete the Portal Txn Type - {0}?"
                                    ConfirmTextFields="PORT_TXN_TYPE_CODE">
                                    <HeaderStyle Width="5%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsPortalTxnTypes" runat="server" ConnectionString="name=AdminPortalEntities"
                        DefaultContainerName="AdminPortalEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PORTAL_TXN_TYPES" OrderBy="it.PORT_TXN_TYPE_CODE,it.DESCRIPTION">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
