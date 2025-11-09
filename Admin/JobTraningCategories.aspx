<%@ Page Language="VB" AutoEventWireup="false" CodeFile="JobTraningCategories.aspx.vb"
    Inherits="Admin_JobTraningCategories" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
</head>
<body>
    <form id="fmJobTraningCategories" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmJobTraningCategories" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpJobTraningCategories" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramJobTraningCategories" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="rgJobTraningCategories">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="rgJobTraningCategories" LoadingPanelID="ralpJobTraningCategories" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbJobTraningCategories" runat="server">
            <script type="text/javascript">

                function rgJobTraningCategories_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var compareHt = window.innerHeight;
                    if (300 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (300 * 0.67) + "px";
                    }

                }

                function pageload() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                        
            </script>
        </telerik:RadScriptBlock>
        <table id="tblJobTraningCategories" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgJobTraningCategories" runat="server" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="true"
                        AllowSorting="True" DataSourceID="edsJobTraningCategories" GroupPanelPosition="Top"
                        Width="100%" ResolvedRenderMode="Classic">
                        <ValidationSettings ValidationGroup="ValJobTrnCatCode" />
                        <ClientSettings>
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgJobTraningCategories_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="JOB_TRN_CAT_ID"
                            EditMode="InPlace" DataSourceID="edsJobTraningCategories">
                            <CommandItemSettings AddNewRecordText="Add JobTraningCategories" />
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditJobTrnCatCode">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="JOB_TRN_CAT_CODE" FilterControlAltText="Filter JOB_TRN_CAT_CODE column"
                                    HeaderText="Categories" AutoPostBackOnFilter="true" SortExpression="JOB_TRN_CAT_CODE"
                                    UniqueName="JOB_TRN_CAT_CODE" AndCurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbJobTrnCatCode" runat="server" MaxLength="22" Width="70%"
                                            Text='<%# Bind("JOB_TRN_CAT_CODE") %>' TabIndex="1" style="text-transform:uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandCategories" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvCategories" runat="server" ControlToValidate="rtbJobTrnCatCode"
                                            Display="Dynamic" ErrorMessage="Please enter Categories" ForeColor="Red" ValidationGroup="valJobTraningCategories"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblJobTrnCatCode" runat="server" Text='<%# Eval("JOB_TRN_CAT_CODE") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                            Width="70%" MaxLength="40" TabIndex="2" style="text-transform:uppercase">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblMandJobTrnCatCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvJobTrnCatCode" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="ValJobTrnCatCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFormatString="Are you sure want to delete the jobTrnCat Code  ? - {0}"
                                    ConfirmTextFields="JOB_TRN_CAT_CODE" FilterControlAltText="Filter delete Categoriescolumn"
                                    UniqueName="DeleteJobTrnCatCode">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsJobTraningCategories" runat="server" ConnectionString="name=Entities"
                        DefaultContainerName="Entities" EnableFlattening="False" EnableInsert="true"
                        EnableUpdate="true" EntitySetName="JOB_TRAINING_CATEGORIES">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
