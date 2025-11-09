<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RevenueCodes.aspx.vb" Inherits="Admin_RevenueCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRevenueCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmRenvCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpRevCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampRenvCode" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgRevnCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgRevnCodes" LoadingPanelID="ralpRevCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbRevCodes" runat="server">
            <script language="javascript" type="text/javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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

                function rgRevnCodes_OnGridCreated(sender, args) {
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
                    if ($find("rgRevnCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgRevnCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgRevnCodes_OnGridCreated($find("<%= rgRevnCodes.ClientID%>"), ' ');
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tb1RenveCodes" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRevnCodes" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowFilteringByColumn="false" AllowSorting="True"
                        CellSpacing="0" DataSourceID="edsRevenueCodes" GridLines="None" Width="800px">
                        <ValidationSettings ValidationGroup="vgRnvCde" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgRevnCodes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="True" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="REV_COD_ID" DataSourceID="edsRevenueCodes" EditMode="InPlace">
                            <CommandItemSettings AddNewRecordText="Add Revenue Code" />
                            <CommandItemTemplate>
                                <table id="tblCommandtemplate" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Revenue Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Revenue Code" ForeColor="White"
                                                CommandName="InitInsert"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="RevenueCodesEdit"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" Width="60px" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="REV_CODE" FilterControlAltText="Filter REV_CODE column"
                                    HeaderText="Code" SortExpression="REV_CODE" UniqueName="REV_CODE" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRenvCodes" runat="server" Text='<%# Bind("REV_CODE") %>'
                                            Width="75%" MaxLength="10" Style="text-transform: uppercase" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvRvCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvRnvCodes" runat="server" ControlToValidate="rtbRenvCodes"
                                            ForeColor="Red" ValidationGroup="vgRnvCde" ErrorMessage="Please enter Code" Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRenvCde" runat="server" Text='<%# Eval("REV_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="120px" VerticalAlign="Top" />
                                    <ItemStyle VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="85%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRenvDesc" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="98%" MaxLength="60" Style="text-transform: uppercase" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvRvDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvRnvDesc" runat="server" ControlToValidate="rtbRenvDesc"
                                            ForeColor="Red" ValidationGroup="vgRnvCde" ErrorMessage="Please enter Description"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblRenvDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="500px" />
                                    <ItemStyle VerticalAlign="Top" Wrap="false" Width="500px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter column column"
                                    UniqueName="RevenueCodesDelete" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete this Revenue Code - {0}?"
                                    ConfirmTextFields="REV_CODE">
                                    <HeaderStyle HorizontalAlign="Center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsRevenueCodes" runat="server" DefaultContainerName="AdmClaimCodeEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="REVENUE_CODES" OrderBy="it.REV_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
