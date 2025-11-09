<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionInterfaceAccounts.aspx.vb"
    Inherits="Admin_CommissionInterfaceAccounts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCommInterAcc" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCommInterAcc" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCommInterAcc" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCommInterAcc" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCommInterAcc">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCommInterAcc" LoadingPanelID="ralpCommInterAcc" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCommInterAcc" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {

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

                function GridCreated(sender, args) {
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
                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }

                    if ($find("rgCommInterAcc").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgCommInterAcc").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    GridCreated($find("<%= rgCommInterAcc.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCommInterAcc" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCommInterAcc" runat="server" CellSpacing="0" AllowAutomaticInserts="true"
                        AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" AllowFilteringByColumn="false"
                        AllowSorting="true" DataSourceID="edsComInterAcc" GridLines="None" HeaderStyle-Font-Bold="true"
                        Width="50%">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="GridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="VgCommInterAcc" />
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="COMM_ACC_ID"
                            AllowMultiColumnSorting="true" DataSourceID="edsComInterAcc" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Commission Interface Account" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Commission Interface Account" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkCommissionInterface" runat="server" Text="Add Commission Interface Account"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter ComInterAccEditCommandColumn column"
                                    UniqueName="ComInterAccEditCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="COMM_GL_NUMBER" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter COMM_GL_NUMBER column" HeaderText="GL Number" SortExpression="COMM_GL_NUMBER"
                                    UniqueName="COMM_GL_NUMBER" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbGLNumber" runat="server" MaxLength="20" MinValue="0"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Width="90%" Text='<%# Bind("COMM_GL_NUMBER") %>'
                                            Style="text-align: right">
                                            <NumberFormat DecimalDigits="0" ZeroPattern="n" GroupSeparator="" />
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfGLNumber" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGLNumber" runat="server" ControlToValidate="rntbGLNumber"
                                            Display="Dynamic" ErrorMessage="Please enter GL Number" ForeColor="Red" ValidationGroup="VgCommInterAcc"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_GL_NUMBER") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlWidth="85%" AutoPostBackOnFilter="true"
                                    FilterControlAltText="Filter DESCRIPTION column" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" MaxLength="60" TabIndex="2" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="85%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDesc"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="VgCommInterAcc"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter CommInAccDelCmdClmn column"
                                    ConfirmTextFormatString="Are you sure you want to delete the Commission Interface Account - {0}?"
                                    UniqueName="CommInAccDelCmdClmn" ConfirmTextFields="COMM_GL_NUMBER">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsComInterAcc" runat="server" DefaultContainerName="AdminBillCommissionEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="COMM_INTERFACE_ACCOUNTS" OrderBy="it.COMM_GL_NUMBER">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
