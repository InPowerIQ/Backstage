<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucOnlineEnrollBenefitClasses.ascx.vb"
    Inherits="Tools_ucOnlineEnrollBenefitClasses" %>
<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<telerik:RadScriptBlock ID="rsbBenClasss" runat="server">
    <script type="text/javascript">
        var BenefitRowIndex;
        var AllowRowSelect = "Y", alertFlag = "YES";

        function imgHotKeys_OnMouseOver(sender, args) {
            var radToolTip = $find("<%=ucHotKeys.ClientID %>" + "_rtHotKey");
            radToolTip.show();
            $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
            ShowHideHotKeys('N', 'N', 'N', 'Y', 'N', 'N', 'N');
        }

        function rcbBenefitCde_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_selectedItem() != null) {
                document.getElementById(sender.get_id().replace("rcbBenefitCde", "lblEdBenefDesc")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblItBenefDesc").innerHTML;
                document.getElementById(sender.get_id().replace("rcbBenefitCde", "lblEdPayrCycle")).innerHTML = $telerik.findElement(eventArgs.get_item().get_element(), "lblItPayrCycle").innerHTML;

            }
        }

        function rcbBenenfitCde_OnClientDropDownClosed(sender, eventArgs) {
            if (sender.get_value() == "") {
                document.getElementById(sender.get_id().replace("rcbBenefitCde", "lblEdBenefDesc")).innerHTML = "";
                document.getElementById(sender.get_id().replace("rcbBenefitCde", "lblEdPayrCycle")).innerHTML = "";
            }
        }

        function rgPlnBenefClass_OnCommand(sender, args) {

            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgBenefitClass")) {
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {
                Page_BlockSubmit = false;
            }

            if (args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfPlnOnlineInfoID.ClientID %>").value == "") {
                    alert("Please add Online Enrollment Info before adding Benefit Class");
                    args.set_cancel(true);
                }
            }

            if ((args.get_commandName() == "RebindGrid") || (args.get_commandName() == "Sort")) {
                if ((sender.get_masterTableView().get_isItemInserted()) || (sender.get_masterTableView().get_editItems().length > 0)) {
                    alert("Please save or cancel changes")
                    args.set_cancel(true);
                }

                var grid = $find("<%= rgContriPerPayroll.ClientID %>");
                if (grid.get_batchEditingManager() != null) {
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                        alert("Please save or cancel the Contributions Per Payroll changes");
                        args.set_cancel(true);
                    }
                }

                if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                    alert("Please save or cancel the Plan changes");
                    args.set_cancel(true);
                }
            }
        }

        function rgContriPerPayroll_OnCommand(sender, args) {
            if (args.get_commandName() == "Edit") {
                if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                    alert("Please save or cancel the Plan changes");
                    args.set_cancel(true);
                }
                if ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_isItemInserted()) {
                    alert("Please save or cancel the Benefit Class changes");
                    args.set_cancel(true);
                }
            }

            if (args.get_commandName() == "Sort") {
                if (sender.get_batchEditingManager() != null) {
                    if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView()) == true) {
                        alert("Please save or cancel the Contributions Per Payroll changes");
                        args.set_cancel(true);
                    }
                }
                if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                    alert("Please save or cancel the Plan changes");
                    args.set_cancel(true);
                }
                if ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_isItemInserted()) {
                    alert("Please save or cancel the Benefit Class changes");
                    args.set_cancel(true);
                }
            }
        }

        function rgBenCon_GridCreated(sender, args) {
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
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var decideHt = (browserWinHeight * 0.4) - 30;
            if (decideHt < 50)
                decideHt = 50;

            if (scrollArea != null) {

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + 55 + "px";

                }
            }
        }

        function rgPlnBenefClass_OnRowClick(sender, args) {
            if (sender.get_masterTableView().get_selectedItems().length > 0) {
                BenefitRowIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
            }
        }

        function rgPlnBenefClass_OnRowSelecting(sender, args) {
            if (AllowRowSelect == "Y") {
                if (($find("<%= rgContriPerPayroll.ClientID %>").get_editItems().length > 0) || ($find("<%= rgContriPerPayroll.ClientID %>").get_masterTableView().get_isItemInserted())) {
                    alert("Please save or cancel the Contributions Per Payroll changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[BenefitRowIndex].set_selected(true);
                    AllowRowSelect = "Y";
                }
                if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                    alert("Please save or cancel the Plan changes");
                    sender.ClientSettings.EnablePostBackOnRowClick = false;
                    args.set_cancel(true);
                    AllowRowSelect = "N";
                    sender.get_masterTableView().get_dataItems()[BenefitRowIndex].set_selected(true);
                    AllowRowSelect = "Y";
                }
            }

        }

        function rcbBenCov_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }


        function imgAddRecordBenf_OnClientClick(sender) {
            if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                alert("Please save or cancel the Plan changes");
                return false;
            }

            if (document.getElementById("<%= hfPlnOnlineInfoID.ClientId %>").value == "") {
                alert("Please add Online Enrollment Info before adding Benefit Class");
                return false;
            }

            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager() != null) {
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                    alert("Please save or cancel the Contributions Per Payroll changes");
                    return false;
                }
            }

        }

        function imgRefresh_OnClientClick(sender) {
            if (($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_isItemInserted()) || ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_editItems().length > 0)) {
                alert("Please save or cancel changes")
                return false;
            }
            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager() != null) {
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                    alert("Please save or cancel the Contributions Per Payroll changes");
                    return false;
                }
            }

            if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                alert("Please save or cancel the Plan changes");
                return false;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function RecInsert_Click(sender) {
            if ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_isItemInserted()) {
                alert("Please save or cancel the Benefit Class changes");
                return false;
            }
            else if ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                alert("Please add Benefit Class before adding Contributions Per Payroll");
                return false;
            }
            else if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                alert("Please save or cancel the Plan changes");
                return false;
            }
            else {
                $find("<%=rgContriPerPayroll.ClientID %>").get_masterTableView().fireCommand("InitInsert", "");
            }
            return false;
        }

        function ibSaveChanges_OnClientClick(sender) {
            if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                alert("Please save or cancel the Plan changes");
                return false;
            }
            if ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_isItemInserted()) {
                alert("Please save or cancel the Benefit Class changes");
                return false;
            }
            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager().get_currentlyEditedRow() == null) {
                if (!grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                    alert("No Changes to save.");
                    return false;
                }
                grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
            }
            return false;
        }

        function ibCancelChanges_OnClientClick(sender) {
            if (document.getElementById("<%= hfBenedt.ClientId %>").value == "Y") {
                alert("Please save or cancel the Plan changes");
                return false;
            }
            if ($find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_isItemInserted()) {
                alert("Please save or cancel the Benefit Class changes");
                return false;
            }
            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                if (res == false)
                    return false;
            }
            grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
            return false;
        }

        function rcbCvgTypCde_OnClientItemsRequesting(sender, args) {
            args.get_context()["pln_id"] = document.getElementById("<%=hfCvgPlnID.ClientID%>").value;
        }

        function rcb_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                    sender.get_items().clear();
                    sender.hideDropDown();
                    if (alertFlag == "YES") {
                        alertFlag = "NO";
                        alert("Session Expired");
                        return false;
                    }
                }
                else {
                    if (sender.get_items().getItem(0).get_text() == "Error") {
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                            sender.get_items().clear();
                            return false;
                        }
                    }
                }
            }
        }

        function rcbCvgTypCde_OnClientDropDownClosed(sender, args) {
            var rtbPlnCvgID = $find(sender.get_id().replace("CVG_TYP_CODE_Insert_rcbCvgTypCde", "PLN_CVG_ID_rtbPlnCvgID"));
            if (sender.get_highlightedItem() != null) {
                rtbPlnCvgID.set_value(sender.get_highlightedItem().get_value());
            }
            else {
                rtbPlnCvgID.set_value("");
            }
        }

        function rgContriPerPayroll_OnBatchEditOpened(sender, args) {
            if (args.get_columnUniqueName() == "EE_CONTRIBUTION_RATE") {
                rntbEEContRate = $telerik.findElement(args.get_cell(), "rntbEEContRate");

                if ($find(rntbEEContRate.id).get_value() == "") {
                    $find(rntbEEContRate.id).set_value("0");
                }
            }

            if (args.get_columnUniqueName() == "ER_CONTRIBUTION_RATE") {
                rntbERContRate = $telerik.findElement(args.get_cell(), "rntbERContRate");

                if ($find(rntbERContRate.id).get_value() == "") {
                    $find(rntbERContRate.id).set_value("0");
                }
            }

            if (args.get_columnUniqueName() == "LIFE_VOLUME") {
                rntbLifeVolume = $telerik.findElement(args.get_cell(), "rntbLifeVolume");

                if ($find(rntbLifeVolume.id).get_value() == "") {
                    $find(rntbLifeVolume.id).set_value("0");
                }
            }

            if (args.get_columnUniqueName() == "DEPENDENT_REQUIRED_FLAG") {
                if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                    var element = document.createElement("input");
                    element.setAttribute("type", "checkbox");
                    element.setAttribute("disabled", "true");
                    element.style.textAlign = "center";
                    args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                    args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                }
            }
            if (args.get_columnUniqueName() == "DISP_FOR_ENROLL") {
                if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                    document.getElementById("ucOnlineEnrollBenefitClasses_rgContriPerPayroll_ucOnlineEnrollBenefitClasses_rgContriPerPayroll_ctl00_DISP_FOR_ENROLL_cbDispForEnrollFlag").checked = true
                    var element = document.createElement("input");
                    element.setAttribute("type", "checkbox");
                    element.setAttribute("disabled", "true");
                    element.style.textAlign = "center";
                    args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                    args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";
                }
            }
            rgBenCon_GridCreated($find("<%= rgContriPerPayroll.ClientID %>"), '');
        }

        function rntbEEContRate_OnBlur(sender, args) {
            if (sender.get_value() == "") {
                sender.set_value("0");
            }
        }

        function rgContriPerPayroll_onkeydown(sender, e) {
            if (e.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                RecInsert_Click();
                e.preventDefault();
            }
        }

        function imgRefreshContri_OnClientClick(sender) {
            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                var res = confirm("There are unsaved changes. Are you sure you want to continue?");
                if (res == false)
                    return false;
            }
        }

        function DeleteContriPayroll(sender, coverage, itemIndex) {
            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager() != null) {
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                    alert("Please save or cancel the changes");
                    return false;
                }
            }
            grid.get_masterTableView().clearSelectedItems();
            grid.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
            if (confirm("Are you sure you want to delete the Contributions Per Payroll - '" + coverage + "'?") == false)
                return false;
        }

        function DeleteBenefitClass(sender, BenCode, itemIndex) {
            var grid = $find("<%= rgContriPerPayroll.ClientID %>");
            if (grid.get_batchEditingManager() != null) {
                if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                    alert("Please save or cancel the Contributions Per Payroll changes");
                    return false;
                }
            }
            $find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().clearSelectedItems();
            $find("<%= rgPlnBenefClass.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
            if (confirm("Are you sure you want to delete the Benefit Class - '" + BenCode + "'?") == false)
                return false;
        }
    </script>
