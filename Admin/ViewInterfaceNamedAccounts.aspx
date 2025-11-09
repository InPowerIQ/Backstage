<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewInterfaceNamedAccounts.aspx.vb"
    Inherits="Admin_ViewInterfaceNamedAccounts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="frmViewInterfaceNamedAccounts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewInterfaceNamedAccounts" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewInterfaceNamedAccounts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramViewInterfaceNamedAccounts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblViewInterfaceNamedAccounts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblViewInterfaceNamedAccounts" LoadingPanelID="ralpViewInterfaceNamedAccounts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbViewInterfaceNamedAccounts" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }

                function rgViewInterfaceNamedAccounts_OnGridCreated(sender, args) {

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

                    if ($find("rgViewInterfaceNamedAccounts").get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = $find("rgViewInterfaceNamedAccounts").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;

                    }
                }

                window.onresize = function () {
                    rgViewInterfaceNamedAccounts_OnGridCreated($find("<%= rgViewInterfaceNamedAccounts.ClientID%>"), ' ');
                }

                                                              
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewInterfaceNamedAccounts" runat="server" width="70%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgViewInterfaceNamedAccounts" runat="server" DataSourceID="edsViewInterfaceNamedAccounts"
                        AllowSorting="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowFilteringByColumn="True" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgViewInterfaceNamedAccounts_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PAY_INT_NAMED_ACC_ID"
                            DataSourceID="edsViewInterfaceNamedAccounts" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="10" TabIndex="1" Text='<%# Bind("NAME") %>'
                                            Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30%" Font-Bold="true" />
                                    <ItemStyle Width="30%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AutoPostBackOnFilter="True" AndCurrentFilterFunction="EqualTo"
                                    CurrentFilterFunction="EqualTo" DataField="PAYROLL_INTERFACE_GL.GL_ACCOUNT" FilterControlAltText="Filter PAYROLL_INTERFACE_GL.GL_ACCOUNT column"
                                    HeaderText="Gl Account" SortExpression="PAYROLL_INTERFACE_GL.GL_ACCOUNT" UniqueName="PAYROLL_INTERFACE_GL.GL_ACCOUNT"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbGlAccount" runat="server" SelectedValue='<%# Bind("PAY_INT_GL_ID") %>'
                                            OnClientSelectedIndexChanged="rcbGlAccount_OnClientSelectedIndexChanged" EnableItemCaching="true"
                                            EnableVirtualScrolling="true" MarkFirstMatch="true" DataValueField="PAY_INT_GL_ID"
                                            DataTextField="GL_ACCOUNT" TabIndex="2" DropDownWidth="350px" EmptyMessage="Select"
                                            AppendDataBoundItems="true" ResolvedRenderMode="Classic" DataSourceID="edsPayrollInterfaceGL"
                                            Height="200px" Width="80%">
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGlAccount" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.GL_ACCOUNT") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" Font-Bold="True" />
                                    <ItemStyle Width="20%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    FilterControlAltText="Filter PAYROLL_INTERFACE_GL.DESCRIPTION column" HeaderText="Description"
                                    SortExpression="PAYROLL_INTERFACE_GL.DESCRIPTION" UniqueName="PAYROLL_INTERFACE_GL.DESCRIPTION"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" TabIndex="3"
                                            ReadOnly="true" Style="text-transform: uppercase" Width="70%">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("PAYROLL_INTERFACE_GL.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50%" Font-Bold="true" />
                                    <ItemStyle Width="50%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsViewInterfaceNamedAccounts" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PAY_INT_NAMED_ACCOUNTS"
                        Include="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                    <asp:EntityDataSource ID="edsPayrollInterfaceGL" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PAYROLL_INTERFACE_GL">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
