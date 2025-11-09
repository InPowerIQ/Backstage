<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimAuditCodes.aspx.vb"
    Inherits="Admin_ClaimAuditCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClmAdtCode" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmClmAdtCode" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClmAdtCode" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClmAdtCode" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblClmAdtCode">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClmAdtCode" LoadingPanelID="ralpClmAdtCode" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimAuditCode" runat="server">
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

                function rgClaimAdtCodes_OnGridCreated(sender, args) {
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
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgClaimAdtCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgClaimAdtCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgClaimAdtCodes_OnGridCreated($find("<%= rgClaimAdtCodes.ClientID%>"), ' ');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblClmAdtCode" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgClaimAdtCodes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" CellSpacing="0" DataSourceID="edsClaimAdtCodes"
                        GridLines="None" Width="70%" AllowFilteringByColumn="false" AllowSorting="True">
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgClaimAdtCodes_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="vgClmCode" />
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLM_ADT_COD_ID"
                            DataSourceID="edsClaimAdtCodes" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Claim Audit Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkAddClmAuditCode" runat="server" Text="Add Claim Audit Code"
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
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" Wrap="False" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="CLM_ADT_CODE" FilterControlAltText="Filter CLM_ADT_CODE column"
                                    HeaderText="Claim Audit Code" SortExpression="CLM_ADT_CODE" UniqueName="CLM_ADT_CODE"
                                    FilterControlWidth="50%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbClmCode" runat="server" Text='<%# Bind("CLM_ADT_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="1" Width="70%" MaxLength="10"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblCodeImportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvClmCode" runat="server" ControlToValidate="rtbClmCode"
                                            ErrorMessage="Please enter Code" ForeColor="Red" ValidationGroup="vgClmCode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblClmCode" runat="server" Text='<%# Eval("CLM_ADT_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="88%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="2" Width="95%" MaxLength="60"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescimportant" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgClmCode"
                                            Display="Dynamic"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="60%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandcolumn column"
                                    UniqueName="DeleteCommandcolumn" ConfirmTextFields="CLM_ADT_CODE" ConfirmTextFormatString="Are you sure you want to delete this Claim Audit Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsClaimAdtCodes" runat="server" DefaultContainerName="AdmClaimsEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CLAIM_AUDIT_CODES" OrderBy="it.CLM_ADT_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
