<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollDeductions.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollDeductions" %>
<telerik:RadScriptBlock ID="rsbPayDeduction" runat="server">
    <script language="javascript" type="text/javascript">
        var alertFlag = "Y";

        // Updated By Vignesh Babu.S.S on 12-02-2016 To set the min grid height
        function rgDeduction_OnGridCreated(sender, args) {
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

            // To Get the Remaining Space in browser window
            var decideHt = browserWinHeight - 370;
            if (decideHt < 50)
                decideHt = 50;
            var scrollarea = sender.GridDataDiv;
            // To get the grid total height
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            if (decideHt > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = decideHt + "px";
            }

            if ($find("<%= rgDeduction.ClientID %>") != null) {
                if ($find("<%= rgDeduction.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                    scrollarea.scrollTop = $find("<%= rgDeduction.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rcbDeductionCode_OnClientSelectedIndexChanged(sender, eventArgs) {            
            if (sender.get_selectedItem() != null) {
                var description = eventArgs.get_item().get_attributes().getAttribute("description");
                var deduction_category = eventArgs.get_item().get_attributes().getAttribute("deduction_category");
                var deduction_priority = eventArgs.get_item().get_attributes().getAttribute("deduction_priority");
                var w2_target_box = eventArgs.get_item().get_attributes().getAttribute("w2_target_box");
                var in_out_ded_flag = eventArgs.get_item().get_attributes().getAttribute("in_out_ded_flag");
                var employee_contrib_flag = eventArgs.get_item().get_attributes().getAttribute("employee_contrib_flag");
                var employer_contrib_flag = eventArgs.get_item().get_attributes().getAttribute("employer_contrib_flag");
                var draft_flag = eventArgs.get_item().get_attributes().getAttribute("draft_flag");
                var noncash_earn_flag = eventArgs.get_item().get_attributes().getAttribute("noncash_earn_flag");

                document.getElementById(sender.get_id().replace("rcbDeductionCode", "lblDeductionDescription")).innerHTML = description;
                document.getElementById(sender.get_id().replace("rcbDeductionCode", "lblDeductionCategory")).innerHTML = deduction_category.replace("<em>", "").replace("</em>", "");
                $find(sender.get_id().replace("rcbDeductionCode", "rntbPriority")).set_value(deduction_priority.replace("<em>", "").replace("</em>", ""));
                $find(sender.get_id().replace("rcbDeductionCode", "rtbDedW2TargetBox")).set_value(w2_target_box.replace("<em>", "").replace("</em>", ""));

                document.getElementById(sender.get_id().replace("rcbDeductionCode", "chkDraftFlag")).checked = (draft_flag == "Y");
                document.getElementById(sender.get_id().replace("rcbDeductionCode", "chkEmployeeContribFlag")).checked = (employee_contrib_flag == "Y");
                document.getElementById(sender.get_id().replace("rcbDeductionCode", "chkEmployerContribFlag")).checked = (employer_contrib_flag == "Y");
                document.getElementById(sender.get_id().replace("rcbDeductionCode", "chkInOutDed")).checked = (in_out_ded_flag == "Y");
                document.getElementById(sender.get_id().replace("rcbDeductionCode", "chkNonCashFlag")).checked = (noncash_earn_flag == "Y");
            }
        }

        // Added by Karthik on 12-19-2016
        function rcbDeductionCode_OnClientItemsRequesting(sender, args) {            
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["client_pay_info_id"] = document.getElementById("<%= hfPayInfoIdDeduction.ClientID %>").value;
            if ($find("<%= rgDeduction.ClientID %>").get_masterTableView().get_editItems().length != 0)
                args.get_context()["addlWhere"] = $find("<%= rgDeduction.ClientID %>").get_masterTableView().get_editItems()[0].getDataKeyValue("DEDUCTION_ID");
            else
                args.get_context()["addlWhere"] = "";
        }

        function rcbDeductionCode_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (alertFlag == "Y") {
                        alertFlag = "N";
                        alert("Session Expired");
                        return false;
                    }
                }
                else if (sender.get_items().getItem(0).get_text() == "Error") {
                    sender.hideDropDown();
                    if (alertFlag == "Y") {
                        alertFlag = "N";
                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                        sender.get_items().clear();
                        return false;
                    }
                }
            }
        }

        function rgDeduction_OnCommand(sender, args) {

            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("valDeduction")) {
                    args.set_cancel(true);
                    var chkInOutDed = document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "chkInOutDed")).checked
                    var rcbINandOutEarning = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbINandOutEarning")).get_value();
                    if ((chkInOutDed == true) && (rcbINandOutEarning == "")) {
                        alert("Please select an In/Out Earning Code for this Deduction.");
                        return false;
                    }
                    var rtbClientDescription = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbClientDeductionDesc")).get_value();
                    var rtbDeductionDescription = document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "lblDeductionDescription")).innerHTML;
                    if ((rtbDeductionDescription != "") && (rtbClientDescription == "")) {
                        $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rtbClientDeductionDesc")).set_value(rtbDeductionDescription);
                    }
                    return false;
                }
            }

            if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("valDeduction")) {
                    var rtbClientDescription = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rtbClientDeductionDesc")).get_value();
                    var rtbDeductionDescription = document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "lblDeductionDescription")).innerHTML;
                    if ((rtbDeductionDescription != "") && (rtbClientDescription == "")) {
                        $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rtbClientDeductionDesc")).set_value(rtbDeductionDescription);
                    }
                    args.set_cancel(true);
                    return false;
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rcbEmployerGL_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbEmployerGL", "lblClientPayrollGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblDedGLNumDescription").innerHTML;
            }
        }

        function rcbEmployeeGL_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbEmployeeGL", "lblEmployeeContributionGLDescription")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblEmpGLNumDescription").innerHTML;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                args.set_cancel(true);
            }
        }

        function AddNewButton_OnClientClick(sender, args) {
            if (document.getElementById("<%= hfPayInfoIdDeduction.ClientID %>").value == "") {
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
<table id="tblDeduction" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgDeduction" runat="server" DataSourceID="edsClientDeductions"
                GroupPanelPosition="Top" AllowFilteringByColumn="false" AllowSorting="true" ResolvedRenderMode="Classic"
                AllowAutomaticDeletes="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowPaging="true" PageSize="10">
                <ValidationSettings ValidationGroup="valDeduction" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgDeduction_OnGridCreated" OnCommand="rgDeduction_OnCommand" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="true" FrozenColumnsCount="2" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="CLIENT_DEDUCTION_ID,DEDUCTION_ID"
                    DataSourceID="edsClientDeductions" CommandItemDisplay="Top" EditMode="InPlace"
                    EditItemStyle-VerticalAlign="Top" AllowMultiColumnSorting="true" TableLayout="Fixed" ClientDataKeyNames="DEDUCTION_ID"
                    InsertItemPageIndexAction="ShowItemOnCurrentPage">
                    <CommandItemSettings AddNewRecordText="Add Deduction" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Deduction" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Deduction" ForeColor="White"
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditDeduction"
                            InsertText="Save">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="65px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTIONS.DEDUCTION_CODE" FilterControlAltText="Filter DEDUCTIONS.DEDUCTION_CODE column"
                            HeaderText="Deduction" SortExpression="DEDUCTIONS.DEDUCTION_CODE" UniqueName="DEDUCTIONS.DEDUCTION_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbDeductionCode" runat="server" Height="180px" MarkFirstMatch="true"
                                 HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                 OnClientSelectedIndexChanged="rcbDeductionCode_OnClientSelectedIndexChanged" TabIndex="1" DropDownWidth="720px" 
                                 Width="80%" OnClientItemsRequesting="rcbDeductionCode_OnClientItemsRequesting" OnClientItemsRequested="rcbDeductionCode_OnClientItemsRequested"
                                 EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrDeductionCode" runat="server" Text="Deduction Code"></asp:Label>
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    <asp:Label ID="lblHdrDedDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrDedCategory" runat="server" Text="Category"></asp:Label>
                                                </td>
                                                <td style="width: 80px;" align="left">
                                                    <asp:Label ID="lblHdrDedPriority" runat="server" Text="Deduction Priority"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrInOutDedFlag" runat="server" Text="In Out Ded Flag"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    #= Text #
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    #= Attributes.description  #
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    #= Attributes.deduction_category  #
                                                </td>
                                                <td style="width: 80px;" align="right">
                                                    #= Attributes.deduction_priority  #
                                                </td>
                                                <td style="width: 100px;" align="center">
                                                    #= Attributes.in_out_ded_flag  #
                                                </td>                                                
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetDeductionCode">
                                    </WebServiceSettings>
                                 </telerik:RadComboBox>
                                <asp:Label ID="lblrfvDeductionCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDeductionCode" runat="server" ControlToValidate="rcbDeductionCode"
                                    ErrorMessage="Please select Deduction" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDeductionCode" runat="server" Text='<%# Eval("DEDUCTIONS.DEDUCTION_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_DEDUCTION_DESC" FilterControlAltText="Filter CLIENT_DEDUCTION_DESC column"
                            HeaderText="Client Description" SortExpression="CLIENT_DEDUCTION_DESC" UniqueName="CLIENT_DEDUCTION_DESC"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbClientDeductionDesc" runat="server" Width="80%" MaxLength="60"
                                    TabIndex="2" Style="text-transform: uppercase" Text='<%# Bind("CLIENT_DEDUCTION_DESC") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvClientDeductionDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvClientDeductionDesc" runat="server" ControlToValidate="rtbClientDeductionDesc"
                                    ErrorMessage="Please enter Client Description" Display="Dynamic" ForeColor="Red"
                                    ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblClientDeductionDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_DEDUCTION_DESC") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="280px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTIONS.DEDUCTION_CATEGORY" FilterControlAltText="Filter DEDUCTIONS.DEDUCTION_CATEGORY column"
                            HeaderText="Category" SortExpression="DEDUCTIONS.DEDUCTION_CATEGORY" UniqueName="DEDUCTIONS.DEDUCTION_CATEGORY"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblDeductionCategory" runat="server" Text='<%# Eval("DEDUCTIONS.DEDUCTION_CATEGORY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblDeductionCategory" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDeductionCategory" runat="server" Text='<%# Eval("DEDUCTIONS.DEDUCTION_CATEGORY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARN_DED_FREQUENCIES2.FRQ_CODE" FilterControlAltText="Filter EARN_DED_FREQUENCIES2.FRQ_CODE column"
                            HeaderText="Frequency" SortExpression="EARN_DED_FREQUENCIES2.FRQ_CODE" UniqueName="EARN_DED_FREQUENCIES2.FRQ_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbFrequencyCode" runat="server" DataTextField="FRQ_CODE"
                                    Filter="StartsWith" TabIndex="3" SelectedValue='<%# Bind("EARN_DED_FRQ_ID") %>'
                                    HighlightTemplatedItems="true" DataValueField="EARN_DED_FRQ_ID" Width="80%" DataSourceID="edsEarnDedFrequencie"
                                    DropDownWidth="450px" OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrDedFrequencyCode" runat="server" Text="Frequency Code"></asp:Label>
                                                </td>
                                                <td style="width: 300px;" align="left">
                                                    <asp:Label ID="lblHdrDedFrequencyDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblDedFrequencyCode" runat="server" SkinID="NoBold" Text='<%# Eval("FRQ_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 300px;">
                                                    <asp:Label ID="lblDedFrequencyDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvFrequencyCode" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvFrequencyCode" runat="server" ControlToValidate="rcbFrequencyCode"
                                    ErrorMessage="Please select Frequency" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblFrequencyCode" runat="server" Text='<%# Eval("EARN_DED_FREQUENCIES2.FRQ_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTION_PRIORITY" DataType="System.Int16"
                            FilterControlAltText="Filter DEDUCTION_PRIORITY column" HeaderText="Priority"
                            SortExpression="DEDUCTION_PRIORITY" UniqueName="DEDUCTION_PRIORITY" FilterControlWidth="65%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" DefaultInsertValue="0">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbPriority" MaxLength="3" Text='<%# Bind("DEDUCTION_PRIORITY") %>'
                                    NumberFormat-DecimalDigits="0" runat="server" Width="80%" NumberFormat-GroupSeparator=""
                                    NumberFormat-AllowRounding="false" Style="text-align: right;" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvPriority" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvPriority" runat="server" ControlToValidate="rntbPriority"
                                    ErrorMessage="Please enter Priority" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPriority" runat="server" Text='<%# Eval("DEDUCTION_PRIORITY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PAYEE_CATEGORY" FilterControlAltText="Filter PAYEE_CATEGORY column"
                            HeaderText="Payee Category" SortExpression="PAYEE_CATEGORY" UniqueName="PAYEE_CATEGORY"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbPayeeCategory" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAYEE_CATEGORY").CurrentFilterValue %>'
                                    Width="90%" TabIndex="5" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbPayeeCategory_OnClientSelectedIndexChanged">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" />
                                        <telerik:RadComboBoxItem runat="server" Text="INVOLUNTARY" Value="INVOLUNTARY" />
                                        <telerik:RadComboBoxItem runat="server" Text="OTHERS" Value="OTHERS" />
                                        <telerik:RadComboBoxItem runat="server" Text="VENDOR" Value="VENDOR" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbPayeeCategory" runat="server">
                                    <script type="text/javascript">
                                        function rcbPayeeCategory_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("PAYEE_CATEGORY", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("PAYEE_CATEGORY", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbPayeeCategory" runat="server" SelectedValue='<%# Bind("PAYEE_CATEGORY") %>'
                                    Width="90%" TabIndex="5" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="NONE" Value="NONE" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="INVOLUNTARY" Value="INVOLUNTARY" />
                                        <telerik:RadComboBoxItem runat="server" Text="OTHERS" Value="OTHERS" />
                                        <telerik:RadComboBoxItem runat="server" Text="VENDOR" Value="VENDOR" />
                                    </Items>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPayeeCategory" runat="server" Text='<%# Eval("PAYEE_CATEGORY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ER_PERCENT" DataType="System.Int32" FilterControlAltText="Filter ER_PERCENT column"
                            HeaderText="ER Percent" SortExpression="ER_PERCENT" UniqueName="ER_PERCENT" FilterControlWidth="60%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbERPercent" MaxLength="8" Text='<%# Bind("ER_PERCENT") %>'
                                    NumberFormat-DecimalDigits="0" runat="server" Width="80%" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvERPercent" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvERPercent" runat="server" ControlToValidate="rntbERPercent"
                                    ErrorMessage="Please enter ER Percent" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERPercent" runat="server" Text='<%# Eval("ER_PERCENT") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ER_AMOUNT" FilterControlAltText="Filter ER_AMOUNT column"
                            HeaderText="ER Amount" SortExpression="ER_AMOUNT" UniqueName="ER_AMOUNT" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbERAmount" MaxLength="12" Text='<%# Bind("ER_AMOUNT") %>'
                                    NumberFormat-DecimalDigits="2" runat="server" Width="80%" Style="text-align: right;"
                                    TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvERAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvERAmount" runat="server" ControlToValidate="rntbERAmount"
                                    ErrorMessage="Please enter ER Amount" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERAmount" runat="server" Text='<%#string.Format("{0:n2}", Eval("ER_AMOUNT")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ER_LIMIT_AMOUNT" FilterControlAltText="Filter ER_LIMIT_AMOUNT column"
                            HeaderText="ER Limit Amt" SortExpression="ER_LIMIT_AMOUNT" UniqueName="ER_LIMIT_AMOUNT"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbERLimitAmount" MaxLength="12" Text='<%# Bind("ER_LIMIT_AMOUNT") %>'
                                    NumberFormat-DecimalDigits="2" runat="server" Width="80%" Style="text-align: right;"
                                    TabIndex="8" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvERLimitAmount" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvERLimitAmount" runat="server" ControlToValidate="rntbERLimitAmount"
                                    ErrorMessage="Please enter ER Limit Amt" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERLimitAmount" runat="server" Text='<%#string.Format("{0:n2}", Eval("ER_LIMIT_AMOUNT")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARN_DED_FREQUENCIES1.FRQ_CODE" FilterControlAltText="Filter EARN_DED_FREQUENCIES1.FRQ_CODE column"
                            HeaderText="ER Limit Freq" SortExpression="EARN_DED_FREQUENCIES1.FRQ_CODE" UniqueName="EARN_DED_FREQUENCIES1.FRQ_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbERLimitFreq" runat="server" DataTextField="FRQ_CODE"
                                    SelectedValue='<%# Bind("ER_LIMIT_EARN_DED_FRQ_ID") %>' HighlightTemplatedItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                    Filter="StartsWith" DataValueField="EARN_DED_FRQ_ID" Width="80%" DataSourceID="edsEarnDedFrequencies"
                                    DropDownWidth="300px" EmptyMessage="Select" TabIndex="9">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrERFrequencyCode" runat="server" Text="Frequency Code"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrERFrequencyDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblERFrequencyCode" runat="server" SkinID="NoBold" Text='<%# Eval("FRQ_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblERFrequencyDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERLimitFreq" runat="server" Text='<%# Eval("EARN_DED_FREQUENCIES1.FRQ_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EE_LIMIT_AMOUNT" FilterControlAltText="Filter EE_LIMIT_AMOUNT column"
                            HeaderText="EE Limit Amt" SortExpression="EE_LIMIT_AMOUNT" UniqueName="EE_LIMIT_AMOUNT"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbEELimitAmout" MaxLength="12" Text='<%# Bind("EE_LIMIT_AMOUNT") %>'
                                    NumberFormat-DecimalDigits="2" runat="server" Width="80%" Style="text-align: right;"
                                    TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvEELimitAmout" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvEELimitAmout" runat="server" ControlToValidate="rntbEELimitAmout"
                                    ErrorMessage="Please enter EE Limit Amt" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEELimitAmout" runat="server" Text='<%#string.Format("{0:n2}", Eval("EE_LIMIT_AMOUNT")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARN_DED_FREQUENCIES.FRQ_CODE" FilterControlAltText="Filter EARN_DED_FREQUENCIES.FRQ_CODE column"
                            HeaderText="EE Limit Freq" SortExpression="EARN_DED_FREQUENCIES.FRQ_CODE" UniqueName="EARN_DED_FREQUENCIES.FRQ_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbEELimitFreq" runat="server" DataTextField="FRQ_CODE"
                                    SelectedValue='<%# Bind("EE_LIMIT_EARN_DED_FRQ_ID") %>' MarkFirstMatch="true"
                                    Filter="StartsWith" DataValueField="EARN_DED_FRQ_ID" DataSourceID="edsEarnDedFrequencies"
                                    DropDownWidth="400px" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                    EmptyMessage="Select" TabIndex="11" Width="140px">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrEELimitFrequencyCode" runat="server" Text="Frequency Code"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrEELimitFrequencyDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblEELimitFrequencyCode" runat="server" SkinID="NoBold" Text='<%# Eval("FRQ_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblEELimitFrequencyDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEELimitFreq" runat="server" Text='<%# Eval("EARN_DED_FREQUENCIES.FRQ_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DATA_TYPE" FilterControlAltText="Filter DATA_TYPE column"
                            HeaderText="Data Type" SortExpression="DATA_TYPE" UniqueName="DATA_TYPE" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbDedDataType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DATA_TYPE").CurrentFilterValue %>'
                                    Width="80%" TabIndex="12" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" OnClientSelectedIndexChanged="rcbDedDataType_OnClientSelectedIndexChanged">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="FLAT_AMT" Value="FLAT_AMT" />
                                        <telerik:RadComboBoxItem runat="server" Text="PERCENT" Value="PERCENT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbDedDataType" runat="server">
                                    <script type="text/javascript">
                                        function rcbDedDataType_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DATA_TYPE", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DATA_TYPE", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbDedDataType" runat="server" SelectedValue='<%# Bind("DATA_TYPE") %>'
                                    Width="80%" TabIndex="12" OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="FLAT_AMT" Value="FLAT_AMT" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="PERCENT" Value="PERCENT" />
                                    </Items>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDedDataType" runat="server" Text='<%# Eval("DATA_TYPE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEFAULT_FLAT_AMT" FilterControlAltText="Filter DEFAULT_FLAT_AMT column"
                            HeaderText="Default Flat Amt" SortExpression="DEFAULT_FLAT_AMT" UniqueName="DEFAULT_FLAT_AMT"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbDefaultFlatAmt" MaxLength="12" Text='<%# Bind("DEFAULT_FLAT_AMT") %>'
                                    NumberFormat-DecimalDigits="2" runat="server" Width="80%" Style="text-align: right;"
                                    TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvDefaultFlatAmt" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDefaultFlatAmt" runat="server" ControlToValidate="rntbDefaultFlatAmt"
                                    ErrorMessage="Please enter Default Flat Amt" Display="Dynamic" ForeColor="Red"
                                    ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDefaultFlatAmt" runat="server" Text='<%#string.Format("{0:n2}",  Eval("DEFAULT_FLAT_AMT")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEFAULT_PERCENT" FilterControlAltText="Filter DEFAULT_PERCENT column"
                            HeaderText="Default Percent" SortExpression="DEFAULT_PERCENT" UniqueName="DEFAULT_PERCENT"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbDefaultPercent" MaxLength="9" Text='<%# Bind("DEFAULT_PERCENT") %>'
                                    NumberFormat-DecimalDigits="4" runat="server" Width="80%" NumberFormat-GroupSeparator=""
                                    Style="text-align: right;" TabIndex="14" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvDefaultPercent" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDefaultPercent" runat="server" ControlToValidate="rntbDefaultPercent"
                                    ErrorMessage="Please enter Default Percent" Display="Dynamic" ForeColor="Red"
                                    ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDefaultPercent" runat="server" Text='<%#string.Format("{0:n4}",  Eval("DEFAULT_PERCENT")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="W2_TARGET_BOX" FilterControlAltText="Filter W2_TARGET_BOX column"
                            HeaderText="W2 Box" SortExpression="W2_TARGET_BOX" UniqueName="W2_TARGET_BOX"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbDedW2TargetBox" runat="server" Text='<%# Bind("W2_TARGET_BOX") %>'
                                    TabIndex="15" Width="80%" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDedW2TargetBox" runat="server" Text='<%# Eval("W2_TARGET_BOX") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" FilterControlWidth="70%" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpDedEffDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                    MinDate="01/01/1900" MaxDate="01/01/3000">
                                    <DateInput ID="diDedEffDate" runat="server" TabIndex="16" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvDedEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDedEffDate" runat="server" ControlToValidate="rdpDedEffDate"
                                    ErrorMessage="Please select Eff Date" Display="Dynamic" ForeColor="Red" ValidationGroup="valDeduction"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDedEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpDedTermDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                    MinDate="01/01/1900" MaxDate="01/01/3000">
                                    <DateInput ID="diDedTermDate" runat="server" TabIndex="17" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvDedTermDate" runat="server" ControlToValidate="rdpDedTermDate"
                                    Display="Dynamic" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpDedEffDate"
                                    ErrorMessage="<br/> Please Check the Date Range" ValidationGroup="valDeduction"></asp:CompareValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDedTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                            HeaderText="Employer Contrib?" SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbEmployerContribFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbEmployerContribFlag_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbEmployerContribFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbEmployerContribFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkEmployerContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                    TabIndex="18" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkEmployerContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkEmployerContribFlag" runat="server" TabIndex="18" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                            HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbEmployeeContribFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbEmployeeContribFlag_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbEmployeeContribFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbEmployeeContribFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkEmployeeContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                    TabIndex="19" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkEmployeeContribFlag" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkEmployeeContribFlag" runat="server" TabIndex="19" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DRAFT_FLAG" FilterControlAltText="Filter DRAFT_FLAG column"
                            HeaderText="Flex125 Draft?" SortExpression="DRAFT_FLAG" UniqueName="DRAFT_FLAG" FilterControlWidth="70%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbDraftFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DRAFT_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbDraftFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbDraftFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbDraftFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkDraftFlag" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                    TabIndex="20" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkDraftFlag" runat="server" Checked='<%# IIF(Eval("DRAFT_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkDraftFlag" runat="server" TabIndex="20" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INCLUDE_IN_ADDL_CHECK_FLAG" FilterControlAltText="Filter INCLUDE_IN_ADDL_CHECK_FLAG column"
                            HeaderText="Incl in Addl Check?" SortExpression="INCLUDE_IN_ADDL_CHECK_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true"
                            UniqueName="INCLUDE_IN_ADDL_CHECK_FLAG">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbIncludeinAddlCheckFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INCLUDE_IN_ADDL_CHECK_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbIncludeinAddlCheckFlag_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbIncludeinAddlCheckFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbIncludeinAddlCheckFlag_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("INCLUDE_IN_ADDL_CHECK_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("INCLUDE_IN_ADDL_CHECK_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkIncludeinAddlCheckFlag" runat="server" Checked='<%# IIF(Eval("INCLUDE_IN_ADDL_CHECK_FLAG")="Y","True","False") %>'
                                    TabIndex="21" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIncludeinAddlCheckFlag" runat="server" Checked='<%# IIF(Eval("INCLUDE_IN_ADDL_CHECK_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkIncludeinAddlCheckFlag" runat="server" TabIndex="21" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTIONS.NONCASH_EARN_FLAG" FilterControlAltText="Filter DEDUCTIONS.NONCASH_EARN_FLAG column"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true" HeaderText="NonCash Earning?"
                            SortExpression="DEDUCTIONS.NONCASH_EARN_FLAG" UniqueName="DEDUCTIONS.NONCASH_EARN_FLAG">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbNonCash" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEDUCTIONS.NONCASH_EARN_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbNonCash_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbNonCash" runat="server">
                                    <script type="text/javascript">
                                        function rcbNonCash_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DEDUCTIONS.NONCASH_EARN_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DEDUCTIONS.NONCASH_EARN_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkNonCashFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("DEDUCTIONS.NONCASH_EARN_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkNonCashFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("DEDUCTIONS.NONCASH_EARN_FLAG")="Y","True","False") %>' />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkNonCashFlag" runat="server" Enabled="false" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTIONS.IN_OUT_DED_FLAG" FilterControlAltText="Filter DEDUCTIONS.IN_OUT_DED_FLAG column"
                            HeaderText="In/Out?" SortExpression="DEDUCTIONS.IN_OUT_DED_FLAG" UniqueName="DEDUCTIONS.IN_OUT_DED_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbInOutDed" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DEDUCTIONS.IN_OUT_DED_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbInOutDed_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbInOutDed" runat="server">
                                    <script type="text/javascript">
                                        function rcbInOutDed_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("DEDUCTIONS.IN_OUT_DED_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("DEDUCTIONS.IN_OUT_DED_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkInOutDed" runat="server" Checked='<%# IIF(Eval("DEDUCTIONS.IN_OUT_DED_FLAG")="Y","True","False") %>'
                                    TabIndex="22" Enabled="false" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkInOutDed" runat="server" Checked='<%# IIF(Eval("DEDUCTIONS.IN_OUT_DED_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkInOutDed" runat="server" TabIndex="22 " Enabled="false" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_EARNINGS.CLIENT_EARNING_DESC" FilterControlAltText="Filter CLIENT_EARNINGS.CLIENT_EARNING_DESC column"
                            HeaderText="In/Out Earning" SortExpression="CLIENT_EARNINGS.CLIENT_EARNING_DESC"
                            UniqueName="CLIENT_EARNINGS.CLIENT_EARNING_DESC" FilterControlWidth="70%" AndCurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="True" CurrentFilterFunction="StartsWith">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbINandOutEarning" runat="server" DataTextField="CLIENT_EARNING_DESC"
                                    Filter="StartsWith" DataValueField="CLIENT_EARNING_ID" DataSourceID="sdsPayTimeCodes"
                                    SelectedValue='<%# Bind("IN_OUT_CLI_EARN_ID") %>' DropDownWidth="700px" TabIndex="23"
                                    Width="90%" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrEarningCode" runat="server" Text="Earning Code"></asp:Label>
                                                </td>
                                                <td style="width: 220px;" align="left">
                                                    <asp:Label ID="lblHdrEarningDesc" runat="server" Text="Client Earning Desc"></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrEarningDataType" runat="server" Text="DataType"></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrEarningDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrEarningInOut" runat="server" Text="IN/OUT"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 120px;">
                                                    <asp:Label ID="lblEarningCode" runat="server" SkinID="NoBold" Text='<%# Eval("EARNING_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 220px;">
                                                    <asp:Label ID="lblEarningDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_EARNING_DESC") %>'></asp:Label>
                                                </td>
                                                <td style="width: 120px;">
                                                    <asp:Label ID="lblEarningDataType" runat="server" SkinID="NoBold" Text='<%# Eval("DATA_TYPE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 120px;">
                                                    <asp:Label ID="lblEarningDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="width: 120px;">
                                                    <asp:Label ID="lblEarningInOut" runat="server" SkinID="NoBold" Text='<%# Eval("IN_OUT_EARN_FLAG") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblINandOutEarning" runat="server" Text='<%# Eval("CLIENT_EARNINGS.CLIENT_EARNING_DESC") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLI_EARN_SET.CLI_EAR_SET_CODE" FilterControlAltText="Filter CLI_EARN_SET.CLI_EAR_SET_CODE column"
                            HeaderText="Earning Set" SortExpression="CLI_EARN_SET.CLI_EAR_SET_CODE" UniqueName="CLI_EARN_SET.CLI_EAR_SET_CODE"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbEarningSet" runat="server" DataTextField="CLI_EAR_SET_CODE"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="24"
                                    SelectedValue='<%# Bind("CLI_EARN_SET_ID") %>' DataValueField="CLI_EARN_SET_ID"
                                    DataSourceID="edsCliEarnSet" DropDownWidth="450px" EmptyMessage="Select" Width="80%">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrCliEarnSetCode" runat="server" Text="Cli Earn Set Code"></asp:Label>
                                                </td>
                                                <td style="width: 200px;" align="left">
                                                    <asp:Label ID="lblHdrCliEarnDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblHdrCliEarnSetId" runat="server" Text="Cli Earn Set Id"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblCliEarnSetCode" runat="server" SkinID="NoBold" Text='<%# Eval("CLI_EAR_SET_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 200px;">
                                                    <asp:Label ID="lblCliEarnDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="display: none;">
                                                    <asp:Label ID="lblCliEarnSetId" runat="server" SkinID="NoBold" Text='<%# Eval("CLI_EARN_SET_ID") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEarningSet" runat="server" Text='<%# Eval("CLI_EARN_SET.CLI_EAR_SET_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                            HeaderText="Employer GL" SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbEmployerGL" runat="server" DataTextField="GL_NUMBER"
                                    SelectedValue='<%# Bind("EMPLOYER_PAY_GL_ID") %>' Width="90%" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                    HighlightTemplatedItems="true" TabIndex="25" OnClientSelectedIndexChanged="rcbEmployerGL_OnClientSelectedIndexChanged"
                                    DataValueField="PAY_GL_ID" DataSourceID="edsPayrollGLs" DropDownWidth="600px"
                                    EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrDedGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrDedGLType" runat="server" Text="GL Type"></asp:Label>
                                                </td>
                                                <td style="width: 300px;" align="left">
                                                    <asp:Label ID="lblHdrDedGLNumDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblDedGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblDedGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 300px;">
                                                    <asp:Label ID="lblDedGLNumDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEmployerGL" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL1.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL1.GL_NUMBER column"
                            HeaderText="Employee GL" SortExpression="CLIENT_PAYROLL_GL1.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL1.GL_NUMBER"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbEmployeeGL" runat="server" DataTextField="GL_NUMBER"
                                    SelectedValue='<%# Bind("EMPLOYEE_PAY_GL_ID") %>' Width="90%" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                    HighlightTemplatedItems="true" DataValueField="PAY_GL_ID" DataSourceID="edsPayrollGL"
                                    DropDownWidth="600px" TabIndex="26" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbEmployeeGL_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrWorkGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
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
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblEmpGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblEmpGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 300px;">
                                                    <asp:Label ID="lblEmpGLNumDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEmployeeGL" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL1.GL_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                            HeaderText="Description" SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION" UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblClientPayrollGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblClientPayrollGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblClientPayrollGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL1.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL1.DESCRIPTION column"
                            HeaderText="Employee Contribution GL Desc" SortExpression="CLIENT_PAYROLL_GL1.DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                            UniqueName="CLIENT_PAYROLL_GL1.DESCRIPTION">
                            <EditItemTemplate>
                                <asp:Label ID="lblEmployeeContributionGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL1.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEmployeeContributionGLDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEmployeeContributionGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL1.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="300px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEDUCTIONS.DESCRIPTION" FilterControlAltText="Filter DEDUCTIONS.DESCRIPTION column"
                            HeaderText="Deduction Description" SortExpression="DEDUCTIONS.DESCRIPTION" UniqueName="DEDUCTIONS.DESCRIPTION"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblDeductionDescription" runat="server" Text='<%# Eval("DEDUCTIONS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblDeductionDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDeductionDescription" runat="server" Text='<%# Eval("DEDUCTIONS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CAPTION_401K" FilterControlAltText="Filter CAPTION_401K column"
                            HeaderText="401K Caption" SortExpression="CAPTION_401K" UniqueName="CAPTION_401K"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCaption401K" runat="server" Width="80%" MaxLength="40"
                                    TabIndex="27" Style="text-transform: uppercase" Text='<%# Bind("CAPTION_401K") %>'
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCaption401K" runat="server" Text='<%# Eval("CAPTION_401K") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CATEGORY_401K" FilterControlAltText="Filter CATEGORY_401K column"
                            HeaderText="401K Category" SortExpression="CATEGORY_401K" UniqueName="CATEGORY_401K"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCategory401k" Width="80%" MaxLength="40" Style="text-transform: uppercase"
                                    runat="server" Text='<%# Bind("CATEGORY_401K") %>' TabIndex="28" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCategory401k" runat="server" Text='<%# Eval("CATEGORY_401K") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OPT_REPORT_FIELD_1" FilterControlAltText="Filter OPT_REPORT_FIELD_1 column"
                            HeaderText="Opt Report Field 1" SortExpression="OPT_REPORT_FIELD_1" UniqueName="OPT_REPORT_FIELD_1"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOptReportField1" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    runat="server" Text='<%# Bind("OPT_REPORT_FIELD_1") %>' TabIndex="29" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOptReportField1" runat="server" Text='<%# Eval("OPT_REPORT_FIELD_1") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OPT_REPORT_FIELD_2" FilterControlAltText="Filter OPT_REPORT_FIELD_2 column"
                            HeaderText="Opt Report Field 2" SortExpression="OPT_REPORT_FIELD_2" UniqueName="OPT_REPORT_FIELD_2"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOptReportField2" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    runat="server" Text='<%# Bind("OPT_REPORT_FIELD_2") %>' TabIndex="30" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOptReportField2" runat="server" Text='<%# Eval("OPT_REPORT_FIELD_2") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="OPT_REPORT_FIELD_3" FilterControlAltText="Filter OPT_REPORT_FIELD_3 column"
                            HeaderText="Opt Report Field 3" SortExpression="OPT_REPORT_FIELD_3" UniqueName="OPT_REPORT_FIELD_3"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbOptReportField3" Width="80%" MaxLength="20" Style="text-transform: uppercase"
                                    runat="server" Text='<%# Bind("OPT_REPORT_FIELD_3") %>' TabIndex="31" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblOptReportField3" runat="server" Text='<%# Eval("OPT_REPORT_FIELD_3") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" HeaderText="Active?"
                            SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbActive" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbActive_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbActive" runat="server">
                                    <script type="text/javascript">
                                        function rcbActive_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("ACTIVE_FLAG", args.get_item().get_value(), "EqualTo");

                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkActiveFlag" TabIndex="32" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkActiveFlag" runat="server" Enabled="false" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkActiveFlag" runat="server" Checked="true" TabIndex="32" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteDeduction" ConfirmTextFormatString="Are you sure you want to delete the Deduction - {0}?"
                            ConfirmTextFields="DEDUCTIONS.DEDUCTION_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="45px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientDeductions" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_DEDUCTIONS" Include="DEDUCTIONS,CLI_EARN_SET,CLIENT_EARNINGS,EARN_DED_FREQUENCIES2,EARN_DED_FREQUENCIES1,EARN_DED_FREQUENCIES,CLIENT_PAYROLL_GL,CLIENT_PAYROLL_GL1"
                OrderBy="it.DEDUCTIONS.DEDUCTION_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                    <asp:Parameter Name="EARN_DED_FRQ_ID" DbType="Int32" />
                    <asp:Parameter Name="DEDUCTION_ID" DbType="Int32" />
                    <asp:Parameter Name="CLIENT_DEDUCTION_ID" DbType="Int32" />
                    <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="INCLUDE_IN_ADDL_CHECK_FLAG" DbType="String" />
                    <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                    <asp:Parameter Name="PAYEE_CATEGORY" DbType="String" DefaultValue="Y" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                    <asp:Parameter Name="EARN_DED_FRQ_ID" DbType="Int32" />
                    <asp:Parameter Name="CLIENT_DEDUCTION_ID" DbType="Int32" />
                    <asp:Parameter Name="DEDUCTION_ID" DbType="Int32" />
                    <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="INCLUDE_IN_ADDL_CHECK_FLAG" DbType="String" />
                    <asp:Parameter Name="DRAFT_FLAG" DbType="String" />
                    <asp:Parameter Name="PAYEE_CATEGORY" DbType="String" DefaultValue="Y" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                </UpdateParameters>
            </asp:EntityDataSource>            
            <asp:EntityDataSource ID="edsCliEarnSet" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableFlattening="False" EntitySetName="CLI_EARN_SET" Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID"
                OrderBy="it.CLI_EAR_SET_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsEarnDedFrequencie" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableFlattening="False" EntitySetName="EARN_DED_FREQUENCIES" Where="it.EARN_DEDUCTION_FLAG='Y'"
                OrderBy="it.FRQ_CODE">
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsPayrollGL" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_GL" Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.gl_type='LIABILITY'"
                OrderBy="it.GL_NUMBER">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsPayrollGLs" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_GL" Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.gl_type='EXPENSE'"
                OrderBy="it.GL_NUMBER">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsEarnDedFrequencies" runat="server" DefaultContainerName="PayDedERMatchEntities"
                EntitySetName="EARN_DED_FREQUENCIES" Where="it.LIMIT_FLAG='Y'" OrderBy="it.FRQ_CODE">
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsPayTimeCodes" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT EARNING_CODE
            , CLIENT_EARNING_ID
            , CLIENT_PAY_INFO_ID
            , CLIENT_EARNING_DESC
            , DATA_TYPE
            , DESCRIPTION
            , IN_OUT_EARN_FLAG                                                                        
      FROM 
            CLIENT_EARNINGS_VIEW 
       WHERE
           CLIENT_PAY_INFO_ID=:P_CLIENT_PAY_INFO_ID 
           AND IN_OUT_EARN_FLAG='Y'
      ORDER BY
           EARNING_CODE">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdDeduction" Name="P_CLIENT_PAY_INFO_ID"
                        DbType="Int32" PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfPayInfoIdDeduction" runat="server" />
        </td>
    </tr>
</table>
