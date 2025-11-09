<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EEOCJobCategories.aspx.vb"
    Inherits="Admin_EEOCJobCategories" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmEEOCJobCategories" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmEEOCJobCategories" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpEEOCJobCategories" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramEEOCJobCategories" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgEEOCJobCategories">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgEEOCJobCategories" LoadingPanelID="ralpEEOCJobCategories" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbEEOCJobCategories" runat="server">
            <script type="text/javascript">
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
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                function rgEEOCJobCategories_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 175;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgEEOCJobCategories").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgEEOCJobCategories").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgEEOCJobCategories_OnGridCreated($find("<%= rgEEOCJobCategories.ClientID%>"), ' ');
                }
              
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblEEOCJobCategories" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgEEOCJobCategories" runat="server" DataSourceID="edsEEOCJobCategories"
                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="False"
                        AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowAutomaticDeletes="true"
                        AllowSorting="true" Width="70%">
                        <ValidationSettings ValidationGroup="ValEEOCJobCode" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgEEOCJobCategories_OnGridCreated" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                        </ClientSettings>
                        <MasterTableView AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                            AutoGenerateColumns="False" DataKeyNames="EEOC_JOB_CAT_ID" EditMode="InPlace"
                            AllowMultiColumnSorting="true" DataSourceID="edsEEOCJobCategories" CommandItemDisplay="Top">
                            <CommandItemSettings AddNewRecordText="Add EEOC Job Categories" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add EEOC Job Category" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkEeocJobCatid" runat="server" Text="Add  EEOC Job Category"
                                                ToolTip="Add EEOC Job Category" CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="90%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEEOCJobCategories">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="EEOC_JOB_CODE" FilterControlAltText="Filter EEOC_JOB_CODE column"
                                    AllowFiltering="true" HeaderText="EEOC Job Code" SortExpression="EEOC_JOB_CODE"
                                    UniqueName="EEOC_JOB_CODE" FilterControlWidth="50%" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbEEOCJobCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("EEOC_JOB_CODE") %>' TabIndex="1" Width="80%" MaxLength="10" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandEEOCJobCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvEEOCJobCode" runat="server" ControlToValidate="rtbEEOCJobCode"
                                            Display="Dynamic" ErrorMessage="Please enter EEOC Job Code" ForeColor="Red" ValidationGroup="ValEEOCJobCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblEEOC_JOB_CODE" runat="server" Text='<%# Eval("EEOC_JOB_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="40%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AllowFiltering="true" HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            TabIndex="2" MaxLength="60" Width="90%" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValEEOCJobCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDESCRIPTION" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the EEOC Job Categories - {0}?"
                                    ConfirmTextFields="EEOC_JOB_CODE" FilterControlAltText="Filter delete EEOC Job column"
                                    UniqueName="DeleteEEOCJobCode">
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsEEOCJobCategories" runat="server" OrderBy="it.EEOC_JOB_CODE"
                        EnableUpdate="true" EnableDelete="true" DefaultContainerName="AdminPayrollHREntities"
                        EnableFlattening="False" EnableInsert="true" EntitySetName="EEOC_JOB_CATEGORIES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
