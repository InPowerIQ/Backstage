<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PreCertReasonCodes.aspx.vb"
    Inherits="Admin_PreCertContactTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPreReasonCodes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPreReasonCodes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPreReasonCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="rampPreReasonCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPreReasonCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPreReasonCodes" LoadingPanelID="ralpPreReasonCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPreReasonCode" runat="server">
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

                function rgPreReasonCodes_OnGridCreated(sender, args) {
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
                    if ($find("rgPreReasonCodes").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPreReasonCodes").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgPreReasonCodes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valPreReasonCodes")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }          
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPreReasonCodes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPreReasonCodes" runat="server" AllowAutomaticDeletes="True"
                        AllowSorting="true" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                        DataSourceID="edsPreReasonCodes" AllowFilteringByColumn="false" GridLines="None"
                        Width="80%">
                        <ValidationSettings ValidationGroup="valPreReasonCodes"></ValidationSettings>
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" />
                            <ClientEvents OnGridCreated="rgPreReasonCodes_OnGridCreated" OnCommand="rgPreReasonCodes_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" CommandItemDisplay="Top"
                            DataKeyNames="PRE_REA_ID" EditMode="InPlace">
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="ibAddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Reason Code" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddPreReasCode" runat="server" Text="Add Reason Code" CommandName="InitInsert"
                                                ToolTip="Add Reason Code" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                CommandName="ShowFilter">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="editPreReasonCodes">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PRE_REA_CODE" FilterControlAltText="Filter PRE_REA_CODE column"
                                    HeaderText="Reason Code" SortExpression="PRE_REA_CODE" UniqueName="PRE_REA_CODE"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbPreReaCode" runat="server" Text='<%# Bind("PRE_REA_CODE") %>'
                                            TabIndex="1" Width="80%" MaxLength="10" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvPreReaCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPreReaCode" runat="server" ControlToValidate="rtbPreReaCode"
                                            Display="Dynamic" ErrorMessage="Please enter Reason Code" ForeColor="Red" ValidationGroup="valPreReasonCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblPreReaCode" runat="server" Text='<%# Eval("PRE_REA_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlWidth="50%" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" Width="70%" MaxLength="60" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valPreReasonCodes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="deletePreReasonCodes"
                                    ConfirmTextFormatString="Are you sure you want to delete the Reason Code - {0}?"
                                    ConfirmTextFields="PRE_REA_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPreReasonCodes" runat="server" ConnectionString="name=AdmClaimsEntities"
                        DefaultContainerName="AdmClaimsEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PRE_REASON_CODES" OrderBy="it.PRE_REA_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
