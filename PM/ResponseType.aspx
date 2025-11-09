<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ResponseType.aspx.vb" Inherits="PM_ResponseType" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="RadScriptManager1" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxManager ID="ramResType" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblResponseType">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblResponseType" LoadingPanelID="ralpResType" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpResType" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbResType" runat="server">
            <script type="text/javascript" language="javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgResType_GridCreated(sender, args) {

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (sender.get_id() == "rgResType") {
                        if (430 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (430 * 0.67) + "px";
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblResponseType" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgResType" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" AllowFilteringByColumn="false"
                        Width="70%" CellSpacing="-1" DataSourceID="edsResType" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgResType_GridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="ValidateResType" />
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsResType" AllowSorting="false"
                            DataKeyNames="RES_TYP_ID" CommandItemDisplay="Top" EditMode="InPlace" CommandItemSettings-AddNewRecordText="Add Response Type"
                            Width="100%">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkResponseType" runat="server" Text="Add Response Type" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommand">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="center" VerticalAlign="Top" Width="1%"
                                        Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="1%" VerticalAlign="Top"
                                        Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="RES_TYP_CODE" FilterControlAltText="Filter RES_TYP_CODE column"
                                    HeaderText="Response Type Code" SortExpression="RES_TYP_CODE" UniqueName="RES_TYP_CODE"
                                    FilterControlWidth="40%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbResTypCode" runat="server" Text='<%# Bind("RES_TYP_CODE") %>'
                                            SkinID="NoBold" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblResTyp" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvResType" runat="server" ControlToValidate="rtbResTypCode"
                                            Display="Dynamic" ErrorMessage="<br>Please Enter Response Type Code" ForeColor="Red"
                                            ValidationGroup="ValidateResType"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblResTypCode" runat="server" Text='<%# Eval("RES_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="6%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Wrap="false" Width="6%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            SkinID="NoBold" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDesc" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                            Display="Dynamic" ErrorMessage="<br>Please Enter Description" ForeColor="Red"
                                            ValidationGroup="ValidateResType"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Left" Width="11%" VerticalAlign="Top" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Wrap="false" Width="11%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="DESCRIPTION"
                                    ConfirmTextFormatString="Are you sure want to delete the description - {0} ?"
                                    UniqueName="DeleteCommand">
                                    <ItemStyle Font-Bold="false" HorizontalAlign="Center" VerticalAlign="Top" Width="1%" />
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="1%" VerticalAlign="top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsResType" runat="server" ConnectionString="name=PMAdminEntities"
                        DefaultContainerName="PMAdminEntities" EnableFlattening="False" EntitySetName="RESPONSE_TYPES"
                        EnableDelete="true" EnableInsert="true" EnableUpdate="true" OrderBy="it.RES_TYP_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
