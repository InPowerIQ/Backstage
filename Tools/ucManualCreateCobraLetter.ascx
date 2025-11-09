<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucManualCreateCobraLetter.ascx.vb"
    Inherits="Tools_ucManualCreateCobraLetter" %>
<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucCobraGroupGrid.ascx" TagName="ucCobraGroupGrid" TagPrefix="UC" %>
<telerik:RadScriptBlock ID="rsbManualCobra" runat="server">
    <script type="text/javascript">

        function imgCobraGrpnum_OnClientClicked(sender, args) {
            ucCobraGroupResult();
            return false;
        }

        function ucCobraGroupReturn(GrpID, GrpNum, GrpName) {
            $find("<%=ucCobraGroup.ClientID %>" + "_rcbGroup").set_text(GrpNum);
            document.getElementById("<%= hfCobraGrpID.ClientID %>").value = GrpID
            document.getElementById("<%= hfCobraGroupName.ClientID %>").value = GrpName
            document.getElementById("<%= btnCobraRebind.ClientID %>").click();
        }

        function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_highlightedItem() != null) {
                document.getElementById("<%= hfCobraGrpID.ClientID %>").value = sender.get_highlightedItem().get_value();
                var cobragrpName = sender.get_highlightedItem().get_attributes().getAttribute("name");
                document.getElementById("<%= hfCobraGroupName.ClientID %>").value = cobragrpName;
            }

        }

        function rgEmployees_OnGridCreated(sender, args) {
            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (120 > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";

            }
            else {
                scrollarea.style.height = "120px";
            }
        }

        window.onresize = function () {
            rgEmployees_OnGridCreated($find("<%= rgEmployees.ClientID%>"), ' ');
            rgDependants_OnGridCreated($find("<%= rgDependants.ClientID%>"), ' ');
        }

        function rgDependants_OnGridCreated(sender, args) {
            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (75 > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = "75px";
            }
        }

        // Commented by Yogesh on 15-Feb-2016
        //        window.onresize = function () {
        //            rgDependants_OnGridCreated($find("<%= rgDependants.ClientID%>"), ' ');
        //        }

        function rcbEvents_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function rcbLetterCreation_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        // Added by Yogesh on 11-Feb-2016

        function rbCreateLetter_OnClientClicking(sender, args) {
            if (document.getElementById("<%= hfCobraGrpID.ClientID %>").value == "") {
                alert("Please select a Group")
                args.set_cancel(true);
            }

        }

        // Added by Yogesh on 15-Feb-2016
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

        function rcbGroup_OnClientTextChange(sender, args) {
            if (sender.get_text() == "") {

                $find("<%= rtbGrpsName.ClientID %>").set_value("");
                $find("<%= rcbEvents.ClientID %>").clearSelection();
                $find("<%= rdpDate.ClientID %>").clear();
                document.getElementById("<%= hfCobraGrpID.ClientID %>").value = "";

            }

        }

    </script>
