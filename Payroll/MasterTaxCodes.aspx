<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MasterTaxCodes.aspx.vb"
    Inherits="Payroll_MasterTaxCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="frmMasterTaxCodes" runat="server">
    <telerik:RadScriptManager ID="rsmMasterTaxCodes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpMasterTaxCodes" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramMasterTaxCodes" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblMasterTaxCodes">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblMasterTaxCodes" LoadingPanelID="ralpMasterTaxCodes" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbMasterTaxCodes" runat="server">
        <script type="text/javascript">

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

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

            function rgMasterTaxCodes_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 165;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                    sender.GridHeaderDiv.style.marginRight = "0px";
                    sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                if ($find("rgMasterTaxCodes").get_masterTableView().get_selectedItems().length > 0) {

                    scrollArea.scrollTop = $find("rgMasterTaxCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            window.onresize = function () {
                rgMasterTaxCodes_OnGridCreated($find("<%= rgMasterTaxCodes.ClientID%>"), ' ');
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }
                
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblMasterTaxCodes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgMasterTaxCodes" runat="server" DataSourceID="edsMasterTaxCodes"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="false"
                        AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true"
                        Width="100%" AllowSorting="true" AllowPaging="true" PageSize="50">
                        <ValidationSettings ValidationGroup="valMasterTaxCodes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="100px" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgMasterTaxCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" InsertItemPageIndexAction="ShowItemOnCurrentPage"
                            DataKeyNames="MASTER_TAX_ID,TAX_CODE" DataSourceID="edsMasterTaxCodes" EditMode="InPlace"
                            AllowSorting="true" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add MasterTax Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add MasterTax Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkMasterTaxCodes" runat="server" Text="Add MasterTax Code" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn UniqueName="EditMasterTaxCodes" ButtonType="ImageButton"
                                    FilterControlAltText="Filter MasterTaxCodescolumn" InsertText="Save">
                                    <ItemStyle Width="8%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    <HeaderStyle Width="8%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="TAX_CODE" FilterControlAltText="Filter TAX_CODE column"
                                    HeaderText="Code" SortExpression="TAX_CODE" UniqueName="TAX_CODE" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbCode" runat="server" Text='<%# Bind("TAX_CODE") %>' TabIndex="1"
                                            Style="text-transform: uppercase" Width="90%" MaxLength="20" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode"
                                            ErrorMessage="Please enter Code" Display="Dynamic" ForeColor="Red" ValidationGroup="valMasterTaxCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblcode" runat="server" Text='<%# Eval("TAX_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="15%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TextMode="MultiLine" TabIndex="2" Style="text-transform: uppercase" Width="80%"
                                            MaxLength="100" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# IF(Eval("DESCRIPTION") Is Nothing, "",Eval("DESCRIPTION").ToUpper) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55%" Wrap="false" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="55%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHORT_DESC" FilterControlAltText="Filter SHORT_DESC column"
                                    HeaderText="Short Desc" SortExpression="SHORT_DESC" UniqueName="SHORT_DESC" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbShortDesc" runat="server" Text='<%# Bind("SHORT_DESC") %>'
                                            TextMode="MultiLine" Style="text-transform: uppercase" MaxLength="50" Width="90%"
                                            TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblShortDesc" runat="server" Text='<%# IF(Eval("SHORT_DESC") Is Nothing, "",Eval("SHORT_DESC").ToUpper) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="22%" Wrap="false" />
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="22%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbStatus" runat="server" Text='<%# Bind("STATUS") %>' TabIndex="4"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Style="text-transform: uppercase" Width="80%" MaxLength="1">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblStatus" runat="server" Text='<%# IF(Eval("STATUS") Is Nothing, "",Eval("STATUS").ToUpper) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PTS_INPUT" FilterControlAltText="Filter PTS_INPUT column"
                                    HeaderText="PTS" SortExpression="PTS_INPUT" UniqueName="PTS_INPUT" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" FilterControlWidth="50%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPTS" runat="server" Text='<%# Bind("PTS_INPUT") %>' TabIndex="5"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Style="text-transform: uppercase" Width="80%" MaxLength="1">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPTS" runat="server" Text='<%# IF(Eval("PTS_INPUT") Is Nothing, "",Eval("PTS_INPUT").ToUpper) %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="DeleteMasterTaxCodes" ConfirmTextFormatString="Are you sure you want to delete the Code - {0}?"
                                    ConfirmTextFields="TAX_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsMasterTaxCodes" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="MASTER_TAX_CODES" OrderBy="it.TAX_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
