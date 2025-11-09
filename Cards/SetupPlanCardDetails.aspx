<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupPlanCardDetails.aspx.vb"
    Inherits="Cards_SetupPlanCardDetails" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="formPlanCardDetails" runat="server">
    <telerik:RadScriptManager ID="rsmPlanCardDetails" runat="server">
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
        <telerik:RadAjaxLoadingPanel ID="ralpPlanCardDetails" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPlanCardDetails" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblSetupPlanCardDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblSetupPlanCardDetails" LoadingPanelID="ralpPlanCardDetails" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPlanCardDetails" runat="server">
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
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

                function rbFind_OnClientClicked(sender, args) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").set_text(GrpNum);
                    document.getElementById("<%= rtbName.ClientID %>").value = grpname;
                    document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                }

                function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                        document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                    }
                }

                function rcbGrp_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                        document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                    }
                }

                function rgPlans_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (110 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (120 * 0.67) + "px";
                    }

                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rbDelete_OnClientClicking(sender, args) {
                    if (confirm("Are you sure you want to delete this Card Info?") == true) {

                    }
                    else {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblSetupPlanCardDetails" runat="server" width="100%">
            <tr>
                <td>
                    <table id="tblPlanCardDetails" runat="server" width="100%">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="padding-left: 8px">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Find" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        </td>
                                        <td style="padding-left: 15px">
                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num"></asp:Label>
                                        </td>
                                        <td>
                                            <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                        </td>
                                        <td style="padding-left: 20px">
                                            <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="320px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <UC:ucSearchGroup ID="ucSearchGroup" runat="server" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table style="table-layout: fixed" width="90%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgPlans" runat="server" Width="100%" AllowFilteringByColumn="false"
                                                DataSourceID="sdsPlans" AllowSorting="true">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings EnablePostBackOnRowClick="true">
                                                    <Selecting AllowRowSelect="true" />
                                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="rgPlans_OnGridCreated" />
                                                </ClientSettings>
                                                <MasterTableView DataSourceID="sdsPlans" AutoGenerateColumns="False" DataKeyNames="PLN_ID"
                                                    CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                    <CommandItemSettings AddNewRecordText="" />
                                                    <CommandItemTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td>
                                                                    <asp:Label ID="lblPlans" runat="server" Text="Plans"></asp:Label>
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td width="10px">
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap">
                                                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                                    </asp:LinkButton>
                                                                </td>
                                                                <td width="10px">
                                                                </td>
                                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </CommandItemTemplate>
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: center">
                                                            There are no records to display
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridBoundColumn HeaderText="Type" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Left"
                                                            HeaderStyle-Font-Bold="true" DataField="pln_typ_code" HeaderStyle-Width="10%"
                                                            FilterControlWidth="60%" ItemStyle-Width="10%" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Plan Num" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" DataField="pln_num"
                                                            FilterControlWidth="70%" HeaderStyle-Width="15%" ItemStyle-Width="15%" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Funding Type" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" DataField="pln_fnd_typ_code"
                                                            FilterControlWidth="70%" HeaderStyle-Width="15%" ItemStyle-Width="15%" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Description" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" DataField="description"
                                                            HeaderStyle-Width="40%" ItemStyle-Width="40%" FilterControlWidth="70%" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Card Template" HeaderStyle-HorizontalAlign="Center"
                                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" DataField="card_description"
                                                            FilterControlWidth="70%" HeaderStyle-Width="15%" ItemStyle-Width="15%" AutoPostBackOnFilter="true"
                                                            CurrentFilterFunction="StartsWith">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Eff Date" HeaderStyle-HorizontalAlign="Center"
                                                            HeaderStyle-Width="12%" ItemStyle-Width="12%" DataFormatString="{0:MM-dd-yyyy}"
                                                            FilterControlWidth="70%" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                            CurrentFilterFunction="EqualTo" DataField="effective_date" AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn HeaderText="Term Date" HeaderStyle-HorizontalAlign="Center"
                                                            CurrentFilterFunction="EqualTo" HeaderStyle-Width="12%" ItemStyle-Width="12%"
                                                            DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" ItemStyle-HorizontalAlign="Center"
                                                            HeaderStyle-Font-Bold="true" DataField="termination_date" AutoPostBackOnFilter="true">
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsPlans" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand="SELECT
                                                                                p.pln_id
                                                                                , pft.pln_fnd_id
                                                                                , pt.pln_typ_id
                                                                                , pt.pln_typ_code
                                                                                , p.pln_num
                                                                                , pft.pln_fnd_typ_code
                                                                                , p.description
                                                                                , p.effective_date
                                                                                , p.termination_date
                                                                                , ct.description        card_description
                                                                FROM
                                                                                plans                               p
                                                                                JOIN plan_funding_types             pft     ON (pft.pln_fnd_id = p.pln_fnd_id)
                                                                                JOIN plan_types                     pt      ON (pt.pln_typ_id = p.pln_typ_id)
                                                                                LEFT JOIN plan_card_templates       pct     ON (pct.pln_id = p.pln_id)
                                                                                LEFT JOIN card_templates            ct      ON (ct.crd_temp_id = pct.crd_temp_id)
                                                                WHERE
                                                                                p.grp_id = :P_GRP_ID
                                                                                AND p.id_card_flag = 'Y'
                                                                                AND pt.pln_typ_code IN ('MEDICAL', 'DENTAL')
                                                                ORDER BY
                                                                                p.effective_date desc
                                                                                , p.termination_date desc">
                                                <SelectParameters>
                                                    <asp:ControlParameter Name="P_GRP_ID" ControlID="hfGroupId" PropertyName="Value"
                                                        DefaultValue="0" />
                                                </SelectParameters>
                                            </asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadDataForm ID="rdfPlanCardInfo" runat="server" DataSourceCount="0" DataSourceID="edsPlanCardInfo"
                                    ResolvedRenderMode="Classic" DataKeyNames="PLN_CRD_INFO_ID">
                                    <EditItemTemplate>
                                        <table id="tblEdit" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo1" runat="server" Text="Card Info 1"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo1" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_1") %>' TabIndex="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo2" runat="server" Text="Card Info 2"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo2" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_2") %>' TabIndex="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo3" runat="server" Text="Card Info 3"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo3" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_3") %>' TabIndex="3">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo4" runat="server" Text="Card Info 4"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo4" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_4") %>' TabIndex="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo5" runat="server" Text="Card Info 5"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo5" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_5") %>' TabIndex="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                                                    TabIndex="6" ToolTip="Update">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                    TabIndex="7" ToolTip="Cancel">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                                                    TabIndex="8" ToolTip="Delete" OnClientClicking="rbDelete_OnClientClicking">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </EditItemTemplate>
                                    <EmptyDataTemplate>
                                        <table id="tblEmpty" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo1" runat="server" Text="Card Info 1"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo1" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo2" runat="server" Text="Card Info 2"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo2" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo3" runat="server" Text="Card Info 3"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo3" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="3">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo4" runat="server" Text="Card Info 4"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo4" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo5" runat="server" Text="Card Info 5"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo5" runat="server" TextMode="MultiLine" Width="600px"
                                                                    TabIndex="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </EmptyDataTemplate>
                                    <InsertItemTemplate>
                                        <table id="tblInsert" runat="server">
                                            <tr>
                                                <td>
                                                    <table>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo1" runat="server" Text="Card Info 1"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo1" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_1") %>' TabIndex="1">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo2" runat="server" Text="Card Info 2"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo2" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_2") %>' TabIndex="2">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo3" runat="server" Text="Card Info 3"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo3" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_3") %>' TabIndex="3">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo4" runat="server" Text="Card Info 4"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo4" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_4") %>' TabIndex="4">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblCardInfo5" runat="server" Text="Card Info 5"></asp:Label>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td width="600px">
                                                                <telerik:RadTextBox ID="rtbCardInfo5" runat="server" TextMode="MultiLine" Width="600px"
                                                                    Text='<%# Bind("PLAN_CARD_INFO_5") %>' TabIndex="5">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td colspan="4" align="center">
                                                                <telerik:RadButton ID="rbSave" runat="server" Text="Save" CommandName="PerformInsert"
                                                                    TabIndex="6" ToolTip="Save">
                                                                </telerik:RadButton>
                                                                <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                                                    TabIndex="7" ToolTip="Cancel">
                                                                </telerik:RadButton>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </td>
                                            </tr>
                                        </table>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                    </ItemTemplate>
                                </telerik:RadDataForm>
                                <asp:EntityDataSource ID="edsPlanCardInfo" runat="server" DefaultContainerName="CardEntities"
                                    EnableDelete="true" EnableInsert="true" EnableUpdate="true" EntitySetName="PLAN_CARD_INFO"
                                    EnableFlattening="False" Where="it.PLN_ID=@PLN_ID">
                                    <WhereParameters>
                                        <asp:ControlParameter ControlID="rgPlans" Name="PLN_ID" DbType="Int32" PropertyName="SelectedValue" />
                                    </WhereParameters>
                                    <InsertParameters>
                                        <asp:ControlParameter ControlID="rgPlans" Name="PLN_ID" DbType="Int32" PropertyName="SelectedValue" />
                                    </InsertParameters>
                                    <UpdateParameters>
                                        <asp:ControlParameter ControlID="rgPlans" Name="PLN_ID" DbType="Int32" PropertyName="SelectedValue" />
                                    </UpdateParameters>
                                </asp:EntityDataSource>
                            </td>
                        </tr>
                    </table>
                </td>
                <td>
                    <asp:Button ID="btnGrpSelect" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
