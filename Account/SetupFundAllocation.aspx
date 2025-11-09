<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupFundAllocation.aspx.vb"
    Inherits="Account_SetupFundAllocation" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmSetupFundAllocation" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmSetupFundAllocation" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupFundAllocation" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramSetupFundAllocation" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFundAllocation">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFundAllocation" LoadingPanelID="ralpSetupFundAllocation" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbChargePostingQuery" runat="server">
            <script type="text/javascript">

                var valOnDelFlag = "Y", deleteButton;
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

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                }

                function rgPlans_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;
                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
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
                    var decideHeight = browserWinHeight / 3.3;
                    if (decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = decideHeight + "px";
                    if (sender.get_id().indexOf("rgPlans") != -1) {
                        if ($find("<%= rgPlans.ClientID %>").get_masterTableView() != null) {
                            if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                $find("<%= rgPlans.ClientID %>").GridDataDiv.scrollTop = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                }

                function rgPlans_OnCommand(sender, args) {
                    if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if ($find("<%= rmSetupFundAlloc.ClientID %>").get_selectedIndex() == 0) {
                            var rgTreatiesInsertItem = $find("<%= rgTreaties.ClientID %>").get_masterTableView().get_insertItem();
                            if (rgTreatiesInsertItem != null) {
                                alert("Please save or cancel the changes.");
                                args.set_cancel(true);
                            }
                        }
                        else {
                            var rgFeeAllocInsertItem = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_insertItem();
                            var rgFeeAllocEditItemLength = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_editItems().length;
                            if (rgFeeAllocInsertItem != null || rgFeeAllocEditItemLength != 0) {
                                alert("Please save or cancel the changes.");
                                args.set_cancel(true);
                            }
                        }
                    }
                }

                function rgPlans_OnRowDeselecting(sender, args) {
                    if ($find("<%= rmSetupFundAlloc.ClientID %>").get_selectedIndex() == 0) {
                        var rgTreatiesInsertItem = $find("<%= rgTreaties.ClientID %>").get_masterTableView().get_insertItem();
                        if (rgTreatiesInsertItem != null) {
                            args.set_cancel(true);
                        }
                    }
                    else {
                        var rgFeeAllocInsertItem = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_insertItem();
                        var rgFeeAllocEditItemLength = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_editItems().length;
                        if (rgFeeAllocInsertItem != null || rgFeeAllocEditItemLength != 0) {
                            args.set_cancel(true);
                        }
                    }
                }

                function rgPlans_OnRowClick(sender, args) {
                    args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = true;
                    if ($find("<%= rmSetupFundAlloc.ClientID %>").get_selectedIndex() == 0) {
                        var rgTreatiesInsertItem = $find("<%= rgTreaties.ClientID %>").get_masterTableView().get_insertItem();
                        if (rgTreatiesInsertItem != null) {
                            alert("Please save or cancel the changes.");
                            args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;
                        }
                    }
                    else {
                        var rgFeeAllocInsertItem = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_insertItem();
                        var rgFeeAllocEditItemLength = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_editItems().length;
                        if (rgFeeAllocInsertItem != null || rgFeeAllocEditItemLength != 0) {
                            alert("Please save or cancel the changes.");
                            args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;
                        }
                    }
                }

                function rgFeeTypes_OnRowDeselecting(sender, args) {
                    var rgFeeAllocInsertItem = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_insertItem();
                    var rgFeeAllocEditItemLength = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_editItems().length;
                    if (rgFeeAllocInsertItem != null || rgFeeAllocEditItemLength != 0) {
                        args.set_cancel(true);
                    }
                }

                function rgFeeTypes_OnRowClick(sender, args) {
                    args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = true;
                    var rgFeeAllocInsertItem = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_insertItem();
                    var rgFeeAllocEditItemLength = $find("<%= rgFeeAllocation.ClientID %>").get_masterTableView().get_editItems().length;
                    if (rgFeeAllocInsertItem != null || rgFeeAllocEditItemLength != 0) {
                        alert("Please save or cancel the changes.");
                        args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;
                    }
                }

                function rbSourcePlanFind_OnClientClicked(sender, args) {
                    BindSourcePlan();
                }

                function rgSourcePlans_OnCommand(sender, args) {
                    BindSourcePlan();
                    args.set_cancel(true);
                }

                function BindSourcePlan() {
                    var SortExp;
                    $find("<%=ralpSetupFundAllocation.ClientID %>").show("<%=rgSourcePlans.ClientID %>");
                    var filterCond = "";
                    var masterTableView = $find("<%=rgSourcePlans.ClientID %>").get_masterTableView();

                    if ($find("<%= rtbPlnNum.ClientID %>").get_value() != "")
                        filterCond = filterCond + " AND Pln_num like '" + $find("<%= rtbPlnNum.ClientID %>").get_value() + "%'";
                    if ($find("<%= rdpPlnEffDate.ClientID %>").get_selectedDate() != null)
                        filterCond = filterCond + " AND Effective_date = '" + $find("<%= rdpPlnEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
                    if ($find("<%= rdpTermDate.ClientID %>").get_selectedDate() != null)
                        filterCond = filterCond + " AND Termination_date = '" + $find("<%= rdpTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + "'";
                    if ($find("<%= rtbDesc.ClientID %>").get_value() != "")
                        filterCond = filterCond + " AND Description like '" + $find("<%= rtbDesc.ClientID %>").get_value() + "%'";
                    if (masterTableView.get_sortExpressions().toString() == "")
                        SortExp = "effective_date desc, termination_date desc, pln_num";
                    else
                        SortExp = masterTableView.get_sortExpressions().toString();
                    wsBackStage.GetPlans(document.getElementById("<%= hfGrpID.ClientID %>").value, SortExp, filterCond, GetPlansSuccess, GetPlansFailure);
                }

                function GetPlansSuccess(PlanList) {
                    var rgSourcePlans = $find("<%=rgSourcePlans.ClientID %>").get_masterTableView();
                    if (PlanList.length > 0) {
                        if (PlanList[0].ErrMsg == "SUCCESS") {
                            rgSourcePlans.set_dataSource(PlanList);
                            rgSourcePlans.dataBind();
                        }
                        else {
                            alert(PlanList[0].ErrMsg);
                        }
                    }
                    else {
                        EmptyGrid();
                    }
                    rgPlans_OnGridCreated($find('<%= rgSourcePlans.ClientID %>'), '');
                    $find("<%= rwSourcePlan.ClientID %>").set_height(document.getElementById("<%= tblSourcePlan.ClientID %>").clientHeight + 50);
                    $find("<%=ralpSetupFundAllocation.ClientID %>").hide("<%=rgSourcePlans.ClientID %>");
                }

                function GetPlansFailure(result) {
                    alert(result.get_message());
                    $find("<%=ralpSetupFundAllocation.ClientID %>").hide("<%=rgSourcePlans.ClientID %>");
                }

                function rgSourcePlans_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfSourcePlnId.ClientID %>").value = args.get_tableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("PLN_ID");
                    $find("<%= rwSourcePlan.ClientID %>").close();
                    $find("<%= rbHidden.ClientID %>").click();
                }

                function rbCopyFrom_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value != 0 && $find("rgPlans").get_masterTableView().get_selectedItems().length != 0) {
                        $find("<%= rtbPlnNum.ClientID %>").set_value("");
                        $find("<%= rdpPlnEffDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpTermDate.ClientID %>").set_selectedDate("");
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        $find("<%= rwSourcePlan.ClientID %>").show();
                        BindSourcePlan();
                    }
                    else
                        alert("Please select a Plan");
                    args.set_cancel(true);
                }

                function EmptyGrid() {
                    $find("<%=rgSourcePlans.ClientID %>").get_masterTableView().set_dataSource(new Array);
                    $find("<%=rgSourcePlans.ClientID %>").get_masterTableView().dataBind();
                }

                function rcbParties_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbParties_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                            return false;
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("Problem in getting Parties. Please contact Administrator");
                                return false;
                            }
                        }
                    }
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGlAcc_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGlAcc_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                            return false;
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("Problem in getting GL Accounts. Please contact Administrator");
                                return false;
                            }
                        }
                    }
                }

                function rcbTreaties_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["effDate"] = new Date($find("rgPlans").get_masterTableView().get_selectedItems()[0].get_element().cells[2].innerHTML).format("dd-MMM-yyyy");
                    args.get_context()["termDate"] = new Date($find("rgPlans").get_masterTableView().get_selectedItems()[0].get_element().cells[3].innerHTML).format("dd-MMM-yyyy");
                }

                function rcbTreaties_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            alert("Session Expired");
                            return false;
                        }
                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.get_items().clear();
                                sender.hideDropDown();
                                alert("Problem in getting Groups. Please contact Administrator");
                                return false;
                            }
                        }
                    }
                }

                function rntbPercentage_OnBlur(sender, args) {
                    var perctge = parseFloat(sender.get_value());
                    if (perctge != "") {
                        if (perctge < -999.999 || perctge > 999.999) {
                            alert("Field must be of form 999D999%");
                            sender.set_value("");
                            sender.focus();
                        }
                    }
                }

                function rcbParties_OnClientLoad(sender, args) {
                    if (document.getElementById("<%= hfComboBoxName.ClientID %>").value != "") {
                        sender.set_text(document.getElementById("<%= hfComboBoxName.ClientID %>").value.split("|")[0]);
                    }
                }

                function rcbGlAcc_OnClientLoad(sender, args) {
                    if (document.getElementById("<%= hfComboBoxName.ClientID %>").value != "") {
                        sender.set_text(document.getElementById("<%= hfComboBoxName.ClientID %>").value.split("|")[1]);
                    }
                }

                function rcbTreaties_OnClientLoad(sender, args) {
                    if (document.getElementById("<%= hfComboNameTreaty.ClientID %>").value != "") {
                        sender.set_text(document.getElementById("<%= hfComboNameTreaty.ClientID %>").value);
                    }
                }

                function OnDeleteClick(sender, pty_num) {
                    if (valOnDelFlag == "Y") {
                        if (confirm("Are you sure you want to delete - " + pty_num) == false)
                            return false;
                    }
                    if (document.getElementById("<%= hfSuperUserFlag.ClientID %>").value == "Y" && valOnDelFlag == "Y") {
                        var pln_id = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_dataItems()[$find("rgPlans").get_masterTableView().get_selectedItems()[0].get_itemIndex()].getDataKeyValue("PLN_ID");
                        PageMethods.CheckFundAllocTxns(pln_id, CheckFundAllocTxnsSuccess, CheckFundAllocTxnsFailure);
                        deleteButton = sender;
                        return false;
                    }
                    valOnDelFlag = "Y";
                }

                function CheckFundAllocTxnsSuccess(retVal) {
                    if (retVal == "SUCCESS") {
                        if (confirm("There are transactions on this record. Please verify before OVERRIDE") == false)
                            return false;
                        else {
                            valOnDelFlag = "N";
                            deleteButton.click();
                        }
                    }
                    else if (retVal != "FAILURE") {
                        alert(retVal);
                        return false;
                    }
                    else {
                        valOnDelFlag = "N";
                        deleteButton.click();
                    }
                }

                function CheckFundAllocTxnsFailure(result) {
                    alert(result.get_message());
                    return false;
                }

                function ibAddTreaty_OnClientClick(sender) {
                    if (document.getElementById("<%= hfGrpID.ClientID %>").value == 0 || $find("rgPlans").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a plan");
                        return false;
                    }
                    else if ((sender.id.toString().indexOf("ibAddFeeAlloc") != -1 || sender.id.toString().indexOf("lbAddFeeAlloc") != -1) && $find("<%= rgFeeTypes.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select a Fee Type");
                        return false;
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8 || keyCode === 13) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFundAllocation" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td style="width: 45px;">
                    <asp:Label ID="lblGroup" Text="Group:" runat="server"></asp:Label>
                </td>
                <td style="width: 155px">
                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                </td>
                <td>
                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="350px"
                        onkeydown="PreventBackSpaceTemp(this,event)">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td colspan="3">
                    <telerik:RadGrid ID="rgPlans" runat="server" AutoGenerateColumns="False" Width="940px"
                        AllowFilteringByColumn="false" AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        DataSourceID="sdsPlans">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Scrolling FrozenColumnsCount="3" AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                            <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnRowDeselecting="rgPlans_OnRowDeselecting"
                                OnRowClick="rgPlans_OnRowClick" OnCommand="rgPlans_OnCommand" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="PLN_ID" ClientDataKeyNames="PLN_ID" TableLayout="Fixed"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top" PageSize="50" AllowPaging="true">
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblPlans" runat="server" Text="Plans" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbPlanClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 63px" align="right">
                                            <asp:LinkButton ID="lbPlanFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="PLN_NUM" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Plan Num" UniqueName="PLN_NUM" FilterControlWidth="110px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="DESCRIPTION" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Description" UniqueName="DESCRIPTION"
                                    FilterControlWidth="210px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="250px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Eff Date" UniqueName="EFFECTIVE_DATE"
                                    DataType="System.DateTime" FilterControlWidth="70px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Term Date" UniqueName="TERMINATION_DATE"
                                    DataType="System.DateTime" FilterControlWidth="70px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PLN_FND_TYP_CODE" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Funding" UniqueName="PLN_FND_TYP_CODE"
                                    FilterControlWidth="110px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PLN_TYP_CODE" FilterControlAltText="Filter column column"
                                    AutoPostBackOnFilter="true" HeaderText="Type" UniqueName="PLN_TYP_CODE" FilterControlWidth="110px">
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsPlans" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
                                                            p.pln_num
                                                            ,p.pln_id
                                                            ,p.description
                                                            ,TO_CHAR(p.effective_date,'MM-dd-yyyy') effective_date
                                                            ,TO_CHAR(p.termination_date,'MM-dd-yyyy') termination_date
                                                            ,pft.pln_fnd_typ_code
                                                            ,pt.pln_typ_code                                                            
                                                        FROM
                                                            plans p
                                                            JOIN plan_funding_types pft ON(pft.pln_fnd_id=p.pln_fnd_id)
                                                            JOIN plan_types pt ON(pt.pln_typ_id=p.pln_typ_id)
                                                        WHERE
                                                            p.grp_id=:P_GRP_ID
                                                        ORDER BY
                                                            p.effective_date desc, p.termination_date desc, p.pln_num
                                                            ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfGrpID" Name="P_GRP_ID" DefaultValue="0" PropertyName="Value" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <asp:HiddenField ID="hfGrpID" runat="server" Value="0" />
                    <telerik:RadButton ID="rbHidden" runat="server" AutoPostBack="true" Style="display: none;">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr id="trCopyFrom" runat="server">
                <td>
                    <telerik:RadButton ID="rbCopyFrom" runat="server" Text="Copy from" OnClientClicking="rbCopyFrom_OnClientClicking"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="3">
                    <telerik:RadTabStrip ID="rtsSetupFundAlloc" runat="server" MultiPageID="rmSetupFundAlloc"
                        AutoPostBack="true" ResolvedRenderMode="Classic" SelectedIndex="0">
                        <Tabs>
                            <telerik:RadTab Text="Treaties" Value="T" PageViewID="rpvTreaties" Selected="true">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Fee Types" Value="FT" PageViewID="rpvFeeTypes">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmSetupFundAlloc" runat="server" Width="100%" SelectedIndex="0"
                        RenderSelectedPageOnly="true">
                        <telerik:RadPageView ID="rpvTreaties" runat="server" Width="100%">
                            <table>
                                <tr>
                                    <td style="vertical-align: top;">
                                        <telerik:RadGrid ID="rgTreaties" runat="server" Width="350px" AutoGenerateColumns="False"
                                            ValidationSettings-ValidationGroup="vgTreaties" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                                            AllowAutomaticInserts="true" AllowSorting="true" AllowAutomaticDeletes="true">                                            
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgPlans_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="FND_ALL_ID,TRY_ID" ClientDataKeyNames="FND_ALL_ID"
                                                TableLayout="Fixed" CommandItemDisplay="Top" EditMode="InPlace">
                                                <CommandItemTemplate>
                                                    <table width="100%" runat="server">
                                                        <tr>
                                                            <td id="tdAddTreaty" runat="server" style="width: 20px">
                                                                <asp:ImageButton ID="ibAddTreaty" runat="server" OnClientClick="return ibAddTreaty_OnClientClick(this)"
                                                                    CommandName="InitInsert" ImageUrl="~\Picture\AddRecord.gif" ToolTip="Add Treaty" />
                                                            </td>
                                                            <td>
                                                                <asp:LinkButton ID="lbAddTreaty" runat="server" OnClientClick="return ibAddTreaty_OnClientClick(this)"
                                                                    Text="Add Treaty" CommandName="InitInsert"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="TreatiesCommandColumn"
                                                        ItemStyle-Wrap="false" InsertText="Save" UpdateText="Save">
                                                        <HeaderStyle VerticalAlign="Top" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="TREATIES.DESCRIPTION" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Treaty" UniqueName="TREATIES.DESCRIPTION"
                                                        FilterControlWidth="80px" SortExpression="TREATIES.DESCRIPTION">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbTreaties" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                                OnClientLoad="rcbTreaties_OnClientLoad" Height="300px" Width="200px" MarkFirstMatch="true" 
                                                                OnClientItemsRequested="rcbTreaties_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                                AppendDataBoundItems="true" OnClientItemsRequesting="rcbTreaties_OnClientItemsRequesting"
                                                                EnableLoadOnDemand="true" DropDownWidth="380px" Filter="StartsWith" TabIndex="61">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 190px">
                                                                                <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 80px">
                                                                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                                            </td>
                                                                            <td align="left">
                                                                                <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                                                       <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 180px; vertical-align:top">
                                                                                               #= Text #
                                                                                               </td>
                                                                                            <td align="left" style="width: 90px; vertical-align:top" >
                                                                                                #= Attributes.effDate #     
                                                                                             </td>
                                                                                              <td align="left" style="vertical-align:top">
                                                                                                #= Attributes.termDate #     
                                                                                             </td>                                                                                              
                                                                                            </tr>
                                                                                        </table>
                                                                </ClientItemTemplate>
                                                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetTreaties">
                                                                </WebServiceSettings>
                                                            </telerik:RadComboBox>
                                                            <asp:RequiredFieldValidator ID="rfvTreaties" runat="server" ControlToValidate="rcbTreaties"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgTreaties">Please select Treaty</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblTreaties" runat="server" Text='<%# Eval("TREATIES.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                                        ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="TREATIES.DESCRIPTION">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsTreaties" runat="server" DefaultContainerName="AccFundAlloc"
                                            EnableDelete="true" EnableFlattening="False" EnableInsert="true"
                                            EntitySetName="PLAN_FUND_ALLOCATIONS" Include="TREATIES" OrderBy="it.TREATIES.DESCRIPTION">
                                        </asp:EntityDataSource>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadGrid ID="rgPercentages" runat="server" Width="650px" AutoGenerateColumns="False"
                                            ValidationSettings-ValidationGroup="vgPerc" AllowSorting="true" GroupPanelPosition="Top"
                                            ResolvedRenderMode="Classic">
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgPlans_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="TRY_DTL_ID" TableLayout="Fixed" CommandItemDisplay="Top"
                                                AllowMultiColumnSorting="true">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblPerc" Text="Percentages" runat="server" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbPlanClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 63px" align="right">
                                                                <asp:LinkButton ID="lbPlanFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter column column"
                                                        HeaderText="Party Num" UniqueName="PARTIES.PTY_NUM" AutoPostBackOnFilter="true"
                                                        FilterControlWidth="160px">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridTemplateColumn DataField="PERCENTAGE" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Percentage" UniqueName="PERCENTAGE" FilterControlWidth="60px"
                                                        SortExpression="PERCENTAGE">
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPercentage" runat="server" Text='<%# Eval("PERCENTAGE","{0:N}") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                            <asp:Label ID="Label1" runat="server" Text="%" SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridBoundColumn DataField="INTERFACE_ACCOUNTS.GL_ACCOUNT" FilterControlAltText="Filter column column"
                                                        HeaderText="GL Account" UniqueName="INTERFACE_ACCOUNTS.GL_ACCOUNT" FilterControlWidth="60px"
                                                        AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="EFFECTIVE_DATE" FilterControlAltText="Filter column column"
                                                        DataFormatString="{0:MM-dd-yyyy}" HeaderText="Eff Date" UniqueName="EFFECTIVE_DATE"
                                                        FilterControlWidth="60px" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="TERMINATION_DATE" FilterControlAltText="Filter column column"
                                                        DataFormatString="{0:MM-dd-yyyy}" HeaderText="Term Date" UniqueName="TERMINATION_DATE"
                                                        FilterControlWidth="60px" AutoPostBackOnFilter="true">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsPercentages" runat="server" DefaultContainerName="AccFundAlloc"
                                            OrderBy="it.EFFECTIVE_DATE desc,it.PARTIES.PTY_NUM" EnableDelete="false" EnableFlattening="False"
                                            EnableInsert="false" EnableUpdate="false" EntitySetName="TREATY_TIER_DETAILS"
                                            Include="PARTIES,INTERFACE_ACCOUNTS,TREATY_TIERS">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvFeeTypes" runat="server" Width="100%">
                            <table>
                                <tr>
                                    <td style="vertical-align: top;">
                                        <telerik:RadGrid ID="rgFeeTypes" runat="server" Width="200px" AutoGenerateColumns="False"
                                            AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic">
                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnRowDeselecting="rgFeeTypes_OnRowDeselecting"
                                                    OnRowClick="rgFeeTypes_OnRowClick" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="FEE_TYP_ID" TableLayout="Fixed" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFeeTypes" Text="Fee Types" runat="server" SkinID="NoBold"></asp:Label>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridBoundColumn DataField="FEE_CODE" FilterControlAltText="Filter column column"
                                                        HeaderText="Fee Type" UniqueName="FEE_CODE">
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsFeeTypes" runat="server" DefaultContainerName="AccFundAlloc"
                                            OrderBy="it.FEE_CODE" EnableDelete="false" EnableFlattening="False" EnableInsert="false"
                                            EnableUpdate="false" EntitySetName="FEE_TYPES" Include="PLAN_FEE_TYPES">
                                        </asp:EntityDataSource>
                                    </td>
                                    <td style="vertical-align: top;">
                                        <telerik:RadGrid ID="rgFeeAllocation" runat="server" Width="710px" AutoGenerateColumns="False"
                                            ValidationSettings-ValidationGroup="vgFeeAlloc" AllowAutomaticDeletes="true"
                                            AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticInserts="true"
                                            AllowAutomaticUpdates="true">
                                            <ClientSettings>
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                <ClientEvents OnGridCreated="rgPlans_OnGridCreated" />
                                                <Selecting AllowRowSelect="true" />
                                            </ClientSettings>
                                            <MasterTableView DataKeyNames="FND_ALL_ID" TableLayout="Fixed" EditMode="InPlace"
                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                <CommandItemTemplate>
                                                    <table width="100%" runat="server">
                                                        <tr>
                                                            <td id="tdAdd" runat="server" style="width: 20px">
                                                                <asp:ImageButton ID="ibAddFeeAlloc" runat="server" OnClientClick="return ibAddTreaty_OnClientClick(this)"
                                                                    CommandName="InitInsert" ImageUrl="~\Picture\AddRecord.gif" ToolTip="Add Fee Allocation" />
                                                            </td>
                                                            <td>
                                                                <asp:LinkButton ID="lbAddFeeAlloc" Text="Add Fee Allocation" OnClientClick="return ibAddTreaty_OnClientClick(this)"
                                                                    runat="server" CommandName="InitInsert"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 70px" align="right">
                                                                <asp:LinkButton ID="lbPlanClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 63px" align="right">
                                                                <asp:LinkButton ID="lbPlanFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                            </td>
                                                            <td style="width: 20px" align="right">
                                                                <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </CommandItemTemplate>
                                                <Columns>
                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="FeeAllocCommandColumn"
                                                        ItemStyle-Wrap="false" InsertText="Save" UpdateText="Save">
                                                        <HeaderStyle VerticalAlign="Top" Width="50px" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" />
                                                    </telerik:GridEditCommandColumn>
                                                    <telerik:GridTemplateColumn DataField="PARTIES.PTY_NUM" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Party Num" UniqueName="PARTIES.PTY_NUM"
                                                        FilterControlWidth="160px" SortExpression="PARTIES.PTY_NUM">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbParties" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                                EnableVirtualScrolling="true" Height="300px" Width="180px" MarkFirstMatch="true"
                                                                OnClientKeyPressing="OnClientKeyPressing" OnClientLoad="rcbParties_OnClientLoad"
                                                                AppendDataBoundItems="true" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbParties_OnClientItemsRequesting"
                                                                OnClientItemsRequested="rcbParties_OnClientItemsRequested" DropDownWidth="580px"
                                                                Filter="StartsWith" TabIndex="71">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 110px">
                                                                                <asp:Label ID="lblPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 240px">
                                                                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                                                            </td>
                                                                            <td align="left" style="width: 180px">
                                                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 110px; vertical-align:top">
                                                                            #= Text #
                                                                            </td>
                                                                            <td align="left" style="width: 240px; vertical-align:top" >
                                                                            #= Attributes.name #     
                                                                            </td>
                                                                            <td align="left" style="vertical-align:top">
                                                                            #= Attributes.firstName #     
                                                                            </td>                                                                                              
                                                                        </tr>
                                                                    </table>
                                                                </ClientItemTemplate>
                                                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetParties">
                                                                </WebServiceSettings>
                                                            </telerik:RadComboBox>
                                                            <asp:RequiredFieldValidator ID="rfvParties" runat="server" ControlToValidate="rcbParties"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgFeeAlloc">Please select Party</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblParties" runat="server" Text='<%# Eval("PARTIES.PTY_NUM") %>' SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INTERFACE_ACCOUNTS.GL_ACCOUNT" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Gl Account" UniqueName="INTERFACE_ACCOUNTS.GL_ACCOUNT"
                                                        FilterControlWidth="70px" SortExpression="INTERFACE_ACCOUNTS.GL_ACCOUNT">
                                                        <EditItemTemplate>
                                                            <telerik:RadComboBox ID="rcbGlAcc" runat="server" EmptyMessage="Select" ChangeTextOnKeyBoardNavigation="true"
                                                                Height="300px" Width="100px" MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing"
                                                                OnClientLoad="rcbGlAcc_OnClientLoad" AppendDataBoundItems="true" EnableLoadOnDemand="true"
                                                                OnClientItemsRequesting="rcbGlAcc_OnClientItemsRequesting" OnClientItemsRequested="rcbGlAcc_OnClientItemsRequested"
                                                                DropDownWidth="150px" Filter="StartsWith" TabIndex="72">
                                                                <HeaderTemplate>
                                                                    <table>
                                                                        <tr>
                                                                            <td align="left" style="width: 140px">
                                                                                <asp:Label ID="lblGLAcc" runat="server" Text="Gl Account"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                                                       <table>
                                                                                           <tr>
                                                                                             <td align="left" style="width: 140px; vertical-align:top">
                                                                                               #= Text #
                                                                                               </td>                                                                                                                                                                                    
                                                                                            </tr>
                                                                                        </table>
                                                                </ClientItemTemplate>
                                                                <WebServiceSettings Path="../wsAccount.asmx" Method="GetGlAccounts">
                                                                </WebServiceSettings>
                                                            </telerik:RadComboBox>
                                                            <asp:RequiredFieldValidator ID="rfvGlAcc" runat="server" ControlToValidate="rcbGlAcc"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgFeeAlloc">Please select GL Account</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblGLAccount" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.GL_ACCOUNT") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="PERCENTAGE" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Percentage" UniqueName="PERCENTAGE" FilterControlWidth="70px"
                                                        SortExpression="PERCENTAGE">
                                                        <EditItemTemplate>
                                                            <telerik:RadNumericTextBox ID="rntbPercentage" runat="server" Text='<%# Bind("PERCENTAGE") %>'
                                                                Width="100px" Type="Percent" TabIndex="73">
                                                                <NumberFormat DecimalDigits="3" />
                                                                <ClientEvents OnBlur="rntbPercentage_OnBlur" />
                                                            </telerik:RadNumericTextBox>
                                                            <asp:RequiredFieldValidator ID="rfvPerc" runat="server" ControlToValidate="rntbPercentage"
                                                                Display="Dynamic" ForeColor="Red" ValidationGroup="vgFeeAlloc">Please enter Percentage</asp:RequiredFieldValidator>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblPercentage" runat="server" Text='<%# Eval("PERCENTAGE","{0:n3}") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                            <asp:Label ID="Label1" runat="server" Text="%" SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="110px" />
                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridTemplateColumn DataField="INTERFACE_ACCOUNTS.DESCRIPTION" FilterControlAltText="Filter TemplateColumn1 column"
                                                        AutoPostBackOnFilter="true" HeaderText="Description" UniqueName="DESCRIPTION"
                                                        FilterControlWidth="160px" SortExpression="INTERFACE_ACCOUNTS.DESCRIPTION">
                                                        <EditItemTemplate>
                                                            <asp:Label ID="lblDescEdit" runat="server" SkinID="NoBold"></asp:Label>
                                                        </EditItemTemplate>
                                                        <ItemTemplate>
                                                            <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("INTERFACE_ACCOUNTS.DESCRIPTION") %>'
                                                                SkinID="NoBold"></asp:Label>
                                                        </ItemTemplate>
                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="200px" />
                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridTemplateColumn>
                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Delete"
                                                        ConfirmTextFormatString="Are you sure you want to delete - {0}?" ConfirmTextFields="PARTIES.PTY_NUM">
                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="35px" Wrap="True" />
                                                    </telerik:GridButtonColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                        <asp:EntityDataSource ID="edsFeeAllocation" runat="server" DefaultContainerName="AccFundAlloc"
                                            OrderBy="it.PARTIES.PTY_NUM" EnableDelete="true" EnableFlattening="False" EnableInsert="true"
                                            EnableUpdate="true" EntitySetName="PLAN_FUND_ALLOCATIONS" Include="PARTIES,INTERFACE_ACCOUNTS">
                                        </asp:EntityDataSource>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                    <asp:HiddenField ID="hfSourcePlnId" runat="server" Value="0" />
                    <asp:HiddenField ID="hfSuperUserFlag" runat="server" Value="N" />
                    <asp:HiddenField ID="hfComboBoxName" runat="server" Value="" />
                    <asp:HiddenField ID="hfComboNameTreaty" runat="server" Value="" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwSourcePlan" runat="server" Title="Plans" Width="680px" Height="400px"
            Behaviors="Move,close" Opacity="100" VisibleStatusbar="false">
            <ContentTemplate>
                <table id="tblSourcePlan" runat="server" width="100%">
                    <tr>
                        <td style="padding-left: 25px; width: 50px;">
                            <asp:Label ID="lblPlnNum" runat="server" Text="Plan Num:"></asp:Label>
                        </td>
                        <td style="width: 180px;">
                            <telerik:RadTextBox ID="rtbPlnNum" runat="server" TabIndex="1" Style="text-transform: uppercase">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblEffDate" runat="server" Text="Eff Date:"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadDatePicker ID="rdpPlnEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                Width="100px">
                                <DateInput ID="diPlnEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                    TabIndex="2">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                    <tr>
                        <td style="padding-left: 25px; width: 50px;">
                            <asp:Label ID="lblDesc" runat="server" Text="Desc:"></asp:Label>
                        </td>
                        <td style="width: 200px;">
                            <telerik:RadTextBox ID="rtbDesc" runat="server" TabIndex="3" Style="text-transform: uppercase">
                            </telerik:RadTextBox>
                        </td>
                        <td style="width: 70px;">
                            <asp:Label ID="lblTermDate" runat="server" Text="Term Date:"></asp:Label>
                        </td>
                        <td style="width: 200px;">
                            <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                Width="100px">
                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                    TabIndex="4">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center">
                            <telerik:RadButton ID="rbSourcePlanFind" runat="server" Text="Find" AutoPostBack="false"
                                OnClientClicked="rbSourcePlanFind_OnClientClicked" TabIndex="5">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center">
                            <telerik:RadGrid ID="rgSourcePlans" runat="server" CellSpacing="0" GridLines="None"
                                AllowSorting="true" Width="650px">
                                <ClientSettings>
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                                    <Selecting AllowRowSelect="true" />
                                    <ClientEvents OnRowSelected="rgSourcePlans_OnRowSelected" OnGridCreated="rgPlans_OnGridCreated"
                                        OnCommand="rgSourcePlans_OnCommand" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_ID" ClientDataKeyNames="PLN_ID"
                                    AllowMultiColumnSorting="true">
                                    <Columns>
                                        <telerik:GridClientSelectColumn FilterControlAltText="Filter column column" UniqueName="column">
                                            <HeaderStyle Width="50px" />
                                            <ItemStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn HeaderText="Plan Num" DataField="Pln_Num">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Effective_Date" HeaderText="Eff Date" UniqueName="EFFECTIVE_DATE">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Termination_date" DataType="System.DateTime"
                                            HeaderText="Term Date" UniqueName="TERMINATION_DATE">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="90px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Description" HeaderText="Description" UniqueName="DESCRIPTION">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="220px" />
                                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="220px" Wrap="false" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
