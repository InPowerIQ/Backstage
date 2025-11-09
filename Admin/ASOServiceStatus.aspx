<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ASOServiceStatus.aspx.vb"
    Inherits="Admin_ASOServiceStatus" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmASOServiceStatus" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmASOServiceStatus" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpASOServiceStatus" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampASOServiceStatus" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblASOServiceStatus">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgASOServiceStatus" LoadingPanelID="ralpASOServiceStatus" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbASOServiceStatus" runat="server">
            <script language="javascript" type="text/javascript">

                function pageload() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rgASOServiceStatus_OnGridCreated(sender, args) {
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
                    if ($find("rgASOServiceStatus").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgASOServiceStatus").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                window.onresize = function () {
                    rgASOServiceStatus_OnGridCreated($find("<%= rgASOServiceStatus.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblASOServiceStatus" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgASOServiceStatus" runat="server" DataSourceID="edsASOServiceStatus"
                        CellSpacing="0" GridLines="None" Width="60%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="true">
                        <ValidationSettings ValidationGroup="ValASOService" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgASOServiceStatus_OnGridCreated" />
                            <Scrolling AllowScroll="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ASO_SRV_STA_ID" DataSourceID="edsASOServiceStatus"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add ASO Service Status " />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add ASO Service Status" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkASOServiceStatus" runat="server" Text="Add ASO Service Status"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ASOEditStatus">
                                    <HeaderStyle Width="5%" Wrap="true" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ASO_STATUS_CODE" FilterControlAltText="Filter ASO_STATUS_CODE column"
                                    HeaderText="ASO Status " SortExpression="ASO_STATUS_CODE" UniqueName="ASO_STATUS_CODE"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Text='<%# Bind("ASO_STATUS_CODE") %>'
                                            MaxLength="10" TabIndex="1" Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValStatus" runat="server" ForeColor="Red" Text="*"></asp:Label></br>
                                        <asp:RequiredFieldValidator ID="rfvASOStatus" runat="server" ControlToValidate="rtbStatus"
                                            ForeColor="Red" ValidationGroup="ValASOService" ErrorMessage="Please enter ASO Status"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblASOStatus" runat="server" Text='<%# Eval("ASO_STATUS_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="20%" />
                                    <ItemStyle Wrap="true" HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            MaxLength="60" TabIndex="2" Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblValDescription" runat="server" ForeColor="Red" Text="*"></asp:Label></br>
                                        <asp:RequiredFieldValidator ID="rfvASODescription" runat="server" ControlToValidate="rtbDescription"
                                            ForeColor="Red" ValidationGroup="ValASOService" ErrorMessage="Please enter Description"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblASODescription" runat="server" Text='<%# Eval("DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="60%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="columnDeleteStatus" ConfirmTextFormatString="Are you sure you want to delete the ASO Status - {0}?"
                                    ConfirmTextFields="ASO_STATUS_CODE">
                                    <HeaderStyle Width="5%" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="5%" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <ItemStyle Wrap="false" />
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:EntityDataSource ID="edsASOServiceStatus" runat="server" DefaultContainerName="AdminASOEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="ASO_SERVICE_STATUS" OrderBy="it.ASO_STATUS_CODE, it.DESCRIPTION">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
