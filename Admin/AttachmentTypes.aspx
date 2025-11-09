<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AttachmentTypes.aspx.vb"
    Inherits="Admin_AttachmentTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAttachmentTypes" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmAttachmentTypes" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbAttachmentTypes" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgAttachmentTypes_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (500 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (500 * 0.67) + "px";
                    }
                    if ($find("<%= rgAttachmentTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgAttachmentTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <telerik:RadAjaxLoadingPanel ID="ralpAttachmentTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramAttachmentTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgAttachmentTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgAttachmentTypes" LoadingPanelID="ralpAttachmentTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblAttachmentTypes" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgAttachmentTypes" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                        CellSpacing="0" DataSourceID="edsAttachmentTypes" GridLines="None" AllowFilteringByColumn="false"
                        Width="80%">
                        <ValidationSettings ValidationGroup="vgAttachmentTypes" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgAttachmentTypes_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="ATT_TYP_ID"
                            DataSourceID="edsAttachmentTypes" EditMode="InPlace" AllowMultiColumnSorting="True">
                            <CommandItemSettings RefreshText="" />
                            <RowIndicatorColumn Visible="False">
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Created="True">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Attachment Type"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter AttachmentTypesEdit column"
                                    UniqueName="AttachmentTypeEditColumn" InsertText="Save" UpdateText="Update">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="9%" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn UniqueName="ATT_TYP_CODE" DataField="ATT_TYP_CODE" FilterControlAltText="Filter ATT_TYP_CODE column"
                                    HeaderText="Type" SortExpression="ATT_TYP_CODE" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbType" runat="server" Style="text-transform: uppercase"
                                            MaxLength="10" Text='<%# Bind("ATT_TYP_CODE") %>' Width="70%" TabIndex="1">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAttachType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:Label ID="lblAttachmentErrMsg" runat="server" SkinID="NoBold" ForeColor="Red"
                                            OnPreRender="lblAttachmentErrMsg_OnPreRender"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvAttachType" runat="server" ErrorMessage="Please enter Type"
                                            ForeColor="Red" ValidationGroup="vgAttachmentTypes" Display="Dynamic" ControlToValidate="rtbType"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblType" runat="server" SkinID="NoBold" Text='<%# Eval("ATT_TYP_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="17%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="17%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="90%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Style="text-transform: uppercase"
                                            MaxLength="60" Text='<%# Bind("DESCRIPTION") %>' Width="90%" TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAttachDesc" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvAttachDesc" runat="server" ErrorMessage="Please enter Description"
                                            ForeColor="Red" ControlToValidate="rtbDescription" Display="Dynamic" ValidationGroup="vgAttachmentTypes"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="25%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SHOW_IN_HIERARCHY" FilterControlAltText="Filter SHOW_IN_HIERARCHY column"
                                    HeaderText="Show In Hierarchy?" SortExpression="SHOW_IN_HIERARCHY" UniqueName="SHOW_IN_HIERARCHY"
                                    AllowFiltering="True" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                    FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbHierarchy" runat="server" TabIndex="3" Enabled="true" Checked='<%# IIF(Eval("SHOW_IN_HIERARCHY")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbHierarchy" TabIndex="3" runat="server" Checked="True" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbHierarchy" runat="server" Enabled="false" Checked='<%# IIF(Eval("SHOW_IN_HIERARCHY")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="12%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="12%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="SECURE_FLAG" FilterControlAltText="Filter SECURE_FLAG column"
                                    HeaderText="Secure?" SortExpression="SECURE_FLAG" UniqueName="SECURE_FLAG" AllowFiltering="True"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbSecureFlag" runat="server" TabIndex="4" Checked='<%# IIF(Eval("SECURE_FLAG")="Y","True","False") %>'
                                            Width="90%" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbSecureFlag" TabIndex="4" runat="server" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbSecureFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("SECURE_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                </telerik:GridTemplateColumn>
                                   <telerik:GridTemplateColumn DataField="APP_STU_PROFILE_FLAG" FilterControlAltText="Filter APP_STU_PROFILE_FLAG column"
                                    HeaderText="App Stu Profile Flag?" SortExpression="APP_STU_PROFILE_FLAG" UniqueName="APP_STU_PROFILE_FLAG" AllowFiltering="True"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="CbAppStuProfileFlag" runat="server" TabIndex="5" Checked='<%# IIf(Eval("APP_STU_PROFILE_FLAG") = "Y", "True", "False") %>'
                                            Width="90%" />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="CbAppStuProfileFlag" TabIndex="5" runat="server" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="CbAppStuProfileFlag" runat="server" Enabled="false" Checked='<%# IIf(Eval("APP_STU_PROFILE_FLAG") = "Y", "True", "False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="14%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete the Type - {0}?"
                                    FilterControlAltText="Filter DeleteCommandColumn column" ConfirmTextFields="ATT_TYP_CODE"
                                    UniqueName="AttachmentTypeDeleteColumn">
                                    <HeaderStyle Width="9%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    <ItemStyle Width="9%" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn UniqueName="AttachmentTypeEditColumn" FilterControlAltText="Filter EditCommandColumn1 column">
                                </EditColumn>
                            </EditFormSettings>
                        </MasterTableView>
                        <FilterItemStyle Wrap="False" />
                        <ItemStyle Wrap="True" />
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsAttachmentTypes" runat="server" DefaultContainerName="AdmGeneralEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="ATTACHMENT_TYPES" OrderBy="it.att_typ_code">
            <InsertParameters>
                <asp:Parameter Name="SHOW_IN_HIERARCHY" DbType="String" />
                <asp:Parameter Name="SECURE_FLAG" DbType="String" />
                <asp:Parameter Name="APP_STU_PROFILE_FLAG" DbType="String" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter Name="SHOW_IN_HIERARCHY" DbType="String" />
                <asp:Parameter Name="SECURE_FLAG" DbType="String" />
                <asp:Parameter Name="APP_STU_PROFILE_FLAG" DbType="String" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
