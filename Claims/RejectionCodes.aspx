<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RejectionCodes.aspx.vb"
    Inherits="Claims_RejectionCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRejectionCodes" runat="server">
    <telerik:RadScriptManager ID="rsmRejectionCodes" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpRejectionCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramRejectionCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblRejectionCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblRejectionCodes" LoadingPanelID="ralpRejectionCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbRejectionCodes" runat="server">
            <script type="text/javascript" language="javascript">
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
                function rgRejectionCodes_OnGridCreated(sender, args) {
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
                        scrollArea.style.height = (browserWinHeight - 190) + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgRejectionCodes_OnGridCreated($find("<%= rgRejectionCodes.ClientID %>"), '');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfRowSelect.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblRejectionCodes" runat="server" width="80%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgRejectionCodes" runat="server" DataSourceID="edsRejectionCodes"
                        GroupPanelPosition="Top" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                        AllowAutomaticUpdates="True" ResolvedRenderMode="Classic" GridLines="None"
                        AllowSorting="true" AllowFilteringByColumn="false">
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <ClientEvents OnGridCreated="rgRejectionCodes_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsRejectionCodes" EditMode="InPlace"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" DataKeyNames="ATT_REJ_ID">
                            <CommandItemSettings AddNewRecordText="Add Rejection Reason" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblCmdRejectionReason" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkRejection" runat="server" Text="Add Rejection Reason" CommandName="InitInsert"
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
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="RejectionCodeEditColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ATT_REJ_CODE" FilterControlAltText="Filter ATT_REJ_CODE column"
                                    HeaderText="Code" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="70%" SortExpression="ATT_REJ_CODE" UniqueName="ATT_REJ_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbRejectionCode" runat="server" Width="80%" MaxLength="10"
                                            Text='<%# Bind("ATT_REJ_CODE") %>' TabIndex="1" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManCode" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvRejectionCode" runat="server" ControlToValidate="rtbRejectionCode"
                                            Display="Dynamic" ErrorMessage="Please enter Rejection Code" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDisplayCode" runat="server" SkinID="NoBold" Text='<%# Eval("ATT_REJ_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true" HeaderText="Description"
                                    CurrentFilterFunction="StartsWith" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="90%" MaxLength="60"
                                            Text='<%# Bind("DESCRIPTION") %>' TabIndex="2" Style="text-transform: uppercase"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="RejectionDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete the Rejection code- {0}?"
                                    ConfirmTextFields="ATT_REJ_CODE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsRejectionCodes" runat="server" ConnectionString="name=ClaimsImageEntities"
                        DefaultContainerName="ClaimsImageEntities" EnableDelete="True" EnableFlattening="False"
                        OrderBy="it.ATT_REJ_CODE" EnableInsert="True" EnableUpdate="True" EntitySetName="ATTACHMENT_REJECTION_CODES">
                    </asp:EntityDataSource>
                      <asp:HiddenField ID="hfRowSelect" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
