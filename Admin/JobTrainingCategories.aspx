<%@ Page Language="VB" AutoEventWireup="false" CodeFile="JobTrainingCategories.aspx.vb"
    Inherits="Admin_JobTrainingCategories" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmJobTrainingCategories" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmJobTrainingCategories" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpJobTrainingCategories" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramJobTrainingCategories" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgJobTrainingCategories">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgJobTrainingCategories" LoadingPanelID="ralpJobTrainingCategories" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbJobTrainingCategories" runat="server">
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
                function rgJobTrainingCategories_OnGridCreated(sender, args) {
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
                    if ($find("rgJobTrainingCategories").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgJobTrainingCategories").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgJobTrainingCategories_OnGridCreated($find("<%= rgJobTrainingCategories.ClientID%>"), ' ');
                }
              
                        
            </script>
        </telerik:RadScriptBlock>
        <table id="tblJobTrainingCategories" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgJobTrainingCategories" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="False"
                        AllowSorting="True" DataSourceID="edsJobTrainingCategories" GroupPanelPosition="Top"
                        Width="70%" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="ValJobTrainingCategories" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgJobTrainingCategories_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="JOB_TRN_CAT_ID"
                            EditMode="InPlace" DataSourceID="edsJobTrainingCategories" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add Job Training Categories" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                ToolTip="Add Job Training Category" CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkJobtrncatid" runat="server" Text="Add Job Training Category"
                                                CommandName="InitInsert" ToolTip="Add Job Training Category" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="90%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="90%" style="white-space: nowrap">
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditJobTrnCatCode">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="JOB_TRN_CAT_CODE" FilterControlAltText="Filter JOB_TRN_CAT_CODE column"
                                    HeaderText="Category" AutoPostBackOnFilter="true" SortExpression="JOB_TRN_CAT_CODE"
                                    UniqueName="JOB_TRN_CAT_CODE" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbJobTrnCatCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            MaxLength="20" Width="80%" Text='<%# Bind("JOB_TRN_CAT_CODE") %>' TabIndex="1"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandJobTrnCatCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="rtbJobTrnCatCode"
                                            Display="Dynamic" ErrorMessage="Please enter Category Code" ForeColor="Red" ValidationGroup="ValJobTrainingCategories">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblJobTrnCatCode" runat="server" Text='<%# Eval("JOB_TRN_CAT_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40%" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("DESCRIPTION") %>' Width="90%" MaxLength="60" TabIndex="2" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValJobTrainingCategories">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70%" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Job Training Category - {0}?"
                                    ConfirmTextFields="JOB_TRN_CAT_CODE" FilterControlAltText="Filter delete Categoriescolumn"
                                    UniqueName="DeleteJobTrnCatCode">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsJobTrainingCategories" runat="server" DefaultContainerName="AdminPayrollHREntities"
                        EnableFlattening="False" EnableInsert="true" EnableDelete="true" EnableUpdate="true"
                        OrderBy="it.JOB_TRN_CAT_CODE" EntitySetName="JOB_TRAINING_CATEGORIES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
