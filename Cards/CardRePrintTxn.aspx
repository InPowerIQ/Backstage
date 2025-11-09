<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CardRePrintTxn.aspx.vb"
    Inherits="Cards_CardRePrintTxn" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
    </style>
</head>
<body>
    <form id="frmCardReprintTxn" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCardReprintTxn" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCardReprintTxn" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramralpCardReprintTxn" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCardRePrintTxn">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCardRePrintTxn" LoadingPanelID="ralpCardReprintTxn" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="btnGrpSelect">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCardRePrintTxn" LoadingPanelID="ralpCardReprintTxn" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rscCardReprint" runat="server">
            <script type="text/javascript">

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

                window.onresize = function () {
                    rgReCardPrintTxn_OnGridCreated($find("<%= rgReCardPrintTxn.ClientID%>"), ' ');
                }

                function rbFind_OnClientClicked(sender, args) {
                    ucSearchGroup("", "N");
                    return false;
                }

                function ucSearchGroupResult(GrpNum, GrpID, ACA_REPORT_BASIS, grpname, context) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = GrpID;
                    $find("<%= ucGroupForGrid.clientID %>" + "_rcbGroup").set_text(GrpNum);
                    $find("<%= rtbName.ClientID %>").set_value(grpname);
                    document.getElementById("<%= btnGrpSelect.ClientID %>").click();
                }

                function rcbGroupSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroupTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID%>").value = "";
                    }
                }

                function rgReCardPrintTxn_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (sender.get_id() == "rgReCardPrintTxn") {
                        if (260 > dataHeight) {
                            scrollArea.style.height = dataHeight + 5 + "px";
                        }
                        else {
                            scrollArea.style.height = "270px";
                        }
                        if ($find("rgReCardPrintTxn").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("rgReCardPrintTxn").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rbRePrint_OnClientClicking(sender, args) {
                    var rgReCardPrintTxn = $find('<%=rgReCardPrintTxn.ClientID %>').get_masterTableView();
                    if (rgReCardPrintTxn.get_selectedItems().length == 0) {
                        alert("Please select atleast one record  ");
                        args.set_cancel(true);
                    }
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
                            var keyCode = evt.charcode || evt.keyCode;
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCardRePrintTxn" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="padding-left: 12px">
                                <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Group" OnClientClick="return rbFind_OnClientClicked(this);" />
                            </td>
                            <td style="padding-left: 10px">
                                <asp:Label ID="lblGrpNum" runat="server" Text="Group #"></asp:Label>
                            </td>
                            <td style="padding: 5px">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td style="padding-left: 30px">
                                <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                            </td>
                            <td style="padding: 5px; width: 60%">
                                <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="90%" ClientEvents-OnKeyPress="RestrictEnterKey"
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
                    <telerik:RadGrid ID="rgReCardPrintTxn" runat="server" DataSourceID="sdsCardRePrintTxns"
                        AllowSorting="true" Width="100%" AllowFilteringByColumn="false" AllowMultiRowSelection="true"
                        AllowPaging="true" PagerStyle-AlwaysVisible="true" PageSize="15">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgReCardPrintTxn_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView DataSourceID="sdsCardRePrintTxns" DataKeyNames="crd_txn_id" AutoGenerateColumns="false"
                            AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                            <NoRecordsTemplate>
                                <div style="text-align: center">
                                    There are no records to display
                                </div>
                            </NoRecordsTemplate>
                            <CommandItemSettings ShowAddNewRecordButton="false" RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblReprintTxn" runat="server" width="100%">
                                    <tr>
                                        <td style="white-space: nowrap; width: 60%;">
                                            <asp:Label ID="lblRePrintTxn" runat="server" Text="Card Reprint Txn" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="right" style="width: 4.5%; white-space: nowrap;">
                                            <asp:LinkButton ID="lnkCardTxnClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="width: 3.8%; white-space: nowrap;">
                                            <asp:LinkButton ID="lnkCardTxnShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 1%;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                    HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                </telerik:GridClientSelectColumn>
                                <telerik:GridBoundColumn DataField="ssn" HeaderText="SSN" FilterControlAltText="Filter SSN column"
                                    SortExpression="SSN" UniqueName="SSN" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="left"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px" ItemStyle-Width="120px" 
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn DataField="member_id" HeaderText="Member ID" FilterControlAltText="Filter member_id column"
                                    SortExpression="member_id" UniqueName="member_id" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="left"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px" ItemStyle-Width="120px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="dep" HeaderText="Dep" FilterControlAltText="Filter DEP column"
                                    SortExpression="DEP" UniqueName="DEP" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="left"
                                    HeaderStyle-Font-Bold="true" HeaderStyle-Width="80px" ItemStyle-Width="80px"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="60%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="name" HeaderText="Name" FilterControlAltText="Filter NAME column"
                                    SortExpression="NAME" UniqueName="NAME" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                    ItemStyle-Width="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="first_Name" HeaderText="First Name" FilterControlAltText="Filter first_Name column"
                                    SortExpression="first_Name" UniqueName="first_Name" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="130px"
                                    ItemStyle-Width="130px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="network" HeaderText="Network" FilterControlAltText="Filter NETWORK column"
                                    SortExpression="NETWORK" UniqueName="NETWORK" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="130px"
                                    ItemStyle-Width="130px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="cardEffdate" HeaderText="Card Eff Date" FilterControlAltText="Filter CARDEFFDATE column"
                                    SortExpression="CARDEFFDATE" UniqueName="CARDEFFDATE" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" DataFormatString="{0:MM-dd-yyyy}"
                                    HeaderStyle-Width="120px" ItemStyle-Width="120px" CurrentFilterFunction="EqualTo"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grp_emp_address" HeaderText="Grp/ Emp" FilterControlAltText="Filter grp_emp_address column"
                                    SortExpression="grp_emp_address" UniqueName="grp_emp_address" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                    ItemStyle-Width="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="txn_src_type" HeaderText="Txn From" FilterControlAltText="Filter txn_src_type column"
                                    SortExpression="txn_src_type" UniqueName="txn_src_type" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                    ItemStyle-Width="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="card_batch_id" HeaderText="Batch" FilterControlAltText="Filter card_batch_id column"
                                    SortExpression="card_batch_id" UniqueName="card_batch_id" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Right" HeaderStyle-Font-Bold="true" HeaderStyle-Width="110px"
                                    ItemStyle-Width="110px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="grp_num" HeaderText="Group" FilterControlAltText="Filter grp_num column"
                                    SortExpression="grp_num" UniqueName="grp_num" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                    ItemStyle-Width="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="rep_loc_code" HeaderText="Rep Loc" FilterControlAltText="Filter rep_loc_code column"
                                    SortExpression="rep_loc_code" UniqueName="rep_loc_code" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="100px"
                                    ItemStyle-Width="100px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="pln_num" HeaderText="Plan Num" FilterControlAltText="Filter pln_num column"
                                    SortExpression="pln_num" UniqueName="pln_num" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="120px"
                                    ItemStyle-Width="120px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="emp_name" HeaderText="Emp Name" FilterControlAltText="Filter emp_name column"
                                    SortExpression="emp_name" UniqueName="emp_name" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="130px"
                                    ItemStyle-Width="130px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="emp_first_name" HeaderText="Emp First Name" FilterControlAltText="Filter emp_first_name column"
                                    SortExpression="emp_first_name" UniqueName="emp_first_name" HeaderStyle-HorizontalAlign="Center"
                                    ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="130px"
                                    ItemStyle-Width="130px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                    FilterControlWidth="80%">
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
            <tr>
                <td align="right">
                    <telerik:RadButton ID="rbRePrint" runat="server" Text="Create RePrint Txn" OnClientClicking="rbRePrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Button ID="btnGrpSelect" runat="server" Text="Hidden" Style="display: none;" />
                    <asp:HiddenField ID="hfGroupId" runat="server" />
                    <asp:SqlDataSource ID="sdsCardRePrintTxns" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
	ct.crd_txn_id
	, ct.plan_types
	, ct.no_of_cards    									no_of_cards
	, ct.card_eff_date  									cardEffdate
	, DECODE(ct.grp_emp_address, 'G', 'Group', 'E', 'Employee')    				grp_emp_address
	, DECODE(ct.txn_source_type, 'E', 'Enroll', 'P', 'Portal', 'M', 'Manual', 'R', 'Reprint')     		txn_src_type
	, ct.crd_bat_id         									card_batch_id
	, ct.crd_temp_id
	, ct.rep_loc_id
	, ct.related_pty_id
	, ct.principal_pty_id
	, ct.cobra_flag
	, ct.pln_id
	, ct.grp_id
	, ct.network_pty_id
	, (SELECT net_pty.pty_num FROM parties net_pty WHERE net_pty.pty_id = ct.network_pty_id)	network
	, (SELECT rl.rep_loc_code FROM reporting_locations rl WHERE rl.rep_loc_id = ct.rep_loc_id)	rep_loc_code
	, pri_pty.fid_ssn 									ssn
    , pri_pty.member_id                             member_id
	, pri_pty.name	 								emp_name
	,  pri_pty.first_name 								emp_first_name	
	, rel_pty.dep_id  									dep
	, rel_pty.name									name
	, rel_pty.first_name 								first_Name	
	, (SELECT pln.pln_num FROM plans pln WHERE pln.pln_id = ct.pln_id)			pln_num
	,  grp.grp_num									grp_num
FROM
	card_txns		ct		
	JOIN card_batches	cb 	ON (cb.crd_bat_id = ct.crd_bat_id)
	JOIN parties	pri_pty	ON (pri_pty.pty_id = ct.principal_pty_id)
	JOIN parties 	rel_pty	ON (rel_pty.pty_id = ct.related_pty_id)	
	JOIN groups	grp	ON (grp.grp_id = ct.grp_id)
WHERE
	cb.status = 'P'
	AND NOT EXISTS (SELECT 1 FROM card_txns ctx WHERE ctx.source_txn_id = ct.crd_txn_id AND ctx.txn_source_type IN ( 'E', 'R', 'M'))
	AND ct.grp_id = :P_GRP_ID">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="hfGroupId" PropertyName="Value" Name="P_GRP_ID"
                                DbType="Int32" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
