<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClassDesignations.aspx.vb"
    Inherits="Admin_ClassDesignations" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmClassDesignations" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClassDesignations" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="rampClassDesignations" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClsDesig">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClsDesig" LoadingPanelID="ralpClassDesignations" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbClsDesig" runat="server">
        <script language="javascript" type="text/javascript">

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function GridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (500 > dataHeight) {

                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (500 * 0.67) + "px";
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblClsDesig" runat="server" width="100%">
        <tr>
            <td>
                <telerik:RadGrid ID="rgClsDesig" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                    AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                    CellSpacing="0" DataSourceID="edsClassDesignations" GridLines="None" Width="60%">
                    <ValidationSettings ValidationGroup="valClsDesig" />
                    <ClientSettings>
                        <Scrolling AllowScroll="True" UseStaticHeaders=" True" />
                        <ClientEvents OnGridCreated="GridCreated" />
                        <Selecting AllowRowSelect="true" />
                    </ClientSettings>
                    <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                        DataKeyNames="CLS_DES_ID" DataSourceID="edsClassDesignations" EditMode="InPlace">
                        <CommandItemSettings AddNewRecordText="Add Class Designation" RefreshText="" />
                        <CommandItemTemplate>
                            <table width="100%" runat="server" id="tblCmdItemTemplate">
                                <tr>
                                    <td style="width: 20px;">
                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                            CommandName="InitInsert" />
                                    </td>
                                    <td style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkAddButton" runat="server" Text="Add Class Designation" CommandName="InitInsert"
                                            SkinID="NoBold"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="70px" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" width="63px" style="white-space: nowrap">
                                        <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap;" width="20px">
                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                    </td>
                                </tr>
                            </table>
                        </CommandItemTemplate>
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ClsDesigEdit"
                                InsertText="Save" UpdateText="Update">
                                <HeaderStyle HorizontalAlign="Center" Width="60px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="CLS_CODE" FilterControlAltText="Filter CLS_CODE column"
                                FilterControlWidth="70%" HeaderText="Code" SortExpression="CLS_CODE" UniqueName="CLS_CODE"
                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbCode" runat="server" MaxLength="10" ValidationGroup="valClsDesig"
                                        TabIndex="1" Width="75%" Style="text-transform: uppercase" Text='<%#Bind("CLS_CODE") %>'
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                        ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="valClsDesig"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblClsCode" runat="server" Text='<%# Eval("CLS_CODE") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                <ItemStyle VerticalAlign="Top" Width="20%" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                FilterControlWidth="90%" HeaderText="Description" SortExpression="DESCRIPTION"
                                UniqueName="DESCRIPTION" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                <EditItemTemplate>
                                    <telerik:RadTextBox ID="rtbDesc" runat="server" MaxLength="60" ValidationGroup="valClsDesig"
                                        Width="96%" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase"
                                        Text='<%#Bind("DESCRIPTION") %>'>
                                    </telerik:RadTextBox>
                                    <asp:Label ID="lblErrDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                        ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valClsDesig"
                                        Display="Dynamic"></asp:RequiredFieldValidator>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="lblClsDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" />
                                <ItemStyle VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                UniqueName="ClsDesigDeletecolumn" ConfirmTextFields="CLS_CODE" ConfirmTextFormatString="Are you sure you want to delete this Class Designation - {0}?">
                                <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                <ItemStyle HorizontalAlign="Center" Width="50px" />
                            </telerik:GridButtonColumn>
                        </Columns>
                        <EditFormSettings>
                            <EditColumn UniqueName="ClsDesigEdit" FilterControlAltText="Filter EditCommandColumn1 column">
                            </EditColumn>
                        </EditFormSettings>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="edsClassDesignations" runat="server" ConnectionString="name=AdminFlexEntities"
                    DefaultContainerName="AdminFlexEntities" EnableDelete="True" EnableFlattening="False"
                    EnableInsert="True" EnableUpdate="True" EntitySetName="CLASS_DESIGNATIONS" OrderBy="it.CLS_CODE">
                </asp:EntityDataSource>
            </td>
        </tr>
        <tr>
            <td align="center">
                <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red" Text=""></asp:Label>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
