<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucCustomerService.ascx.vb"
    Inherits="Tools_WebUserControl" %>
<%@ Register Src="~/Tools/ucAccumulatorQuery.ascx" TagName="ucAccumulatorQuery" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucHistory.ascx" TagName="ucHistory" TagPrefix="UC" %>
<asp:HiddenField ID="hfCustPartyID" runat="server" />
<asp:HiddenField ID="hfEmployeePtyID" runat="server" />
<asp:HiddenField ID="hfClmHdrID" runat="server" />
<style id="style1" type="text/css" runat="server">
    .ComboLabelStyle
    {
        font-weight: bold;
    }
</style>
<telerik:RadScriptBlock ID="rsbCustService" runat="server">
    <script language="javascript" type="text/javascript">

        var alertFlag = "YES";

        function rgCustServiceCalls_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (130 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (130 * 0.67) + "px";
            }
            if ($find("<%= rgCustServiceCalls.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                scrollArea.scrollTop = $find("<%= rgCustServiceCalls.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
            }
        }

        function rgAccumSummary_OnGridCreated(sender, args) {
            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (100 > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = (100 * 0.67) + "px";
            }
        }

        function rgPlanDoc_OnGridCreated(sender, args) {
            var scrollarea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (100 > dataHeight) {
                scrollarea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollarea.style.height = (100 * 0.67) + "px";
            }
        }

        function rcbCalltype_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbCall = sender.get_id();
            var senderID = sender.get_element().id;
            var lblUserName = eventArgs.get_item().get_element().getElementsByTagName("span")[4].innerHTML;
            document.getElementById(senderID.replace("rcbCalltype", "lblReslve")).innerHTML = lblUserName;
            var flagResolve = eventArgs.get_item().get_element().getElementsByTagName("span")[2].innerHTML;

            if (flagResolve == "N") {
                $find(senderID.replace("rcbCalltype", "rcbStatus")).set_text("RESOLVED");
            }
            else {
                $find(senderID.replace("rcbCalltype", "rcbStatus")).set_text("INITIATED");
            }
        }

        function imgHistory_OnClientClick(sender) {
            var rgCustServiceCalls = $find("<%= rgCustServiceCalls.ClientID %>").get_masterTableView();
            var HistRowIndex = sender.parentElement.parentElement.rowIndex - 1;
            var cust_call_id = rgCustServiceCalls.get_dataItems(0)[HistRowIndex].getDataKeyValue("CST_CALL_ID");
            ucHistory(cust_call_id);
            return false;
        }

        function rbAccumulator_OnClick(sender) {
            if (document.getElementById("<%= hfCustPartyID.ClientID %>").value != "") {
                document.getElementById("<%=ucAccumulatorQuery.ClientID %>_hfAccumPtyID").value = $find("<%=rcbMember.ClientID %>").get_value();
                ucAccumulatorsQuery($find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("first_name"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("Gender"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("LastName"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("birth_date"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("marital_status"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("fid_ssn"));
                $find("<%= rwAccumulator.ClientID %>").show();
            } else {
                alert("Please select a Party or save if this is a new Party ");
            }
        }

        function rgCustServiceCalls_OnCommand(sender, args) {
            if (args.get_commandName() == "InitInsert") {
                if (document.getElementById("<%= hfCustPartyID.ClientID %>").value == 0) {
                    alert("Please select a Party or save if this is a new Party ");
                    args.set_cancel(true);
                }
            }

            if (args.get_commandName() == "PerformInsert") {
                if (!Page_ClientValidate("vgCustService")) {
                    args.set_cancel(true);
                }
            }

            else if (args.get_commandName() == "CancelInsert") {
                Page_BlockSubmit = false;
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

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 13) || (args.get_keyCode == 10)) {
                args.set_cancel(true);
            }
        }


        function rcbClaim_OnClientItemsRequesting(sender, args) {
            sender.trackChanges();
            args.get_context()["patient_pty_id"] = $find("<%= rcbMember.ClientID %>").get_value();
            args.get_context()["matchStr"] = sender.get_text();
        }


        function rcbClaim_OnClientSelectedIndexChanged(sender, args) {
            document.getElementById("<%= hfClmHdrID.ClientID%>").value = sender.get_value();
        }

        function rcbClaim_OnClientDropDownClosed(sender, args) {
            if (sender.get_highlightedItem() != null) {
                sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("claimref"));
            }
        }



        function rcbClaim_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
                    if (item != null) {

                    }
                    sender.commitChanges();

                }
                else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Problem in getting Claim Number. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        function rcbClaim_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("claimref"));
                }
            }
        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function ucAttachmentClose() {
            ucAccumulatorsQuery($find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("first_name"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("Gender"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("LastName"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("birth_date"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("marital_status"), $find("<%=rcbMember.ClientID %>").get_selectedItem().get_attributes().getAttribute("fid_ssn"));
            $find("<%= rwAccumulator.ClientID %>").show();
        }
       

    </script>
</telerik:RadScriptBlock>
<table id="tblCust" runat="server">
    <tr>
        <td>
            <telerik:RadComboBox ID="rcbMember" Label="Member" runat="server" MarkFirstMatch="True"
                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" AutoPostBack="true"
                DataTextField="NAME" DataValueField="PTY_ID" DataSourceID="sdsMember" Width="400px"
                LabelCssClass="ComboLabelStyle" HighlightTemplatedItems="true">
            </telerik:RadComboBox>
        </td>
        <td style="padding-left: 20px">
            <telerik:RadComboBox ID="rcbYear" runat="server" Label="Year" LabelCssClass="ComboLabelStyle"
                OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                AutoPostBack="true" Width="100px">
            </telerik:RadComboBox>
        </td>
        <td>
            <telerik:RadButton ID="rbClaims" runat="server" Text="Claims" AutoPostBack="false">
            </telerik:RadButton>
            <telerik:RadTextBox ID="rtbOthCvg" runat="server" Visible="false" Text="OTH CVG"
                Width="65px" ReadOnly="true" BackColor="LightPink" onkeydown="PreventBackSpaceTemp(this, event);">
            </telerik:RadTextBox>
        </td>
    </tr>
</table>
<table id="tblCustomer" runat="server" width="100%" style="table-layout: fixed;">
    <tr>
        <td>
            <telerik:RadGrid ID="rgCustServiceCalls" runat="server" CellSpacing="0" DataSourceID="edsCustomerService"
                GridLines="None" AutoGenerateColumns="False" Width="100%" AllowAutomaticInserts="True"
                AllowAutomaticUpdates="True" AllowAutomaticDeletes="true">
                <ValidationSettings ValidationGroup="vgCustService" />
                <ClientSettings EnablePostBackOnRowClick="true">
                    <Scrolling AllowScroll="true" FrozenColumnsCount="2" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgCustServiceCalls_OnGridCreated" OnCommand="rgCustServiceCalls_OnCommand" />
                    <Selecting AllowRowSelect="true" />
                </ClientSettings>
                <MasterTableView DataKeyNames="CST_CALL_ID,CS_ORG_USR_ID,CALL_TIME,CLM_HDR_ID" DataSourceID="edsCustomerService"
                    ClientDataKeyNames="CST_CALL_ID" CommandItemDisplay="Top" EditMode="InPlace">
                    <RowIndicatorColumn Visible="False">
                    </RowIndicatorColumn>
                    <ExpandCollapseColumn Created="True">
                    </ExpandCollapseColumn>
                    <CommandItemSettings AddNewRecordText="Add Customer Service Call" RefreshText="" />
                    <Columns>
                        <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter CustEditColumn column"
                            InsertText="Save" UpdateText="Update" UniqueName="CustEditColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridEditCommandColumn>
                        <telerik:GridTemplateColumn DataField="CST_CALL_TYP_ID" DataType="System.Int32" FilterControlAltText="Filter CST_CALL_TYP_ID column"
                            HeaderText="Call Type" SortExpression="CST_CALL_TYP_ID" UniqueName="CST_CALL_TYP_ID">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbCalltype" runat="server" DataSourceID="edsCustServiceCallTyps"
                                    OnClientKeyPressing="OnClientKeyPressing" TabIndex="11" DataTextField="CST_CALL_TYP_CODE"
                                    DataValueField="CST_CALL_TYP_ID" Filter="StartsWith" SelectedValue='<%# Bind("CST_CALL_TYP_ID") %>'
                                    EmptyMessage="Select" Height="200px" Width="80%" HighlightTemplatedItems="true"
                                    MarkFirstMatch="true" DropDownWidth="840px" DropDownAutoWidth="Disabled" OnClientSelectedIndexChanged="rcbCalltype_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="100%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td style="width: 15%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblhdrType" Width="100%" runat="server" Text="Type"></asp:Label>
                                                </td>
                                                <td style="width: 48%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblHdrDesc" Width="100%" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblHdrResolve" Width="100%" runat="server" Text="Resolve?"></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblHdrOutCorres" Width="100%" runat="server" Text="Out Corres?"></asp:Label>
                                                </td>
                                                <td style="width: 28%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblHdrUserName" Width="100%" runat="server" Text="User Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td style="width: 15%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblType" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("CST_CALL_TYP_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 48%" align="left">
                                                    <asp:Label ID="lblDesc" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblResolve" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("NEEDS_RESOLUTION_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblOutCorres" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("NEEDS_OUT_CORR_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="width: 28%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblUserName" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvCallType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvCallType" runat="server" Display="Dynamic" ControlToValidate="rcbCalltype"
                                    ErrorMessage="Please select Call Type" ForeColor="Red" ValidationGroup="vgCustService"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbCalltype" runat="server" DataSourceID="edsCustServiceCallTyps"
                                    TabIndex="1" DataTextField="CST_CALL_TYP_CODE" DataValueField="CST_CALL_TYP_ID"
                                    Filter="StartsWith" SelectedValue='<%# Bind("CST_CALL_TYP_ID") %>' EmptyMessage="Select"
                                    Height="200px" Width="80%" HighlightTemplatedItems="true" MarkFirstMatch="true"
                                    DropDownWidth="840px" DropDownAutoWidth="Disabled" OnClientSelectedIndexChanged="rcbCalltype_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="100%" style="table-layout: fixed; white-space: nowrap">
                                            <tr>
                                                <td style="width: 15%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblhdrType" Width="100%" runat="server" Text="Type"></asp:Label>
                                                </td>
                                                <td style="width: 48%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblHdrDesc" Width="100%" runat="server" Text="Description"></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblHdrResolve" Width="100%" runat="server" Text="Resolve?"></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblHdrOutCorres" Width="100%" runat="server" Text="Out Corres?"></asp:Label>
                                                </td>
                                                <td style="width: 28%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblHdrUserName" Width="100%" runat="server" Text="User Name"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="100%" style="table-layout: fixed;">
                                            <tr>
                                                <td style="width: 15%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblType" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("CST_CALL_TYP_CODE") %>'></asp:Label>
                                                </td>
                                                <td style="width: 48%" align="left">
                                                    <asp:Label ID="lblDesc" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblResolve" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("NEEDS_RESOLUTION_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="width: 18%; white-space: nowrap" align="center">
                                                    <asp:Label ID="lblOutCorres" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("NEEDS_OUT_CORR_FLAG") %>'></asp:Label>
                                                </td>
                                                <td style="width: 28%; white-space: nowrap" align="left">
                                                    <asp:Label ID="lblUserName" runat="server" Width="100%" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblCustCallTypes" runat="server" SkinID="NoBold" Text='<%# Eval("CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE") %>'></asp:Label>
                                <asp:Label ID="lblrfvCallType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCustCallType" runat="server" SkinID="NoBold" Text='<%# Eval("CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CALLED_BY" FilterControlAltText="Filter CALLED_BY column"
                            HeaderText="Called By" SortExpression="CALLED_BY" UniqueName="CALLED_BY">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbCalledBy" runat="server" Style="text-transform: uppercase"
                                    MaxLength="30" Resize="None" Text='<%# Bind("CALLED_BY") %>' Width="100%" TabIndex="12">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblCall" runat="server" SkinID="NoBold" Text='<%# Eval("CALLED_BY") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCalledBy" runat="server" SkinID="NoBold" Text='<%# Eval("CALLED_BY") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PROVIDER_NAME" FilterControlAltText="Filter PROVIDER_NAME column"
                            HeaderText="Provider" SortExpression="PROVIDER_NAME" UniqueName="PROVIDER_NAME">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbProviderName" runat="server" Style="text-transform: uppercase"
                                    MaxLength="40" Text='<%# Bind("PROVIDER_NAME") %>' Width="100%" TabIndex="13">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblProVider" runat="server" SkinID="NoBold" Text='<%# Eval("PROVIDER_NAME") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblProviderName" runat="server" SkinID="NoBold" Text='<%# Eval("PROVIDER_NAME") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO" FilterControlAltText="Filter CONTACT_INFO column"
                            HeaderText="Contact Info" SortExpression="CONTACT_INFO" UniqueName="CONTACT_INFO">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbContactInfo" runat="server" Style="text-transform: uppercase"
                                    MaxLength="255" Text='<%# Bind("CONTACT_INFO") %>' Width="100%" TabIndex="14">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblContact" runat="server" SkinID="NoBold" Text='<%# Eval("CONTACT_INFO") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblContactInfo" runat="server" SkinID="NoBold" Text='<%# Eval("CONTACT_INFO") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="140px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="140px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="Filter TemplateColumn2 column"
                            HeaderText="" UniqueName="TemplateColumn2">
                            <ItemTemplate>
                                <telerik:RadButton ID="rtbMore" runat="server" Text="More..." AutoPostBack="false"
                                    OnClientClicked="rbMore_OnClientClicked">
                                </telerik:RadButton>
                            </ItemTemplate>
                            <InsertItemTemplate>
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CALL_TIME" DataType="System.DateTime" FilterControlAltText="Filter CALL_TIME column"
                            HeaderText="Call Time" SortExpression="CALL_TIME" UniqueName="CALL_TIME">
                            <EditItemTemplate>
                                <asp:Label ID="lblCallTime" runat="server" SkinID="NoBold" Text='<%# Bind("CALL_TIME", "{0:MM-dd-yyyy hh:mm:ss tt}") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblCallTime" runat="server" SkinID="NoBold" Text='<%# Eval("CALL_TIME") %>'></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblCallTime" runat="server" SkinID="NoBold" Text='<%# Eval("CALL_TIME", "{0:MM-dd-yyyy hh:mm:ss tt}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="150px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="150px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CLM_HDR_ID" DataType="System.Int32" FilterControlAltText="Filter CLM_HDR_ID column"
                            HeaderText="Claim" SortExpression="CLM_HDR_ID" UniqueName="CLM_HDR_ID">
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbClaim" runat="server" Width="90%" MarkFirstMatch="true"
                                    OnClientDropDownClosed="rcbClaim_OnClientDropDownClosed" OnClientKeyPressing="rcbClaim_OnClientKeyPressing"
                                    Filter="StartsWith" EmptyMessage="Select" EnableLoadOnDemand="true" TabIndex="15"
                                    OnClientItemsRequested="rcbClaim_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbClaim_OnClientSelectedIndexChanged"
                                    OnClientItemsRequesting="rcbClaim_OnClientItemsRequesting">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblClaim" runat="server" Text="Claim Ref">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                      
                                                                             <td align="left" >
                                                                                   #= Attributes.claimref #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetClaimRefs">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </InsertItemTemplate>
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbClaim" runat="server" Width="90%" MarkFirstMatch="true"
                                    OnClientDropDownClosed="rcbClaim_OnClientDropDownClosed" Text='<%# Eval("CLAIM_HDRS.CLAIM_REF") %>'
                                    Filter="StartsWith" EmptyMessage="Select" EnableLoadOnDemand="true" TabIndex="15"
                                    OnClientKeyPressing="rcbClaim_OnClientKeyPressing" OnClientItemsRequested="rcbClaim_OnClientItemsRequested"
                                    OnClientSelectedIndexChanged="rcbClaim_OnClientSelectedIndexChanged" OnClientItemsRequesting="rcbClaim_OnClientItemsRequesting">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblClaim" runat="server" Text="Claim Ref">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                      
                                                                             <td align="left" >
                                                                                   #= Attributes.claimref #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetClaimRefs">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblClaims" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIM_HDRS.CLAIM_REF") %>'></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblClaim" runat="server" SkinID="NoBold" Text='<%# Eval("CLAIM_HDRS.CLAIM_REF") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="170px" />
                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Wrap="false" Width="170px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CST_SOURCE" FilterControlAltText="Filter CST_SOURCE column"
                            HeaderText="Source" SortExpression="CST_SOURCE" UniqueName="CST_SOURCE">
                            <EditItemTemplate>
                                <asp:Label ID="lblSource" runat="server" SkinID="NoBold" Text='<%# Eval("CST_SOURCE") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbSource" runat="server" SelectedValue='<%# Bind("CST_SOURCE") %>'
                                    Width="80%" TabIndex="16" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="PHONE" Value="PHONE" />
                                        <telerik:RadComboBoxItem runat="server" Text="MAIL" Value="MAIL" />
                                        <telerik:RadComboBoxItem runat="server" Text="FAX" Value="FAX" />
                                        <telerik:RadComboBoxItem runat="server" Text="EMAIL" Value="EMAIL" />
                                        <telerik:RadComboBoxItem runat="server" Text="OTHER" Value="OTHER" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblSource" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvSource" runat="server" ControlToValidate="rcbSource"
                                    ErrorMessage="Please select Source" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCustService"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblSource" runat="server" SkinID="NoBold" Text='<%# Eval("CST_SOURCE") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CST_STATUS" FilterControlAltText="Filter CST_STATUS column"
                            HeaderText="Status" SortExpression="CST_STATUS" UniqueName="CST_STATUS">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbStatus" runat="server" SelectedValue='<%# Bind("CST_STATUS") %>'
                                    Enabled="false" Width="80%" TabIndex="17">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="INITIATED" Value="INITIATED" />
                                        <telerik:RadComboBoxItem runat="server" Text="RESOLVED" Value="RESOLVED" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfvStatus" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvStatus" runat="server" Display="Dynamic" ControlToValidate="rcbStatus"
                                    ErrorMessage="Please select Status" ForeColor="Red" ValidationGroup="vgCustService"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblstatus" runat="server" SkinID="NoBold" Text='<%# Eval("CST_STATUS") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="130px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="130px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="Filter TemplateColumn3 column"
                            UniqueName="TemplateColumn3">
                            <ItemTemplate>
                                <asp:ImageButton ID="imgHistory" runat="server" OnClientClick="return imgHistory_OnClientClick(this);"
                                    ImageUrl="../Picture/History.jpg" ToolTip="History" Width="18px" Height="18px" />
                            </ItemTemplate>
                            <InsertItemTemplate>
                            </InsertItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="Filter CS_ORG_USR_ID column" HeaderText="CS Rep"
                            SortExpression="CS_ORG_USR_ID" DataField="CS_ORG_USR_ID" UniqueName="CS_ORG_USR_ID"
                            DataType="System.Int32">
                            <ItemTemplate>
                                <asp:Label ID="lblCsRep" runat="server" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'></asp:Label>
                            </ItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblCsRep" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn FilterControlAltText="Filter RESOLV_ORG_USR_ID column"
                            HeaderText="Resolver" UniqueName="RESOLV_ORG_USR_ID" DataType="System.Int32"
                            SortExpression="RESOLV_ORG_USR_ID" DataField="RESOLV_ORG_USR_ID">
                            <ItemTemplate>
                                <asp:Label ID="lblResolver" runat="server" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS1.USERNAME") %>'></asp:Label>
                            </ItemTemplate>
                            <EditItemTemplate>
                                <asp:Label ID="lblReslve" runat="server" SkinID="NoBold" Text='<%# Eval("ORGANIZATION_USERS1.USERNAME") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblReslve" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="RESOLVED_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter RESOLVED_DATE column" HeaderText="Res. Date" SortExpression="RESOLVED_DATE"
                            UniqueName="RESOLVED_DATE">
                            <EditItemTemplate>
                                <asp:Label ID="lblResDate" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblResDate" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVED_DATE") %>'></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblResDate" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVED_DATE", "{0:MM-dd-yyyy}") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="RESOLVER_COMMENT" FilterControlAltText="Filter RESOLVER_COMMENT column"
                            HeaderText="Resolver Comment" SortExpression="RESOLVER_COMMENT" UniqueName="RESOLVER_COMMENT">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbResComment" runat="server" Style="text-transform: uppercase"
                                    MaxLength="4000" Text='<%# Bind("RESOLVER_COMMENT") %>' Width="90%" TabIndex="8">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblResolvecmt" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVER_COMMENT") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblResComment" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVER_COMMENT") %>'></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblResComment" runat="server" SkinID="NoBold" Text='<%# Eval("RESOLVER_COMMENT") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                Width="250px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="250px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" ConfirmTextFields="CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE"
                            FilterControlAltText="Filter column column" ConfirmTextFormatString="Are you sure want to delete the Call Type - {0}?"
                            UniqueName="CustDeletecolumn" Visible="true" CommandName="Delete">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
</table>
<table id="tblRepCom" runat="server" width="100%">
    <tr>
        <td>
            <asp:DataList ID="dlCustService" runat="server" DataKeyField="CST_CALL_ID" DataSourceID="edsCustService">
                <EditItemTemplate>
                    <asp:Label ID="lblRepComment" runat="server" Text="Comment"></asp:Label>
                    <br />
                    <telerik:RadTextBox ID="rtbRepComment" runat="server" MaxLength="4000" Width="500%"
                        TabIndex="18" Resize="Horizontal" Style="text-transform: uppercase" TextMode="MultiLine"
                        Text='<%# Bind("CS_REP_COMMENT") %>' BorderColor="Black" Height="70px" onkeydown="PreventBackSpaceTemp(this, event);"
                        ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </EditItemTemplate>
                <ItemTemplate>
                    <asp:Label ID="lblRepComment" runat="server" Text="Comment"></asp:Label>
                    <br />
                    <telerik:RadTextBox ID="rtbRepComment" runat="server" MaxLength="4000" Width="500%"
                        TabIndex="18" onkeydown="PreventBackSpaceTemp(this, event);" Resize="Horizontal"
                        ReadOnly="true" TextMode="MultiLine" Text='<%# Bind("CS_REP_COMMENT") %>' BorderColor="Black"
                        Style="text-transform: uppercase" Height="70px" ClientEvents-OnKeyPress="RestrictEnterKey">
                    </telerik:RadTextBox>
                </ItemTemplate>
            </asp:DataList>
        </td>
    </tr>
</table>
<asp:EntityDataSource ID="edsCustService" runat="server" ConnectionString="name=CustServiceEntities"
    DefaultContainerName="CustServiceEntities" EnableFlattening="False" EntitySetName="CUSTOMER_SERVICE_CALLS"
    Select="it.[CST_CALL_ID], it.[CS_REP_COMMENT]" Where="it.CST_CALL_ID=@CST_CALL_ID">
    <WhereParameters>
        <asp:ControlParameter ControlID="rgCustServiceCalls" Name="CST_CALL_ID" DbType="Int32"
            PropertyName="SelectedValue" />
    </WhereParameters>
</asp:EntityDataSource>
<asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
    SelectCommand="SELECT
              '' cst_call_id
            , '' cs_rep_comment
           FROM 
              dual"></asp:SqlDataSource>
<table id="tblAccumSum" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td valign="top" style="width: 50%">
            <asp:Label ID="lblHdrs" runat="server" Text="Accumulators"></asp:Label>
            <telerik:RadGrid ID="rgAccumSummary" runat="server" Width="100%" DataSourceID="sdsAccumulator">
                <ClientSettings>
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="1" />
                    <ClientEvents OnGridCreated="rgAccumSummary_OnGridCreated" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" DataSourceID="sdsAccumulator">
                    <NoRecordsTemplate>
                        No records to display
                    </NoRecordsTemplate>
                    <RowIndicatorColumn Visible="false">
                    </RowIndicatorColumn>
                    <Columns>
                        <telerik:GridBoundColumn DataField="acc_name" FilterControlAltText="Filter ACC_NAME column"
                            HeaderText="Acc Name" ReadOnly="True" SortExpression="ACC_NAME" UniqueName="ACC_NAME">
                            <HeaderStyle Width="190px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="190px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="Limit" FilterControlAltText="Filter LIMIT column"
                            HeaderText="Limit/ Satisfied/ Remaining" ReadOnly="True" SortExpression="LIMIT"
                            UniqueName="LIMIT">
                            <HeaderStyle Width="250px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="plan_type" FilterControlAltText="Filter PLAN_TYPE column"
                            HeaderText="Plan Type" ReadOnly="True" SortExpression="PLAN_TYPE" UniqueName="PLAN_TYPE">
                            <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="acc_year" FilterControlAltText="Filter ACC_YEAR column"
                            HeaderText="Year" ReadOnly="True" SortExpression="ACC_YEAR" UniqueName="ACC_YEAR">
                            <HeaderStyle Width="100px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="acc_type" FilterControlAltText="Filter ACC_TYPE column"
                            HeaderText="Acc type" ReadOnly="True" SortExpression="ACC_TYPE" UniqueName="ACC_TYPE">
                            <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="acc_desc" FilterControlAltText="Filter ACC_DESC column"
                            HeaderText="Acc Description" ReadOnly="True" SortExpression="ACC_DESC" UniqueName="ACC_DESC">
                            <HeaderStyle Width="250px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
        <td>
        </td>
        <td valign="top" style="width: 50%">
            <asp:Label ID="lblHdrPln" runat="server" Text="Plan Docs"></asp:Label>
            <telerik:RadGrid ID="rgPlanDoc" runat="server" DataSourceID="sdsPlanDocs" Width="100%">
                <ClientSettings>
                    <Scrolling AllowScroll="true" FrozenColumnsCount="1" UseStaticHeaders="true" />
                    <ClientEvents OnGridCreated="rgPlanDoc_OnGridCreated" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="false" AllowMultiColumnSorting="true" DataKeyNames="att_id"
                    DataSourceID="sdsPlanDocs">
                    <NoRecordsTemplate>
                        No records to display
                    </NoRecordsTemplate>
                    <RowIndicatorColumn Visible="false">
                    </RowIndicatorColumn>
                    <Columns>
                        <telerik:GridTemplateColumn UniqueName="ViewAttach" HeaderStyle-HorizontalAlign="Center"
                            HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                            HeaderStyle-Width="30px" ItemStyle-HorizontalAlign="center" ItemStyle-VerticalAlign="Top"
                            ItemStyle-Width="30px" ItemStyle-Wrap="false">
                            <ItemTemplate>
                                <asp:ImageButton ID="ibViewAttachment" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                    Width="18px" Height="18px" CommandName="ViewAttach" />
                            </ItemTemplate>
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="pln_num" FilterControlAltText="Filter PLN_NUM column"
                            HeaderText="Plan" ReadOnly="True" SortExpression="PLN_NUM" UniqueName="PLN_NUM">
                            <ItemTemplate>
                                <asp:LinkButton ID="lnkAttach" runat="server" ForeColor="Blue" CommandName="ViewAttach"
                                    Text='<%# Eval("pln_num") %>'></asp:LinkButton>
                            </ItemTemplate>
                            <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridBoundColumn DataField="pln_dates" FilterControlAltText="Filter PLN_DATE column"
                            HeaderText="Period" ReadOnly="True" SortExpression="PLN_DATE" UniqueName="PLN_DATE">
                            <HeaderStyle Width="190px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="190px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter DESCRIPTION column"
                            HeaderText="Description" ReadOnly="True" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                            <HeaderStyle Width="250px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                        <telerik:GridBoundColumn DataField="att_typ_code" FilterControlAltText="Filter ATT_TYP_CODE column"
                            HeaderText="Type" ReadOnly="True" SortExpression="ATT_TYP_CODE" UniqueName="ATT_TYP_CODE">
                            <HeaderStyle Width="150px" HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True"
                                Wrap="false" />
                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                        </telerik:GridBoundColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
        </td>
    </tr>
    <tr align="right">
        <td colspan="3">
            <telerik:RadButton ID="rbAccumulator" runat="server" AutoPostBack="false" Text="Accumulators"
                OnClientClicked="rbAccumulator_OnClick">
            </telerik:RadButton>
        </td>
    </tr>
    <tr align="center">
        <td>
            <asp:EntityDataSource ID="edsCustomerService" runat="server" ConnectionString="name=CustServiceEntities"
                DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="CUSTOMER_SERVICE_CALLS"
                OrderBy="it.CALL_TIME DESC" Include="CUST_SERVICE_CALL_TYPES, ORGANIZATION_USERS, ORGANIZATION_USERS1, CLAIM_HDRS"
                Where="it.PATIENT_PTY_ID=@PATIENT_PTY_ID">
                <WhereParameters>
                    <asp:ControlParameter ControlID="rcbMember" Name="PATIENT_PTY_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                </WhereParameters>
                <InsertParameters>
                    <asp:ControlParameter ControlID="rcbMember" Name="PATIENT_PTY_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                    <asp:Parameter Name="CS_REP_COMMENT" DbType="String" />
                    <asp:Parameter Name="NEEDS_RESOLUTION_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="NEEDS_OUT_CORR_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="CS_TYPE" DbType="String" DefaultValue="MEMBER" />
                    <asp:ControlParameter ControlID="hfClmHdrID" Name="CLM_HDR_ID" DbType="Int32" PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="rcbMember" Name="PATIENT_PTY_ID" DbType="Int32"
                        PropertyName="SelectedValue" />
                    <asp:Parameter Name="CS_REP_COMMENT" DbType="String" />
                    <asp:Parameter Name="NEEDS_RESOLUTION_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="NEEDS_OUT_CORR_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="CS_TYPE" DbType="String" DefaultValue="MEMBER" />
                    <asp:ControlParameter ControlID="hfClmHdrID" Name="CLM_HDR_ID" DbType="Int32" PropertyName="Value" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsMember" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                            cscp.pty_id    
                                        , cscp.dep_id 
                                        , DECODE(cscp.gender, 'M', 'MALE', 'F', 'FEMALE', '')  Gender  
                                        , cscp.first_name  
                                        , TO_CHAR(cscp.birth_date, 'MM-DD-RRRR')    birth_date
                                        , cscp.name LastName
                                        , cscp.marital_status
                                        , cscp.fid_ssn
                                        , CASE                                   
                                                WHEN  cscp.pty_id = :P_PTY_ID THEN 
                                                      'EMPLOYEE'
                                                ELSE
                                                      ( SELECT 
                                                            rt.rel_code 
                                                      FROM
                                                            party_relationships           pr
                                                            JOIN relationship_types rt    ON    ( rt.rel_typ_id = pr.rel_typ_id )
                                                      WHERE
                                                            pr.principal_pty_id = :P_PTY_ID
                                                            AND pr.related_pty_id = cscp.pty_id ) 
                                           END || ' - ' 
                                           || cscp.first_name || ' ' 
                                           || cscp.name || ', '
                                          || TO_CHAR(cscp.birth_date, 'MM-DD-RRRR')
                                          || DECODE(cscp.gender, 'M', ', MALE', 'F', ', FEMALE', '')
                                          || ' (' || cscp.pty_id || ') ' NAME
                                    FROM  
                                          parties cscp
                                    WHERE 
                                         cscp.pty_id IN (
                                    SELECT
                                          p2.pty_id
                                    FROM
                                          parties         p
                                          JOIN parties      p2                        ON ( 1 = 1)
                                          LEFT JOIN party_relationships pr    ON ( p.pty_id = pr.principal_pty_id )
                                    WHERE
                                          p.pty_id = :P_PTY_ID
                                          AND (
                                                p2.pty_id = p.pty_id
                                                OR
                                                p2.pty_id = pr.related_pty_id )
                                    )
                                    ORDER BY
                                           cscp.dep_id 
">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfCustPartyID" Name="P_PTY_ID" PropertyName="Value"
                        DbType="Int32" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:EntityDataSource ID="edsCustServiceCallTyps" runat="server" ConnectionString="name=CustServiceEntities"
                DefaultContainerName="CustServiceEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="CUST_SERVICE_CALL_TYPES"
                Include="ORGANIZATION_USERS" Where="it.cs_type='MEMBER'" OrderBy="it.CST_CALL_TYP_CODE">
                <InsertParameters>
                    <asp:Parameter Name="CS_TYPE" DbType="String" DefaultValue="MEMBER" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="CS_TYPE" DbType="String" DefaultValue="MEMBER" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsAccumulator" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
                                        veas.acc_name
                                        , LTRIM(TO_CHAR(NVL(veas.limit, 0), '$999,999.00')) || '/ ' ||
                                          LTRIM(TO_CHAR(NVL(veas.satisfied, 0), '$999,999.00')) || '/ ' ||
                                          LTRIM(TO_CHAR(NVL(veas.remaining, 0), '$999,999.00')) Limit
                                        , veas.plan_type 
                                        , veas.acc_year
                                        , veas.acc_type
                                        , veas.acc_desc 
                        FROM
                                        vw_ecs_accum_summary           veas
                        WHERE
                                        veas.pty_id = :P_PATIENT_PTY_ID
                                        AND  veas.acc_year = :P_YEAR

">
                <SelectParameters>
                    <asp:ControlParameter ControlID="rcbMember" Name="P_PATIENT_PTY_ID" DbType="Int32"
                        PropertyName="SelectedValue" DefaultValue="0" />
                    <asp:ControlParameter ControlID="rcbYear" Name="P_YEAR" PropertyName="SelectedValue"
                        DbType="Int32" DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsPlanDocs" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT

        att.att_id
      , att.description
      , att.pln_id
      , (SELECT aty.att_typ_code FROM attachment_types aty WHERE aty.att_typ_id = att.att_typ_id) att_typ_code
      , (SELECT pln.pln_num FROM plans pln WHERE pln.pln_id = att.pln_id)                                   pln_num
      , (SELECT 
                  TO_CHAR(pln.effective_date, 'MM-DD-RRRR') || ' TO ' || TO_CHAR(pln.termination_date, 'MM-DD-RRRR') 
            FROM 
                  plans pln 
            WHERE 
                  pln.pln_id = att.pln_id)                                                                              pln_dates
FROM
      attachments att
WHERE       
      att.pln_id IN 
            (
                  SELECT
                        pp.pln_id
                  FROM
                        plan_participants   pp
                        JOIN plans          pln ON (pln.pln_id = pp.pln_id)
                  WHERE
                        pp.pty_id = :P_PATIENT_PTY_ID
                        AND NOT EXISTS
                              (
                                    SELECT
                                         1
                                    FROM
                                          plan_carriers
                                    WHERE
                                          pln_id = pln.pln_id
                              )
                        AND :P_YEAR IN (TO_CHAR(pln.effective_date, 'RRRR') , TO_CHAR(pln.termination_date, 'RRRR'))
            )
ORDER BY
        att.pln_id DESC, att.att_id DESC

">
                <SelectParameters>
                    <asp:ControlParameter ControlID="rcbMember" Name="P_PATIENT_PTY_ID" DbType="Int32"
                        PropertyName="SelectedValue" DefaultValue="0" />
                    <asp:ControlParameter ControlID="rcbYear" Name="P_YEAR" PropertyName="SelectedValue"
                        DbType="Int32" DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
        <td>
            <UC:ucHistory ID="ucHistory" runat="server" />
        </td>
    </tr>
</table>
<div>
    <telerik:RadWindow ID="rwAccumulator" runat="server" Modal="true" VisibleStatusbar="false"
        Title="Accumulator Query" Width="938px" Behaviors="Close, Move" Height="580px">
        <ContentTemplate>
            <table>
                <tr>
                    <td>
                        <UC:ucAccumulatorQuery ID="ucAccumulatorQuery" runat="server" />
                    </td>
                </tr>
            </table>
        </ContentTemplate>
    </telerik:RadWindow>
</div>
