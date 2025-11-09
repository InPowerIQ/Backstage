<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimErrorCodes.aspx.vb"
    Inherits="PM_ClaimErrorCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimErrCode" runat="server">
    <telerik:RadScriptManager ID="rsmClaimErrorCode" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimErrCode" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramErrorCode" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblClaimErrCode">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClaimErrCode" LoadingPanelID="ralpClaimErrCode" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rcbErrCode" runat="server">
            <script type="text/javascript" language="javascript">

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


                function pageLoad() {

                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }


                function GridCreated(sender, args) {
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

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (browserWinHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (browserWinHeight - 180) + "px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    GridCreated($find("<%= rgClaimErrCode.ClientID %>"), '');
                }

                function Notes_Blur(sender, args) {
                    var rtbNotes = sender;
                    rtbNotes.set_value(rtbNotes.get_value().replace(/\< /g, '<'));
                    rtbNotes.set_value(rtbNotes.get_value().replace(/\</g, '< '));
                }

                function rgClaimErrCode_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbClaimErrorCode.click();
                    }
                }

                function rgClaimErrCode_OnCommand(sender, args) {
                    if (args.get_commandName() == "Delete") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        var errorCode = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ERROR_CODE");
                        if (!confirm("Are you sure you want to delete this Claim Error Code - " + errorCode + " ?"))
                            args.set_cancel(true);
                    }

                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("vgClaimError")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }

                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblClaimErrCode" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadButton ID="rbClaimErrorCode" runat="server" Text="Get Claim Error Code (F8)">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgClaimErrCode" runat="server" DataSourceID="EDSClaimErrCodes"
                        AllowAutomaticDeletes="True" Width="100%" AllowFilteringByColumn="false" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" AllowSorting="True" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        OnKeyDown="rgClaimErrCode_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="vgClaimError" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgClaimErrCode_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="EDSClaimErrCodes" AutoGenerateColumns="False" DataKeyNames="AMD_ERR_CODE_ID"
                            ClientDataKeyNames="ERROR_CODE" AllowMultiColumnSorting="true" EditMode="InPlace"
                            CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add Claim Error Code" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkClaimErrorCodes" runat="server" Text="Add Claim Error Code"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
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
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="ErrorCodeEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ERROR_CODE" AutoPostBackOnFilter="false" HeaderText="Error Code"
                                    SortExpression="ERROR_CODE" UniqueName="ERROR_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbErrorCode" runat="server" Text='<%# Bind("ERROR_CODE") %>'
                                            Width="80%" ClientEvents-OnBlur="Notes_Blur" TabIndex="1" MaxLength="20">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvErrorCode" runat="server" ControlToValidate="rtbErrorCode"
                                            Display="Dynamic" ErrorMessage="Please enter Error Code" ForeColor="Red" ValidationGroup="vgClaimError"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblErrorCode" runat="server" Text='<%# Eval("ERROR_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="15%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="15%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%" HeaderText="Description"
                                    SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnBlur="Notes_Blur" Width="80%" MaxLength="60" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblReqDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvErrDesc" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgClaimError"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_RESOLUTION" FilterControlAltText="Filter CLIENT_RESOLUTION column"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%" HeaderText="Client Resolution"
                                    SortExpression="CLIENT_RESOLUTION" UniqueName="CLIENT_RESOLUTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbClientResolution" runat="server" Text='<%# Bind("CLIENT_RESOLUTION") %>'
                                            ClientEvents-OnBlur="Notes_Blur" TabIndex="3" Width="90%" TextMode="MultiLine">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblReqClientDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvClientErrDesc" runat="server" ControlToValidate="rtbClientResolution"
                                            Display="Dynamic" ErrorMessage="Please enter Client Resolution" ForeColor="Red"
                                            ValidationGroup="vgClaimError"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblClientResolution" runat="server" Text='<%# Eval("CLIENT_RESOLUTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="RESOLUTION" FilterControlAltText="Filter RESOLUTION column"
                                    AutoPostBackOnFilter="false" FilterControlWidth="70%" HeaderText="Internal Resolution"
                                    SortExpression="RESOLUTION" UniqueName="RESOLUTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbInternalRes" runat="server" Text='<%# Bind("RESOLUTION") %>'
                                            ClientEvents-OnBlur="Notes_Blur" TabIndex="4" Width="90%" TextMode="MultiLine">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblReqInternalDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvErrInternalDesc" runat="server" ControlToValidate="rtbInternalRes"
                                            Display="Dynamic" ErrorMessage="Please enter Internal Resolution" ForeColor="Red"
                                            ValidationGroup="vgClaimError"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblInternalRes" runat="server" Text='<%# Eval("RESOLUTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    UniqueName="ClaimErrDeleteCmndColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:Label ID="lblClaimError" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="EDSClaimErrCodes" runat="server" ConnectionString="name=PMAdminEntities"
            DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
            OrderBy="it.ERROR_CODE ASC" EnableInsert="True" EnableUpdate="True" EntitySetName="AMD_ERROR_CODES">
        </asp:EntityDataSource>
       </div>
    </form>
</body>
</html>