</telerik:RadScriptBlock>
<table id="tb1PlnBenefClass" width="100%" style="table-layout: fixed;">

    <tr>
        <td style="width: 50%; vertical-align: top">
            <telerik:RadGrid ID="rgPlnBenefClass" runat="server" AllowAutomaticDeletes="True"
                AllowFilteringByColumn="false" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                DataSourceID="edsPlnBenefitClasses" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                Width="100%" AllowSorting="True">
                <ValidationSettings ValidationGroup="vgBenefitClass" />
                <ClientSettings EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnCommand="rgPlnBenefClass_OnCommand" OnGridCreated="rgBenCon_GridCreated"
                        OnRowClick="rgPlnBenefClass_OnRowClick" OnRowSelecting="rgPlnBenefClass_OnRowSelecting" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_BEN_CLS_ID" DataSourceID="edsPlnBenefitClasses"
                    CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true">
                    <CommandItemSettings AddNewRecordText="Add Benefit Class" />
                    <CommandItemTemplate>
                        <table id="tblBenfClassCmItmTmplte" runat="server" width="100%">
                            <tr>
                                <td style="width: 1%">
                                    <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        ToolTip="Add Benefit Class" OnClientClick=" return imgAddRecordBenf_OnClientClick(this);"
                                        CommandName="InitInsert" />
                                </td>
                                <td style="white-space: nowrap; width: 85%;">
                                    <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecordBenf_OnClientClick(this);"
                                        CommandName="InitInsert" Text="Add Benefit Class" SkinID="NoBold" ToolTip="Add Benefit Class"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 6%;">
                                    <asp:LinkButton ID="lnkBenfClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return imgRefresh_OnClientClick(this);"> 
                                    </asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 6%;">
                                    <asp:LinkButton ID="lnkBenfLnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return imgRefresh_OnClientClick(this);">
                                    </asp:LinkButton>
                                </td>
                                <td align="right" width="5%" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgBenRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this);" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="PlanBenefClassEdit"
                            InsertText="Save">
                            <HeaderStyle Width="15px" Wrap="false" HorizontalAlign="Center" VerticalAlign="Top" />
                            <ItemStyle HorizontalAlign="Center" Width="15px" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="BENEFIT_CLASSES.BEN_CLASS_CODE" UniqueName="BENEFIT_CLASSES.BEN_CLASS_CODE"
                            HeaderText="Benefit Class" FilterControlAltText="Filter BENEFIT_CLASSES.BEN_CLASS_CODE column"
                            SortExpression="BENEFIT_CLASSES.BEN_CLASS_CODE" AutoPostBackOnFilter="true" FilterControlWidth="180px">
                            <ItemTemplate>
                                <asp:Label ID="lblBenefitCde" runat="server" Text='<%#Eval("BENEFIT_CLASSES.BEN_CLASS_CODE")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbBenefitCde" runat="server" DataSourceID="edsBenefitClasses"
                                    OnClientKeyPressing="rcbBenCov_OnClientKeyPressing" DataTextField="BEN_CLASS_CODE"
                                    DataValueField="BEN_CLS_ID" SelectedValue='<%# Bind("BEN_CLS_ID") %>' EmptyMessage="Select"
                                    MarkFirstMatch="true" DropDownWidth="500px" Width="120px" Filter="StartsWith"
                                    EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbBenefitCde_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbBenenfitCde_OnClientDropDownClosed" HighlightTemplatedItems="true"
                                    TabIndex="11" Style="text-transform: uppercase;">
                                    <HeaderTemplate>
                                        <table width="450px">
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblHdBenefCode" runat="server" Text="Benefit Class"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 150px;">
                                                    <asp:Label ID="lblHdBenefDesc" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblHdPayrCycle" runat="server" Text="Payroll Cycle"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 80px;">
                                                    <asp:Label ID="lblItBenefCode" runat="server" SkinID="NoBold" Text='<%# Eval("BEN_CLASS_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 200px;">
                                                    <asp:Label ID="lblItBenefDesc" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="width: 80px;">
                                                    <asp:Label ID="lblItPayrCycle" runat="server" SkinID="NoBold" Text='<%# Eval("PAYROLL_CYCLES.PRC_CODE") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReqBenCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvBenefCde" runat="server" ControlToValidate="rcbBenefitCde"
                                    ErrorMessage="Please select Benefit Class" ForeColor="Red" ValidationGroup="vgBenefitClass"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" />
                            <ItemStyle Width="50px" VerticalAlign="Top" HorizontalAlign="Left" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="BENEFIT_CLASSES.DESCRIPTION" FilterControlAltText="Filter BENEFIT_CLASSES.DESCRIPTION column"
                            HeaderText="Description" SortExpression="BENEFIT_CLASSES.DESCRIPTION" UniqueName="BENEFIT_CLASSES.DESCRIPTION"
                            AutoPostBackOnFilter="true" FilterControlWidth="270px">
                            <EditItemTemplate>
                                <asp:Label ID="lblEdBenefDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblBenefitDesc" runat="server" Text='<%# Eval("BENEFIT_CLASSES.DESCRIPTION") %>'
                                    SkinID="NoBold">  </asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="70px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE" FilterControlAltText="Filter BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE column"
                            HeaderText="Payroll Cycle" SortExpression="BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE"
                            AutoPostBackOnFilter="true" UniqueName="BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE"
                            FilterControlWidth="180px">
                            <EditItemTemplate>
                                <asp:Label ID="lblEdPayrCycle" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEdPayrCycleCde" runat="server" Text='<%# Eval("BENEFIT_CLASSES.PAYROLL_CYCLES.PRC_CODE") %>'
                                    SkinID="NoBold">  </asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Wrap="false" VerticalAlign="Top"
                                Width="50px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                            UniqueName="PlanBenfClassDelete" ConfirmTextFormatString="Are you sure you want to delete the Benefit Class- {0}?"
                            ConfirmTextFields="BENEFIT_CLASSES.BEN_CLASS_CODE">
                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10px" Wrap="false" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsPlnBenefitClasses" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="PLAN_BENEFIT_CLASSES"
                Include="BENEFIT_CLASSES,BENEFIT_CLASSES.PAYROLL_CYCLES">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfPlnOnlineInfoID" Name="PLN_ONLINE_INFO_ID" DbType="Int32"
                        PropertyName="Value" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsBenefitClasses" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                EnableFlattening="False" EntitySetName="BENEFIT_CLASSES" Include="PAYROLL_CYCLES"
                Where="it.GRP_ID=@GRP_ID" OrderBy="it.BEN_CLASS_CODE">
                <WhereParameters>
                    <asp:ControlParameter ControlID="hfBenefClsGrpID" Name="GRP_ID" DbType="Int32" PropertyName="Value" />
                </WhereParameters>
            </asp:EntityDataSource>
        </td>

        <td style="width: 50%; vertical-align: top">
            <telerik:RadGrid ID="rgContriPerPayroll" runat="server" AllowAutomaticDeletes="True"
                AllowAutomaticInserts="True" AllowAutomaticUpdates="True" GroupPanelPosition="Top"
                ResolvedRenderMode="Classic" DataSourceID="edsPlanBenefCvgRates" Width="100%"
                AllowSorting="true" onkeydown="rgContriPerPayroll_onkeydown(this,event);">
                <ValidationSettings ValidationGroup="vgCntriPerPayroll" />
                <ClientSettings>
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnCommand="rgContriPerPayroll_OnCommand" OnGridCreated="rgBenCon_GridCreated"
                        OnBatchEditOpened="rgContriPerPayroll_OnBatchEditOpened" />
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="150px" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_BEN_CVG_RATE_ID" DataSourceID="edsPlanBenefCvgRates"
                    CommandItemDisplay="Top" EditMode="Batch" AllowMultiColumnSorting="True">
                    <BatchEditingSettings EditType="Row" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~\Picture\AddRecord.gif"
                                        ToolTip="Add Contributions Per Payroll" OnClientClick="return RecInsert_Click(this);" />
                                </td>
                                <td style="width: 160px">
                                    <asp:LinkButton ID="lbAddNewRecord" runat="server" Text="Add Contributions Per Payroll"
                                        OnClientClick="return RecInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                        ToolTip="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                </td>
                                <td style="width: 75px">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" ToolTip="Save Changes"
                                        OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                        ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" ToolTip="Cancel Changes"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="white-space: nowrap; width: 25px">
                                    <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                        ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                </td>
                                <td style="width: 20px" align="right">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE"
                            UniqueName="CVG_TYP_CODE" HeaderText="Coverage" FilterControlAltText="Filter PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE column"
                            SortExpression="PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbCvgTypCde" runat="server" Filter="StartsWith" OnClientKeyPressing="rcbBenCov_OnClientKeyPressing"
                                    EmptyMessage="Select" DataValueField="pln_cvg_id" DataTextField="cvg_typ_code"
                                    AppendDataBoundItems="true" AutoPostBack="false" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                    ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                    Width="120px" TabIndex="21" MarkFirstMatch="true" OnClientItemsRequesting="rcbCvgTypCde_OnClientItemsRequesting"
                                    OnClientDropDownClosed="rcbCvgTypCde_OnClientDropDownClosed">
                                    <WebServiceSettings Path="../Groups/SetUpOnlineEnrollmentOptions.aspx" Method="GetCoverage">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReqCvgTypCde" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCvgTypCde" runat="server" ControlToValidate="rcbCvgTypCde"
                                    ErrorMessage="Please select Coverage" ForeColor="Red" ValidationGroup="vgCntriPerPayroll"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblEditCvgTypeCode" runat="server" SkinID="NoBold" Text='<%#Eval("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE")%>'>
                                </asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCvgTypeCode" runat="server" Text='<%#Eval("PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE")%>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="15px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="20px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLN_CVG_ID" UniqueName="PLN_CVG_ID">
                            <InsertItemTemplate>
                                <telerik:RadTextBox ID="rtbPlnCvgID" runat="server" Text='<%#Bind("PLN_CVG_ID") %>'
                                    Enabled="false" Width="0px">
                                </telerik:RadTextBox>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPlnCvgID" runat="server" Text='<%#Eval("PLN_CVG_ID") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                            <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EE_CONTRIBUTION_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter EE_CONTRIBUTION_RATE column" HeaderText="EE Contribution"
                            SortExpression="EE_CONTRIBUTION_RATE" UniqueName="EE_CONTRIBUTION_RATE">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbEEContRate" runat="server" LabelWidth="64px" MaxLength="12"
                                    NumberFormat-DecimalDigits="2" Text='<%# Bind("EE_CONTRIBUTION_RATE") %>' Width="80px"
                                    TabIndex="22" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                    IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                    ClientEvents-OnBlur="rntbEEContRate_OnBlur">
                                </telerik:RadNumericTextBox>
                                <asp:RangeValidator ID="rvEEContribution" runat="server" ControlToValidate="rntbEEContRate"
                                    Type="Currency" MinimumValue="-999999.99" Display="Dynamic" ValidationGroup="vgCntriPerPayroll"
                                    ErrorMessage="<br/>Field must be of form<br/>999,999.99" MaximumValue="999999.99"
                                    ForeColor="Red"></asp:RangeValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEEContRate" runat="server" Text='<%#string.Format("{0:n2}", Eval("EE_CONTRIBUTION_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="14px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="14px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ER_CONTRIBUTION_RATE" DataType="System.Decimal"
                            FilterControlAltText="Filter ER_CONTRIBUTION_RATE column" HeaderText="ER Contribution"
                            SortExpression="ER_CONTRIBUTION_RATE" UniqueName="ER_CONTRIBUTION_RATE">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbERContRate" runat="server" LabelWidth="64px" MaxLength="12"
                                    NumberFormat-DecimalDigits="2" Text='<%# Bind("ER_CONTRIBUTION_RATE") %>' Width="80px"
                                    TabIndex="23" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                    IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                    ClientEvents-OnBlur="rntbEEContRate_OnBlur">
                                </telerik:RadNumericTextBox>
                                <asp:RangeValidator ID="rvERContribution" runat="server" ControlToValidate="rntbERContRate"
                                    Type="Currency" MinimumValue="-999999.99" Display="Dynamic" ValidationGroup="vgCntriPerPayroll"
                                    ErrorMessage="<br/>Field must be of form<br/>999,999.99" MaximumValue="999999.99"
                                    ForeColor="Red"></asp:RangeValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblERContRate" runat="server" Text='<%#string.Format("{0:n2}", Eval("ER_CONTRIBUTION_RATE")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="14px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="14px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LIFE_VOLUME" DataType="System.Decimal" FilterControlAltText="Filter LIFE_VOLUME column"
                            HeaderText="Life Volume" SortExpression="LIFE_VOLUME" UniqueName="LIFE_VOLUME">
                            <EditItemTemplate>
                                <telerik:RadNumericTextBox ID="rntbLifeVolume" runat="server" LabelWidth="64px" MaxLength="12"
                                    NumberFormat-DecimalDigits="2" Text='<%# Bind("LIFE_VOLUME") %>' Width="80px"
                                    TabIndex="24" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right"
                                    IncrementSettings-InterceptArrowKeys="false" IncrementSettings-InterceptMouseWheel="false"
                                    ClientEvents-OnBlur="rntbEEContRate_OnBlur">
                                </telerik:RadNumericTextBox>
                                <asp:RangeValidator ID="rvLifeVolume" runat="server" ControlToValidate="rntbLifeVolume"
                                    Type="Currency" MinimumValue="-999999.99" Display="Dynamic" ValidationGroup="vgCntriPerPayroll"
                                    ErrorMessage="<br/>Field must be of form<br/>999,999.99" MaximumValue="999999.99"
                                    ForeColor="Red"></asp:RangeValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblLifeVolume" runat="server" Text='<%#string.Format("{0:n2}", Eval("LIFE_VOLUME")) %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="13px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="13px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DISP_FOR_ENROLL" FilterControlAltText="Filter DISP_FOR_ENROLL column"
                            HeaderText="Disp for Enroll?" SortExpression="DISP_FOR_ENROLL" UniqueName="DISP_FOR_ENROLL">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbDispForEnrollFlag" runat="server" Checked='<%# IIf(Eval("DISP_FOR_ENROLL") Is DBNull.Value, "True", IIf(Eval("DISP_FOR_ENROLL") = "Y", "True", "False")) %>'
                                    TabIndex="25" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbDispForEnrollFlag" runat="server" Checked='<%# IIf(Eval("DISP_FOR_ENROLL") Is DBNull.Value, "True", IIf(Eval("DISP_FOR_ENROLL") = "Y", "True", "False")) %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="11px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="11px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="DEPENDENT_REQUIRED_FLAG" FilterControlAltText="Filter DEPENDENT_REQUIRED_FLAG column"
                            HeaderText="Dep Req?" SortExpression="DEPENDENT_REQUIRED_FLAG" UniqueName="DEPENDENT_REQUIRED_FLAG">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbDepReqFlag" runat="server" Checked='<%# IIf(Eval("DEPENDENT_REQUIRED_FLAG") = "Y", "True", "False") %>'
                                    TabIndex="25" />
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbDepReqFlag" runat="server" Checked='<%# IIF(Eval("DEPENDENT_REQUIRED_FLAG")="Y","True","False") %>'
                                    SkinID="NoBold" Enabled="false" />
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="10px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="10px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                            UniqueName="ContriPerPayrollDelete" ConfirmTextFormatString="Are you sure you want to delete the Contributions Per Payroll- {0}?"
                            ConfirmTextFields="PLAN_COVERAGE_TYPES.COVERAGE_TYPES.CVG_TYP_CODE">
                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5px" Wrap="false" />
                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsPlanBenefCvgRates" runat="server" DefaultContainerName="SetUpOnlineEnrollEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="PLAN_BENEFIT_CVG_RATES" Include="PLAN_COVERAGE_TYPES,PLAN_COVERAGE_TYPES.COVERAGE_TYPES"
                Where="it.PLN_BEN_CLS_ID=@PLN_BEN_CLS_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="rgPlnBenefClass" DbType="Int32" Name="PLN_BEN_CLS_ID"
                        PropertyName="SelectedValue" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="rgPlnBenefClass" DbType="Int32" Name="PLN_BEN_CLS_ID"
                        PropertyName="SelectedValue" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:HiddenField ID="hfBenfClass" runat="server" Value="" />
            <asp:HiddenField ID="hfContripay" runat="server" Value="" />
            <asp:HiddenField ID="hfBenedt" runat="server" Value="N" />
            <uc:ucHotKeys ID="ucHotKeys" runat="server" />
        </td>
    </tr>
    <tr>
        <td colspan="2">
            <asp:HiddenField ID="hfPlnOnlineInfoID" runat="server" />
            <asp:HiddenField ID="hfBenefClsGrpID" runat="server" />
            <asp:HiddenField ID="hfCvgPlnID" runat="server" />
        </td>
    </tr>
</table>
