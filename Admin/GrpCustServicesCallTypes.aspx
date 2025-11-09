<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GrpCustServicesCallTypes.aspx.vb"
    Inherits="Admin_GrpCustServicesCallTypes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCustServiceCallTypes" runat="server">
    <telerik:RadScriptManager ID="RadScriptManager1" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpCustServiceCallTypes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCustServiceCallTypes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgGrpCusService">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgGrpCusService" LoadingPanelID="ralpCustServiceCallTypes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbGrpCustService" runat="server">
            <script language="javascript" type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rgGrpCusService_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (350 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (350 * 0.67) + "px";
                    }
                    if ($find("<%= rgGrpCusService.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgGrpCusService.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCustServiceCallTypes" runat="server" width="100%">
            <tr id="trServicesCall" runat="server">
                <td>
                    <telerik:RadGrid ID="rgGrpCusService" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AutoGenerateColumns="False"
                        DataSourceID="edsCusServiceCallType" Width="80%" AllowSorting="True" GroupPanelPosition="Top"
                        AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="vgGrpCustService" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgGrpCusService_OnGridCreated" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="CST_CALL_TYP_ID" DataSourceID="edsCusServiceCallType"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="True" >
                            <CommandItemSettings RefreshText="" />
                            <RowIndicatorColumn Visible="True" FilterControlAltText="Filter RowIndicator column">
                                <HeaderStyle></HeaderStyle>
                            </RowIndicatorColumn>
                            <ExpandCollapseColumn Visible="True" FilterControlAltText="Filter ExpandColumn column">
                            </ExpandCollapseColumn>
                            <CommandItemTemplate>
                                <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Group Customer Service Call Type"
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
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter EditCommandColumn column"
                                    InsertText="Save" UpdateText="Save" CancelText="Cancel" UniqueName="GrpCusServiceEditColumn">
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="10%" />
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="10%" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="CST_CALL_TYP_CODE" FilterControlAltText="Filter CST_CALL_TYP_CODE column"
                                    HeaderText="Type Code" HeaderStyle-Width="25%" FilterControlWidth="70%" SortExpression="CST_CALL_TYP_CODE"
                                    UniqueName="CST_CALL_TYP_CODE" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbTypeCode" TabIndex="1" runat="server" Text='<%# Bind("CST_CALL_TYP_CODE") %>'
                                            Width="70%" MaxLength="10" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblRfTypeCode" runat="server" Text="*" ForeColor="Red"></asp:Label><br>
                                        <asp:Label ID="lblTypeCodeErrMsg" runat="server" ForeColor="Red" OnPreRender="lblTypeCodeErrMsg_PreRender"></asp:Label>
                                        <asp:RequiredFieldValidator ID="rfvErrTypeCode" runat="server" ControlToValidate="rtbTypeCode"
                                            ErrorMessage="Please enter Type Code" ForeColor="Red" Display="Dynamic" ValidationGroup="vgGrpCustService"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblTypeCode" runat="server" Text='<%# Eval("CST_CALL_TYP_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="17%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="17%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" FilterControlWidth="90%"
                                    DataType="System.String" UniqueName="DESCRIPTION" AutoPostBackOnFilter="true"
                                    CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" TabIndex="2" runat="server" MaxLength="60"
                                            Text='<%# Bind("DESCRIPTION") %>' Width="90%" Style="text-transform: uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblRfDescription" runat="server" Text="*" ForeColor="Red"></asp:Label><br>
                                        <asp:RequiredFieldValidator ID="rfvErrDescription" runat="server" ControlToValidate="rtbDescription"
                                            ErrorMessage="Please enter Description" ForeColor="Red" Display="Dynamic" ValidationGroup="vgGrpCustService"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="25%" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="25%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="NEEDS_RESOLUTION_FLAG" FilterControlAltText="Filter NEEDS_RESOLUTION_FLAG column"
                                    HeaderText="Needs Resolution?" SortExpression="NEEDS_RESOLUTION_FLAG" UniqueName="NEEDS_RESOLUTION_FLAG"
                                    AllowFiltering="true" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbResolutionFlag" TabIndex="3" runat="server" Checked='<%# IIF(Eval("NEEDS_RESOLUTION_FLAG")="Y","True","False") %>' />
                                    </EditItemTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbResolutionFlag" TabIndex="3" runat="server" />
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbResolutionFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("NEEDS_RESOLUTION_FLAG")="Y","True","False") %>' />
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="12%" Wrap="false" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="12%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.USERNAME" FilterControlAltText="Filter ORGANIZATION_USERS.USERNAME column"
                                    HeaderText="Supervisor" SortExpression="ORGANIZATION_USERS.USERNAME" FilterControlWidth="80%"
                                    UniqueName="ORGANIZATION_USERS.USERNAME" AllowFiltering="true" AutoPostBackOnFilter="true"
                                    DataType="System.String" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbSupervisor" runat="server" DataSourceID="edsOrgUsers"
                                            Filter="Contains" MarkFirstMatch="true" HighlightTemplatedItems="true" DataTextField="USERNAME"
                                            DataValueField="ORG_USR_ID" SelectedValue='<%# Bind("DEF_SUPR_USR_ID") %>' EmptyMessage="Select"
                                            DropDownWidth="550px" Width="80%" TabIndex="4">
                                            <HeaderTemplate>
                                                <table width="600px">
                                                    <tr>
                                                        <td style="width: 200px;" align="left">
                                                            <asp:Label ID="lblHdrUserName" runat="server" Text="User Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 280px;" align="left">
                                                            <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                        </td>
                                                        <td style="width: 380px;" align="left">
                                                            <asp:Label ID="lblLastName" runat="server" Text="Last Name"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 200px;">
                                                            <asp:Label ID="lblUserName" runat="server" SkinID="NoBold" Text='<%# Eval("username") %>'></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 200px;">
                                                            <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold" Text='<%# Eval("first_name") %>'></asp:Label>
                                                        </td>
                                                        <td align="left" style="width: 200px;">
                                                            <asp:Label ID="lblLastName" runat="server" SkinID="NoBold" Text='<%# Eval("last_name") %>'></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblUserName" SkinID="NoBold" runat="server" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="20%"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="20%" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                                    ConfirmTextFields="CST_CALL_TYP_CODE" Text="Delete" UniqueName="GrpCusServiceDeleteColumn"
                                    ConfirmTextFormatString="Are you sure want to delete the Type Code - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10%" />
                                </telerik:GridButtonColumn>
                            </Columns>
                            <EditFormSettings>
                                <EditColumn FilterControlAltText="Filter EditCommandColumn column" ButtonType="ImageButton"
                                    InsertText="Save">
                                </EditColumn>
                                <FormTableItemStyle VerticalAlign="Top" />
                                <FormTableAlternatingItemStyle VerticalAlign="Top" />
                                <FormTableItemStyle VerticalAlign="Top"></FormTableItemStyle>
                                <FormTableAlternatingItemStyle VerticalAlign="Top"></FormTableAlternatingItemStyle>
                            </EditFormSettings>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <asp:EntityDataSource ID="edsOrgUsers" runat="server" DefaultContainerName="AdmGeneralEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="ORGANIZATION_USERS">
        </asp:EntityDataSource>
        <asp:EntityDataSource ID="edsCusServiceCallType" runat="server" DefaultContainerName="AdmGeneralEntities"
            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
            EntitySetName="CUST_SERVICE_CALL_TYPES" Include="ORGANIZATION_USERS" OrderBy="it.CST_CALL_TYP_CODE">
            <InsertParameters>
                <asp:Parameter DbType="String" Name="NEEDS_RESOLUTION_FLAG" />
                <asp:Parameter DbType="String" Name="NEEDS_OUT_CORR_FLAG" DefaultValue="N" />
                <asp:Parameter DbType="String" Name="CS_TYPE" DefaultValue="GROUP" />
            </InsertParameters>
            <UpdateParameters>
                <asp:Parameter DbType="String" Name="NEEDS_RESOLUTION_FLAG" />
                <asp:Parameter DbType="String" Name="NEEDS_OUT_CORR_FLAG" DefaultValue="N" />
                <asp:Parameter DbType="String" Name="CS_TYPE" DefaultValue="GROUP" />
            </UpdateParameters>
        </asp:EntityDataSource>
    </div>
    </form>
</body>
</html>
