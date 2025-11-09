<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SelfPayReasons.aspx.vb"
    Inherits="PM_SelfPayReasons" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmSelfPayReasons" runat="server">
        <telerik:RadScriptManager ID="rsmSelfPayReasons" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSelfPayReasons" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSelfPayReasons" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgSelfpayReasons">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgSelfpayReasons" LoadingPanelID="ralpSelfPayReasons" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSelfPayReasons" runat="server">
            <script type="text/javascript">                
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function rgSelfPayReasons_OnGridCreated(sender, args) {
                    var BrowserWinHeight;
                    if (typeof (window.innerWidth) == 'number') {
                        //Non-IE                  
                        BrowserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        BrowserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        BrowserWinHeight = document.body.clientHeight;
                    }
                    var provdecidedHt = BrowserWinHeight - 200;
                    var scrollArea = $find("<%= rgSelfPayReasons.ClientID %>").GridDataDiv;
                    var dataHeight = $find("<%= rgSelfPayReasons.ClientID %>").get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt < 50)
                        provdecidedHt = 50;
                    if (scrollArea != null) {

                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 0 + "px";
                            $find("<%= rgSelfPayReasons.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgSelfPayReasons.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgSelfPayReasons.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgSelfPayReasons.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }
            function rgSelfPayReasons_OnCommand(sender, args) {

                if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                    if (!Page_ClientValidate("vgSelfPayReasons")) {
                        args.set_cancel(true);
                    }
                }
                if (args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }
            }
            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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
            <table id="tbSelfPayreaasons" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <telerik:RadGrid ID="rgSelfpayReasons" runat="server" AllowPaging="true"
                            AutoGenerateColumns="false" GroupPanelPosition="Top" AllowFilteringByColumn="false"
                            Width="750px" AllowSorting="true" DataSourceID="sdsSelfPayReasons" PagerStyle-AlwaysVisible="true">
                            <GroupingSettings CaseSensitive="false" />
                            <ValidationSettings ValidationGroup="vgSelfPayReasons" CommandsToValidate="PerformInsert,Update" EnableValidation="true" />
                            <ClientSettings Selecting-AllowRowSelect="true" AllowKeyboardNavigation="false">
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                <ClientEvents OnGridCreated="rgSelfPayReasons_OnGridCreated" OnCommand="rgSelfPayReasons_OnCommand" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true"
                                TableLayout="Fixed" DataKeyNames="selfpay_rea_id">
                                <NoRecordsTemplate>
                                    <center>
                                        No reasons to display
                                    </center>
                                </NoRecordsTemplate>
                                <CommandItemTemplate>
                                    <table width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="ibSelfPayReasons" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Self Pay Reasons" CommandName="InitInsert" />
                                            </td>
                                            <td style="white-space: nowrap">
                                                <asp:LinkButton ID="lbSelfPayReason" runat="server" Text="Add Self Pay Reasons" SkinID="NoBold"
                                                    ToolTip="Add Self Pay Reason" CommandName="InitInsert"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkSelfPayReasonsClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkSelfPayReasonsShowHideFilter" runat="server" Text="Show Filter"
                                                    CommandName="ShowFilter" Visible="true">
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
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditCommandColumn"
                                        Visible="false">
                                        <ItemStyle Width="25px" HorizontalAlign="Center" />
                                        <HeaderStyle Width="25px" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn AutoPostBackOnFilter="true" HeaderText="Code" CurrentFilterFunction="StartsWith" SortExpression="REASON_CODE" DataField="reason_code">
                                        <ItemTemplate>
                                            <asp:Label ID="lblSelfPayReasonscode" SkinID="NoBold" runat="server" Text='<%# Eval("reason_code") %>' Font-Bold="false"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbSelfPayReasonsCode" runat="server" Text='<%# Bind("reason_code") %>' TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="120px" MaxLength="20" Style="text-transform: uppercase" />
                                            <asp:Label ID="lblselfPayreasonscode" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvSelfPayReasonscode" runat="server" ControlToValidate="rtbSelfPayReasonsCode"
                                                ValidationGroup="vgSelfPayReasons" Display="Dynamic" ErrorMessage="Please enter code"
                                                ForeColor="Red" />
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="55px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="55px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn AutoPostBackOnFilter="true" FilterControlWidth="80%" DataField="reason"
                                        HeaderText="Self Pay Reasons" CurrentFilterFunction="StartsWith" SortExpression="reason">
                                        <ItemTemplate>
                                            <asp:Label ID="lblSelfPayReasons" SkinID="NoBold" runat="server" Text='<%# Eval("reason") %>' Font-Bold="false"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <telerik:RadTextBox ID="rtbSelfPayReasons" runat="server" Text='<%# Bind("reason") %>' TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" Width="380px" MaxLength="125" />
                                            <asp:Label ID="lblselfPayreasons" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                            <asp:RequiredFieldValidator ID="rfvSelfPayReasons" runat="server" ControlToValidate="rtbSelfPayReasons"
                                                ValidationGroup="vgSelfPayReasons" Display="Dynamic" ErrorMessage="Please enter reason"
                                                ForeColor="Red" />
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                        ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="REASON_CODE">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10px" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                        <asp:SqlDataSource ID="sdsSelfPayReasons"
                            ProviderName="System.Data.OracleClient" runat="server"
                            SelectCommand=" SELECT
                                                srs.selfpay_rea_id
                                                , srs.reason_code
                                                , srs.reason
                                            FROM
                                                selfpay_reasons srs 
                                            ORDER BY
                                                srs.reason_code "></asp:SqlDataSource>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
