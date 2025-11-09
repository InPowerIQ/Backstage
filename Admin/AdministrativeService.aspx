<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AdministrativeService.aspx.vb"
    Inherits="Admin_AdministrativeService" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
     <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAdminService" runat="server">
    <div>
        <telerik:RadScriptManager ID="RadScrAdminService" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpAdminServices" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAdminServices" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAdminService">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAdminService" LoadingPanelID="ralpAdminServices" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rbScriptblck" runat="server">
            <script language="javascript" type="text/javascript">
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
                        scrollArea.style.height = (browserWinHeight - 220) + "px";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {

                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }


                function rtb_Blur(sender, args) {
                    var rtbNotes = sender;
                    rtbNotes.set_value(rtbNotes.get_value().replace(/\< /g, '<'));
                    rtbNotes.set_value(rtbNotes.get_value().replace(/\</g, '< '));
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    GridCreated($find("<%= rgAdministrativeServices.ClientID %>"), '');
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblAdminService" runat="server">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAdministrativeServices" runat="server" CellSpacing="0" DataSourceID="EDSAdministrativeService"
                        MasterTableView-AllowMultiColumnSorting="true" GridLines="None" AllowFilteringByColumn="false"
                        AllowSorting="True" Width="100%" ValidationSettings-ValidationGroup="ValidateAdmin">
                        <GroupingSettings CaseSensitive="False" />
                        <ValidationSettings ValidationGroup="ValidateAdmin"></ValidationSettings>
                        <ClientSettings>
                         <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="GridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="ADM_SERV_ID" DataSourceID="EDSAdministrativeService" 
                            CommandItemDisplay="Top" EditMode="InPlace" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                            AllowAutomaticUpdates="True">
                          <%--  <CommandItemSettings AddNewRecordText="Add Administrative Services"></CommandItemSettings>--%>
                          <CommandItemSettings RefreshText ="" />
                            <RowIndicatorColumn Visible="True" FilterControlAltText="Filter RowIndicator column">
                                <HeaderStyle Width="20px"></HeaderStyle>
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Visible="True" FilterControlAltText="Filter ExpandColumn column">
                                <HeaderStyle Width="20px"></HeaderStyle>
                            </ExpandCollapseColumn>
                              <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Administrative Services"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="AdministrativeserviceEdit"
                                    FilterControlAltText="Filter EditCommandColumn column">
                                    <HeaderStyle Width="55px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ADM_SERV_CODE" FilterControlAltText="Filter ADM_SERV_CODE column"
                                    HeaderText="Service Code" SortExpression="ADM_SERV_CODE" UniqueName="ADM_SERV_CODE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbServicecode" runat="server" Text='<%# Bind("ADM_SERV_CODE") %>'
                                            ClientEvents-OnBlur="rtb_Blur" TabIndex="1" MaxLength="10" Width="80%" Wrap="False"
                                            Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblReqAdminErr" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:Label ID="lblAdminErr" runat="server" Text="" ForeColor="Red"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvServiceCode" runat="server" ControlToValidate="rtbServicecode"
                                            ValidationGroup="ValidateAdmin" ErrorMessage="Please enter Service Code" ForeColor="Red" Display="Dynamic"
                                            Font-Bold="false"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblServiceCode" runat="server" SkinID="NoBold" Text='<%# Eval("ADM_SERV_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="15%" HorizontalAlign="Center" Wrap="False" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    AutoPostBackOnFilter="true" HeaderText="Description" SortExpression="DESCRIPTION"
                                    UniqueName="DESCRIPTION" FilterControlWidth="130px">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            ClientEvents-OnBlur="rtb_Blur" TabIndex="2" MaxLength="60" Width="80%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescriptionErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br>
                                            <asp:RequiredFieldValidator ID="rfvDescrition" runat="server" ControlToValidate="rtbDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValidateAdmin"></asp:RequiredFieldValidator>
                                        </br>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" Width="30%" HorizontalAlign="Center" Wrap="true" />
                                    <ItemStyle VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NOTIFICATION_EMAILS" FilterControlAltText="Filter NOTIFICATION_EMAILS column"
                                    AutoPostBackOnFilter="true" HeaderText="Emails seperated by comma" SortExpression="NOTIFICATION_EMAILS"
                                    UniqueName="NOTIFICATION_EMAILS" FilterControlWidth="200px">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbNotificationEmail" runat="server" Text='<%# Bind("NOTIFICATION_EMAILS") %>'
                                            ClientEvents-OnBlur="rtb_Blur" TabIndex="3" MaxLength="4000" Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblNotificationEmail" runat="server" SkinID="NoBold" Text='<%# Eval("NOTIFICATION_EMAILS") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="true" Width="45%" />
                                    <ItemStyle VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_IN_ONB_RULE_FLAG" FilterControlAltText="Filter SHOW_IN_ONB_RULE_FLAG column"
                                    HeaderText="Show in Onboarding rule setup?" SortExpression="SHOW_IN_ONB_RULE_FLAG" UniqueName="SHOW_IN_ONB_RULE_FLAG"
                                    FilterControlWidth="70%">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ChkShowInOnbRuleFlag" runat="server" Checked='<%# IIf(Eval("SHOW_IN_ONB_RULE_FLAG") = "Y", "True", "False")  %>'
                                        Enabled="false" TabIndex="4" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbShowInOnbRuleFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("SHOW_IN_ONB_RULE_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbShowInOnbRuleFlag_OnClientSelectedIndexChanged" Filter="StartsWith" 
                                            MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                           </Items>
                                      </telerik:RadComboBox>
                                      <telerik:RadScriptBlock ID="rsbShowInOnbRuleActiveFlag" runat="server">
                                          <script type="text/javascript">
                                              function rcbShowInOnbRuleFlag_OnClientSelectedIndexChanged(sender, args) {
                                                   var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                   if (args.get_item().get_value() == "All")
                                                       tableView.filter("SHOW_IN_ONB_RULE_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                       tableView.filter("SHOW_IN_ONB_RULE_FLAG", args.get_item().get_value(), "EqualTo");
                                               }
                                          </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="ChkShowInOnbRuleFlag" runat="server" TabIndex="4" Checked='<%# IIf(Eval("SHOW_IN_ONB_RULE_FLAG") = "Y", "True", "False")  %>' />
                                     </EditItemTemplate>
                                     <InsertItemTemplate>
                                        <asp:CheckBox ID="ChkShowInOnbRuleFlag" runat="server" TabIndex="4" />
                                    </InsertItemTemplate>
                                     <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="105px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="105px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                    ConfirmTextFields="ADM_SERV_CODE" Text="Delete" UniqueName="AdminDeleteColumn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Service Code  - {0}? ">
                                    <HeaderStyle Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn column" UniqueName="AdministrativeServiceEdit">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblAdminErr" runat="server" Text="" ForeColor="Red"></asp:Label>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="EDSAdministrativeService" runat="server" ConnectionString="name=AdmGeneralEntities"
            DefaultContainerName="AdmGeneralEntities" EnableDelete="True" EnableFlattening="False"
            EnableInsert="True" EnableUpdate="True" EntitySetName="ADMIN_SERVICES" OrderBy="it.adm_serv_code">
            <InsertParameters>
                <asp:Parameter Name="SHOW_IN_ONB_RULE_FLAG" DbType="String" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="SHOW_IN_ONB_RULE_FLAG" DbType="String" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
