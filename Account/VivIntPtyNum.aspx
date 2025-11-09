<%@ Page Language="VB" AutoEventWireup="false" CodeFile="VivIntPtyNum.aspx.vb" Inherits="Account_VivIntPtyNum" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmVivIntPtyNum" runat="server">
    <asp:ScriptManager ID="smVivIntPtyNum" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </asp:ScriptManager>
    <telerik:RadScriptBlock ID="rsbVivIntPtyNum" runat="server">
        <script type="text/javascript" language="javascript">
            $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function rgVivIntPtyNum_OnGridCreated(sender, args) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (600 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = (600 * 0.67) + "px";
                }
                if ($find("<%= rgVivIntPtyNum.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = $find("<%= rgVivIntPtyNum.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function ibSearchGroup_OnClientClick(sender) {
                ucSearchGroup('', 'N');
                return false;
            }

            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                var grpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                var rtbGroupName = $find("<%= rtbGroupName.ClientID%>");
                rtbGroupName.set_value(grpName);
                document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                document.getElementById("<%=btnSelGrp.clientID %>").click();
            }

            function rcbGroup_OnClientBlur(sender, args) {
                if (sender.get_text() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    sender.clearSelection();
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    document.getElementById("<%=btnSelGrp.clientID %>").click();
                }
            }


            function ucSearchGroupResult(grp_num, grp_id, aca_rep_basis, grp_name) {
                document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                $find("<%= rtbGroupName.ClientID %>").set_value(grp_name);
                var rcbGroup = $find("<%= ucGroupForGrid.ClientID %>_rcbGroup");
                rcbGroup.set_text(grp_num);
                document.getElementById("<%=btnSelGrp.clientID %>").click();
            }
        </script>
    </telerik:RadScriptBlock>
    <telerik:RadAjaxLoadingPanel ID="ralpVivIntPtyNum" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramVivIntPtyNum" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblVivIntPtyNum">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblVivIntPtyNum" LoadingPanelID="ralpVivIntPtyNum" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <table id="tblVivIntPtyNum" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <table style="table-layout: fixed">
                    <tr>
                        <td>
                            <asp:ImageButton ID="ibSearchGroup" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                ToolTip="Search Group" Width="18px" Height="18px" OnClientClick="return ibSearchGroup_OnClientClick(this);" />
                            <uc:ucSearchGroup ID="ucsearchGroup" runat="server" />
                        </td>
                        <td height="30px">
                            <asp:Label ID="lblToGroup" runat="server" Text="Group Num"></asp:Label>
                        </td>
                        <td width="160px" align="left">
                            <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                        </td>
                        <td>
                            <asp:Label ID="lblToGrpName" runat="server" Text="Group Name"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="250px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                            <asp:HiddenField ID="hfGrpID" runat="server" />
                            <asp:Button ID="btnSelGrp" runat="server" Style="display: none" />
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgVivIntPtyNum" runat="server" DataSourceID="EDSHealthCenters"
                    AllowAutomaticUpdates="true" GroupPanelPosition="Top" IsExporting="False" GridLines="None"
                    AllowSorting="True" Width="100%">
                    <ClientSettings>
                        <Selecting AllowRowSelect="true" />
                        <Scrolling AllowScroll="True" UseStaticHeaders="true" FrozenColumnsCount="6" />
                        <Scrolling />
                        <ClientEvents OnGridCreated="rgVivIntPtyNum_OnGridCreated" />
                    </ClientSettings>
                    <ValidationSettings ValidationGroup="vgVivIntPtyNum" />
                    <GroupingSettings CollapseAllTooltip="Collapse all groups"></GroupingSettings>
                    <MasterTableView AutoGenerateColumns="False" DataKeyNames="HC_ID,HC_NAME" DataSourceID="EDSHealthCenters"
                        EditMode="Inplace" AllowMultiColumnSorting="True" TableLayout="Fixed" Width="100%">
                        <Columns>
                            <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                UniqueName="VivIntPtyNumEditColumn" >
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            </telerik:GridEditCommandColumn>
                            <telerik:GridTemplateColumn DataField="HC_NAME" FilterControlAltText="Filter HC_NAME column"
                                HeaderText="HC Name" SortExpression="HC_NAME" UniqueName="HC_NAME">
                                <ItemTemplate>
                                    <asp:Label ID="HC_NAMELabel" runat="server" SkinID="NoBold" Font-Bold="false" Text='<%# Eval("HC_NAME") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="300px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="true"
                                    Width="300px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="INTERFACE_PTY_NUM" FilterControlAltText="Filter INTERFACE_PTY_NUM column"
                                HeaderText="Interface Pty Num" SortExpression="INTERFACE_PTY_NUM" UniqueName="INTERFACE_PTY_NUM">
                                <EditItemTemplate>
                                    <asp:TextBox ID="InterfacePtyNumTextBox" runat="server" Width="100%" Style="text-transform: uppercase;"
                                        Text='<%# Bind("INTERFACE_PTY_NUM") %>' TabIndex="1"  MaxLength="40" ></asp:TextBox>
                                </EditItemTemplate>
                                <ItemTemplate>
                                    <asp:Label ID="INTERFACE_PTY_NUMLabel" runat="server" SkinID="NoBold" Text='<%# Eval("INTERFACE_PTY_NUM") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="true"
                                    Width="140px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="140px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ATHLETIC_BILLING_CENTER_FLAG" FilterControlAltText="Filter ATHLETIC_BILLING_CENTER_FLAG column"
                                HeaderText="Athletic?" SortExpression="ATHLETIC_BILLING_CENTER_FLAG"
                                UniqueName="ATHLETIC_BILLING_CENTER_FLAG" AllowSorting="false" >
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbAthleticBill" runat="server" Width="30px" Checked='<%# IIF(Eval("ATHLETIC_BILLING_CENTER_FLAG")="Y","True","False") %>' Enabled="false" />
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="100px" />
                                <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="100px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="COUNSELING_CENTER_FLAG" FilterControlAltText="Filter COUNSELING_CENTER_FLAG column"
                                HeaderText="Counseling?" SortExpression="COUNSELING_CENTER_FLAG" UniqueName="COUNSELING_CENTER_FLAG" AllowSorting="false">
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbCounselingCenFlag" runat="server" Width="30px" Checked='<%# IIF(Eval("COUNSELING_CENTER_FLAG")="Y","True","False") %>' Enabled="false" />
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="100px" />
                                <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="100px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="COUNSELING_CENTER_FLAG" FilterControlAltText="Filter COUNSELING_CENTER_FLAG column"
                                HeaderText="Health?" SortExpression="COUNSELING_CENTER_FLAG" UniqueName="COUNSELING_CENTER_FLAG" AllowSorting="false"> 
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbHealthCenFlag" runat="server" Width="30px" Checked='<%# IIF(Eval("COUNSELING_CENTER_FLAG")="N","True","false") %>' Enabled="false" />
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="100px" />
                                <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="100px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                HeaderText="Address 1" SortExpression="ADDRESS_1" UniqueName="ADDRESS_1">
                                <ItemTemplate>
                                    <asp:Label ID="ADDRESS_1Label" runat="server" SkinID="NoBold" Text='<%# Eval("ADDRESS_1") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="250px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="true"
                                    Width="250px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                HeaderText="Address 2" SortExpression="ADDRESS_2" UniqueName="ADDRESS_2">
                                <ItemTemplate>
                                    <asp:Label ID="ADDRESS_2Label" runat="server" SkinID="NoBold" Text='<%# Eval("ADDRESS_2") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="150px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="true"
                                    Width="150px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                HeaderText="City" SortExpression="CITY" UniqueName="CITY">
                                <ItemTemplate>
                                    <asp:Label ID="CITYLabel" runat="server" SkinID="NoBold" Text='<%# Eval("CITY") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="120px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="120px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                HeaderText="State" SortExpression="STATE" UniqueName="STATE">
                                <ItemTemplate>
                                    <asp:Label ID="STATELabel" runat="server" SkinID="NoBold" Text='<%# Eval("STATE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="50px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="50px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP">
                                <ItemTemplate>
                                    <asp:Label ID="ZIPLabel" runat="server" SkinID="NoBold" Text='<%# Eval("ZIP") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="100px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="100px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="PHONE" FilterControlAltText="Filter PHONE column"
                                HeaderText="Phone" SortExpression="PHONE" UniqueName="PHONE">
                                <ItemTemplate>
                                    <asp:Label ID="PHONELabel" runat="server" SkinID="NoBold" Text='<%# Eval("PHONE") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                    Width="150px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Font-Bold="false" Wrap="false"
                                    Width="150px" />
                            </telerik:GridTemplateColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:EntityDataSource ID="EDSHealthCenters" runat="server" ConnectionString="name=PMSoftcareClaimHoldsEntities"
                    DefaultContainerName="PMSoftcareClaimHoldsEntities" EnableFlattening="False"
                    EnableUpdate="True" EntitySetName="HEALTH_CENTERS" OrderBy="it.HC_NAME">
                </asp:EntityDataSource>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
