<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GeographicCodes.aspx.vb"
    Inherits="Payroll_GeographicCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="frmGeographicCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmGeographicCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpGeographicCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramGeographicCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGeographicCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGeographicCodes" LoadingPanelID="ralpGeographicCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGeoCode" runat="server">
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

                function rgGeographicCodes_OnGridCreated(sender, args) {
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
                    if ($find("rgGeographicCodes").get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = $find("rgGeographicCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgGeographicCodes_OnGridCreated($find("<%= rgGeographicCodes.ClientID%>"), ' ');
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblGeographicCodes" runat="server" width="70%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgGeographicCodes" runat="server" DataSourceID="edsGeographicCodes"
                        AllowSorting="true" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" Width="100%" AllowFilteringByColumn="false" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="vgGeographicCodes" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgGeographicCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="MT_GEO_ID" DataSourceID="edsGeographicCodes"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Geographic Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Geographic Code" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkGeographicCodes" runat="server" Text="Add Geographic Code"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter GeographicCodescolumn"
                                    UniqueName="EditGeographicCodes" InsertText="Save" >
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="GEO_CODE" FilterControlAltText="Filter GEO_CODE column"
                                    HeaderText="Geo Code" SortExpression="GEO_CODE" UniqueName="GEO_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbGeoCode" runat="server" MaxLength="2" TabIndex="1" Text='<%# Bind("GEO_CODE") %>'
                                            Width="80%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandGeoCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvGeoCode" runat="server" ControlToValidate="rtbGeoCode"
                                            Display="Dynamic" ErrorMessage="Please enter Geo Code" ForeColor="Red" ValidationGroup="vgGeographicCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGeoCode" runat="server" Text='<%# Eval("GEO_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="15%" Font-Bold="True" />
                                    <ItemStyle Width="15%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="True"
                                    CurrentFilterFunction="StartsWith" DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="256" TabIndex="2"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" TextMode="MultiLine"
                                            Width="90%">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgGeographicCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50%" Font-Bold="true" />
                                    <ItemStyle Width="50%" HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteGeographicCodes"
                                    ConfirmTextFormatString="Are you sure you want to delete the Geographic Code -{0}?"
                                    ConfirmTextFields="GEO_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsGeographicCodes" runat="server" DefaultContainerName="EntitiesPayrollDetail"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="GEOGRAPHIC_CODES" OrderBy="it.GEO_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