</telerik:RadScriptBlock>
<table id="tblManualCobra" runat="server" width="100%">
    <tr>
        <td>
            <fieldset>
                <table width="100%">
                    <tr>
                        <td colspan="6">
                            <asp:HiddenField ID="hfCobraGrpID" runat="server" />
                            <asp:Button ID="btnCobraRebind" runat="server" Style="display: none" />
                            <asp:HiddenField ID="hfCobraGroupName" runat="server" />
                            <UC:ucCobraGroupGrid ID="ucCobraGroupGrid" runat="server" />
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:ImageButton ID="imgCobraGrpnum" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                ToolTip="Search Groups" Width="18px" OnClientClick="return imgCobraGrpnum_OnClientClicked(this);" />
                        </td>
                        <td>
                            <asp:Label ID="lblGroups" runat="server" Text="Group"></asp:Label>
                        </td>
                        <td>
                            <UC:ucCobraGroup ID="ucCobraGroup" runat="server" />
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbGrpsName" ReadOnly="true" runat="server" Width="350px"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgEmployees" runat="server" Width="100%" DataSourceID="sdsEmployees"
                                AllowMultiRowSelection="true" AutoGenerateColumns="false" AllowSorting="true"
                                AllowFilteringByColumn="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="true">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                    <ClientEvents OnGridCreated="rgEmployees_OnGridCreated" />
                                </ClientSettings>
                                <MasterTableView DataSourceID="sdsEmployees" DataKeyNames="pty_id, cobra_flag, grp_ins_id"
                                    AutoGenerateColumns="false" Width="100%" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <CommandItemSettings ShowAddNewRecordButton="false" />
                                    <CommandItemTemplate>
                                        <table id="tblEmpCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblEmployees" runat="server" Text="Employees" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkCobraEmpClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkCobraEmpShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                        <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                            HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="SSN" FilterControlAltText="Filter SSN column"
                                            SortExpression="fid_ssn" UniqueName="SSN" HeaderStyle-HorizontalAlign="Center"
                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="15%"
                                            ItemStyle-Width="15%" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Last Name" DataField="name" FilterControlAltText="Filter LastName column"
                                            SortExpression="name" UniqueName="LastName" HeaderStyle-HorizontalAlign="Center"
                                            CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Wrap="false" ItemStyle-Wrap="true" HeaderStyle-Width="15%" ItemStyle-Width="15%"
                                            FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="First Name" DataField="first_name" FilterControlAltText="Filter FirstName column"
                                            SortExpression="first_name" UniqueName="FirstName" HeaderStyle-HorizontalAlign="Center"
                                            HeaderStyle-Wrap="false" ItemStyle-Wrap="true" CurrentFilterFunction="StartsWith"
                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="15%"
                                            ItemStyle-Width="15%" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="DOB" DataField="birth_date" FilterControlAltText="Filter DOB column"
                                            CurrentFilterFunction="EqualTo" SortExpression="birth_date" UniqueName="DOB"
                                            DataFormatString="{0:MM-dd-yyyy}" HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center"
                                            HeaderStyle-Font-Bold="true" HeaderStyle-Width="15%" ItemStyle-Width="15%" FilterControlWidth="70%"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn HeaderText="COBRA?" DataField="cobra_flag" FilterControlAltText="Filter COBRAFLAG column"
                                            SortExpression="cobra_flag" UniqueName="COBRAFLAG">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbCobraFlag" runat="server" Checked='<%# IIF(Eval("cobra_flag") = "Y", "True", "False") %>'
                                                    Enabled="False" />
                                            </ItemTemplate>
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbCobraFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("COBRAFLAG").CurrentFilterValue %>'
                                                    OnClientSelectedIndexChanged="rcbCobraFlg_OnClientSelectedIndexChanged" Width="50px"
                                                    OnClientKeyPressing="rcbEvents_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                                    ChangeTextOnKeyBoardNavigation="true">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                                <telerik:RadScriptBlock ID="rsbCobraFlg" runat="server">
                                                    <script type="text/javascript">
                                                        function rcbCobraFlg_OnClientSelectedIndexChanged(sender, args) {
                                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                            if (args.get_item().get_value() == "All")
                                                                tableView.filter("COBRAFLAG", args.get_item().get_value(), "NoFilter");
                                                            else
                                                                tableView.filter("COBRAFLAG", args.get_item().get_value(), "EqualTo");

                                                        }
                                                    </script>
                                                </telerik:RadScriptBlock>
                                            </FilterTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                Width="10%" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn HeaderText="Hire Date" DataField="hire_date" FilterControlAltText="Filter HireDate column"
                                            SortExpression="hire_date" UniqueName="HireDate" DataFormatString="{0:MM-dd-yyyy}"
                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="15%" ItemStyle-Width="15%" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Term Date" DataField="termination_date" FilterControlAltText="Filter TermDate column"
                                            SortExpression="termination_date" UniqueName="TermDate" DataFormatString="{0:MM-dd-yyyy}"
                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="15%" ItemStyle-Width="15%" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Event" DataField="event_code" FilterControlAltText="Filter Event column"
                                            SortExpression="event_code" UniqueName="Event" HeaderStyle-HorizontalAlign="Center"
                                            CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="15%" ItemStyle-Width="15%" FilterControlWidth="70%" AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsEmployees" runat="server" ProviderName="System.Data.OracleClient"
                                SelectCommand="SELECT
     p.pty_id
    , grp_ins_id
	, p.fid_ssn
	, p.name
	, p.first_name
	, p.birth_date
	, gi.cobra_flag
	, gi.hire_date
	, gi.termination_date
	, ete.event_code
