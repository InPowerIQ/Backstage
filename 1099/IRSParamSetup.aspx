<%@ Page Language="VB" AutoEventWireup="false" CodeFile="IRSParamSetup.aspx.vb" Inherits="_1099_IRSParamSetup" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style>
        .AlignRight
        {
            text-align: right;
        }
    </style>
</head>
<body>
    <form id="frmIRSParamSetup" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmIRSParamSetup" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpIRSParamSetup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampIRSParamSetup" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgIRSParamSetup">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgIRSParamSetup" LoadingPanelID="ralpIRSParamSetup" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbIRSParamSetup" runat="server">
            <script language="javascript" type="text/javascript">
                function pageLoad(sender, args) {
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

                function rgIRSParamSetup_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }
                    var otherCtrlHt = 200;
                    var decideHeight = (browserWinHeight - otherCtrlHt) * 1.1;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 0 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblIRSParamSetup" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgIRSParamSetup" runat="server" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowAutomaticDeletes="True" AllowSorting="True"
                        DataSourceID="edsIRSParamSetup" Width="600px" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="vgIRSParamSetup" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgIRSParamSetup_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" EditMode="InPlace"
                            DataSourceID="edsIRSParamSetup" AllowMultiColumnSorting="true" DataKeyNames="IRS_PRM_ID">
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add IRS Parameter"/>
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add IRS Parameter"
                                                SkinID="NoBold" ToolTip ="Add IRS Parameter"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="IRSParamEdit"
                                    InsertText="Save" UpdateText="Update">
                                    <HeaderStyle Width="40px" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" Width="40px" Wrap="false" VerticalAlign="Top" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="IRS_YEAR" FilterControlAltText="Filter IRS_YEAR column"
                                    HeaderText="Year" SortExpression="IRS_YEAR" UniqueName="IRS_YEAR" FilterControlWidth="70%"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbYear" runat="server" Width="60px" TabIndex="1"
                                            DataType="Double" CssClass="AlignRight" MaxLength="4" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            DbValue='<%# Bind("IRS_YEAR") %>' NumberFormat-DecimalDigits="0">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvYear" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvYear" runat="server" ControlToValidate="rntbYear"
                                            ErrorMessage="Please enter <br/>Year" ForeColor="Red" ValidationGroup="vgIRSParamSetup"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblyear" runat="server" Text='<%# Eval("IRS_YEAR") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="60px" />
                                    <ItemStyle Wrap="false" Width="60px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT_CAP_1099" FilterControlAltText="Filter AMOUNT_CAP_1099 column"
                                    HeaderText="1099 Limit" SortExpression="AMOUNT_CAP_1099" UniqueName="AMOUNT_CAP_1099"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAmtCap1099" runat="server" Width="100px" TabIndex="2"
                                            DataType="Double" CssClass="AlignRight" MaxLength="13" DbValue='<%# Bind("AMOUNT_CAP_1099") %>'
                                            ValidationGroup="vgIRSParamSetup" NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvAmtCap1099" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAmtCap1099" runat="server" ControlToValidate="rntbAmtCap1099"
                                            ErrorMessage="Please enter 1099 Limit" ForeColor="Red" ValidationGroup="vgIRSParamSetup"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmtCap1099" runat="server" Text='<%# Eval("AMOUNT_CAP_1099","{0:N}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="90px" />
                                    <ItemStyle Wrap="false" Width="90px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AMOUNT_CAP_W2" FilterControlAltText="Filter AMOUNT_CAP_W2 column"
                                    HeaderText="W2 Limit" SortExpression="AMOUNT_CAP_W2" UniqueName="AMOUNT_CAP_W2"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadNumericTextBox ID="rntbAmtCapW2" runat="server" Width="100px" TabIndex="3"
                                            DataType="Double" CssClass="AlignRight" MaxLength="13" DbValue='<%# Bind("AMOUNT_CAP_W2") %>'
                                            ValidationGroup="vgIRSParamSetup" NumberFormat-DecimalDigits="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadNumericTextBox>
                                        <asp:Label ID="lblrfvAmtCapW2" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAmtCapW2" runat="server" ControlToValidate="rntbAmtCapW2"
                                            ErrorMessage="Please enter W2 Limit" ForeColor="Red" ValidationGroup="vgIRSParamSetup"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAmountCapW2" runat="server" Text='<%# Eval("AMOUNT_CAP_W2","{0:N}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" Width="90px" />
                                    <ItemStyle Wrap="false" Width="90px" HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="IRSParamDeletecolumn" ConfirmTextFields="IRS_YEAR" ConfirmTextFormatString="Are you sure you want to delete this Year - {0}?">
                                    <HeaderStyle Width="30px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" Width="30px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsIRSParamSetup" runat="server" DefaultContainerName="IRSSetupEntities"
                        EnableDelete="true" EnableInsert="true" EnableUpdate="true" EnableFlattening="false"
                        EntitySetName="IRS_PARAMETERS" OrderBy ="it.IRS_YEAR desc">
                        <InsertParameters>
                            <asp:Parameter Name="USER_CAN_UPDATE" DbType="String" DefaultValue="Y"></asp:Parameter>
                        </InsertParameters>                     
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
