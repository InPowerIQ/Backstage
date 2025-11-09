<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCopyBillingRate.ascx.vb"
    Inherits="ucCopyBillingRate" %>
<telerik:RadAjaxLoadingPanel ID="ralpCopyBill" runat="server">
</telerik:RadAjaxLoadingPanel>
<telerik:RadScriptBlock ID="rsbCpyPlan" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";
        function rcbGroupNum_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }


        function rcbGroupNum_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_selectedItem() != null) {
                $find(sender.get_id().replace("rcbDestDetail", "rtbDestPlanNum")).set_value(args.get_item().get_attributes().getAttribute("Plan"));
                $find(sender.get_id().replace("rcbDestDetail", "rtbGrpDesc")).set_value(args.get_item().get_attributes().getAttribute("Name"));
                $find(sender.get_id().replace("rcbDestDetail", "rtbDestPlanDesc")).set_value(args.get_item().get_attributes().getAttribute("Desc"));

                document.getElementById("<%= hfDestGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpId");
                document.getElementById("<%= hfDestPlnId.ClientID %>").value = args.get_item().get_attributes().getAttribute("PlnId");
            }

        }

        function rcbSourceGroup_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbSourceGroup_OnClientItemsRequested(sender, args) {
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

        function rcbSourceGroup_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_selectedItem() != null) {
                $find(sender.get_id().replace("rcbSourceGroup", "rtbName")).set_value(args.get_item().get_attributes().getAttribute("Plan"));
                document.getElementById("<%= hfSourceGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("GrpId");
                document.getElementById("<%= hfSourcePlnId.ClientID %>").value = args.get_item().get_attributes().getAttribute("PlnId");
            }
        }

        function rbCopy_OnClientClicking(sender, args) {          
            $find("<%= rgCopyRates.ClientID%>").get_batchEditingManager()._tryCloseEdits(document.body);         
        }

        function rbCopy_onClientClicked(sender, args) {        
            if (!Page_ClientValidate("vgCpyPlan")) {
                Page_BlockSubmit = false;
            }
            else {
                var p_string = "";
                var source_code, source_codeCell, des_code, des_codeCell, factor, factorCell;
                var rgCopyRates = $find("<%= rgCopyRates.ClientID %>").get_masterTableView();
                var CopyRates = $find("<%= rgCopyRates.ClientID %>");
                var dataItemCount = rgCopyRates.get_dataItems().length;
                if ((document.getElementById("<%= hfSourceGrpId.ClientID %>").value == "") || (document.getElementById("<%= hfDestGrpId.ClientID %>").value == "")) {
                    alert("For Copying Billing Rates, the followings are required values: Source Group/Plan Number, Source Rate As On, Source/Dest Rep Locations, & Rate Factor");
                }
                else {
                    if (dataItemCount == "0") {
                        alert("Rate Multiplication Factor Should Be Greater Than Zero");
                        return false;
                    }
                    else {
                        for (var itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = rgCopyRates.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                source_codeCell = dataItem.get_cell("SourceID");
                                source_code = CopyRates.get_batchEditingManager().getCellValue(source_codeCell);
                                des_codeCell = dataItem.get_cell("DestID");
                                des_code = CopyRates.get_batchEditingManager().getCellValue(des_codeCell);
                                factorCell = dataItem.get_cell("Factor");
                                factor = CopyRates.get_batchEditingManager().getCellValue(factorCell);
                                if (factor == "" || factor <= 0) {
                                    alert("Rate Multiplication Factor Should Be Greater Than Zero");
                                    return false;
                                }
                            }
                            if (p_string == "") {
                                p_string = source_code + "^" + des_code + "^" + factor;
                            }
                            else {
                                p_string = p_string + "," + source_code + "^" + des_code + "^" + factor;
                            }
                        }
                    }
                    var src_grp_id = document.getElementById("<%= hfSourceGrpId.ClientID %>").value;
                    var dest_grp_id = document.getElementById("<%= hfDestGrpId.ClientID %>").value;
                    var src_pln_id = document.getElementById("<%= hfSourcePlnId.ClientID %>").value;
                    var dest_pln_id = document.getElementById("<%= hfDestPlnId.ClientID %>").value;
                    var rte_as_date = $find("<%= rdpRateAsOn.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                    var eff_date = $find("<%= rdpEffective.ClientID%>").get_selectedDate().format("dd-MMM-yy");
                    $find("<%= ralpCopyBill.ClientID %>").show("<%= tblCopyPlanRates.ClientID%>");
                    wsBill.CopyBillingRates(p_string, src_grp_id, dest_grp_id, src_pln_id, dest_pln_id, rte_as_date, eff_date, CopyBillingRatesSuccess, CopyBillingRatesFailure);
                }
            }
            return false;
        }

        function CopyBillingRatesSuccess(result) {
            if (result.split("|")[0] == "ERROR") {
                alert(result.split("|")[1]);
                BindEmptyControls();
                $find("<%= ralpCopyBill.ClientID %>").hide("<%= tblCopyPlanRates.ClientID%>");
            }
            else if (result.split("|")[0] == "SUCCESS") {
                alert("Successfully Copied the Billing Rates");
                BindEmptyControls();
                $find("<%= ralpCopyBill.ClientID %>").hide("<%= tblCopyPlanRates.ClientID%>");
            }
        }

        function CopyBillingRatesFailure(result) {
            alert(result.get_message());
        }

        function BindEmptyControls() {
            document.getElementById("<%= hfSourceGrpId.ClientID %>").value = "";
            document.getElementById("<%= hfDestGrpId.ClientID %>").value = "";
            $find("<%= rcbSourceGroup.ClientID%>").clearItems();
            $find("<%= rcbSourceGroup.ClientID%>").clearSelection();
            $find("<%= rcbSourceGroup.ClientID%>").set_value("");
            $find("<%= rcbSourceGroup.ClientID%>").set_text("");
            $find("<%= rtbName.ClientID%>").set_value("");
            $find("<%= rdpRateAsOn.ClientID%>").set_selectedDate(null);

            $find("<%= rcbDestDetail.ClientID%>").clearItems();
            $find("<%= rcbDestDetail.ClientID%>").clearSelection();
            $find("<%= rcbDestDetail.ClientID%>").set_value("");
            $find("<%= rcbDestDetail.ClientID%>").set_text("");
            $find("<%= rtbGrpDesc.ClientID%>").set_value("");
            $find("<%= rdpEffective.ClientID%>").set_selectedDate(null);
            $find("<%= rtbDestPlanNum.ClientID%>").set_value("");
            $find("<%= rtbDestPlanDesc.ClientID%>").set_value("");
            $find("<%= rdpTermDate.ClientID%>").set_selectedDate(null);
            BindEmptyCopyRates();
        }

        function rgCopyRates_OnGridCreated(sender, args) {
            if (sender != null) {
                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (150 > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                    $find("<%= rgCopyRates.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                    $find("<%= rgCopyRates.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }
                else {
                    scrollArea.style.height = 150 + "px";
                    $find("<%= rgCopyRates.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                    $find("<%= rgCopyRates.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                }

                if ($find("<%= rgCopyRates.ClientID %>") != null) {
                    if ($find("<%= rgCopyRates.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgCopyRates.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
            }
        }

        function rgCopyRates_OnBatchEditOpened(sender, args) {
            rgCopyRates_OnGridCreated($find("<%= rgCopyRates.ClientID %>"), ''); 
            if (args.get_columnUniqueName() == "Factor") {
                var rtbFactorCode = $telerik.findElement(args.get_cell(), "rtbFactorCode");
                if ($find(rtbFactorCode.id).get_value() == "") {
                    $find(rtbFactorCode.id).set_value("1.00");
                    }
                }
            }

        function Insert_Click(sender) {          
            if (document.getElementById("<%= hfSourceGrpId.ClientID %>").value == "" || document.getElementById("<%= hfDestGrpId.ClientID %>").value == "") {
                alert("Please select Source/Destination Group");
                return false;
            }
            else {
                $find("<%= rgCopyRates.ClientID%>").get_batchEditingManager().addNewRecord($find("<%= rgCopyRates.ClientID%>").get_masterTableView());
            }
            return false;
        }

        function BindEmptyCopyRates() {
            var masterTableView = $find("<%= rgCopyRates.ClientID %>").get_masterTableView();
            masterTableView.set_virtualItemCount(0);
            masterTableView.set_dataSource(new Array());
            masterTableView.dataBind();
            rgCopyRates_OnGridCreated($find("<%= rgCopyRates.ClientID %>"), '');
        }

        function ibCancelChanges_OnClientClick(sender) {
            var rgCopyRates = $find("<%= rgCopyRates.ClientID%>");
            if (rgCopyRates.get_batchEditingManager().hasChanges(rgCopyRates.get_masterTableView()) == true) {
                if (confirm("There are unsaved changes. Are you sure you want to continue?") == false)
                    return false;
                else {
                    BindEmptyCopyRates();
                }
            }        
        }

        function rcbDesc_OnClientKeyPressing(sender, args) {

            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

        function rcbDestDetail_OnClientDropDownClosed(sender, args) {
            if (sender.get_text() == "") {
                $find("<%= rtbGrpDesc.ClientID %>").set_value("");
                $find("<%= rtbDestPlanNum.ClientID %>").set_value("");
                $find("<%= rtbDestPlanDesc.ClientID %>").set_value("");
                document.getElementById("<%= hfDestGrpId.ClientID %>").value = "";
            }
        }

        function rcbSourceGroup_OnClientDropDownClosed(sender, args) {
            if (sender.get_text() == "") {
                $find("<%= rtbName.ClientID %>").set_value("");
                document.getElementById("<%= hfSourceGrpId.ClientID %>").value = "";
                document.getElementById("<%= hfSourcePlnId.ClientID %>").value = "";
            }
        }

        function rcbSourceCode_OnClientItemsRequesting(sender, args) {
            sender.clearItems();
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grp_id"] = document.getElementById("<%= hfSourceGrpId.ClientID%>").value;
        }

        function rcbSourceCode_OnClientDropDownClosed(sender, args) {
            $find(sender.get_id().replace("SourceCode_rcbSourceCode", "SourceID_rtbSourceID")).set_value(sender.get_value());
        }

        function rcbDestCode_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["grp_id"] = document.getElementById("<%= hfDestGrpId.ClientID %>").value;
        }

        function rcbDestCode_OnClientDropDownClosed(sender, args) {
            sender.clearItems();
            var rtbDestID = $find(sender.get_id().replace("DestCode_rcbDestCode", "DestID_rtbDestID"));
            rtbDestID.set_value(sender.get_value());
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

    </script>
</telerik:RadScriptBlock>
<table id="tblCopyPlanRates" runat="server">
    <tr>
        <td>
            <table>
                <tr>
                    <td colspan="1">
                        <asp:HiddenField ID="hfSourceGrpId" runat="server" />
                        <asp:HiddenField ID="hfDestGrpId" runat="server" />
                        <asp:HiddenField ID="hfSourcePlnId" runat="server" />
                        <asp:HiddenField ID="hfDestPlnId" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblSourcedes" runat="server" Text="Group "></asp:Label>
                                </td>
                                <td style="padding-right: 7px" valign="top">
                                    <telerik:RadComboBox ID="rcbSourceGroup" runat="server" AppendDataBoundItems="true"
                                        OnClientKeyPressing="rcbDesc_OnClientKeyPressing" Filter="StartsWith" EmptyMessage=""
                                        TabIndex="1" HighlightTemplatedItems="true" Width="150px" DropDownWidth="420px"
                                        EnableLoadOnDemand="true" OnClientDropDownClosed="rcbSourceGroup_OnClientDropDownClosed"
                                        OnClientItemsRequesting="rcbSourceGroup_OnClientItemsRequesting" OnClientItemsRequested="rcbSourceGroup_OnClientItemsRequested"
                                        OnClientSelectedIndexChanged="rcbSourceGroup_OnClientSelectedIndexChanged" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 120px">
                                                        <asp:Label ID="lblGrpNumber" runat="server" Text="Group Num">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 120px">
                                                        <asp:Label ID="lblGrpName" runat="server" Text="Plan Num">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 80px">
                                                        <asp:Label ID="lblEffectiveDate" runat="server" Text="Eff Date">
                                                        </asp:Label>
                                                    </td>
                                                    <td align="left" style="width: 80px">
                                                        <asp:Label ID="lblSourcTermDate" runat="server" Text="Term Date">
                                                        </asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 120px;vertical-align :top;">
                                                            #= Text #
                                                        </td>
                                                        <td align="Left" style="width: 120px;vertical-align :top;">
                                                            #= Attributes.Plan #
                                                        </td>
                                                        <td align="center" style="width: 80px;vertical-align :top;">
                                                            #= Attributes.EffDte #
                                                        </td>
                                                        <td align="center" style="width: 80px;vertical-align :top;">
                                                            #= Attributes.TrmDte #
                                                        </td>
                                                    </tr>
                                                </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="../wsBill.asmx" Method="GetCopyRenewPlan">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td style="padding-left: 10px" valign="top">
                                    <asp:Label ID="lblDescription" runat="server" Text="Source Plan Num"></asp:Label>
                                </td>
                                <td style="padding-left: 5px" valign="top">
                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="true" Width="260PX" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                                <td style="padding-left: 20px" valign="top">
                                    <asp:Label ID="lblGetRate" runat="server" Text="Get Rates As On "></asp:Label>
                                </td>
                                <td style="padding-left: 5px" valign="top">
                                    <telerik:RadDatePicker ID="rdpRateAsOn" runat="server" Width="100px">
                                        <DateInput ID="dirdpRateAsOn" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2">
                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lbReq" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvGetrate" runat="server" Text="Please enter Rate As On"
                                        ForeColor="Red" Display="Dynamic" ControlToValidate="rdpRateAsOn" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <fieldset style="width: 850px">
                                        <legend>
                                            <asp:Label ID="lblDestDetails" runat="server" Text="Destination Details :"></asp:Label>
                                        </legend>
                                        <table>
                                            <tr>
                                                <td style="padding-left: 10px" valign="top">
                                                    <asp:Label ID="lblSourceNum" runat="server" Text="Group Num"></asp:Label>
                                                </td>
                                                <td valign="top">
                                                    <telerik:RadComboBox ID="rcbDestDetail" runat="server" AppendDataBoundItems="true"
                                                        TabIndex="3" HighlightTemplatedItems="true" Filter="StartsWith" EmptyMessage=""
                                                        Width="160px" EnableLoadOnDemand="true" DropDownWidth="880px" OnClientDropDownClosed="rcbDestDetail_OnClientDropDownClosed"
                                                        OnClientKeyPressing="rcbDesc_OnClientKeyPressing" OnClientItemsRequesting="rcbGroupNum_OnClientItemsRequesting"
                                                        OnClientItemsRequested="rcbSourceGroup_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroupNum_OnClientSelectedIndexChanged"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblGrpNum" runat="server" Text="Group Num ">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 100px;">
                                                                        <asp:Label ID="lblPlanNum" runat="server" Text="Plan Num ">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date ">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 80px;">
                                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date ">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 180px;">
                                                                        <asp:Label ID="lblPlanName" runat="server" Text="Name">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td align="left" style="width: 200px;">
                                                                        <asp:Label ID="lblDestDescription" runat="server" Text="Description">
                                                                        </asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblDestStatus" runat="server" Text="Status">
                                                                        </asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                    <table>
                                        <tr>
                                             <td align="left" style="width: 80px;vertical-align :top;">
                                               #= Text # 
                                            </td>
                                             <td align="left" style="width: 100px;vertical-align :top;">
                                                #= Attributes.Plan # 
                                            </td>
                                             <td align="left" style="width: 80px;vertical-align :top;">
                                                 #= Attributes.EffDte # 
                                            </td>
                                             <td align="left" style="width: 80px;vertical-align :top;">
                                              #= Attributes.TrmDte # 
                                            </td>
                                             <td align="left" style="width: 180px;vertical-align :top;">
                                             #= Attributes.Name # 
                                            </td>
                                             <td align="left" style="width: 200px;vertical-align :top;">
                                             #= Attributes.Desc # 
                                            </td>
                                            <td align="left" style="vertical-align :top;">
                                              #= Attributes.Status #
                                            </td>
                                        </tr>
                                    </table>
                                                        </ClientItemTemplate>
                                                        <WebServiceSettings Path="../wsBill.asmx" Method="GetCopyRenewPlan">
                                                        </WebServiceSettings>
                                                    </telerik:RadComboBox>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbGrpDesc" runat="server" ReadOnly="true" Width="280PX"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 1px" valign="top">
                                                    <asp:Label ID="lblRateas" runat="server" Text="Rates Eff Date"></asp:Label>
                                                </td>
                                                <td style="padding-left: 5px" valign="top">
                                                    <telerik:RadDatePicker ID="rdpEffective" runat="server" Width="100px">
                                                        <DateInput ID="dirdpEffective" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4">
                                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblRateEff" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvRateEff" runat="server" Text="Please enter Rates Eff Date"
                                                        ForeColor="Red" Display="Dynamic" ControlToValidate="rdpEffective" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                                </td>
                                            </tr>
                                            <tr>
                                                <td style="padding-left: 10px" valign="top">
                                                    <asp:Label ID="lblDestPlan" runat="server" Text="Plan Num"></asp:Label>
                                                </td>
                                                <td style="padding-left: 2px" valign="top">
                                                    <telerik:RadTextBox ID="rtbDestPlanNum" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td style="padding-left: 10px" valign="top">
                                                    <telerik:RadTextBox ID="rtbDestPlanDesc" runat="server" ReadOnly="true" Width="280PX"
                                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblSourceTermDate" runat="server" Text="Term Date"></asp:Label>
                                                </td>
                                                <td style="padding-left: 5px">
                                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px">
                                                        <DateInput ID="dirdpNewTerm" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5">
                                                            <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </td>
                                            </tr>
                                            <tr>
                                            </tr>
                                        </table>
                                    </fieldset>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblCpyFrmPlan" runat="server" Text="Billable Reporting Locations :"></asp:Label>
                                    <table>
                                        <tr>
                                            <td align="left">
                                                <telerik:RadGrid ID="rgCopyRates" runat="server" AllowAutomaticDeletes="True" Width="550"
                                                    AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="false"
                                                    CellSpacing="0" GridLines="None" AllowFilteringByColumn="false">
                                                    <ValidationSettings ValidationGroup="vgCpyPlansds" />
                                                    <ClientSettings>
                                                        <ClientEvents OnGridCreated="rgCopyRates_OnGridCreated" OnBatchEditOpened="rgCopyRates_OnBatchEditOpened" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                    </ClientSettings>
                                                    <MasterTableView EditMode="Batch" CommandItemDisplay="Top" AllowSorting="false" AllowMultiColumnSorting="true"
                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top">
                                                        <CommandItemSettings AddNewRecordText="Add Reporting Locations" ShowRefreshButton="false"
                                                            ShowSaveChangesButton="false" />
                                                        <BatchEditingSettings EditType="Row" />
                                                        <CommandItemTemplate>
                                                            <table width="100%">
                                                                <tr>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                            ToolTip="Add Network" OnClientClick="return Insert_Click(this);" />
                                                                    </td>
                                                                    <td style="width: 70px; white-space: nowrap">
                                                                        <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Reporting Location"
                                                                            OnClientClick="return Insert_Click(this);"></asp:LinkButton>
                                                                    </td>
                                                                    <td style="width: 20px">
                                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                            ToolTip="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);" />
                                                                    </td>
                                                                    <td align="left" style="white-space: nowrap;">
                                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </CommandItemTemplate>
                                                        <Columns>
                                                            <telerik:GridTemplateColumn HeaderText="Source Code" UniqueName="SourceCode" SortExpression="SourceCode">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInjury" SkinID="NoBold" runat="server"></asp:Label></ItemTemplate>
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox runat="server" ID="rcbSourceCode" AppendDataBoundItems="true"
                                                                        EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false"
                                                                        Filter="StartsWith" DataTextField="rep_loc_code" DataValueField="rep_loc_id"
                                                                        OnClientItemsRequesting="rcbSourceCode_OnClientItemsRequesting" OnClientKeyPressing="rcbDesc_OnClientKeyPressing"
                                                                        MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientItemsRequested="rcbSourceGroup_OnClientItemsRequested"
                                                                        OnClientDropDownClosed="rcbSourceCode_OnClientDropDownClosed" DropDownWidth="280px"
                                                                        EmptyMessage="Select" Width="150px">
                                                                        <HeaderTemplate>
                                                                            <table>
                                                                                <tr>
                                                                                    <td align="left" style="width: 100px;">
                                                                                        <asp:Label ID="lblSourceCde" runat="server" Text="Location"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 100px;">
                                                                                        <asp:Label ID="lblSourceDesc" runat="server" Text="Description">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;vertical-align :top;">
                                                                    #= Text #
                                                                </td>
                                                                <td align="left" style="width: 100px;vertical-align :top;">
                                                                    #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                                        </ClientItemTemplate>
                                                                        <WebServiceSettings Path="../wsBill.asmx" Method="GetSourceDestCodes">
                                                                        </WebServiceSettings>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblMandInjury" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvInjury" runat="server" ControlToValidate="rcbSourceCode"
                                                                        ForeColor="Red" ErrorMessage="Please select Source Code" Display="Dynamic" ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" />
                                                                <HeaderStyle Width="200px" Font-Bold="true" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="SourceID" SortExpression="SourceID"
                                                                DataType="System.Int32">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbSourceID" runat="server" Enabled="false" Width="0px">
                                                                    </telerik:RadTextBox>
                                                                </EditItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                                <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn HeaderText="Dest Code" UniqueName="DestCode" SortExpression="DestCode">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblInjury" runat="server"></asp:Label></ItemTemplate>
                                                                <EditItemTemplate>
                                                                    <telerik:RadComboBox runat="server" ID="rcbDestCode" AppendDataBoundItems="true"
                                                                        EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false"
                                                                        Filter="StartsWith" DataTextField="rep_loc_code" DataValueField="rep_loc_id"
                                                                        OnClientKeyPressing="rcbDesc_OnClientKeyPressing" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                                                        OnClientItemsRequested="rcbSourceGroup_OnClientItemsRequested" EmptyMessage="select"
                                                                        OnClientItemsRequesting="rcbDestCode_OnClientItemsRequesting" DropDownWidth="280px"
                                                                        Width="150px" OnClientDropDownClosed="rcbDestCode_OnClientDropDownClosed">
                                                                        <HeaderTemplate>
                                                                            <table>
                                                                                <tr>
                                                                                    <td align="left" style="width: 100px;">
                                                                                        <asp:Label ID="lblDestCode" runat="server" Text="Location"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left" style="width: 100px;">
                                                                                        <asp:Label ID="lblDestDesc" runat="server" Text="Description">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;vertical-align :top;">
                                                                    #= Text #
                                                                </td>
                                                                <td align="left" style="width: 100px;vertical-align :top;">
                                                                    #= Attributes.description #
                                                                </td>
                                                            </tr>
                                                        </table>
                                                                        </ClientItemTemplate>
                                                                        <WebServiceSettings Path="../wsBill.asmx" Method="GetSourceDestCodes">
                                                                        </WebServiceSettings>
                                                                    </telerik:RadComboBox>
                                                                    <asp:Label ID="lblMandDest" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                    <br />
                                                                    <asp:RequiredFieldValidator ID="rfvDestCode" runat="server" ControlToValidate="rcbDestCode"
                                                                        Font-Size="Small" ForeColor="Red" ErrorMessage="Please select Dest Code" Display="Dynamic"
                                                                        ValidationGroup="vgCpyPlan"></asp:RequiredFieldValidator>
                                                                </EditItemTemplate>
                                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" Width="200px" Font-Bold="true" />
                                                                <HeaderStyle Width="200px" Font-Bold="true" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn HeaderText="" UniqueName="DestID" SortExpression="DestID"
                                                                DataType="System.Int32">
                                                                <EditItemTemplate>
                                                                    <telerik:RadTextBox ID="rtbDestID" runat="server" Enabled="false" Width="0px">
                                                                    </telerik:RadTextBox>
                                                                </EditItemTemplate>
                                                                <HeaderStyle HorizontalAlign="Center" Width="0px" Wrap="false" />
                                                                <ItemStyle VerticalAlign="Top" Width="0px" Wrap="false" />
                                                            </telerik:GridTemplateColumn>
                                                            <telerik:GridTemplateColumn HeaderText="Factor" UniqueName="Factor">
                                                                <ItemTemplate>
                                                                    <asp:Label ID="lblDxCode" SkinID="NoBold" runat="server"></asp:Label></ItemTemplate>
                                                                <EditItemTemplate>
                                                                    <div id="divFactor" runat="server" style="table-layout: fixed">
                                                                        <telerik:RadNumericTextBox ID="rtbFactorCode" runat="server" Width="50px" NumberFormat-GroupSeparator="">
                                                                        </telerik:RadNumericTextBox>
                                                                    </div>
                                                                </EditItemTemplate>
                                                                <HeaderStyle Width="150px" Font-Bold="true" VerticalAlign="Top" />
                                                                <ItemStyle VerticalAlign="Top" Width="150px" HorizontalAlign="Left" />
                                                            </telerik:GridTemplateColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td width="420px">
                                </td>
                                <td align="center">                                
                                    <telerik:RadButton ID="rbCopy" Text="Copy Billing/Rates" runat="server" Width="130px"
                                        ValidationGroup="vgCpyPlan" AutoPostBack="false" OnClientClicking ="rbCopy_OnClientClicking" OnClientClicked="rbCopy_onClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </td>
    </tr>
</table>