FROM
	group_insured gi
	JOIN parties p ON (p.pty_id = gi.pty_id)
	LEFT JOIN enroll_term_events ete ON (ete.enr_trm_evt_id = gi.enr_trm_evt_id)
WHERE
	gi.grp_id = :P_COBRA_GRP_NAME
ORDER BY
    gi.hire_date DESC
    , gi.termination_date DESC
    ">
                                <SelectParameters>
                                    <asp:ControlParameter ControlID="hfCobraGrpID" Name="P_COBRA_GRP_NAME" DbType="Int32"
                                        DefaultValue="0" />
                                </SelectParameters>
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <telerik:RadGrid ID="rgDependants" runat="server" DataSourceID="sdsDependants" Width="100%"
                                AllowSorting="true" AllowMultiRowSelection="true" AllowFilteringByColumn="false">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings EnablePostBackOnRowClick="false">
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                    <ClientEvents OnGridCreated="rgDependants_OnGridCreated" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="false" DataKeyNames="pty_rel_id" DataSourceID="sdsDependants"
                                    Width="100%" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                    <NoRecordsTemplate>
                                        <div style="text-align: center">
                                            There are no records to display
                                        </div>
                                    </NoRecordsTemplate>
                                    <CommandItemSettings ShowAddNewRecordButton="false" />
                                    <CommandItemTemplate>
                                        <table id="tblEmpCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td style="white-space: nowrap;">
                                                    <asp:Label ID="lblDependents" runat="server" Text="Dependants" SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 70px;">
                                                    <asp:LinkButton ID="lnkCobraDepClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" style="white-space: nowrap; width: 63px;">
                                                    <asp:LinkButton ID="lnkCobraDepShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                        <telerik:GridClientSelectColumn HeaderText="Sel?" HeaderStyle-Width="35px" ItemStyle-Width="35px"
                                            HeaderStyle-Font-Bold="true" ItemStyle-Wrap="false">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn DataField="fid_ssn" HeaderText="SSN" FilterControlAltText="Filter DEPSSN column"
                                            SortExpression="fid_ssn" UniqueName="DEPSSN" HeaderStyle-HorizontalAlign="Center"
                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true" HeaderStyle-Width="20%"
                                            ItemStyle-Width="20%" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="name" HeaderText="Last Name" FilterControlAltText="Filter DEPNAME column"
                                            SortExpression="name" UniqueName="DEPNAME" HeaderStyle-HorizontalAlign="Center"
                                            CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="20%" ItemStyle-Width="20%" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="first_name" HeaderText="First Name" FilterControlAltText="Filter FNAME column"
                                            SortExpression="first_name" UniqueName="FNAME" HeaderStyle-HorizontalAlign="Center"
                                            CurrentFilterFunction="StartsWith" ItemStyle-HorizontalAlign="Left" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="20%" ItemStyle-Width="20%" FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="birth_date" HeaderText="DOB" FilterControlAltText="Filter DEPDOB column"
                                            SortExpression="birth_date" UniqueName="DEPDOB" DataFormatString="{0:MM-dd-yyyy}"
                                            HeaderStyle-HorizontalAlign="Center" ItemStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                            HeaderStyle-Width="15%" ItemStyle-Width="15%" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="rel_code" HeaderText="Relationship" FilterControlAltText="Filter DEPRELATIONSHIP column"
                                            SortExpression="rel_code" UniqueName="DEPRELATIONSHIP" HeaderStyle-HorizontalAlign="Center"
                                            ItemStyle-HorizontalAlign="Left" HeaderStyle-Width="15%" ItemStyle-Width="15%"
                                            CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true" FilterControlWidth="70%"
                                            AutoPostBackOnFilter="true">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridTemplateColumn HeaderText="COBRA?" FilterControlAltText="Filter COBRADEPFLAG column"
                                            SortExpression="COBRADEPFLAG" UniqueName="COBRADEPFLAG" AllowFiltering="false"
                                            AllowSorting="false">
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbDepCobra" runat="server" Enabled="False" />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                                Width="10%" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="10%" />
                                        </telerik:GridTemplateColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <asp:Label ID="lblEvent" runat="server" Text="Event"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbEvents" runat="server" DataSourceID="sdsEvents" DataValueField="event_code"
                                            DataTextField="event_code" MarkFirstMatch="true" AllowCustomText="true" HighlightTemplatedItems="true"
                                            ChangeTextOnKeyBoardNavigation="true" Filter="StartsWith" EmptyMessage="Select"
                                            TabIndex="1" OnClientKeyPressing="rcbEvents_OnClientKeyPressing" DropDownWidth="470px">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 170px">
                                                            <asp:Label ID="lblEvent" runat="server" Text="Event"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblDesc" runat="server" Text="Description"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td style="width: 170px">
                                                            <asp:Label ID="lblEventCode" runat="server" Text='<%# Eval("event_code") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                        <td style="width: 300px">
                                                            <asp:Label ID="lblEvtDesc" runat="server" Text='<%# Eval("description") %>' SkinID="NoBold"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </ItemTemplate>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblDate" runat="server" Text="Date"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadDatePicker ID="rdpDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                            Width="100px">
                                            <DateInput ID="diDate" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                    <td style=" width:110px">
                                        <asp:Label ID="lblLetterCreation" runat="server" Text="Letter Creation For"></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbLetterCreation" runat="server" Filter="StartsWith" OnClientKeyPressing="rcbLetterCreation_OnClientKeyPressing"
                                            DropDownWidth="200px" MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                            Width="200px" AutoPostBack="false" TabIndex="3">
                                            <Items>
                                                <telerik:RadComboBoxItem Value="EE" Text="Either Employee or Dependent" />
                                                <telerik:RadComboBoxItem Value="EF" Text="Both Employee and Dependent" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="6" align="center">
                            <telerik:RadButton ID="rbCreateLetter" runat="server" Text="Create Letter" TabIndex="4"
                                OnClientClicking="rbCreateLetter_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <asp:SqlDataSource ID="sdsDependants" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
    pr.pty_rel_id
	, p.fid_ssn
	, p.name
	, p.first_name
	, p.birth_date
	, rt.rel_code   
FROM
	party_relationships pr
	JOIN relationship_types rt ON ( rt.rel_typ_id = pr.rel_typ_id )
	JOIN parties p ON ( p.pty_id = pr.related_pty_id )
WHERE
	pr.principal_pty_id = :P_GI_PTY_ID
ORDER BY 
    p.name, p.first_name
 ">
                        <SelectParameters>
                            <asp:ControlParameter ControlID="rgEmployees" Name="P_GI_PTY_ID" DbType="Int32" DefaultValue="0"
                                PropertyName="SelectedValue" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsEvents" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT
    enr_trm_evt_id
	, event_code
	, description
FROM
	enroll_term_events
ORDER BY
	event_code"></asp:SqlDataSource>
                </table>
            </fieldset>
        </td>
    </tr>
</table>
