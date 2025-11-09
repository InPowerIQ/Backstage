<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollWorkComp.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollWorkComp" %>
<asp:HiddenField ID="hfPayInfoIdWorkComp" runat="server" />
<asp:HiddenField ID="hfWorkCompID" runat="server" />
<telerik:RadScriptBlock ID="rsbPayWorkComp" runat="server">
    <script language="javascript" type="text/javascript">

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rgWorkComp_OnGridCreated(sender, args) {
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

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHt = browserWinHeight - 320;
            // Added By Vignesh Babu.S.S on 12-02-2016 To Set Min Height for Grid
            // To Set the Min Grid size while grid height below 50 px
            if (decideHt < 50)
                decideHt = 50;
            if (decideHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = decideHt + "px";
            }
            if ($find("<%= rgWorkComp.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgWorkComp.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rcbWorkCompCode_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbWorkCompCode", "lblWorkDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblWorkCompDescription").innerHTML;
                $find(sender.get_id().replace("rcbWorkCompCode", "rntbWorkwywctaxrate")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblWyWcTaxRate").innerHTML);
                $find(sender.get_id().replace("rcbWorkCompCode", "rntbWorkwalieetaxrate")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblWaLiEeTaxRate").innerHTML);
                $find(sender.get_id().replace("rcbWorkCompCode", "rntbWorkwaliertaxrate")).set_value($telerik.findElement(eventArgs.get_item().get_element(), "lblWaLiErTaxRate").innerHTML);
                var lblTax = $telerik.findElement(eventArgs.get_item().get_element(), "lblTax").innerHTML;
                var lblEmper = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmper").innerHTML;
                var lblEmpee = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmpee").innerHTML;
                var lblDraft = $telerik.findElement(eventArgs.get_item().get_element(), "lblDraft").innerHTML;
                document.getElementById(sender.get_id().replace("rcbWorkCompCode", "chkWorkTaxable")).checked = (lblTax == "Y");
                document.getElementById(sender.get_id().replace("rcbWorkCompCode", "chkWorkEmployerContrib")).checked = (lblEmper == "Y");
                document.getElementById(sender.get_id().replace("rcbWorkCompCode", "chkWorkEmployeeContrib")).checked = (lblEmpee == "Y");
                document.getElementById(sender.get_id().replace("rcbWorkCompCode", "chkWorkDraft")).checked = (lblDraft == "Y");
                document.getElementById("<%= hfWorkCompID.ClientID %>").value = sender.get_value();
            }
        }

        function rcbGLNumber_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbGLNumber", "lblWorkGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblWorkGLNumDescription").innerHTML;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdWorkComp.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
        }            
    </script>
</telerik:RadScriptBlock>
<table id="tblWorkComp" runat="server" style="table-layout: fixed;" width="100%">
    <tr>
        <td>
            <telerik:RadGrid ID="rgWorkComp" runat="server" DataSourceID="edsClientWorkCompClass"
                AllowSorting="true" GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%"
                AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                AllowFilteringByColumn="false">
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgWorkComp_OnGridCreated" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                </ClientSettings>
                <ValidationSettings ValidationGroup="valWorkComp" />
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLI_WRK_COMP_ID" DataSourceID="edsClientWorkCompClass"
                    CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Work Comp" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        CommandName="InitInsert" ToolTip="Add Work Comp" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Work Comp" ForeColor="White"
                                        CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);"></asp:LinkButton>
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditWorkComp"
                            InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="WORKERS_COMP_CLASS.WRK_COMP_CODE" FilterControlAltText="Filter WORKERS_COMP_CLASS.WRK_COMP_CODE column"
                            HeaderText="Work Comp Code" SortExpression="WORKERS_COMP_CLASS.WRK_COMP_CODE"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" UniqueName="WORKERS_COMP_CLASS.WRK_COMP_CODE"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                               <telerik:RadComboBox ID="rcbWorkCompCode" runat="server" DataTextField="WRK_COMP_CODE"
                                    HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" TabIndex="1" DataValueField="WRK_COMP_ID" DataSourceID="sdsWorkersCompClass"
                                    DropDownWidth="700px" EmptyMessage="Select" Width="80%" OnClientSelectedIndexChanged="rcbWorkCompCode_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrWorkCompCode" runat="server" Text="Work Comp Code"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrWorkCompDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblHdrTax" runat="server" Text="Tax"></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblHdrEmper" runat="server" Text="Emper"></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblHdrEmpee" runat="server" Text="Empee"></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblHdrDraft" runat="server" Text="Draft"></asp:Label>
                                                </td>
                                                 <td style="width: 100px;" align="center">
                                                  <asp:Label ID="lblHdrWyWcTaxRate" runat="server" Text="WY Tax Rate"></asp:Label>
                                                </td>
                                                 <td style="width: 120px;" align="center">
                                                     <asp:Label ID="lblHdrWaLiEeTaxRate" runat="server" Text="WA L&I Employee Tax Rate"></asp:Label>
                                                </td>
                                                 <td style="width: 120px;" align="center">
                                                    <asp:Label ID="lblHdrWaLiErTaxRate"  runat="server" Text="WA L&I Employer Tax Rate"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblWorkCompCode" runat="server" SkinID="NoBold" Text='<%# Eval("WRK_COMP_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblWorkCompDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblTax" runat="server" Text='<%# Eval("TAXABLE_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblEmper" runat="server" Text='<%# Eval("EMPLOYER_CONTRIB_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblEmpee" runat="server" Text='<%# Eval("EMPLOYEE_CONTRIB_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblDraft" runat="server" Text='<%# Eval("DRAFT_FLAG") %>'></asp:Label>
                                                    </td>
                                                      <td style="width: 85px;" align="right">
                                                     <asp:Label ID="lblWyWcTaxRate" runat="server" SkinID="NoBold" Text='<%#String.Format("{0:n6}", Eval("WY_WC_TAX_RATE")) %>'></asp:Label>
                                                </td>
                                                 <td style="width: 125px;" align="right">
                                                     <asp:Label ID="lblWaLiEeTaxRate" runat="server" SkinID="NoBold" Text='<%#String.Format("{0:n6}", Eval("WA_LI_EE_TAX_RATE")) %>'></asp:Label>
                                                </td>
                                                 <td style="width: 125px;" align="right">
                                                     <asp:Label ID="lblWaLiErTaxRate" runat="server" SkinID="NoBold" Text='<%#String.Format("{0:n6}", Eval("WA_LI_ER_TAX_RATE")) %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvWorkCompCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvWorkCompCode" runat="server" ControlToValidate="rcbWorkCompCode"
                                    ErrorMessage="Please select Wrk Comp Code" Display="Dynamic" ForeColor="Red"
                                    ValidationGroup="valWorkComp"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkCompCode" runat="server" Text='<%# Eval("WORKERS_COMP_CLASS.WRK_COMP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WORKERS_COMP_CLASS.DESCRIPTION" FilterControlAltText="Filter WORKERS_COMP_CLASS.DESCRIPTION column"
                            HeaderText="Description" SortExpression="WORKERS_COMP_CLASS.DESCRIPTION" UniqueName="WORKERS_COMP_CLASS.DESCRIPTION"
                            FilterControlWidth="70%" AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                            <EditItemTemplate>
                                <asp:Label ID="lblWorkDescription" runat="server" Text='<%# Eval("WORKERS_COMP_CLASS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblWorkDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkDescription" runat="server" Text='<%# Eval("WORKERS_COMP_CLASS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="RATE_FACTOR" DataType="System.Decimal" FilterControlAltText="Filter RATE_FACTOR column"
                            HeaderText="Rate" SortExpression="RATE_FACTOR" UniqueName="RATE_FACTOR" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkRateFactor" MaxLength="9" Text='<%# Bind("RATE_FACTOR") %>'
                                    TabIndex="3" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvRate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvRate" runat="server" ControlToValidate="rntbWorkRateFactor"
                                    ErrorMessage="Please enter Rate" Display="Dynamic" ForeColor="Red" ValidationGroup="valWorkComp"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkRateFactor" runat="server" Text='<%#string.Format("{0:n6}", Eval("RATE_FACTOR" )) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TAXABLE_FLAG" FilterControlAltText="Filter TAXABLE_FLAG column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Taxable?"
                            SortExpression="TAXABLE_FLAG" UniqueName="TAXABLE_FLAG" FilterControlWidth="80%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbWorkTaxable" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbWorkTaxable_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbWorkTaxable" runat="server">
                                    <script type="text/javascript">
                                        function rcbWorkTaxable_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("TAXABLE_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkWorkTaxable" runat="server" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                    TabIndex="4" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkWorkTaxable" runat="server" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkWorkTaxable" runat="server" TabIndex="3" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Employer Contrib?"
                            SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG" FilterControlWidth="80%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbWorkEmployerContrib" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbWorkEmployerContrib_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbWorkEmployerContrib" runat="server">
                                    <script type="text/javascript">
                                        function rcbWorkEmployerContrib_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("EMPLOYER_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkWorkEmployerContrib" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                    TabIndex="5" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkWorkEmployerContrib" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkWorkEmployerContrib" runat="server" TabIndex="5" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Employee Contrib?"
                            SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG" FilterControlWidth="80%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbWorkEmployeeContrib" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbWorkEmployeeContrib_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbWorkEmployeeContrib" runat="server">
                                    <script type="text/javascript">
                                        function rcbWorkEmployeeContrib_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("EMPLOYEE_CONTRIB_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkWorkEmployeeContrib" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                    TabIndex="6" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkWorkEmployeeContrib" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkWorkEmployeeContrib" runat="server" TabIndex="6" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DRAFT_FLAG" FilterControlAltText="Filter DRAFT_FLAG column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo" HeaderText="Draft?"
                            SortExpression="DRAFT_FLAG" UniqueName="DRAFT_FLAG" FilterControlWidth="80%">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbWorkDraft" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DRAFT_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbWorkDraft_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbWorkDraft" runat="server">
                                    <script type="text/javascript">
                                        function rcbWorkDraft_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DRAFT_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DRAFT_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkWorkDraft" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                    TabIndex="7" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkWorkDraft" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkWorkDraft" runat="server" TabIndex="7" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="GL Number"
                            SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbGLNumber" runat="server" DataTextField="GL_NUMBER" SelectedValue='<%# Bind("PAY_GL_ID") %>'
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="PAY_GL_ID"
                                    DataSourceID="edsWorkClientPayrollGL" DropDownWidth="550px" OnClientSelectedIndexChanged="rcbGLNumber_OnClientSelectedIndexChanged"
                                    TabIndex="8" Height="200px" Width="90%" EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLType" runat="server" Text="GL Type"></asp:Label>
                                                </td>
                                                <td style="width: 300px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLNumDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblWorkGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                </td>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblWorkGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 300px;">
                                                    <asp:Label ID="lblWorkGLNumDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvGLNumber" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvGLNumber" runat="server" ControlToValidate="rcbGLNumber"
                                    ErrorMessage="Please select GL Number" Display="Dynamic" ForeColor="Red" ValidationGroup="valWorkComp"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblGLNumber" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith" HeaderText="GL Description"
                            SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION" UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblWorkGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblWorkGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WY_WC_TAX_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter WY_WC_TAX_RATE column" HeaderText="WY Tax Rate"
                            SortExpression="WY_WC_TAX_RATE" UniqueName="WY_WC_TAX_RATE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkwywctaxrate" MaxLength="9" Text='<%# Bind("WY_WC_TAX_RATE") %>'
                                    TabIndex="9" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkwywctaxrate" runat="server" Text='<%#string.Format("{0:n6}", Eval("WY_WC_TAX_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WA_LI_EE_TAX_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter WA_LI_EE_TAX_RATE column" HeaderText="WA L&I Employee Tax Rate"
                            SortExpression="WA_LI_EE_TAX_RATE" UniqueName="WA_LI_EE_TAX_RATE" AutoPostBackOnFilter="True"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkwalieetaxrate" MaxLength="9" Text='<%# Bind("WA_LI_EE_TAX_RATE") %>'
                                    TabIndex="10" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkwalieetaxrate" runat="server" Text='<%#string.Format("{0:n6}", Eval("WA_LI_EE_TAX_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WA_LI_ER_TAX_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter WA_LI_ER_TAX_RATE column" HeaderText="WA L&I Employer Tax Rate" SortExpression="WA_LI_ER_TAX_RATE"
                            UniqueName="WA_LI_ER_TAX_RATE" AutoPostBackOnFilter="True" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbWorkwaliertaxrate" MaxLength="9" Text='<%# Bind("WA_LI_ER_TAX_RATE") %>'
                                    TabIndex="11" Width="80%" NumberFormat-DecimalDigits="6" runat="server" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWorkwaliertaxrate" runat="server" Text='<%#string.Format("{0:n6}", Eval("WA_LI_ER_TAX_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteWorkComp" ConfirmTextFormatString="Are you sure you want to delete the Work Comp Code - {0}?"
                            ConfirmTextFields="WORKERS_COMP_CLASS.WRK_COMP_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientWorkCompClass" runat="server" DefaultContainerName="PayLeaveEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_WORK_COMP_CLASS" Include="WORKERS_COMP_CLASS,CLIENT_PAYROLL_GL"
                OrderBy="it.WORKERS_COMP_CLASS.WRK_COMP_CODE">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdWorkComp" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="WRK_COMP_ID" DbType="Int32" />
                    <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdWorkComp" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsWorkClientPayrollGL" runat="server" DefaultContainerName="PayLeaveEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_PAYROLL_GL" Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.gl_type='EXPENSE'"
                OrderBy="it.GL_NUMBER">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdWorkComp" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsWorkersCompClass" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT wcc.wrk_comp_id
                                     , wcc.wrk_comp_code
                                     , wcc.description
                                     , wcc.taxable_flag
                                     , wcc.employer_contrib_flag
                                     , wcc.employee_contrib_flag
                                     , wcc.draft_flag 
                                     , wcc.WY_WC_TAX_RATE
                                     , wcc.WA_LI_EE_TAX_RATE
                                     , wcc.WA_LI_ER_TAX_RATE                                                                                                                                                  
                               FROM 
                                     workers_comp_class wcc
                               WHERE
                                    NOT EXISTS(SELECT 1 FROM client_work_comp_class cwcc WHERE cwcc.client_pay_info_id = :P_CLIENT_PAY_INFO_ID 
                                    AND cwcc.wrk_comp_id = wcc.wrk_comp_id)
                               ORDER BY
                                    wcc.wrk_comp_code">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdWorkComp" Name="P_CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
</table>
