<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BankSignatures.aspx.vb"
    Inherits="BankSignatures" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmBankSignatures" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmBankSignatures" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpBankSignatrues" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramBankSignatrues" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBankSignatures">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBankSignatures" LoadingPanelID="ralpBankSignatrues" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbBankSignatures" runat="server">
            <script language="javascript" type="text/javascript">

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

                function rgBankSignatures_OnGridCreated(sender, args) {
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
                    if ($find("<%= rgBankSignatures.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgBankSignatures.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgBankSignatures_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgSignature")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBankSignatures" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgBankSignatures" runat="server" DataSourceID="edsBankSignatures"
                        GridLines="None" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                        <ValidationSettings ValidationGroup="vgSignature" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgBankSignatures_OnGridCreated" OnCommand="rgBankSignatures_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="SIG_ID"
                            DataSourceID="edsBankSignatures" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Bank Signature" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBnkSign" runat="server" Text="Add Bank Signature" CommandName="InitInsert"
                                                SkinID="NoBold"></asp:LinkButton>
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="Name" SortExpression="NAME" UniqueName="NAME" FilterControlWidth="80%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' MaxLength="30"
                                            TabIndex="1" Width="90%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            ErrorMessage="Please enter Name" ForeColor="Red" ValidationGroup="vgSignature"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblName" runat="server" Text='<%# Eval("NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FILE_NAME" FilterControlAltText="Filter FILE_NAME column"
                                    HeaderText="File Name" SortExpression="FILE_NAME" UniqueName="FILE_NAME" FilterControlWidth="85%"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbFileName" runat="server" Text='<%# Bind("FILE_NAME") %>'
                                            TabIndex="2" Width="95%" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblFileImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvFileName" runat="server" ControlToValidate="rtbFileName"
                                            ErrorMessage="Please enter File Name" ForeColor="Red" ValidationGroup="vgSignature"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFileName" runat="server" Text='<%# Eval("FILE_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="NAME" ConfirmTextFormatString="Are you sure you want to delete the Bank signature - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsBankSignatures" runat="server" DefaultContainerName="AdmClaimsEntities"
                        EnableDelete="True" EnableFlattening="False" OrderBy="it.NAME" EnableInsert="True"
                        EnableUpdate="True" EntitySetName="SIGNATURES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
