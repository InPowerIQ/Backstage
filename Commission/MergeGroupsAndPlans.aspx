<%@ Page Language="VB" AutoEventWireup="false" CodeFile="MergeGroupsAndPlans.aspx.vb"
    Inherits="Commission_MergeGroupsAndPlans" %>

<%@ Register Src="~/Tools/ucSearchCommGroups.ascx" TagName="ucSearchCommGroups" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmMerge" runat="server">
    <div id="divMerge" runat="server">
        <telerik:RadScriptManager ID="rsmMergeGroupsandPlans" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpMergeGroupsandPlans" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramMergeGroupsandPlans" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblMergeGroupsandPlans">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblMergeGroupsandPlans" LoadingPanelID="ralpMergeGroupsandPlans" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPlans">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPlans" LoadingPanelID="ralpMergeGroupsandPlans" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblGroups">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblGroups" LoadingPanelID="ralpMergeGroupsandPlans" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbMergeGroupsAndPlans" runat="server">
            <script type="text/javascript">
                var browserWinHeight;

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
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

                    //   browserWinHeight = (browserWinHeight - 400);
                    var tabStrip = $find("<%= rtsMergeGroupsAndPlans.ClientID %>");
                    if (tabStrip != null) {
                        if (tabStrip.get_selectedTab().get_text() == "Merge Plans") {

                            rgMergeThisPlan_OnGridCreated($find("<%= rgMergeThisPlan.ClientID %>"), '');
                            rgFundAllocationFrom_OnGridCreated();
                            rgMergeTo_OnGridCreated();
                            rgFundAllocationTo_OnGridCreated();
                        }
                    }
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";

                }

                function rcbCommPlan_SelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbCommPlan_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfCommGroupID.ClientID %>").value = "";
                    }
                }

                function rgMergeThisPlan_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgMergeThisPlan.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.09;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgMergeThisPlan.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgFundAllocationFrom_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgFundAllocationFrom.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.132;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgFundAllocationFrom.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgFundAllocationFrom.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function rgMergeTo_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgMergeTo.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.09;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgMergeTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        if ($find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgFundAllocationTo_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgFundAllocationTo.ClientID %>").GridDataDiv;
                    var provdecidedHt = browserWinHeight * 0.132;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgFundAllocationTo.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + "px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgFundAllocationTo.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                    }
                }

                function imgFind_OnClientClicked(sender, args) {
                    ucSearchCommGroup();
                    return false;
                }

                function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID) {
                    document.getElementById("<%= hfCommGroupID.ClientID %>").value = CommGrpID;
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").set_text(Name);
                    $find("<%= ucCommGroupForGrid.ClientID %>" + "_rcbCommGroups").commitChanges();
                    document.getElementById("<%=btnSelectgroup.ClientID %>").click();
                }

                function rbMergePlans_OnClientClicking(sender, args) {

                    if (document.getElementById("<%= hfCommGroupID.ClientID %>").value == "") {
                        alert("Please select a Group");
                        args.set_cancel(true);
                        return false;
                    }

                    if (($find("<%= rgMergeThisPlan.ClientID %>").get_selectedItems().length == 0) && ($find("<%= rgMergeTo.ClientID %>").get_selectedItems().length == 0)) {
                        alert("Please select Plans");
                        args.set_cancel(true);
                        return false;
                    }

                    var mergeFromPlanID = $find("<%=rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                    var mergeToPlanID = $find("<%=rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                    var MergefromPlanTypeId = $find("<%=rgMergeThisPlan.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_TYP_ID");
                    var MergeToPlanTypeID = $find("<%=rgMergeTo.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_TYP_ID");

                    if (mergeToPlanID == mergeFromPlanID) {
                        alert("Please select different plans");
                        args.set_cancel(true);
                        return false;
                    }
                    else if (MergefromPlanTypeId != MergeToPlanTypeID) {
                        alert("WARNING!!! The plan types do not match");
                        args.set_cancel(true);
                        return false;
                    }

                    if (!confirm("This operation can not be reversed.  Are you sure to continue?")) {
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        document.getElementById("<%= hfConfirm.ClientID %>").value = "Yes";
                    }
                }


                function rbMergeGroup_OnClientClicking(sender, args) {

                    if ($find("<%= ucCommGroupForGridMergeFrom.ClientID %>" + "_rcbCommGroups").get_value() == "") {
                        alert("Please select From Group");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= ucCommGroupForGridMergeTo.ClientID %>" + "_rcbCommGroups").get_value() == "") {
                        alert("Please select To Group");
                        args.set_cancel(true);
                        return false;
                    }

                    if ($find("<%= ucCommGroupForGridMergeFrom.ClientID %>" + "_rcbCommGroups").get_value() == $find("<%= ucCommGroupForGridMergeTo.ClientID %>" + "_rcbCommGroups").get_value()) {
                        alert("Please select different groups");
                        args.set_cancel(true);
                        return false;
                    }
                    else {
                        if (!confirm("This can not be reversed.  Are you sure to continue?")) {
                            args.set_cancel(true);
                            return false;
                        }
                        else {
                            document.getElementById("<%= hfMergeGroupConfirm.ClientID %>").value = "Yes";
                        }
                    }
                }
          
                    
            </script>
        </telerik:RadScriptBlock>
        <table id="tblMergeGroupsandPlans" runat="server">
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsMergeGroupsAndPlans" runat="server" resolvedrendermode="Classic"
                        MultiPageID="rmpMergeGroupsAndPlans" Width="100%" SelectedIndex="0">
                        <Tabs>
                            <telerik:RadTab Text="Merge Plans" Selected="True" PageViewID="rpvMergePlans" Value="MergePlan">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Merge Groups" PageViewID="rpvMergeGroups" Value="MergeGroup">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadMultiPage ID="rmpMergeGroupsAndPlans" runat="server" SelectedIndex="0">
                        <telerik:RadPageView ID="rpvMergePlans" runat="server">
                            <table id="tblPlans" runat="server">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                        ToolTip="Search Commission Groups" OnClientClick="return imgFind_OnClientClicked(this);" />
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblMergeGroups" Text="Name" runat="server"></asp:Label>
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td>
                                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                                                </td>
                                                <td width="10px">
                                                </td>
                                                <td align="left">
                                                    <telerik:RadButton ID="rbMergePlans" runat="server" Text="Merge" Wrap="false" OnClientClicking="rbMergePlans_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="tblMergeThisPlanFrom" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgMergeThisPlan" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="True" DataSourceID="edsMergePlansFrom"
                                                        AllowFilteringByColumn="False">
                                                        <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                                                            <ClientEvents OnGridCreated="rgMergeThisPlan_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_PLN_ID" CommandItemDisplay="Top"
                                                            ClientDataKeyNames="COMM_PLN_TYP_ID,COMM_PLN_ID" AllowMultiColumnSorting="true"
                                                            DataSourceID="edsMergePlansFrom" EditMode="Inplace">
                                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No Records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:Label ID="lblMergeFrom" runat="server" Text="Merge This Plan" />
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
                                                                <telerik:GridTemplateColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                                    HeaderText="Policy" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER"
                                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPolicy" runat="server" SkinID="NoBold" Text='<%# Eval("POLICY_NUMBER") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="COMM_PLN_ID" FilterControlAltText="Filter COMM_PLN_ID column"
                                                                    AllowFiltering="True" HeaderText="Plan ID" SortExpression="COMM_PLN_ID" UniqueName="COMM_PLN_ID"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblCommPlnID" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_PLN_ID") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLAN_TYPES.COMM_PLN_TYP_CODE column"
                                                                    HeaderText="Type" SortExpression="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" UniqueName="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE"
                                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblTypeCode" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PARTIES2.NAME" FilterControlAltText="Filter PARTIES2.NAME column"
                                                                    AllowFiltering="True" HeaderText="Name" SortExpression="PARTIES2.NAME" UniqueName="PARTIES2.NAME"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPartyName" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES2.NAME") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="180px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PARTIES1.PTY_NUM" FilterControlAltText="Filter PARTIES1.PTY_NUM column"
                                                                    HeaderText="Agent" SortExpression="PARTIES1.PTY_NUM" UniqueName="PARTIES1.PTY_NUM"
                                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPartyNum" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES1.PTY_NUM") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                    HeaderText="Effective Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                    DataType="System.DateTime" AllowFiltering="True" AutoPostBackOnFilter="true"
                                                                    FilterControlWidth="70%" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="110px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                                    HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AllowFiltering="True"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPtyID" runat="server" SkinID="NoBold" Text='<%# Eval("CREATED_BY") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="130px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsMergePlansFrom" runat="server" DefaultContainerName="CommissionEntities"
                                                        EnableFlattening="False" Include="PARTIES2,COMM_PLAN_TYPES,PARTIES1" OrderBy="it.COMM_PLAN_TYPES.COMM_PLN_TYP_CODE,it.POLICY_NUMBER,it.EFFECTIVE_DATE"
                                                        EntitySetName="COMM_PLANS" EntityTypeFilter="COMM_PLANS" Where="it.COMM_GRP_ID=@COMM_GRP_ID">
                                                        <WhereParameters>
                                                            <asp:ControlParameter ControlID="hfCommGroupID" Name="COMM_GRP_ID" PropertyName="Value"
                                                                DbType="Int32" DefaultValue="0" />
                                                        </WhereParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="tblFundAllocationFrom" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgFundAllocationFrom" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                                        AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                        GridLines="None" AllowSorting="True" DataSourceID="edsFundAllocationFrom">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgFundAllocationFrom_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_FND_ID" CommandItemDisplay="Top"
                                                            AllowMultiColumnSorting="true" DataSourceID="edsFundAllocationFrom">
                                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No Records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:Label ID="lblFundFrom" runat="server" Text="Fund Allocation" />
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
                                                                <telerik:GridTemplateColumn DataField="AGENT_REP_RECD_PERCENT" DataType="System.Decimal"
                                                                    FilterControlAltText="Filter AGENT_REP_RECD_PERCENT column" HeaderText="Agent Rep %"
                                                                    AllowFiltering="True" SortExpression="AGENT_REP_RECD_PERCENT" UniqueName="AGENT_REP_RECD_PERCENT"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAgentRep" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_RECD_PERCENT")) %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="AGENT_REP_COMM_PERCENT" DataType="System.Decimal"
                                                                    AllowFiltering="True" FilterControlAltText="Filter AGENT_REP_COMM_PERCENT column"
                                                                    HeaderText="Agent Comm %" SortExpression="AGENT_REP_COMM_PERCENT" UniqueName="AGENT_REP_COMM_PERCENT"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblAgentComm" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_COMM_PERCENT")) %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                                                                    HeaderText="Recipient" SortExpression="PARTIES.PTY_NUM" UniqueName="PARTIES.PTY_NUM"
                                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblRecipient" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.PTY_NUM") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER" FilterControlAltText="Filter COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER column"
                                                                    HeaderText="GL" SortExpression="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER" UniqueName="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowFiltering="True">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblGL" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="80px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="80px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PERCENTAGE" DataType="System.Decimal" FilterControlAltText="Filter PERCENTAGE column"
                                                                    HeaderText="ECS %" SortExpression="PERCENTAGE" UniqueName="PERCENTAGE" FilterControlWidth="70%"
                                                                    AllowFiltering="True" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEcsPercent" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("PERCENTAGE")) %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                    HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                    AllowFiltering="True" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                                    AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblEffDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                                    HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                                    AllowFiltering="True" AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                                    AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblTermDate" runat="server" SkinID="NoBold" Text='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsFundAllocationFrom" runat="server" DefaultContainerName="CommissionEntities"
                                                        OrderBy="it.PARTIES.PTY_NUM" EnableFlattening="False" Include="PARTIES,COMM_INTERFACE_ACCOUNTS"
                                                        EntitySetName="COMM_FUND_ALLOCATIONS">
                                                        <WhereParameters>
                                                            <asp:ControlParameter ControlID="rgMergeThisPlan" PropertyName="SelectedValue" DefaultValue="0"
                                                                DbType="Int32" />
                                                        </WhereParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="tblMergeThisPlanTo" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgMergeTo" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                                        AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                                        AllowSorting="True" DataSourceID="edsMergePlansTo">
                                                        <ClientSettings Selecting-AllowRowSelect="true" EnablePostBackOnRowClick="true">
                                                            <ClientEvents OnGridCreated="rgMergeTo_OnGridCreated" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_PLN_ID" CommandItemDisplay="Top"
                                                            ClientDataKeyNames="COMM_PLN_TYP_ID,COMM_PLN_ID" AllowMultiColumnSorting="true"
                                                            DataSourceID="edsMergePlansTo">
                                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No Records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:Label ID="lblMergeTo" runat="server" Text="Merge To" />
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
                                                                <telerik:GridTemplateColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                                    HeaderText="Policy" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER"
                                                                    AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToPolicy" runat="server" SkinID="NoBold" Text='<%# Eval("POLICY_NUMBER") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="COMM_PLN_ID" FilterControlAltText="Filter COMM_PLN_ID column"
                                                                    AllowFiltering="true" HeaderText="Plan ID" SortExpression="COMM_PLN_ID" UniqueName="COMM_PLN_ID"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToCommPlnID" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_PLN_ID") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="right" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLAN_TYPES.COMM_PLN_TYP_CODE column"
                                                                    HeaderText="Type" SortExpression="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" UniqueName="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE"
                                                                    AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToTypeCode" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PARTIES2.NAME" FilterControlAltText="Filter PARTIES2.NAME column"
                                                                    AllowFiltering="True" HeaderText="Name" SortExpression="PARTIES2.NAME" UniqueName="PARTIES2.NAME"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPartyName" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES2.NAME") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="180px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PARTIES1.PTY_NUM" FilterControlAltText="Filter PARTIES1.PTY_NUM column"
                                                                    HeaderText="Agent" SortExpression="PARTIES1.PTY_NUM" UniqueName="PARTIES1.PTY_NUM"
                                                                    AllowFiltering="True" FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblPartyNum" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES1.PTY_NUM") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="120px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                    HeaderText="Effective Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                                    AllowFiltering="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToEffDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="110px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                                                                    HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AllowFiltering="true"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToPtyID" runat="server" SkinID="NoBold" Text='<%# Eval("CREATED_BY") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="130px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsMergePlansTo" runat="server" DefaultContainerName="CommissionEntities"
                                                        EnableFlattening="False" Include="PARTIES2,COMM_PLAN_TYPES,PARTIES1" OrderBy="it.COMM_PLAN_TYPES.COMM_PLN_TYP_CODE,it.POLICY_NUMBER,it.EFFECTIVE_DATE"
                                                        EntitySetName="COMM_PLANS" EntityTypeFilter="COMM_PLANS" Where="it.COMM_GRP_ID=@COMM_GRP_ID">
                                                        <WhereParameters>
                                                            <asp:ControlParameter ControlID="hfCommGroupID" Name="COMM_GRP_ID" PropertyName="Value"
                                                                DbType="Int32" DefaultValue="0" />
                                                        </WhereParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                        <table id="FundAllocationTo" runat="server">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgFundAllocationTo" runat="server" CellSpacing="-1" AllowMultiColumnSorting="true"
                                                        GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowSorting="True" AllowFilteringByColumn="false"
                                                        DataSourceID="edsFundAllocationTo">
                                                        <ClientSettings Selecting-AllowRowSelect="true">
                                                            <ClientEvents OnGridCreated="rgFundAllocationTo_OnGridCreated" />
                                                            <Selecting AllowRowSelect="True" />
                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        </ClientSettings>
                                                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="COMM_FND_ID" CommandItemDisplay="Top"
                                                            AllowMultiColumnSorting="true" DataSourceID="edsFundAllocationTo">
                                                            <CommandItemSettings ShowAddNewRecordButton="false" />
                                                            <NoRecordsTemplate>
                                                                <center>
                                                                    No Records to display.</center>
                                                            </NoRecordsTemplate>
                                                            <CommandItemTemplate>
                                                                <table width="100%">
                                                                    <tr>
                                                                        <td style="white-space: nowrap;">
                                                                            <asp:Label ID="lblFundFrom" runat="server" Text="Fund Allocation" />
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
                                                                <telerik:GridTemplateColumn DataField="AGENT_REP_RECD_PERCENT" DataType="System.Decimal"
                                                                    FilterControlAltText="Filter AGENT_REP_RECD_PERCENT column" HeaderText="Agent Rep %"
                                                                    AllowFiltering="true" SortExpression="AGENT_REP_RECD_PERCENT" UniqueName="AGENT_REP_RECD_PERCENT"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToAgentRep" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_RECD_PERCENT")) %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="AGENT_REP_COMM_PERCENT" DataType="System.Decimal"
                                                                    FilterControlAltText="Filter AGENT_REP_COMM_PERCENT column" HeaderText="Agent Comm %"
                                                                    AllowFiltering="true" SortExpression="AGENT_REP_COMM_PERCENT" UniqueName="AGENT_REP_COMM_PERCENT"
                                                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToAgentComm" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AGENT_REP_COMM_PERCENT")) %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter PARTIES.PTY_NUM column"
                                                                    HeaderText="Recipient" SortExpression="PARTIES.PTY_NUM" UniqueName="PARTIES.PTY_NUM"
                                                                    AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToRecipient" runat="server" SkinID="NoBold" Text='<%# Eval("PARTIES.PTY_NUM") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="150px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER" FilterControlAltText="Filter COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER column"
                                                                    HeaderText="GL" SortExpression="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER" UniqueName="COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER"
                                                                    AllowFiltering="true" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToGL" runat="server" SkinID="NoBold" Text='<%# Eval("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER") %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="PERCENTAGE" DataType="System.Decimal" FilterControlAltText="Filter PERCENTAGE column"
                                                                    HeaderText="ECS %" SortExpression="PERCENTAGE" UniqueName="PERCENTAGE" FilterControlWidth="70%"
                                                                    AllowFiltering="true" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToEcsPercent" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("PERCENTAGE")) %>'></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                                                        Width="60px" />
                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="60px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter EFFECTIVE_DATE column"
                                                                    HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                                    AllowFiltering="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToEffDate" runat="server" SkinID="NoBold" Text='<%# Bind("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridTemplateColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter TERMINATION_DATE column"
                                                                    HeaderText="Term Date" SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE"
                                                                    AutoPostBackOnFilter="true" FilterControlWidth="70%" DataType="System.DateTime"
                                                                    AllowFiltering="true" AllowSorting="true">
                                                                    <ItemTemplate>
                                                                        <asp:Label ID="lblToTermDate" runat="server" SkinID="NoBold" Text='<%# Bind("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                                                    </ItemTemplate>
                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                                        Width="90px" />
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                                </telerik:GridTemplateColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                    <asp:EntityDataSource ID="edsFundAllocationTo" runat="server" DefaultContainerName="CommissionEntities"
                                                        OrderBy="it.PARTIES.PTY_NUM" EnableFlattening="False" Include="COMM_INTERFACE_ACCOUNTS,PARTIES"
                                                        EntitySetName="COMM_FUND_ALLOCATIONS">
                                                        <WhereParameters>
                                                            <asp:ControlParameter ControlID="rgMergeTo" PropertyName="SelectedValue" DefaultValue="0"
                                                                DbType="Int32" />
                                                        </WhereParameters>
                                                    </asp:EntityDataSource>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                    <td>
                                        <UC:ucSearchCommGroups ID="ucSearchCommGroups" runat="server" />
                                        <asp:HiddenField ID="hfMergeGroupConfirm" runat="server" />
                                        <asp:HiddenField ID="hfCommGroupID" runat="server" />
                                        <asp:HiddenField ID="hfConfirm" runat="server" />
                                        <asp:Button ID="btnSelectgroup" runat="server" Style="display: none;" />
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvMergeGroups" runat="server">
                            <table id="tblGroups" runat="server">
                                <tr>
                                    <td>
                                        <table>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblMergeThis" Text="Merge This" runat="server"></asp:Label>
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td>
                                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGridMergeFrom" runat="server" TabIndex="1" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblMergeTo" Text="To" runat="server"></asp:Label>
                                                </td>
                                                <td width="5px">
                                                </td>
                                                <td>
                                                    <UC:ucCommGroupForGrid ID="ucCommGroupForGridMergeTo" runat="server" TabIndex="2" />
                                                </td>
                                            </tr>
                                            <tr>
                                                <td align="left">
                                                    <telerik:RadButton ID="rbMergeGroup" runat="server" Text="Merge" Wrap="false" OnClientClicking="rbMergeGroup_OnClientClicking">
                                                    </telerik:RadButton>
                                                </td>
                                            </tr>
                                        </table>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
