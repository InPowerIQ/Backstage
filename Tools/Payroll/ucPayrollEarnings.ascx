<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPayrollEarnings.ascx.vb"
    Inherits="Tools_Payroll_ucPayrollEarnings" %>
<asp:HiddenField ID="hfPayInfoIdEarnings" runat="server" />
<telerik:RadScriptBlock ID="rsbEarnings" runat="server">
    <script language="javascript" type="text/javascript">
        var AllowRowSelect = "Y";
        var SelectedIndex;

        function rgEarnings_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgEarnings_OnRowSelecting(sender, args) { 
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfTaxEclus.ClientID%>").value == "yes") {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function EaringsInsert_OnClientClick(sender) {
            if (document.getElementById("<%= hfPayInfoIdEarnings.ClientID %>").value == "") {
                alert("Please select Group");
                return false;
            }
            if (document.getElementById("<%= hfTaxEclus.ClientID %>").value == "yes") {
                alert("Please save or cancel the changes");
                return false;
            }
        }

        function TaxExclusionsInsert_OnClientClick(sender) {
            if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                alert("Please save or cancel the changes");
                return false;
            }
            else if ($find("<%= rgEarnings.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                alert("Please select Earnings before adding Tax Exclusion.");
                return false;
            }
        }

        function rgTaxExclusions_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgTaxExculsion")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
        }

        function rgTaxExclusions_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgTaxExclusions_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                    alert("Please save or cancel the changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                    AllowRowSelect = "Y"
                }
            }
        }

        function rgEarnings_OnCommand(sender, args) {     
            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgEarnings")) {
                    args.set_cancel(true);
                    return false;
                }
                if (args.get_commandName() == "PerformInsert") {
                    var chkNonCash = document.getElementById(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "chkNonCash")).checked;
                    var rcbCashDedu = $find(sender.get_masterTableView().get_insertItem().cells[0].firstChild.id.replace("PerformInsertButton", "rcbCashDedu")).get_value();
                }
                else if (args.get_commandName() == "Update") {
                    var chkNonCash = document.getElementById(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "chkNonCash")).checked;
                    var rcbCashDedu = $find(sender.get_masterTableView().get_editItems()[0].get_element().cells[0].firstChild.id.replace("UpdateButton", "rcbCashDedu")).get_value();
                }
                if (chkNonCash == true) {
                    if (rcbCashDedu == "") {
                        alert("Please select a NonCash Deduction Code for this Earning.");
                        args.set_cancel(true);
                    }
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfTaxEclus.ClientID %>").value == "yes") {
                    alert("Please save or cancel the changes");
                    args.set_cancel(true);
                }
            }
        }

        function rgEarnings_OnGridCreated(sender, args) {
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
            var browserWinHeight = browserWinHeight - 320;
            var scrollArea = $find("<%= rgEarnings.ClientID %>").GridDataDiv;
            var dataHeight = $find("<%= rgEarnings.ClientID %>").get_masterTableView().get_element().clientHeight;
            var decideHt = (browserWinHeight * 0.4) - 30;
            if (decideHt < 50)
                decideHt = 50;

            if (scrollArea != null) {

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";

                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rgTaxExclusions_OnGridCreated(sender, args) {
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

            var browserWinHeight = browserWinHeight - 320;
            var scrollArea = $find("<%=rgTaxExclusions.ClientID %>").GridDataDiv;
            var dataHeight = $find("<%=rgTaxExclusions.ClientID %>").get_masterTableView().get_element().clientHeight;
            var decideHt = browserWinHeight * 0.4;
            if (decideHt < 50)
                decideHt = 50;

            if (scrollArea != null) {
                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + "px";
                }
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                }
            }
        }

        function rcbEarningGLNumber_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblEarDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblEarDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbEarningGLNumber", "lblEditEarningGLDesc")).innerHTML = lblEarDescription;
            }
        }

        function rcbEarning_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblEarningDescription = eventArgs.get_item().get_attributes().getAttribute("description");
                document.getElementById(sender.get_id().replace("rcbEarning", "lblEditEarningDescription")).innerHTML = lblEarningDescription;
                var lblW2trgetBox = eventArgs.get_item().get_attributes().getAttribute("w2_target_box");

                if (($find(sender.get_id().replace("rcbEarning", "rtbCliEarningDescription")).get_value() == "")) {
                    $find(sender.get_id().replace("rcbEarning", "rtbCliEarningDescription")).set_value(lblEarningDescription.replace("<em>", "").replace("</em>", ""));
                    $find(sender.get_id().replace("rcbEarning", "rtbW2TargetBox")).set_value(lblW2trgetBox.replace("<em>", "").replace("</em>", ""));
                }

                var lblWageType = eventArgs.get_item().get_attributes().getAttribute("Wage_type");
                document.getElementById(sender.get_id().replace("rcbEarning", "lblEditWageType")).innerHTML = lblWageType;

                var lblInOutEarn = eventArgs.get_item().get_attributes().getAttribute("in_out_earn_flag");
                var lblTipsFlag = eventArgs.get_item().get_attributes().getAttribute("Tips_flag");
                var lblTaxFlag = eventArgs.get_item().get_attributes().getAttribute("Taxable_Flag");
                var lblEmployerContribute = eventArgs.get_item().get_attributes().getAttribute("Employer_contrib_flag");
                var lblEmployeeContribFlag = eventArgs.get_item().get_attributes().getAttribute("Employee_contrib_flag");
                var lblNonCashFlag = eventArgs.get_item().get_attributes().getAttribute("NonCash_earn_flag");

                document.getElementById(sender.get_id().replace("rcbEarning", "chkInOut")).checked = (lblInOutEarn == "Y");
                document.getElementById(sender.get_id().replace("rcbEarning", "chkTips")).checked = (lblTipsFlag == "Y");
                document.getElementById(sender.get_id().replace("rcbEarning", "chkTaxable")).checked = (lblTaxFlag == "Y");
                document.getElementById(sender.get_id().replace("rcbEarning", "chkEarningEmployerContrib")).checked = (lblEmployerContribute == "Y");
                document.getElementById(sender.get_id().replace("rcbEarning", "chkEarningEmployeeContrib")).checked = (lblEmployeeContribFlag == "Y");
                document.getElementById(sender.get_id().replace("rcbEarning", "chkNonCash")).checked = (lblNonCashFlag == "Y");                
            }
        }

        function rcbEarning_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["client_pay_info_id"] = document.getElementById("<%= hfPayInfoIdEarnings.ClientID %>").value;
            if ($find("<%= rgEarnings.ClientID %>").get_masterTableView().get_editItems().length != 0)
                args.get_context()["addlWhere"] = $find("<%= rgEarnings.ClientID %>").get_masterTableView().get_editItems()[0].getDataKeyValue("EARNING_ID");
            else
                args.get_context()["addlWhere"] = "";
        }

        function rcbEarning_OnClientItemsRequested(sender, args) {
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

        function rcbTaxType_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                var lblTaxAuthority = $telerik.findElement(eventArgs.get_item().get_element(), "lblTaxAuthority").innerHTML;
                document.getElementById(sender.get_id().replace("rcbTaxType", "lblEditTaxAuthority")).innerHTML = lblTaxAuthority;
                var lblTaxDescription = $telerik.findElement(eventArgs.get_item().get_element(), "lblTaxDescription").innerHTML;
                document.getElementById(sender.get_id().replace("rcbTaxType", "lblEditTaxDescription")).innerHTML = lblTaxDescription;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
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
<table id="tblEarnings" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgEarnings" runat="server" DataSourceID="edsClientEarnings"
                Width="100%" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="true"
                AllowAutomaticInserts="true" AllowAutomaticUpdates="true" AllowSorting="true" AllowPaging="true" PageSize="5">
                <ValidationSettings ValidationGroup="vgEarnings" />
                <ClientSettings EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgEarnings_OnGridCreated" OnCommand="rgEarnings_OnCommand"
                        OnRowClick="rgEarnings_OnRowClick" OnRowSelecting="rgEarnings_OnRowSelecting" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CLIENT_EARNING_ID"
                    AllowMultiColumnSorting="true" EditMode="InPlace" DataSourceID="edsClientEarnings" TableLayout="Fixed" ClientDataKeyNames="EARNING_ID"
                    InsertItemPageIndexAction="ShowItemOnCurrentPage">
                    <CommandItemSettings AddNewRecordText="Add Earning" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px;">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Earning" CommandName="InitInsert" OnClientClick="return EaringsInsert_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Earning" ForeColor="White"
                                        ToolTip="Add Earning" CommandName="InitInsert" OnClientClick="return EaringsInsert_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td style="white-space: nowrap;" align="right" width="70px">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                        CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td style="white-space: nowrap;" align="right" width="63px">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
                                        CommandName="ShowFilter">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditEarning">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="EARNINGS.EARNING_CODE" FilterControlAltText="Filter EARNINGS.EARNING_CODE column"
                            HeaderText="Earning" SortExpression="EARNINGS.EARNING_CODE" UniqueName="EARNINGS.EARNING_CODE"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbEarning" runat="server" Height="80%" MarkFirstMatch="true"
                                 HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                 OnClientSelectedIndexChanged="rcbEarning_OnClientSelectedIndexChanged" TabIndex="1" DropDownWidth="800px" 
                                 Width="80%" OnClientItemsRequesting="rcbEarning_OnClientItemsRequesting" OnClientItemsRequested="rcbEarning_OnClientItemsRequested"
                                 EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 140px;" align="left">
                                                    <asp:Label ID="lblHdrEarningCode" runat="server" Text="Earning Code"></asp:Label>
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    <asp:Label ID="lblHdrEarningDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 140px;" align="left">
                                                    <asp:Label ID="lblHdrWageType" runat="server" Text="Wage Type"></asp:Label>
                                                </td>
                                                <td style="width: 120px;" align="left">
                                                    <asp:Label ID="lblHdrInOutEarn" runat="server" Text="In Out Earn Flag"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrTips" runat="server" Text="Tips Flag"></asp:Label>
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
                                                    #= Attributes.Wage_type  #
                                                </td>
                                                <td style="width: 80px;" align="right">
                                                    #= Attributes.in_out_earn_flag  #
                                                </td>
                                                <td style="width: 100px;" align="center">
                                                    #= Attributes.Tips_flag  #
                                                </td>                                                
                                            </tr>
                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsPayroll.asmx" Method="GetEarningCode">
                                    </WebServiceSettings>
                                 </telerik:RadComboBox>                                
                                <asp:Label ID="lblrfvrcbEarnings" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvEarnings" runat="server" ErrorMessage="Please select Earning"
                                    ValidationGroup="vgEarnings" ControlToValidate="rcbEarning" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEarnings" runat="server" Text='<%# Eval("EARNINGS.EARNING_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="170px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="170px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_EARNING_DESC" FilterControlAltText="Filter CLIENT_EARNING_DESC column"
                            HeaderText="Client Description" SortExpression="CLIENT_EARNING_DESC" UniqueName="CLIENT_EARNING_DESC"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCliEarningDescription" Width="80%" runat="server" Text='<%# Bind("CLIENT_EARNING_DESC") %>'
                                    TabIndex="102" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblrfvrEarnDesc" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvEarnDesc" runat="server" ErrorMessage="Please enter Client Description"
                                    ValidationGroup="vgEarnings" ControlToValidate="rtbCliEarningDescription" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblClientdescription" runat="server" Text='<%# Eval("CLIENT_EARNING_DESC") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="240px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="240px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TIME_CLOCK_EARNING_CODE" FilterControlAltText="Filter TIME_CLOCK_EARNING_CODE column"
                            HeaderText="Time Clock Earning Code" SortExpression="TIME_CLOCK_EARNING_CODE"
                            UniqueName="TIME_CLOCK_EARNING_CODE" FilterControlWidth="80%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbTimeClockEarningCode" Width="80%" MaxLength="20" runat="server"
                                    Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    TabIndex="103" Text='<%# Bind("TIME_CLOCK_EARNING_CODE") %>'>
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTimeClockEarningCode" runat="server" Text='<%# Eval("TIME_CLOCK_EARNING_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARN_DED_FREQUENCIES.FRQ_CODE" FilterControlAltText="Filter EARN_DED_FREQUENCIES.FRQ_CODE column"
                            HeaderText="Frequency" SortExpression="EARN_DED_FREQUENCIES.FRQ_CODE" UniqueName="EARN_DED_FREQUENCIES.FRQ_CODE"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbFrequency" runat="server" DataTextField="FRQ_CODE" DataValueField="EARN_DED_FRQ_ID"
                                    DataSourceID="edsEarnDedFrequencies" DropDownWidth="400px" TabIndex="104" MarkFirstMatch="true"
                                    HighlightTemplatedItems="true" Filter="StartsWith" Width="80%" OnClientKeyPressing="OnClientKeyPressing"
                                    EmptyMessage="Select" SelectedValue='<%# Bind("EARN_DED_FRQ_ID") %>'>
                                    <HeaderTemplate>
                                        <table width="350px">
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrFrqCode" runat="server" Text="Frq Code"></asp:Label>
                                                </td>
                                                <td style="width: 250px;" align="left">
                                                    <asp:Label ID="lblHdrFrqDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="350px">
                                            <tr>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblFrqCode" runat="server" SkinID="NoBold" Text='<%# Eval("FRQ_CODE") %>'></asp:Label>
                                                </td>
                                                <td align="left" style="width: 250px;">
                                                    <asp:Label ID="lblFrqDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvFreq" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvFrequncy" runat="server" ErrorMessage="Please select Frequency"
                                    ValidationGroup="vgEarnings" ControlToValidate="rcbFrequency" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblFrequency" runat="server" Text='<%# Eval("EARN_DED_FREQUENCIES.FRQ_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.GL_NUMBER" FilterControlAltText="Filter CLIENT_PAYROLL_GL.GL_NUMBER column"
                            HeaderText="GL Number" SortExpression="CLIENT_PAYROLL_GL.GL_NUMBER" UniqueName="CLIENT_PAYROLL_GL.GL_NUMBER"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbEarningGLNumber" runat="server" DataTextField="GL_NUMBER"
                                    OnClientSelectedIndexChanged="rcbEarningGLNumber_OnClientSelectedIndexChanged"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith" Width="80%"
                                    TabIndex="105" OnClientKeyPressing="OnClientKeyPressing" DataValueField="pay_gl_id"
                                    DataSourceID="edsClientPayrollGl" DropDownWidth="450px" EmptyMessage="Select"
                                    SelectedValue='<%# Bind("PAY_GL_ID") %>'>
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrEarGLNumber" runat="server" Text="GL Number"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrEarGLType" runat="server" Text="GL Type"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrEarDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" style="width: 100px;">
                                                    <asp:Label ID="lblEarGLNumber" runat="server" SkinID="NoBold" Text='<%# Eval("GL_NUMBER") %>'></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 100px;">
                                                    <asp:Label ID="lblEarGLType" runat="server" SkinID="NoBold" Text='<%# Eval("GL_TYPE") %>'></asp:Label>
                                                </td>
                                                <td valign="top" style="width: 150px;">
                                                    <asp:Label ID="lblEarDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblreqGlNum" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvGlNumber" runat="server" ErrorMessage="Please select GL Number"
                                    ValidationGroup="vgEarnings" ControlToValidate="rcbEarningGLNumber" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEarningGLNumber" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.GL_NUMBER") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARNINGS.WAGE_TYPE" FilterControlAltText="Filter EARNINGS.WAGE_TYPE column"
                            HeaderText="Wage Type" SortExpression="EARNINGS.WAGE_TYPE" UniqueName="EARNINGS.WAGE_TYPE"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditWageType" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditWageType" runat="server" Text='<%# Eval("EARNINGS.WAGE_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblWageType" runat="server" Text='<%# Eval("EARNINGS.WAGE_TYPE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DATA_TYPE" FilterControlAltText="Filter DATA_TYPE column"
                            HeaderText="Data Type" SortExpression="DATA_TYPE" UniqueName="DATA_TYPE" FilterControlWidth="80%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbDateType" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("DATA_TYPE").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbDateType_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="FLAT_AMT" Value="FLAT_AMT" />
                                        <telerik:RadComboBoxItem runat="server" Text="PERCENT" Value="PERCENT" />
                                        <telerik:RadComboBoxItem runat="server" Text="UNITS" Value="UNITS" />    
                                        <telerik:RadComboBoxItem runat="server" Text="UNIT_DEFAULT" Value="UNIT_DEFAULT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbDateType" runat="server">
                                    <script type="text/javascript">
                                        function rcbDateType_OnClientSelectedIndexChanged(sender, args) {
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
                                <telerik:RadComboBox ID="rcbDataType" runat="server" SelectedValue='<%# Bind("DATA_TYPE") %>'
                                    OnClientKeyPressing="OnClientKeyPressing" MarkFirstMatch="true" Filter="StartsWith"
                                    HighlightTemplatedItems="true" TabIndex="106" Width="90%">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="FLAT_AMT" Value="FLAT_AMT" />
                                        <telerik:RadComboBoxItem runat="server" Text="PERCENT" Value="PERCENT" />
                                        <telerik:RadComboBoxItem runat="server" Text="UNITS" Value="UNITS" />
                                        <telerik:RadComboBoxItem runat="server" Text="UNIT_DEFAULT" Value="UNIT_DEFAULT" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvrcbDataType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvDataType" runat="server" ErrorMessage="Please select Data Type"
                                    ValidationGroup="vgEarnings" ControlToValidate="rcbDataType" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDataType" runat="server" Text='<%# Eval("DATA_TYPE") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="UNIT_RATE" DataType="System.Decimal" FilterControlAltText="Filter UNIT_RATE column"
                            HeaderText=" Default Unit Rate" SortExpression="UNIT_RATE" UniqueName="UNIT_RATE" FilterControlWidth="65%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rtbUnitRates" Width="80%" runat="server" TabIndex="107"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" NumberFormat-DecimalDigits="4" EnabledStyle-HorizontalAlign="Right"
                                    MaxLength="9" Text='<%# Bind("UNIT_RATE") %>'>
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblUnitRateReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvUnitRate" runat="server" ControlToValidate="rtbUnitRates"
                                    ErrorMessage="Please enter  Default Unit Rate" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEarnings">
                                </asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblUnitRates" runat="server" Text='<%# Eval("UNIT_RATE", "{0:n4}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="W2_TARGET_BOX" FilterControlAltText="Filter W2_TARGET_BOX column"
                            HeaderText="W2 Target Box" SortExpression="W2_TARGET_BOX" UniqueName="W2_TARGET_BOX"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbW2TargetBox" Width="80%" MaxLength="10" runat="server"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="108" Text='<%# Bind("W2_TARGET_BOX") %>'
                                    Style="text-transform: uppercase">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblW2TargetBox" runat="server" Text='<%# Eval("W2_TARGET_BOX") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" FilterControlWidth="80%" CurrentFilterFunction="EqualTo"
                            AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpCliEarningEffDate" runat="server" MaxDate="01-01-3000"
                                    MinDate="01-01-1800" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>' Width="100px">
                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="109">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEffDateReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpCliEarningEffDate"
                                    ErrorMessage="Please select Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgEarnings">
                                </asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="80%"
                            CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpCliEarningTermDate" runat="server" MaxDate="01-01-3000"
                                    MinDate="01-01-1800" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>' Width="100px">
                                    <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="110">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TAXABLE_FLAG" FilterControlAltText="Filter TAXABLE_FLAG column"
                            HeaderText="Taxable?" SortExpression="TAXABLE_FLAG" UniqueName="TAXABLE_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbTaXFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TAXABLE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbTaXFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbTaXFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbTaXFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkTaxable" runat="server" TabIndex="111" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkITaxable" runat="server" Checked='<%# IIF(Eval("TAXABLE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkTaxable" runat="server" TabIndex="111" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="WC_EXCLUDE_FLAG" FilterControlAltText="Filter WC_EXCLUDE_FLAG column"
                            HeaderText="WC Exclude?" SortExpression="WC_EXCLUDE_FLAG" UniqueName="WC_EXCLUDE_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbWCExclude" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("WC_EXCLUDE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbWcExclude_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbWCExclude" runat="server">
                                    <script type="text/javascript">
                                        function rcbWcExclude_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("WC_EXCLUDE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("WC_EXCLUDE_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkWCExclude" runat="server" TabIndex="112" Checked='<%# IIF(Eval("WC_EXCLUDE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIWCExclude" runat="server" Checked='<%# IIF(Eval("WC_EXCLUDE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkWCExclude" runat="server" TabIndex="112" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EMPLOYER_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYER_CONTRIB_FLAG column"
                            HeaderText="Employer Contrib?" SortExpression="EMPLOYER_CONTRIB_FLAG" UniqueName="EMPLOYER_CONTRIB_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbEmployer" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYER_CONTRIB_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbEmployer_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbEmployer" runat="server">
                                    <script type="text/javascript">
                                        function rcbEmployer_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkEarningEmployerContrib" runat="server" TabIndex="113" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIEarningEmployerContrib" runat="server" Checked='<%# IIF(Eval("EMPLOYER_CONTRIB_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkEarningEmployerContrib" runat="server" TabIndex="113" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EMPLOYEE_CONTRIB_FLAG" FilterControlAltText="Filter EMPLOYEE_CONTRIB_FLAG column"
                            HeaderText="Employee Contrib?" SortExpression="EMPLOYEE_CONTRIB_FLAG" UniqueName="EMPLOYEE_CONTRIB_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbEmployee" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EMPLOYEE_CONTRIB_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbEmployee_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbrcbEmployee" runat="server">
                                    <script type="text/javascript">
                                        function rcbEmployee_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkEarningEmployeeContrib" runat="server" TabIndex="114" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIEarningEmployeeContrib" runat="server" Checked='<%# IIF(Eval("EMPLOYEE_CONTRIB_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkEarningEmployeeContrib" runat="server" TabIndex="114" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="SAVINGS_EXCLUDE_FLAG" FilterControlAltText="Filter SAVINGS_EXCLUDE_FLAG column"
                            HeaderText="Savings Exclude?" SortExpression="SAVINGS_EXCLUDE_FLAG" UniqueName="SAVINGS_EXCLUDE_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbSavingExclude" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("SAVINGS_EXCLUDE_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbSavingExclude_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbSavingExclude" runat="server">
                                    <script type="text/javascript">
                                        function rcbSavingExclude_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("SAVINGS_EXCLUDE_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("SAVINGS_EXCLUDE_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkSavingsExclude" runat="server" TabIndex="115" Checked='<%# IIF(Eval("SAVINGS_EXCLUDE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkISavingsExclude" runat="server" Checked='<%# IIF(Eval("SAVINGS_EXCLUDE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkSavingsExclude" runat="server" TabIndex="115" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INCLUDE_IN_ADDL_CHECK_FLAG" FilterControlAltText="Filter INCLUDE_IN_ADDL_CHECK_FLAG column"
                            HeaderText="Incl in Addl Check?" SortExpression="INCLUDE_IN_ADDL_CHECK_FLAG"
                            UniqueName="INCLUDE_IN_ADDL_CHECK_FLAG" FilterControlWidth="70%" CurrentFilterFunction="StartsWith"
                            AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbIncAddFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("INCLUDE_IN_ADDL_CHECK_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbIncAddFlag_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbAddFlag" runat="server">
                                    <script type="text/javascript">
                                        function rcbIncAddFlag_OnClientSelectedIndexChanged(sender, args) {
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
                                <asp:CheckBox ID="chkIncludeinAddlCheck" runat="server" TabIndex="116" Checked='<%# IIF(Eval("INCLUDE_IN_ADDL_CHECK_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIIncludeinAddlCheck" runat="server" Checked='<%# IIF(Eval("INCLUDE_IN_ADDL_CHECK_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkIncludeinAddlCheck" runat="server" TabIndex="116" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EXCL_FROM_NET_CALC_FLAG" FilterControlAltText="Filter EXCL_FROM_NET_CALC_FLAG column"
                            HeaderText="Excl from Net calc?" SortExpression="EXCL_FROM_NET_CALC_FLAG" UniqueName="EXCL_FROM_NET_CALC_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbEXculde" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EXCL_FROM_NET_CALC_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbEXculde_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbEXculde" runat="server">
                                    <script type="text/javascript">
                                        function rcbEXculde_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("EXCL_FROM_NET_CALC_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("EXCL_FROM_NET_CALC_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkExclfromNetCalc" runat="server" TabIndex="117" Checked='<%# IIF(Eval("EXCL_FROM_NET_CALC_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIExclfromNetCalc" runat="server" Checked='<%# IIF(Eval("EXCL_FROM_NET_CALC_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkExclfromNetCalc" runat="server" TabIndex="117" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARNINGS.IN_OUT_EARN_FLAG" FilterControlAltText="Filter EARNINGS.IN_OUT_EARN_FLAG column"
                            HeaderText="In/Out?" SortExpression="EARNINGS.IN_OUT_EARN_FLAG" UniqueName="EARNINGS.IN_OUT_EARN_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbInOut" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EARNINGS.IN_OUT_EARN_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbInOut_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbInOut" runat="server">
                                    <script type="text/javascript">
                                        function rcbInOut_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("EARNINGS.IN_OUT_EARN_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("EARNINGS.IN_OUT_EARN_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkInOut" runat="server" Enabled="false" TabIndex="118" Checked='<%# IIF(Eval("EARNINGS.IN_OUT_EARN_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIInOut" runat="server" Checked='<%# IIF(Eval("EARNINGS.IN_OUT_EARN_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkInOut" runat="server" Enabled="false" TabIndex="118" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TIPS_FLAG" FilterControlAltText="Filter TIPS_FLAG column"
                            HeaderText="Tips?" SortExpression="TIPS_FLAG" UniqueName="TIPS_FLAG" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbTips" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("TIPS_FLAG").CurrentFilterValue %>'
                                    OnClientSelectedIndexChanged="rcbTips_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                    Filter="StartsWith" MarkFirstMatch="true">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                        <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                    </Items>
                                </telerik:RadComboBox>
                                <telerik:RadScriptBlock ID="rsbTips" runat="server">
                                    <script type="text/javascript">
                                        function rcbTips_OnClientSelectedIndexChanged(sender, args) {
                                            var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                            if (args.get_item().get_value() == "All")
                                                tableView.filter("TIPS_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("TIPS_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkTips" runat="server" TabIndex="119" Checked='<%# IIF(Eval("TIPS_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkITips" runat="server" Checked='<%# IIF(Eval("TIPS_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkTips" runat="server" TabIndex="119" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARNINGS.NONCASH_EARN_FLAG" FilterControlAltText="Filter EARNINGS.NONCASH_EARN_FLAG column"
                            HeaderText="NonCash Earning?" SortExpression="EARNINGS.NONCASH_EARN_FLAG" UniqueName="EARNINGS.NONCASH_EARN_FLAG"
                            FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <FilterTemplate>
                                <telerik:RadComboBox ID="rcbNonCash" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("EARNINGS.NONCASH_EARN_FLAG").CurrentFilterValue %>'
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
                                                tableView.filter("EARNINGS.NONCASH_EARN_FLAG", args.get_item().get_value(), "NoFilter");
                                            else
                                                tableView.filter("EARNINGS.NONCASH_EARN_FLAG", args.get_item().get_value(), "EqualTo");
                                        }
                                    </script>
                                </telerik:RadScriptBlock>
                            </FilterTemplate>
                            <EditItemTemplate>
                                <asp:CheckBox ID="chkNonCash" runat="server" Enabled="false" TabIndex="119" Checked='<%# IIF(Eval("EARNINGS.NONCASH_EARN_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkINonCash" runat="server" Checked='<%# IIF(Eval("EARNINGS.NONCASH_EARN_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkNonCash" runat="server" Enabled="false" TabIndex="119" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC"
                            FilterControlAltText="Filter CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC column"
                            HeaderText="Non Cash Ded" SortExpression="CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC"
                            UniqueName="CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbCashDedu" runat="server" Width="120px" DropDownWidth="430px"
                                    DataSourceID="sdsNonCashFlag" EmptyMessage="Select" DataTextField="deduction_code"
                                    DataValueField="client_deduction_id" TabIndex="120" OnClientKeyPressing="OnClientKeyPressing"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" Filter="StartsWith" SelectedValue='<%# Bind("NONCASH_CLI_DED_ID") %>'>
                                    <HeaderTemplate>
                                        <table width="410px">
                                            <tr>
                                                <td style="width: 130px;" align="left">
                                                    <asp:Label ID="lblHdrDedCode" runat="server" Text="Deduction Code"></asp:Label>
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    <asp:Label ID="lblHdrClidesc" runat="server" Text="Client Deduction Desc"></asp:Label>
                                                </td>
                                                <td style="width: 130px;" align="left">
                                                    <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="410px">
                                            <tr>
                                                <td style="width: 130px;">
                                                    <asp:Label ID="lblDeductCode" runat="server" SkinID="NoBold" Text='<%# Eval("deduction_code") %>'></asp:Label>
                                                </td>
                                                <td style="width: 150px;">
                                                    <asp:Label ID="lblCliDedutDesc" runat="server" SkinID="NoBold" Text='<%# Eval("client_deduction_desc") %>'></asp:Label>
                                                </td>
                                                <td style="width: 130px;">
                                                    <asp:Label ID="lblDescr" runat="server" SkinID="NoBold" Text='<%# Eval("Description") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCliDedDec" runat="server" Text='<%# Eval("CLIENT_DEDUCTIONS1.CLIENT_DEDUCTION_DESC") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="180px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="180px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EARNINGS.DESCRIPTION" FilterControlAltText="Filter EARNINGS.DESCRIPTION column"
                            HeaderText="Earning Description" SortExpression="EARNINGS.DESCRIPTION" UniqueName="EARNINGS.DESCRIPTION"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditEarningDescription" runat="server" Text='<%# Eval("EARNINGS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditEarningDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEarninDescription" runat="server" Text='<%# Eval("EARNINGS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="200px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLIENT_PAYROLL_GL.DESCRIPTION" FilterControlAltText="Filter CLIENT_PAYROLL_GL.DESCRIPTION column"
                            HeaderText="GL Description" SortExpression="CLIENT_PAYROLL_GL.DESCRIPTION" UniqueName="CLIENT_PAYROLL_GL.DESCRIPTION"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditEarningGLDesc" runat="server" SkinID="NoBold" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditEarningGLDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEarningGLDescription" runat="server" Text='<%# Eval("CLIENT_PAYROLL_GL.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="220px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="220px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                            HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG" FilterControlWidth="70%"
                            CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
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
                                <asp:CheckBox ID="chkActive" runat="server" TabIndex="121" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="chkIActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="chkActive" runat="server" Checked="true" TabIndex="121" />
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                            UniqueName="DeleteEarning" ConfirmTextFormatString="Are you sure you want to delete the Earning- {0}?"
                            ConfirmTextFields="EARNINGS.EARNING_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsClientEarnings" runat="server" DefaultContainerName="PayHoursEarningEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CLIENT_EARNINGS" Include="EARNINGS,EARN_DED_FREQUENCIES,CLIENT_PAYROLL_GL,CLIENT_DEDUCTIONS1"
                OrderBy="it.EARNINGS.EARNING_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdEarnings" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdEarnings" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                    <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                    <asp:Parameter Name="WC_EXCLUDE_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="SAVINGS_EXCLUDE_FLAG" DbType="String" />
                    <asp:Parameter Name="INCLUDE_IN_ADDL_CHECK_FLAG" DbType="String" />
                    <asp:Parameter Name="EXCL_FROM_NET_CALC_FLAG" DbType="String" />
                    <asp:Parameter Name="TIPS_FLAG" DbType="String" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                    <asp:Parameter Name="EARNING_ID" DbType="Int32" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="TAXABLE_FLAG" DbType="String" />
                    <asp:Parameter Name="WC_EXCLUDE_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYER_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="EMPLOYEE_CONTRIB_FLAG" DbType="String" />
                    <asp:Parameter Name="SAVINGS_EXCLUDE_FLAG" DbType="String" />
                    <asp:Parameter Name="INCLUDE_IN_ADDL_CHECK_FLAG" DbType="String" />
                    <asp:Parameter Name="EXCL_FROM_NET_CALC_FLAG" DbType="String" />
                    <asp:Parameter Name="TIPS_FLAG" DbType="String" />
                    <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                    <asp:Parameter Name="EARNING_ID" DbType="Int32" />
                </UpdateParameters>
            </asp:EntityDataSource>            
            <asp:EntityDataSource ID="edsEarnDedFrequencies" runat="server" DefaultContainerName="PayHoursEarningEntities"
                EnableFlattening="False" EntitySetName="EARN_DED_FREQUENCIES" Where="it.EARN_DEDUCTION_FLAG = 'Y'"
                OrderBy="it.FRQ_CODE">
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsClientPayrollGl" runat="server" DefaultContainerName="PayHoursEarningEntities"
                EnableFlattening="False" EntitySetName="CLIENT_PAYROLL_GL" Where="it.CLIENT_PAY_INFO_ID=@CLIENT_PAY_INFO_ID AND it.GL_TYPE='EXPENSE'"
                OrderBy="it.GL_NUMBER">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdEarnings" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsNonCashFlag" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                    csdv.client_deduction_id
                                    ,csdv.deduction_code
                                    ,csdv.client_deduction_desc
                                    ,csdv.Description
                               FROM
                                    Client_deductions_view   csdv
                               WHERE
                                   csdv.client_pay_info_id = :CLIENT_PAY_INFO_ID AND csdv.noncash_earn_flag = 'Y'
                               ORDER BY
                                   csdv.deduction_code">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPayInfoIdEarnings" Name="CLIENT_PAY_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <telerik:RadGrid ID="rgTaxExclusions" runat="server" AllowAutomaticDeletes="true"
                DataSourceID="edsEarningsTaxExclusions" AllowSorting="true" AllowAutomaticInserts="true"
                AllowAutomaticUpdates="true" Width="690px">
                <ValidationSettings ValidationGroup="vgTaxExculsion" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                    <ClientEvents OnGridCreated="rgTaxExclusions_OnGridCreated" OnCommand="rgTaxExclusions_OnCommand"
                        OnRowClick="rgTaxExclusions_OnRowClick" OnRowSelecting="rgTaxExclusions_OnRowSelecting" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" EditMode="InPlace" DataKeyNames="TAX_EXCL_ID"
                    DataSourceID="edsEarningsTaxExclusions" AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                    <CommandItemSettings AddNewRecordText="Add Tax Exclusion" />
                    <CommandItemTemplate>
                        <table id="tblCommandtemplate" runat="server" width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Tax Exclusion" CommandName="InitInsert" OnClientClick="return TaxExclusionsInsert_OnClientClick(this);" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Tax Exclusion" ForeColor="White"
                                        ToolTip="Add Tax Exclusion" CommandName="InitInsert" OnClientClick="return TaxExclusionsInsert_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td style="white-space: nowrap;" align="right" width="70px">
                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ForeColor="White"
                                        CommandName="ClearFilter">
                                    </asp:LinkButton>
                                </td>
                                <td style="white-space: nowrap;" align="right" width="63px">
                                    <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ForeColor="White"
                                        CommandName="ShowFilter">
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
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="editExclusion">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="TAX_TYPE_CODES.TAX_TYP_CODE" FilterControlAltText="Filter TAX_TYPE_CODES.TAX_TYP_CODE column"
                            HeaderText="Tax Type" SortExpression="TAX_TYPE_CODES.TAX_TYP_CODE" UniqueName="TAX_TYPE_CODES.TAX_TYP_CODE"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbTaxType" runat="server" DataTextField="TAX_TYP_CODE"
                                    Width="110px" TabIndex="201" Filter="StartsWith" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    OnClientSelectedIndexChanged="rcbTaxType_OnClientSelectedIndexChanged" SelectedValue='<%# Bind("TAX_TYP_ID") %>'
                                    DataValueField="TAX_TYP_ID" DataSourceID="edsTaxTypeCode" OnClientKeyPressing="OnClientKeyPressing"
                                    DropDownWidth="450px" EmptyMessage="Select">
                                    <HeaderTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td style="width: 90px;" align="left">
                                                    <asp:Label ID="lblHdrTaxTypCode" runat="server" Text="Tax Type"></asp:Label>
                                                </td>
                                                <td style="width: 100px;" align="left">
                                                    <asp:Label ID="lblHdrTaxAuthority" runat="server" Text="Tax Authority"></asp:Label>
                                                </td>
                                                <td style="width: 210px;" align="left">
                                                    <asp:Label ID="lblHdrTaxDescription" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td style="width: 90px;">
                                                    <asp:Label ID="lblTaxTypCode" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_TYP_CODE ") %>'></asp:Label>
                                                </td>
                                                <td style="width: 100px;">
                                                    <asp:Label ID="lblTaxAuthority" runat="server" SkinID="NoBold" Text='<%# Eval("TAX_AUTHORITY") %>'></asp:Label>
                                                </td>
                                                <td style="width: 210px;">
                                                    <asp:Label ID="lblTaxDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvTaxType" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                <asp:RequiredFieldValidator ID="rfvTaxType" runat="server" ErrorMessage="Please select Tax Type"
                                    ValidationGroup="vgTaxExculsion" ControlToValidate="rcbTaxType" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTaxType" runat="server" Text='<%# Eval("TAX_TYPE_CODES.TAX_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TAX_TYPE_CODES.TAX_AUTHORITY" FilterControlAltText="Filter TAX_TYPE_CODES.TAX_AUTHORITY column"
                            HeaderText="Tax Authority" SortExpression="TAX_TYPE_CODES.TAX_AUTHORITY" UniqueName="TAX_TYPE_CODES.TAX_AUTHORITY"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditTaxAuthority" runat="server" Text='<%# Eval("TAX_TYPE_CODES.TAX_AUTHORITY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditTaxAuthority" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTaxAuthority" runat="server" Text='<%# Eval("TAX_TYPE_CODES.TAX_AUTHORITY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TAX_TYPE_CODES.DESCRIPTION" FilterControlAltText="Filter TAX_TYPE_CODES.DESCRIPTION column"
                            HeaderText="Description" SortExpression="TAX_TYPE_CODES.DESCRIPTION" UniqueName="TAX_TYPE_CODES.DESCRIPTION"
                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditTaxDescription" runat="server" Text='<%# Eval("TAX_TYPE_CODES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditTaxDescription" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTaxDescription" runat="server" Text='<%# Eval("TAX_TYPE_CODES.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="280px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="280px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filtercolumn column"
                            UniqueName="DeleteExclusion" ConfirmTextFormatString="Are you sure you want to delete the Tax Exclusion- {0}?"
                            ConfirmTextFields="TAX_TYPE_CODES.TAX_TYP_CODE">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsEarningsTaxExclusions" runat="server" DefaultContainerName="PayHoursEarningEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="EARNING_TAX_EXCLUSIONS" Include="TAX_TYPE_CODES">
                <WhereParameters>
                    <asp:ControlParameter ControlID="rgEarnings" Name="CLIENT_EARNING_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="rgEarnings" Name="CLIENT_EARNING_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsTaxTypeCode" runat="server" DefaultContainerName="PayHoursEarningEntities"
                EnableFlattening="False" EntitySetName="TAX_TYPE_CODES" OrderBy="it.SORT_ORDER">
            </asp:EntityDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <asp:HiddenField ID="hfSaveChanges" runat="server" />
            <asp:HiddenField ID="hfTaxEclus" runat="server" />
        </td>
    </tr>
</table>
