<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReviewRating.aspx.vb" Inherits="Admin_ReviewRating" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmReviewRatings" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmReviewRatings" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpReviewRatings" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramReviewRatings" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgReviewRatings">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgReviewRatings" LoadingPanelID="ralpReviewRatings" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbReviewRatings" runat="server">
            <script type="text/javascript">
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rgReviewRatings_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 135;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgReviewRatings").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgReviewRatings").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgReviewRatings_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("ValReviewRatings")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
                window.onresize = function () {
                    rgReviewRatings_OnGridCreated($find("<%= rgReviewRatings.ClientID%>"), ' ');
                }
                         
            </script>
        </telerik:RadScriptBlock>
        <table id="tdlReviewRatings" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReviewRatings" runat="server" AllowFilteringByColumn="False"
                        AutoGenerateColumns="false" DataSourceID="edsReviewRatings" GroupPanelPosition="Top"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" Width="900px" AllowAutomaticUpdates="True"
                        AllowSorting="True">
                        <ValidationSettings ValidationGroup="ValReviewRatings" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgReviewRatings_OnGridCreated" OnCommand="rgReviewRatings_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView AllowMultiColumnSorting="true" AutoGenerateColumns="False" EditMode="InPlace"
                            CommandItemDisplay="Top" DataKeyNames="REV_RATING_ID" DataSourceID="edsReviewRatings">
                            <CommandItemSettings AddNewRecordText="Add Review Rating" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkReviewRatings" runat="server" Text="Add Review Rating" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditReviewRatings">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="REV_RATING_CODE" FilterControlAltText="Filter REV_RATING_CODE column"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                                    HeaderText="Review Rating" SortExpression="REV_RATING_CODE" UniqueName="REV_RATING_CODE">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbReviewRatings" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("REV_RATING_CODE") %>' Width="70%" TabIndex="1" MaxLength="10"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandRevRatingCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvRevRatingCode" runat="server" ControlToValidate="rtbReviewRatings"
                                            Display="Dynamic" ErrorMessage="Please enter Review Rating" ForeColor="Red" ValidationGroup="ValReviewRatings"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="labReviewRatings" runat="server" Text='<%# Eval("REV_RATING_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="170px" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AllowSorting="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="80%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' Width="90%" TabIndex="2" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblManDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValReviewRatings"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Review Rating - {0}?"
                                    ConfirmTextFields="REV_RATING_CODE" FilterControlAltText="Filter delete ReviewRatingscolumn"
                                    UniqueName="DeleteReviewRatings">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsReviewRatings" runat="server" EnableUpdate="true" EnableDelete="true"
                        EnableInsert="true" DefaultContainerName="AdminPayrollHREntities" EnableFlattening="False"
                        OrderBy="it.REV_RATING_CODE" EntitySetName="REVIEW_RATINGS">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
