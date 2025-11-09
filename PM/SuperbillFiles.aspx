<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SuperbillFiles.aspx.vb"
    Inherits="SuperbillFiles" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmSuperbillFiles" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmSupBillFiles" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSupBillFiles" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSupBillFiles" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSupBillFiles">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSupBillFiles" LoadingPanelID="ralpSupBillFiles" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSupBillFiles" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgSuperBillFiles_OnGridCreated(sender, args) {

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (sender.get_id() == "rgSuperBillFiles") {
                        if (430 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = (430 * 0.67) + "px";
                        }
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgSuperBillFiles_OnGridCreated($find("<%= rgSuperBillFiles.ClientID %>"), '');
                }

               
            
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSupBillFiles" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgSuperBillFiles" runat="server" DataSourceID="edsSupBillFiles"
                        AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                        HeaderStyle-Font-Bold="true" AllowSorting="true" AllowFilteringByColumn="false"
                        Width="100%">
                        <ValidationSettings ValidationGroup="VgSuperBillFiles" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgSuperBillFiles_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="SBF_ID"
                            EditMode="InPlace" DataSourceID="edsSupBillFiles">
                            <CommandItemSettings AddNewRecordText="Add SuperBill File" />
                            <CommandItemTemplate>
                                <table id="tblBillItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 1%">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add SuperBill File" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap; width: 5%;">
                                            <asp:LinkButton ID="lnkBillCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add SuperBill File"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="88%">
                                            <asp:LinkButton ID="lnkBillClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 80%">
                                            <asp:LinkButton ID="lnkBillShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="5%" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter SupBillFileEditCmdClmn column"
                                    UniqueName="SupBillFileEditCmdClmn">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="FORMAT_NAME" FilterControlAltText="Filter FORMAT_NAME column"
                                    HeaderText="Format Name" SortExpression="FORMAT_NAME" UniqueName="FORMAT_NAME"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFrmtName" runat="server" MaxLength="10" Width="85%" TabIndex="1"
                                            Text='<%#Bind("FORMAT_NAME") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfFrmtName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFrmtName" runat="server" ControlToValidate="rtbFrmtName"
                                            Display="Dynamic" ErrorMessage="Please enter Format Name" ForeColor="Red" ValidationGroup="VgSuperBillFiles"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFrmtName" runat="server" SkinID="NoBold" Text='<%# Eval("FORMAT_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FILE_NAME" FilterControlAltText="Filter FILE_NAME column"
                                    HeaderText="File Name" SortExpression="FILE_NAME" UniqueName="FILE_NAME" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFileName" runat="server" MaxLength="60" Width="85%" TabIndex="2"
                                            Text='<%#Bind("FILE_NAME") %>'>
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvFileName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFileName" runat="server" ControlToValidate="rtbFileName"
                                            Display="Dynamic" ErrorMessage="Please enter File Name" ForeColor="Red" ValidationGroup="VgSuperBillFiles"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFileName" runat="server" SkinID="NoBold" Text='<%# Eval("FILE_NAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="COMMENTS" FilterControlAltText="Filter COMMENTS column"
                                    HeaderText="Comments" SortExpression="COMMENTS" UniqueName="COMMENTS" CurrentFilterFunction="StartsWith"
                                    AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbComments" runat="server" MaxLength="4000" TextMode="MultiLine"
                                            Width="85%" Height="30%" TabIndex="3" Text='<%#Bind("COMMENTS") %>' Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblComments" runat="server" SkinID="NoBold" Text='<%# Eval("COMMENTS") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="30%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn CommandName="Delete" ButtonType="ImageButton" ConfirmTextFormatString="Are you sure you want to delete this SuperBill File - {0}?"
                                    ConfirmTextFields="FILE_NAME" UniqueName="SupBilFileDelCmdClmn">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsSupBillFiles" runat="server" ConnectionString="name=PMAdminEntities"
                        DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="SUPERBILL_FILES" OrderBy="it.FORMAT_NAME">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
