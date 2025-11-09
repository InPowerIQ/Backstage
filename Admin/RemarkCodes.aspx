<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RemarkCodes.aspx.vb" Inherits="Admin_RemarkCodes" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmRemarkCodes" runat="server">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpRemarkCodes" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadAjaxManager ID="ramRemarkCodes" runat="server">
                <AjaxSettings>
                    <telerik:AjaxSetting AjaxControlID="rgRemarkCodes">
                        <UpdatedControls>
                            <telerik:AjaxUpdatedControl ControlID="rgRemarkCodes" LoadingPanelID="ralpRemarkCodes" />
                        </UpdatedControls>
                    </telerik:AjaxSetting>
                </AjaxSettings>
            </telerik:RadAjaxManager>
            <telerik:RadScriptBlock ID="rsbRemarkCodes" runat="server">
                <script lang="javascript" type="text/javascript">

                    function pageLoad() {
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

                    function rgRemarkCodes_OnGridCreated(sender, args) {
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
                        var otherCtrlHt = 155;
                        var decideHt = browserWinHeight - otherCtrlHt;
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (decideHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHt + "px";
                        }
                        if ($find("rgRemarkCodes").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgRemarkCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }

                    function rgRemarkCodes_OnCommand(sender, args) {
                        if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                            if (!Page_ClientValidate("vgRemarkCodes")) {
                                args.set_cancel(true);
                            }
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
            <table width="100%" style="table-layout: fixed" runat="server">
                <tr>
                    <td>
                        <table id="tblRemarkCodes" runat="server" width="70%">
                            <tr>
                                <td>
                                    <telerik:RadGrid ID="rgRemarkCodes" runat="server" DataSourceID="sdsRemarkCodes"
                                        CellSpacing="0" Width="70%" AllowAutomaticInserts="false" AllowAutomaticUpdates="false"
                                        AllowAutomaticDeletes="false" AllowFilteringByColumn="false" AllowSorting="true">
                                        <ValidationSettings ValidationGroup="vgRemarkCodes" EnableValidation="true" />
                                        <GroupingSettings CaseSensitive="false" />
                                        <ClientSettings>
                                            <ClientEvents OnGridCreated="rgRemarkCodes_OnGridCreated" OnCommand="rgRemarkCodes_OnCommand" />
                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="25px" />
                                            <Selecting AllowRowSelect="true" />
                                        </ClientSettings>
                                        <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="false" EditMode="InPlace" DataKeyNames="cig_rem_cod_id" AllowMultiColumnSorting="true">
                                            <NoRecordsTemplate>
                                                <div style="text-align: left">
                                                    No record to display
                                                </div>
                                            </NoRecordsTemplate>
                                            <CommandItemSettings AddNewRecordText="Add Remark Codes" />
                                            <CommandItemTemplate>
                                                <table id="tblRemarkCodesCmd" runat="server" width="100%">
                                                    <tr>
                                                        <td style="width: 20px;">
                                                            <asp:ImageButton ID="AddNewRecordButton" Text="Add Remark Codes" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                CommandName="InitInsert" ToolTip="Add Remark Code" />
                                                        </td>
                                                        <td style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkAddReamrkCodes" runat="server" Text="Add Remark Code"
                                                                CommandName="InitInsert" SkinID="NoBold" ToolTip="Add Remark Code"></asp:LinkButton>
                                                        </td>
                                                        <td runat="server" align="right" width="70px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td runat="server" align="right" width="63px" style="white-space: nowrap">
                                                            <asp:LinkButton ID="lnkShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td runat="server" align="right" style="white-space: nowrap;" width="20px">
                                                            <asp:ImageButton ID="ïmgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </CommandItemTemplate>
                                            <Columns>
                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save" CancelText="Cancel" UniqueName="EditCommandColumn">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                </telerik:GridEditCommandColumn>
                                                <telerik:GridTemplateColumn HeaderText="Code" DataField="remark_code" UniqueName="REMARK_CODE" SortExpression="REMARK_CODE"
                                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" FilterControlAltText="Filter REMARK_CODE column" CurrentFilterFunction="StartsWith">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblCode" Text='<%#Bind("remark_code") %>' runat="server" SkinID="NoBold" Width="20%"></asp:Label>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbCode" Text='<%#Bind("remark_code") %>' runat="server" ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="80" Style="text-transform: uppercase" Width="90%" TabIndex="1" onkeydown="PreventBackSpaceTemp(this, event);" AutoPostBack="false">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvCode" runat="server" ControlToValidate="rtbCode" ErrorMessage="Please enter Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRemarkCodes">
                                                        </asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="10%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridTemplateColumn HeaderText="Payer EOB Message" DataField="payer_eob_message" UniqueName="PAYER_EOB_MESSAGE" CurrentFilterFunction="StartsWith" SortExpression="PAYER_EOB_MESSAGE" FilterControlWidth="95%" AutoPostBackOnFilter="true" FilterControlAltText="Filter PAYER_EOB_MESSAGE column">
                                                    <ItemTemplate>
                                                        <asp:Label ID="lblDescription" Text='<%#Bind("payer_eob_message") %>' runat="server" SkinID="NoBold" Width="150px">
                                                        </asp:Label>
                                                    </ItemTemplate>
                                                    <EditItemTemplate>
                                                        <telerik:RadTextBox ID="rtbDescription" Text='<%#Bind("payer_eob_message") %>' AutoPostBack="false" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase" runat="server" MaxLength="80" Width="100%" TabIndex="2" onkeydown="PreventBackSpaceTemp(this, event);"></telerik:RadTextBox>
                                                        <asp:Label ID="lblDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvDesc" runat="server" ControlToValidate="rtbDescription"
                                                            ErrorMessage="Please enter Description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgRemarkCodes"></asp:RequiredFieldValidator>
                                                    </EditItemTemplate>
                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                        Width="40%" />
                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="50%" />
                                                </telerik:GridTemplateColumn>
                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn" ConfirmText="Are you sure you want to delete this code - {0}?">
                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="5%" />
                                                </telerik:GridButtonColumn>
                                            </Columns>
                                        </MasterTableView>
                                    </telerik:RadGrid>
                                    <asp:SqlDataSource ID="sdsRemarkCodes" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
                                                        cig_rem_cod_id
                                                        , remark_code
                                                        , payer_eob_message
                                                      FROM
                                                        CIGNA_REMARK_CODES
                                                      ORDER BY
                                                        REMARK_CODE"></asp:SqlDataSource>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
