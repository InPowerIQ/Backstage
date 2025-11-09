<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SkillSetRating.aspx.vb"
    Inherits="Admin_SkillSetRating" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmSkillSetRating" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmSkillSetRating" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSkillSetRating" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSkillSetRating" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgSkillSetRating">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgSkillSetRating" LoadingPanelID="ralpSkillSetRating" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSkillSetRating" runat="server">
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

                function rgSkillSetRating_OnGridCreated(sender, args) {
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
                    if ($find("rgSkillSetRating").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgSkillSetRating").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgSkillSetRating_OnGridCreated($find("<%=  rgSkillSetRating.ClientID%>"), ' ');
                }

                function rgSkillSetRating_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("ValSkillSetRating")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblSkillSetRating" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgSkillSetRating" runat="server" AllowFilteringByColumn="False"
                        AllowSorting="true" DataSourceID="edsSkillSetRating" GroupPanelPosition="Top"
                        Width="900px" AllowAutomaticInserts="true" AllowAutomaticDeletes="true" AllowAutomaticUpdates="true">
                        <ValidationSettings ValidationGroup="ValSkillSetRating" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgSkillSetRating_OnGridCreated" OnCommand="rgSkillSetRating_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" SaveScrollPosition="true" />
                        </ClientSettings>
                        <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" AutoGenerateColumns="False"
                            CommandItemDisplay="Top" DataKeyNames="SKILL_SET_RATE_ID" DataSourceID="edsSkillSetRating">
                            <CommandItemSettings AddNewRecordText="Add Skill Set Rating" />
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddSkillsetRating" runat="server" Text="Add Skill Set Rating"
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
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditSkillSetRating">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="SKILL_SET_RATE_CODE" FilterControlAltText="Filter SKILL_SET_RATE_CODE column"
                                    HeaderText="Skill Rating Code" AutoPostBackOnFilter="true" SortExpression="SKILL_SET_RATE_CODE"
                                    UniqueName="SKILL_SET_RATE_CODE" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbSkillSetRatingCode" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("SKILL_SET_RATE_CODE") %>' Style="text-transform: uppercase" Width="80%"
                                            MaxLength="10" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandSkillSetRatingCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvSkillSetRatingCode" runat="server" ControlToValidate="rtbSkillSetRatingCode"
                                            Display="Dynamic" ErrorMessage="Please enter Skill Rating Code" ForeColor="Red"
                                            ValidationGroup="ValSkillSetRating"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblSkillSetRateCode" runat="server" Text='<%# Eval("SKILL_SET_RATE_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            Text='<%# Bind("DESCRIPTION") %>' Style="text-transform: uppercase" Width="90%"
                                            MaxLength="60" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValSkillSetRating"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure you want to delete the Skill Rating Code - {0}?"
                                    ConfirmTextFields="SKILL_SET_RATE_CODE" FilterControlAltText="Filter delete SkillSetRatingcolumn"
                                    UniqueName="DeleteSkillSetRating">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsSkillSetRating" runat="server" ConnectionString="name=AdminPayrollHREntities"
                        DefaultContainerName="AdminPayrollHREntities" EnableFlattening="False" EntitySetName="SKILL_SET_RATINGS"
                        EnableInsert="true" EnableUpdate="true" EnableDelete="true" OrderBy="it.SKILL_SET_RATE_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
