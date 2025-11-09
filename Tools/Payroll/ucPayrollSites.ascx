<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollSites.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollSites" %>
<asp:HiddenField ID="hfPayInfoIdSites" runat="server" />
<telerik:RadScriptBlock ID="rsbSites" runat="server">
    <script language="javascript" type="text/javascript">

        function rgSites_OnGridCreated(sender, args) {                        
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

            var decideHt = browserWinHeight - 320;
            if (decideHt < 50)
                decideHt = 50;
            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (decideHt > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = decideHt + "px";
            }

            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                scrollarea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rcbGeoCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblGeoCodeDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblGeoCodeDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbGeoCode", "lblGeoDescription")).innerHTML = lblGeoCodeDescription;
            }
        }

        function rcbTaxLocationID_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblItemTaxLocationCode = $telerik.findElement(eventArgs.get_item().get_element(), "lblLocName").innerHTML;
                $find(sender.get_id().replace("rcbTaxLocationID", "rtbCountryName")).set_value(lblItemTaxLocationCode);
            }
        }

        function rcbMuniLocationID_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblItemMuniLocationCode = $telerik.findElement(eventArgs.get_item().get_element(), "lblMuncicName").innerHTML;
                $find(sender.get_id().replace("rcbMuniLocationID", "rtbMuniName")).set_value(lblItemMuniLocationCode);
            }
        }

        function rcbSchoolLocationID_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblItemSchoolLocationName = $telerik.findElement(eventArgs.get_item().get_element(), "lblschoolName").innerHTML;
                $find(sender.get_id().replace("rcbSchoolLocationID", "rtbSchoolDistName")).set_value(lblItemSchoolLocationName);
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdSites.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }        

    </script>
