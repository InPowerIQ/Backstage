<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CounDSM5.aspx.vb" Inherits="PM_CounDSM5" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCounDSM5" runat="server">
    <telerik:RadScriptManager ID="rsmCounDSM5" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClaimErrCode" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramErrorCode" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divDSM5">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divDSM5" LoadingPanelID="ralpClaimErrCode" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rcbErrCode" runat="server">
        <script type="text/javascript" language="javascript">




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
                    scrollArea.style.height = (browserWinHeight - 160) + "px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {

                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            // Resize the grid while resizing the window.
            window.onresize = function () {
                GridCreated($find("<%= rgCounDSM5.ClientID %>"), '');
            }

            // Added By Vignesh Babu.S.S on 12-29-2016 -- Begin
            function rgCounDSM5_OnKeyDown(event) { 
                if(event.keyCode == 119)
                    rbGetRecord.click()        
            }

            function rgCounDSM5_OnCommand(sender, args) {
                if (args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgDsm-5Code")) {
                        args.set_cancel(true);
                        return false;
                    }
                }
                else if (args.get_commandName() == "Delete") {
                    var icd9Code = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ICD9");
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    if (!confirm("Are you sure you want to delete this DSM-5 Code - " + icd9Code + " ?")) {
                        args.set_cancel(true);
                    }
                }
            }
            // Added By Vignesh Babu.S.S on 12-29-2016 -- End

        </script>
    </telerik:RadScriptBlock>
    <div id="divDSM5" runat="server">
        <table>
            <tr>
                <td>
                    <telerik:RadButton ID="rbGetRecord" runat="server" ToolTip="Get Record (F8)" Text="Get Record (F8)">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgCounDSM5" runat="server" DataSourceID="edsCounDSM5" GroupPanelPosition="Top"
                        AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowFilteringByColumn="false"
                        ResolvedRenderMode="Classic" Width="100%" AllowSorting="true" OnKeyDown="rgCounDSM5_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="vgDsm-5Code" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="GridCreated" OnCommand="rgCounDSM5_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="COUN_DSM5_ID,ICD9" ClientDataKeyNames = "ICD9" DataSourceID="edsCounDSM5"
                            CommandItemDisplay="Top" Width="100%" EditMode="InPlace" AllowMultiColumnSorting="true">
                            <CommandItemSettings AddNewRecordText="Add DSM-5 Code" RefreshText="" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkDSM5" runat="server" Text="Add DSM-5 Code" CommandName="InitInsert"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="DSMEditCmdClm"
                                    Visible="false">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="6%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ICD9" FilterControlAltText="Filter ICD9 column"
                                    AllowFiltering="true" AutoPostBackOnFilter="false" HeaderStyle-Font-Bold="true"
                                    HeaderText="ICD9 Code" SortExpression="ICD9" UniqueName="ICD9" HeaderStyle-HorizontalAlign="Center">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbICD9" runat="server" MaxLength="10" Text='<%# Bind("ICD9") %>'
                                            TabIndex="1" Width="70%">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblICD9" runat="server" Text='<%# Eval("ICD9") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="15%" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" Width="15%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ICD10" FilterControlAltText="Filter ICD10 column"
                                    AllowFiltering="true" AutoPostBackOnFilter="false" HeaderStyle-Font-Bold="true"
                                    HeaderText="ICD10 Code" SortExpression="ICD10" UniqueName="ICD10" HeaderStyle-HorizontalAlign="Center">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbICD10" runat="server" MaxLength="10" Text='<%# Bind("ICD10") %>'
                                            TabIndex="2" Width="70%">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblICD10" runat="server" Text='<%# Eval("ICD10") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="15%" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" Width="15%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="false" HeaderText="Description" SortExpression="DESCRIPTION"
                                    AllowFiltering="true" UniqueName="DESCRIPTION" FilterControlWidth="60%" HeaderStyle-Font-Bold="true"
                                    HeaderStyle-HorizontalAlign="Center">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="80%" MaxLength="500"
                                            Text='<%# Bind("DESCRIPTION") %>' TabIndex="3">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescription" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Description" ValidationGroup="vgDsm-5Code"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Width="35%" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Left" Width="35%" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn CommandName="Delete" ButtonType="ImageButton" FilterControlAltText="Filter column column" UniqueName="column">
                                    <HeaderStyle Width="5%" VerticalAlign="Top" />
                                    <ItemStyle HorizontalAlign="Center" Width="5%" VerticalAlign="Top" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsCounDSM5" runat="server" ConnectionString="name=PMAdminEntities"
                        DefaultContainerName="PMAdminEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EntitySetName="COUNSELING_DSM5_CODES" OrderBy="it.icd9,it.icd10">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
