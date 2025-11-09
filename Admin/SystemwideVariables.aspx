<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SystemwideVariables.aspx.vb"
    Inherits="Admin_SystemwideVariables" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmGblVariables" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGblVariables" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGblVariables" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampGblVariables" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgGblVariables">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgGblVariables" LoadingPanelID="ralpGblVariables" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGblVariables" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgGblVariables_OnGridCreated(sender, args) {
                    var browserWinheight = document.body.clientHeight;

                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        // Non-IE
                        browserWinheight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeihgt)) {
                        //IE 6+ in 'standards compliant mode'
                        browserWinheight = document.body.clientHeihgt;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE $ compatible
                        browserWinheight = document.body.clientHeight;
                    }

                    var otherCtrlHt = 155;
                    var DecidedHt = browserWinheight - otherCtrlHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (DecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = DecidedHt + "px";
                    }
                    if ($find("<%= rgGblVariables.ClientID%>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgGblVariables.ClientID%>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgGblVariables_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgGblVar")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tb1GblVariables" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGblVariables" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="False"
                        AllowSorting="True" DataSourceID="edsGlobalVariables" Width="900px">
                        <ValidationSettings ValidationGroup="vgGblVar" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgGblVariables_OnGridCreated" OnCommand="rgGblVariables_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="GV_ID"
                            DataSourceID="edsGlobalVariables" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    No records to display
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Systemwide Variable" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" CommandName="InitInsert" Text="Add Systemwide Variable"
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
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn">
                                    <HeaderStyle Width="50px" Wrap="false" VerticalAlign="Top" HorizontalAlign="Center" />
                                    <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GV_CODE" FilterControlAltText="Filter GV_CODE column"
                                    HeaderText="Code" SortExpression="GV_CODE" UniqueName="GV_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbGblVblCode" runat="server" Text='<%# Bind("GV_CODE") %>'
                                            Width="90%" MaxLength="10" Style="text-transform: uppercase" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblGblVrbl" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGblVarblCode" runat="server" ControlToValidate="rtbGblVblCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgGblVar" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGblVarCode" runat="server" Text='<%# Eval("GV_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Width="120px" Wrap="false"
                                        VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Width="120px" HorizontalAlign="Left" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="VALUE" FilterControlAltText="Filter VALUE column"
                                    HeaderText="Value" SortExpression="VALUE" UniqueName="VALUE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbGblVblValue" runat="server" Text='<%# Bind("VALUE") %>'
                                            MaxLength="40" Style="text-transform: uppercase" TabIndex="2" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblGblVar" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGblVblValue" runat="server" ControlToValidate="rtbGblVblValue"
                                            ErrorMessage="Please enter Value" ForeColor="Red" ValidationGroup="vgGblVar"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGblVarValue" runat="server" Text='<%# Eval("VALUE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="false" VerticalAlign="Top"
                                        Width="250px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" Width="250px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbGblVblDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            MaxLength="80" Style="text-transform: uppercase" TabIndex="3" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblGblVblDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGblVblDescription" runat="server" ControlToValidate="rtbGblVblDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgGblVar"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGblVarDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" Font-Bold="True" Wrap="false" VerticalAlign="Top"
                                        Width="350px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" HorizontalAlign="Left" Width="350px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteCommandColumn" ConfirmTextFormatString="Are you sure you want to delete this Systemwide Variable - {0}?"
                                    ConfirmTextFields="GV_CODE">
                                    <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsGlobalVariables" runat="server" DefaultContainerName="GeneralEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="GLOBAL_VARIABLES" OnInserting="edsGlobalVariables_CUDFunction"
                        OnUpdating="edsGlobalVariables_CUDFunction" OrderBy="it.GV_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