</telerik:RadScriptBlock>
<table id="tblSites" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgSites" runat="server" DataSourceID="edsClientWorkSites" GridLines="None"
                Width="100%" AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                AllowFilteringByColumn="false" AllowSorting="true">
                <ValidationSettings ValidationGroup="valSites" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgSites_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLIENT_WORK_SITE_ID,STATE,ZIP,CITY"
                    DataSourceID="edsClientWorkSites" CommandItemDisplay="Top" EditMode="InPlace" TableLayout="Fixed"
                    AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Site" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Site" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Site" ForeColor="White"
                                        ToolTip="Add Site" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditSites" InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="WORK_SITE_CODE" FilterControlAltText="Filter WORK_SITE_CODE column"
                            HeaderText="Work Site" SortExpression="WORK_SITE_CODE" UniqueName="WORK_SITE_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbWorkSiteCode" runat="server" Text='<%# Bind("WORK_SITE_CODE") %>'
                                    Width="80%" MaxLength="10" TabIndex="1" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvWorkSiteCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvWorkSiteCode" runat="server" ControlToValidate="rtbWorkSiteCode"
                                    Display="Dynamic" ErrorMessage="Please enter Work Site" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkSiteCode" runat="server" Text='<%# Eval("WORK_SITE_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE" FilterControlAltText="Filter WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE column"
                            HeaderText="Time Zone" SortExpression="WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE"
                            UniqueName="WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbTimeZone" runat="server" DataTextField="WRK_TIME_ZONE_CODE"
                                    HighlightTemplatedItems="true" Filter="StartsWith" MarkFirstMatch="true" SelectedValue='<%# Bind("WRK_TIME_ZONE_ID") %>'
                                    DataValueField="WRK_TIME_ZONE_ID" Width="130px" OnClientKeyPressing="OnClientKeyPressing"
                                    DataSourceID="edsWorksiteTimezone" DropDownWidth="400px" ChangeTextOnKeyBoardNavigation="true"
                                    EmptyMessage="Select" TabIndex="2">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 200px;" align="left">
                                                    <asp:Label ID="lblHdrZoneCode" runat="server" Text="Wrk Time Zone Code"></asp:Label>
                                                </td>
                                                <td style="width: 200px;" align="left">
                                                    <asp:Label ID="lblHdrZoneDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 200px;">
                                                    <asp:Label ID="lblZoneCode" runat="server" SkinID="NoBold" Text='<%# Eval("WRK_TIME_ZONE_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 200px;">
                                                    <asp:Label ID="lblZoneDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvTimeZone" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvTimeZone" runat="server" ControlToValidate="rcbTimeZone"
                                    Display="Dynamic" ErrorMessage="Please select Time Zone" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTimeZone" runat="server" Text='<%# Eval("WORKSITE_TIMEZONES.WRK_TIME_ZONE_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDescription" runat="server" Text='<%# Bind("DESCRIPTION") %>'
                                    Width="80%" MaxLength="60" Style="text-transform: uppercase" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvDescription" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                    Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ADDRESS1" FilterControlAltText="Filter ADDRESS1 column"
                            HeaderText="Address1" SortExpression="ADDRESS1" UniqueName="ADDRESS1" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAddress1" runat="server" Text='<%# Bind("ADDRESS1") %>'
                                    Width="80%" MaxLength="40" Style="text-transform: uppercase" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                                    Display="Dynamic" ErrorMessage="Please enter Address1" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAddress1" runat="server" Text='<%# Eval("ADDRESS1") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ADDRESS2" FilterControlAltText="Filter ADDRESS2 column"
                            HeaderText="Address2" SortExpression="ADDRESS2" UniqueName="ADDRESS2" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbAddress2" runat="server" Text='<%# Bind("ADDRESS2") %>'
                                    Width="80%" MaxLength="40" Style="text-transform: uppercase" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblAddress2" runat="server" Text='<%# Eval("ADDRESS2") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                            HeaderText="City" SortExpression="CITY" UniqueName="CITY" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' Width="80%"
                                    TabIndex="6" MaxLength="40" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvCity" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                    Display="Dynamic" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                            HeaderText="State" SortExpression="STATE" UniqueName="STATE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbPayrollState" runat="server" DataSourceID="edsPayrollStates"
                                    SelectedValue='<%# Bind("STATE") %>' ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                    MarkFirstMatch="true" TabIndex="7" Width="70%" DataTextField="STATE_CODE" DataValueField="STATE_CODE"
                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" Height="200px"
                                    DropDownWidth="330px" EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table width="300px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblHdrStateCode" runat="server" Text="State Code"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblHdrStateName" runat="server" Text="State Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblStateCode" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 200px;">
                                                    <asp:Label ID="lblStateName" runat="server" SkinID="NoBold" Text='<%# Eval("STATE_NAME") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvState" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rcbPayrollState"
                                    Display="Dynamic" ErrorMessage="Please select State" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                            HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' Width="80%"
                                    AutoPostBack="true" TabIndex="8" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    OnTextChanged="rtbzip_TextChanged">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvZip" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                    Display="Dynamic" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="valSites"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TAX_LOCATION_ID" FilterControlAltText="Filter TAX_LOCATION_ID column"
                            HeaderText="Tax Location Id" SortExpression="TAX_LOCATION_ID" UniqueName="TAX_LOCATION_ID"
                            FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbTaxLocationID" runat="server" TabIndex="9" DropDownWidth="400px"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" Width="90%" OnClientSelectedIndexChanged="rcbTaxLocationID_OnClientSelectedIndexChanged"
                                    EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table width="300px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblHdrtaxid" runat="server" Text="Tax Location Id"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblHdrLocName" runat="server" Text="Location"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 100px;">
                                                    <asp:Label ID="lblTaxId" runat="server" SkinID="NoBold" Text='<%# Eval("Tax_id") %>'></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 200px;">
                                                    <asp:Label ID="lblLocName" runat="server" SkinID="NoBold" Text='<%# Eval("County") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTaxLocationID" runat="server" Text='<%# Eval("TAX_LOCATION_ID") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="COUNTY_NAME" FilterControlAltText="Filter COUNTY_NAME column"
                            HeaderText="County Name" SortExpression="COUNTY_NAME" UniqueName="COUNTY_NAME"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCountryName" runat="server" Width="90%" TabIndex="10"
                                    Text='<%# Bind("COUNTY_NAME") %>' ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCountryName" runat="server" Text='<%# Eval("COUNTY_NAME") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="280px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MUNI_LOCATION_ID" FilterControlAltText="Filter MUNI_LOCATION_ID column"
                            HeaderText="Muni Location Id" SortExpression="MUNI_LOCATION_ID" UniqueName="MUNI_LOCATION_ID"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbMuniLocationID" runat="server" DropDownWidth="400px"
                                    HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" TabIndex="11"
                                    Filter="StartsWith" MarkFirstMatch="true" Width="80%" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbMuniLocationID_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="300px">
                                            <tr>
                                                <td align="left" style="width: 110px;">
                                                    <asp:Label ID="lblHdrMuniId" runat="server" Text="Muni Location Id"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblHdrMuniciName" runat="server" Text="Location"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 110px;">
                                                    <asp:Label ID="lblMunciId" runat="server" SkinID="NoBold" Text='<%# Eval("Municipal_id") %>'></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 200px;">
                                                    <asp:Label ID="lblMuncicName" runat="server" SkinID="NoBold" Text='<%# Eval("MunicipalName") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMuniLocationID" runat="server" Text='<%# Eval("MUNI_LOCATION_ID") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MUNI_NAME" FilterControlAltText="Filter MUNI_NAME column"
                            HeaderText="Municipality" SortExpression="MUNI_NAME" UniqueName="MUNI_NAME" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMuniName" runat="server" Width="90%" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Text='<%# Bind("MUNI_NAME") %>' Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMuniName" runat="server" Text='<%# Eval("MUNI_NAME") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SCHOOL_LOCATION_ID" FilterControlAltText="Filter SCHOOL_LOCATION_ID column"
                            HeaderText="School Location Id" SortExpression="SCHOOL_LOCATION_ID" UniqueName="SCHOOL_LOCATION_ID"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbSchoolLocationID" runat="server" TabIndex="13" DropDownWidth="400px"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" Width="80%" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbSchoolLocationID_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="300px">
                                            <tr>
                                                <td align="left" style="width: 120px;">
                                                    <asp:Label ID="lblHdrSchoolId" runat="server" Text="School Location Id"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblHdrSchoolName" runat="server" Text="Location"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 120px;">
                                                    <asp:Label ID="lblSchoolId" runat="server" SkinID="NoBold" Text='<%# Eval("School_id") %>'></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 200px;">
                                                    <asp:Label ID="lblschoolName" runat="server" SkinID="NoBold" Text='<%# Eval("SchoolName") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSchoolLocationID" runat="server" Text='<%# Eval("SCHOOL_LOCATION_ID") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SCHOOL_DIST_NAME" FilterControlAltText="Filter SCHOOL_DIST_NAME column"
                            HeaderText="School Dist Name" SortExpression="SCHOOL_DIST_NAME" UniqueName="SCHOOL_DIST_NAME"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbSchoolDistName" runat="server" Width="90%" TabIndex="14"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("SCHOOL_DIST_NAME") %>'
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSchoolName" runat="server" Text='<%# Eval("SCHOOL_DIST_NAME") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLOSE_DATE" DataType="System.DateTime" FilterControlAltText="Filter CLOSE_DATE column"
                            HeaderText="Close Date" SortExpression="CLOSE_DATE" UniqueName="CLOSE_DATE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpCloseDate" runat="server" Width="80%" DbSelectedDate='<%# Bind("CLOSE_DATE") %>'
                                    MinDate="01-01-1900" MaxDate="01-01-3000">
                                    <DateInput ID="diCloseDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="15">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCloseDate" runat="server" Text='<%# Eval("CLOSE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MASTER_TAX_COMMENTS" FilterControlAltText="Filter MASTER_TAX_COMMENTS column"
                            HeaderText="Master Tax Comments" SortExpression="MASTER_TAX_COMMENTS" UniqueName="MASTER_TAX_COMMENTS"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMasterTaxComments" runat="server" Text='<%# Bind("MASTER_TAX_COMMENTS") %>'
                                    TabIndex="16" Width="80%" MaxLength="50" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMasterTaxComments" runat="server" Text='<%# Eval("MASTER_TAX_COMMENTS") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MT_REPORT_UNIT_NUM" FilterControlAltText="Filter MT_REPORT_UNIT_NUM column"
                            HeaderText="MT Report Unit Num" SortExpression="MT_REPORT_UNIT_NUM" UniqueName="MT_REPORT_UNIT_NUM"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMTReportUnitNum" runat="server" Text='<%# Bind("MT_REPORT_UNIT_NUM") %>'
                                    TabIndex="17" Width="80%" MaxLength="5" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMtReportUnitNum" runat="server" Text='<%# Eval("MT_REPORT_UNIT_NUM") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="MT_ALT_WORKSITE_ID" FilterControlAltText="Filter MT_ALT_WORKSITE_ID column"
                            FilterControlWidth="70%" HeaderText="Alt Worksite ID" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="StartsWith" SortExpression="MT_ALT_WORKSITE_ID" UniqueName="MT_ALT_WORKSITE_ID">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbMtAltWorkSiteID" Width="80%" MaxLength="21" Style="text-transform: uppercase"
                                    TabIndex="18" runat="server" Text='<%# Bind("MT_ALT_WORKSITE_ID") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblMtAltWorkSiteID" runat="server" Text='<%# Eval("MT_ALT_WORKSITE_ID") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="GEOGRAPHIC_CODES.GEO_CODE" FilterControlAltText="Filter GEOGRAPHIC_CODES.GEO_CODE column"
                            HeaderText="Geo Code" SortExpression="GEOGRAPHIC_CODES.GEO_CODE" UniqueName="GEOGRAPHIC_CODES.GEO_CODE"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbGeoCode" runat="server" DataTextField="GEO_CODE" DataValueField="MT_GEO_ID"
                                    DataSourceID="edsGeographicCodes" DropDownWidth="400px" Height="200px" TabIndex="19"
                                    SelectedValue='<%# Bind("MT_GEO_ID") %>' Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true" Width="80%" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbGeoCode_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="350px">
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrGeoCode" runat="server" Text="Geo Code"></asp:Label>
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    <asp:Label ID="lblHdrGeoDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="350px">
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblGeoCode" runat="server" SkinID="NoBold" Text='<%# Eval("GEO_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 250px;">
                                                    <asp:Label ID="lblGeoCodeDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblGeoCode" runat="server" Text='<%# Eval("GEOGRAPHIC_CODES.GEO_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="GEOGRAPHIC_CODES.DESCRIPTION" FilterControlAltText="Filter GEOGRAPHIC_CODES.DESCRIPTION column"
                            HeaderText="Geo Code Description" SortExpression="GEOGRAPHIC_CODES.DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                            UniqueName="GEOGRAPHIC_CODES.DESCRIPTION">
                            <EditItemTemplate>
                                <asp:Label ID="lblGeoDescription" runat="server" Text='<%# Eval("GEOGRAPHIC_CODES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblGeoDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblGeoDescription" runat="server" Text='<%# Eval("GEOGRAPHIC_CODES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="270px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                            HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbchkActive" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbchkActive_OnClientSelectedIndexChanged" Filter="StartsWith"
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbchkActive" runat="server">
                                    <script type="text/javascript">
                                        function rcbchkActive_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "StartsWith");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" TabIndex="20" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked="true" TabIndex="20" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteSites" ConfirmTextFormatString="Are you sure you want to delete the Work Site - {0}?"
                            ConfirmTextFields="WORK_SITE_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientWorkSites" runat="server" DefaultContainerName="PayBankSitesEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_WORK_SITES" Include="WORKSITE_TIMEZONES,GEOGRAPHIC_CODES"
                OrderBy="it.WORK_SITE_CODE">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdSites" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="DAY_LIGHT_SAVINGS_FLAG" DbType="String" DefaultValue="Y" />
                    <asp:Parameter Name="TAX_LOCATION_ID" DbType="String" />
                    <asp:Parameter Name="STATE" DbType="String" />
                    <asp:Parameter Name="MUNI_LOCATION_ID" DbType="String" />
                    <asp:Parameter Name="SCHOOL_LOCATION_ID" DbType="String" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="TAX_LOCATION_ID" DbType="String" />
                    <asp:Parameter Name="STATE" DbType="String" />
                    <asp:Parameter Name="MUNI_LOCATION_ID" DbType="String" />
                    <asp:Parameter Name="SCHOOL_LOCATION_ID" DbType="String" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsWorksiteTimezone" runat="server" DefaultContainerName="PayBankSitesEntities"
                EnableFlattening="False" EntitySetName="WORKSITE_TIMEZONES" OrderBy="it.WRK_TIME_ZONE_CODE">
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsGeographicCodes" runat="server" DefaultContainerName="PayBankSitesEntities"
                EnableFlattening="False" EntitySetName="GEOGRAPHIC_CODES" OrderBy="it.GEO_CODE">
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsPayrollStates" runat="server" DefaultContainerName="PayBankSitesEntities"
                EnableFlattening="False" EntitySetName="PAYROLL_STATES" OrderBy="it.STATE_CODE">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
