<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucEmpCOBRA.ascx.vb" Inherits="Tools_ucEmpCOBRA" %>
<telerik:RadScriptBlock ID="rsbCobra" runat="server">
    <script type="text/javascript" language="javascript">

        function rgCobraLetters_OnGridCreated(sender, args) {
            if ($find("<%= ralpCobra.ClientID %>") != null) {
                $find("<%= ralpCobra.ClientID %>").hide("<%= rgCobraLetters.ClientID %>");
            }
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;

            if (150 > dataHeight) {
                scrollArea.style.height = dataHeight + 20 + "px";
            }
            else {
                scrollArea.style.height = (150 * 0.67) + "px";
            }
        }

        function rgCobraEventDates_OnGridCreated(sender, args) {
            if ($find("<%= ralpCobra.ClientID %>") != null) {
                $find("<%= ralpCobra.ClientID %>").hide("<%= rgCobraEventDates.ClientID %>");
            }
            var rwCOBRAEvents = $find("<%= rwCOBRAEvents.ClientID %>");
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;


            if (200 > dataHeight) {
                if (dataHeight == 0) {
                    scrollArea.style.height = dataHeight + 40 + "px";
                } else {
                    scrollArea.style.height = dataHeight + 30 + "px";
                }
            }
            else {
                scrollArea.style.height = (200 * 0.67) + "px";

            }

            if (document.getElementById("<%= hfCobraContext.ClientID %>").value == "DEPENDANT") {
                if (rwCOBRAEvents != null) {
                    rwCOBRAEvents.set_height(document.getElementById("<%= tblUcCobra.ClientID %>").clientHeight + 200 + "px");
                }
            }


        }
        function rgCobraLetters_OnCommand(sender, args) {
            $find("<%= ralpCobra.ClientID %>").show("<%= rgCobraLetters.ClientID %>");
            if (args.get_commandName() == "Update") {
                if (!Page_ClientValidate("vgCobraletters")) {
                    $find("<%= ralpCobra.ClientID %>").hide("<%= rgCobraLetters.ClientID %>");
                    args.set_cancel(true);
                }

            }
            else if (args.get_commandName() == "CancelUpdate") {

                Page_BlockSubmit = false;
            }
        }

        function rgCobraEventDates_OnCommand(sender, args) {
            $find("<%= ralpCobra.ClientID %>").show("<%= rgCobraEventDates.ClientID %>");

            if ((args.get_commandName() == "PerformInsert") || (args.get_commandName() == "Update")) {
                if (!Page_ClientValidate("vgCobraEvents")) {
                    $find("<%= ralpCobra.ClientID %>").hide("<%= rgCobraEventDates.ClientID %>");
                    args.set_cancel(true);
                }
            }
            else if ((args.get_commandName() == "CancelInsert") || (args.get_commandName() == "CancelUpdate")) {

                Page_BlockSubmit = false;
            }
        }

        function rcbEventType_OnClientSelectedIndexChanged(sender, eventArgs) {
            var rcbEventType = sender.get_id();
            var senderID = sender.get_element().id;
            var lblCBEventDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
            document.getElementById(sender.get_id().replace("rcbEventType", "lblInsEventDesc")).innerHTML = lblCBEventDesc
        }

        function rgCobraLetters_OnRowClick(sendr, args) {
            document.getElementById("<%= hfCbrOutID.ClientID %>").value = args.get_tableView().get_owner()._clientKeyValues[args.get_itemIndexHierarchical()].CBR_OUT_ID
            document.getElementById("<%= hfCbRdfName.ClientID %>").value = args.get_tableView().get_owner()._clientKeyValues[args.get_itemIndexHierarchical()]["COBRA_LETTER_TYPES.RDF_NAME"]
        }

        function ibViewCobra_OnClientClick(sender, cbr_out_id, rdf_name) {
            document.getElementById("<%= hfCbrOutID.ClientID %>").value = cbr_out_id;
            document.getElementById("<%= hfCbRdfName.ClientID %>").value = rdf_name;
            document.getElementById("<%=rbViewReport.ClientID %>").click();
            return false;

        }

        function rwCOBRAEvents_OnClientShow(sender) {
            var rwCOBRAEvents = $find(sender.get_id());
            var rgCobraLetters = $find("<%= rgCobraLetters.clientID %>");
            var rgCobraEventDates = $find("<%= rgCobraEventDates.clientID %>");

            if (document.getElementById("<%= hfCobraContext.ClientID %>").value == "DEPENDANT") {
                document.getElementById("<%= trCobraLetters.ClientID %>").style.display = 'none';
                rgCobraEventDates_OnGridCreated(rgCobraEventDates, "")
            }
            else {
                rgCobraLetters_OnGridCreated(rgCobraLetters, "");
                rgCobraEventDates_OnGridCreated(rgCobraEventDates, "");
            }

            //            if (document.getElementById("<%= hfCobraContext.ClientID %>").value == "DEPENDANT") {
            //                if (rwCOBRAEvents != null) {
            //                    rwCOBRAEvents.set_height(200 + "px");
            //                }
            //            }

        }

        function BindCobraPayments() {
            var CobraPayments = $find("<%= rgCobraPayments.ClientID %>").get_masterTableView();
            var CobraGrid = $find("<%= rgCobraPayments.ClientID %>")
            var PartyID = document.getElementById("<%= hfCobraPtyID.clientID%>").value;
            var GrpID = document.getElementById("<%= hfCobraGrpID.clientID%>").value
            var totBill = $find("<%= rtbTotBillAmount.ClientID %>")
            var TotRec = $find("<%= rtbTotRecAmt.ClientID %>")
            var TotalRow
            wsBackStage.GetCobraPayments(CobraPayments.get_sortExpressions().toString(), PartyID, GrpID, GetCobraPaymentsSuccess, GetCobraPaymentsFailure);
            function GetCobraPaymentsSuccess(CobraPaymentList) {
                if (CobraPaymentList.length > 0) {
                    if (CobraPaymentList[0].ErrMsg == "SUCCESS") {
                        CobraPayments.set_virtualItemCount(CobraPaymentList[0].RowCount);
                        CobraPayments.set_dataSource(CobraPaymentList);
                        CobraPayments.dataBind();
                        TotalRow = ((CobraPaymentList[0].RowCount) - 1)
                        totBill.set_value(CobraPaymentList[TotalRow].TotBillAmount)
                        TotRec.set_value(CobraPaymentList[TotalRow].TotReceivedAmt)
                        $find("<%= rwPaymentHistory.ClientID %>").show()
                        rgCobraPayments_OnGridCreated(CobraGrid, "");

                    }
                    else {
                        alert(CobraPaymentList[0].ErrMsg);
                    }
                }
                else {
                    CobraEmptyGrid();
                }
                return false;
            }
            function GetCobraPaymentsFailure(result) {

                alert("Problem in getting Cobra Payments list. Please contact administrator.");
            }

        }

        function CobraEmptyGrid() {
            $find("<%= rgCobraPayments.ClientID %>").get_masterTableView().set_dataSource(new Array());
            $find("<%= rgCobraPayments.ClientID %>").get_masterTableView().dataBind();
            $find("<%= rwPaymentHistory.ClientID %>").show()
        }

        function rgCobraPayments_OnGridCreated(sender, args) {

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;
            if (240 > dataHeight) {
                scrollArea.style.height = dataHeight + 20 + "px";
            }
            else {
                scrollArea.style.height = "250px";

            }
        }


        function returnbtnCoraGrid_OnClientClick(sender) {

        }

        function rbPaymentHistroy_OnClientClicked(sender) {
            BindCobraPayments();

        }
        function RestrictEnterKey(sender, args) {

            if ((args.get_keyCode() == 13) || (args.get_keyCode() == 10)) {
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

        function rwCOBRAEvents_OnClientClose(sender, args) {
            document.getElementById("<%= hfCobraGrpInsID.ClientID %>").value = "";
            document.getElementById("<%= hfCobraGrpID.ClientID %>").value = "";
            document.getElementById("<%= hfCobraPlnPrtId.ClientID %>").value = "";
            document.getElementById("<%= hfCobraPtyID.ClientID %>").value = "";
        }

        function rbCobarPrint_OnClientClicked(sender, args) {
            document.getElementById("<%=rdPaymentPrint.ClientID %>").click();
        }

        function rwPaymentHistory_OnClientShow(sender, args) {

            var rgCobraPayments = $find("<%= rgCobraPayments.ClientID %>");
            rgCobraPayments_OnGridCreated(rgCobraPayments, '');
        }
        function rcbEventType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
        function rcbCobraEnrollTermEvents_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
    </script>
</telerik:RadScriptBlock>
<div id="divCobra" runat="server">
    <table id="tblCobraRcd" runat="server" cellpadding="0" cellspacing="0" width="100%"
        style="table-layout: fixed">
        <tr>
            <td>
                <table id="tblUcCobra" runat="server" cellpadding="0" cellspacing="0" width="100%"
                    style="table-layout: fixed">
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfCobraGrpInsID" runat="server" />
                            <asp:HiddenField ID="hfCobraGrpID" runat="server" />
                            <asp:HiddenField ID="hfCobraPlnPrtId" runat="server" />
                            <asp:HiddenField ID="hfCobraPtyID" runat="server" />
                            <asp:HiddenField ID="hfCbrOutID" runat="server" />
                            <asp:HiddenField ID="hfCbRdfName" runat="server" />
                            <asp:HiddenField ID="hfCobraContext" runat="server" />
                            <asp:Button ID="btnCoraGrid" runat="server" Style="display: none" />
                            <telerik:RadWindow ID="rwCOBRAEvents" runat="server" Title="COBRA Events" Width="810px"
                                Modal="true" Height="400px" Behaviors="Move,close,Resize" VisibleStatusbar="false"
                                OnClientShow="rwCOBRAEvents_OnClientShow" OnClientClose="rwCOBRAEvents_OnClientClose">
                                <ContentTemplate>
                                    <asp:UpdatePanel ID="upCobra" runat="server" UpdateMode="Conditional">
                                        <ContentTemplate>
                                            <table id="tblCOBRA" runat="server" width="790px" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCobraEventDates" runat="server" DataSourceID="edsCobraTypes"
                                                            AllowAutomaticDeletes="true" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                                                            Width="770px">
                                                            <ValidationSettings ValidationGroup="vgCobraEvents" />
                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                <Selecting AllowRowSelect="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnCommand="rgCobraEventDates_OnCommand" OnGridCreated="rgCobraEventDates_OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CBR_EVT_DT_ID"
                                                                DataSourceID="edsCobraTypes" EditMode="InPlace">
                                                                <CommandItemSettings AddNewRecordText="Add COBRA Event Dates" />
                                                                <Columns>
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                        UniqueName="EditColumn">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="CBR_EVT_DT_ID" DataType="System.Int32" FilterControlAltText="Filter CBR_EVT_DT_ID column"
                                                                        HeaderText="Type" SortExpression="CBR_EVT_DT_ID" UniqueName="CBR_EVT_DT_ID">
                                                                        <InsertItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbEventType" runat="server" DataSourceID="edsCobraEventTypes"
                                                                                DataTextField="CBR_EVT_DT_CODE" DataValueField="CBR_EVT_DT_TYP_ID" Width="110px"
                                                                                TabIndex="11" HighlightTemplatedItems="true" AllowCustomText="true" MarkFirstMatch="true"
                                                                                DropDownWidth="310px" Filter="StartsWith" OnClientKeyPressing="rcbEventType_OnClientKeyPressing"
                                                                                SelectedValue='<%# Bind("CBR_EVT_DT_TYP_ID") %>' Height="100px" OnClientSelectedIndexChanged="rcbEventType_OnClientSelectedIndexChanged">
                                                                                <HeaderTemplate>
                                                                                    <table width="300px">
                                                                                        <tr>
                                                                                            <td align="left" width="100px">
                                                                                                <asp:Label ID="lblEventHdr" runat="server" Text="Event Code"></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" width="200px">
                                                                                                <asp:Label ID="lblEventDesctHdr" runat="server" Text="Description"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </HeaderTemplate>
                                                                                <ItemTemplate>
                                                                                    <table width="300px">
                                                                                        <tr>
                                                                                            <td align="left" width="100px">
                                                                                                <asp:Label ID="lblCBEventCode" runat="server" Text='<%# Eval("CBR_EVT_DT_CODE") %>'
                                                                                                    SkinID="NoBold"></asp:Label>
                                                                                            </td>
                                                                                            <td align="left" width="200px">
                                                                                                <asp:Label ID="lblCBEventDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </ItemTemplate>
                                                                            </telerik:RadComboBox>
                                                                            <asp:Label ID="lblEventReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvEventType" runat="server" ControlToValidate="rcbEventType"
                                                                                ErrorMessage="Please select Event" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCobraEvents"></asp:RequiredFieldValidator>
                                                                        </InsertItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEditEvent" runat="server" Text='<%# Eval("COBRA_EVENT_DATE_TYPES.CBR_EVT_DT_CODE") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblEvent" runat="server" Text='<%# Eval("COBRA_EVENT_DATE_TYPES.CBR_EVT_DT_CODE") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False"
                                                                            Font-Bold="true" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn FilterControlAltText="Filter DESCRIPTION column" HeaderText="Description"
                                                                        SortExpression="DESCRIPTION" UniqueName="DESCRIPTION">
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEditEventDesc" runat="server" Text='<%# Eval("COBRA_EVENT_DATE_TYPES.DESCRIPTION") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </EditItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblInsEventDesc" runat="server" SkinID="NoBold"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblEventDesc" runat="server" Text='<%# Eval("COBRA_EVENT_DATE_TYPES.DESCRIPTION") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="False"
                                                                            Font-Bold="true" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="EVENT_DATE" DataType="System.DateTime" FilterControlAltText="Filter EVENT_DATE column"
                                                                        HeaderText="Event Date" SortExpression="EVENT_DATE" UniqueName="EVENT_DATE">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadDatePicker ID="rdpEventDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                                                DbSelectedDate='<%# Bind("EVENT_DATE")%>' Width="110px">
                                                                                <DateInput ID="diEventDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                                                                    TabIndex="12">
                                                                                </DateInput>
                                                                            </telerik:RadDatePicker>
                                                                            <asp:Label ID="lblEvenDateReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                            <br />
                                                                            <asp:RequiredFieldValidator ID="rfvEventDate" runat="server" ControlToValidate="rdpEventDate"
                                                                                ErrorMessage="Please enter Event Date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCobraEvents"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblEventDate" runat="server" Text='<%# Eval("EVENT_DATE","{0:MM-dd-yyyy}") %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False"
                                                                            Font-Bold="true" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="ACTIVE_FLAG" FilterControlAltText="Filter ACTIVE_FLAG column"
                                                                        HeaderText="Active?" SortExpression="ACTIVE_FLAG" UniqueName="ACTIVE_FLAG">
                                                                        <EditItemTemplate>
                                                                            <asp:CheckBox ID="cbActive" runat="server" TabIndex="13" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>' />
                                                                        </EditItemTemplate>
                                                                        <InsertItemTemplate>
                                                                            <asp:CheckBox ID="cbActive" runat="server" Checked="true" TabIndex="13" />
                                                                        </InsertItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:CheckBox ID="cbActive" runat="server" Checked='<%# IIF(Eval("ACTIVE_FLAG")="Y","True","False") %>'
                                                                                Enabled="false" />
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="False"
                                                                            Font-Bold="true" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="False" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                        UniqueName="DeleteCommandColumn" ConfirmTextFormatString="Are you sure want to delete the Cobra Event - {0}?"
                                                                        ConfirmTextFields="COBRA_EVENT_DATE_TYPES.CBR_EVT_DT_CODE">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" Wrap="False" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                                <EditFormSettings>
                                                                    <EditColumn FilterControlAltText="Filter EditCommandColumn1 column" UniqueName="EditCommandColumn1">
                                                                    </EditColumn>
                                                                </EditFormSettings>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:EntityDataSource ID="edsCobraTypes" runat="server" ConnectionString="name=EnrollFlexEntities"
                                                            DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                                                            EnableInsert="True" EnableUpdate="True" EntitySetName="COBRA_EVENT_DATES" Include="COBRA_EVENT_DATE_TYPES"
                                                            Where="it.PTY_ID=@PTY_ID">
                                                            <WhereParameters>
                                                                <asp:ControlParameter ControlID="hfCobraPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                                            </WhereParameters>
                                                            <InsertParameters>
                                                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                                                                <asp:ControlParameter ControlID="hfCobraPtyID" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                                                            </InsertParameters>
                                                            <UpdateParameters>
                                                                <asp:Parameter Name="ACTIVE_FLAG" DbType="String" />
                                                            </UpdateParameters>
                                                        </asp:EntityDataSource>
                                                        <asp:EntityDataSource ID="edsCobraEventTypes" runat="server" ConnectionString="name=EnrollFlexEntities"
                                                            DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                                                            EnableInsert="True" EnableUpdate="True" EntitySetName="COBRA_EVENT_DATE_TYPES">
                                                        </asp:EntityDataSource>
                                                    </td>
                                                </tr>
                                                <tr id="trCobraLetters" runat="server" style="display: inline">
                                                    <td>
                                                        <table width="770px">
                                                            <tr>
                                                                <td>
                                                                    <telerik:RadGrid ID="rgCobraLetters" runat="server" DataSourceID="edsCobra" AllowAutomaticUpdates="True"
                                                                        AllowAutomaticDeletes="True" Width="770px">
                                                                        <ValidationSettings ValidationGroup="vgCobraletters" />
                                                                        <ClientSettings>
                                                                            <Selecting AllowRowSelect="true" />
                                                                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                                                            <ClientEvents OnCommand=" rgCobraLetters_OnCommand" OnGridCreated="rgCobraLetters_OnGridCreated"
                                                                                OnRowClick="rgCobraLetters_OnRowClick" />
                                                                        </ClientSettings>
                                                                        <MasterTableView DataSourceID="edsCobra" AutoGenerateColumns="False" DataKeyNames="CBR_OUT_ID,RECIPIENT_PTY_ID"
                                                                            EditMode="InPlace" ClientDataKeyNames="CBR_OUT_ID">
                                                                            <Columns>
                                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                                    UniqueName="editCobraColumn">
                                                                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="False" />
                                                                                </telerik:GridEditCommandColumn>
                                                                                <telerik:GridTemplateColumn UniqueName="ViewCobra" HeaderStyle-HorizontalAlign="Center"
                                                                                    HeaderStyle-VerticalAlign="Top" HeaderStyle-Wrap="false" HeaderStyle-Font-Bold="true"
                                                                                    AllowFiltering="false" HeaderStyle-Width="50px" ItemStyle-HorizontalAlign="center"
                                                                                    ItemStyle-VerticalAlign="Top" ItemStyle-Width="50px" ItemStyle-Wrap="false">
                                                                                    <ItemTemplate>
                                                                                        <asp:ImageButton ID="ibViewCobra" runat="server" ToolTip="View" ImageUrl="~/Picture/ViewIcon.png"
                                                                                            Width="18px" Height="18px" />
                                                                                    </ItemTemplate>
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="RECIPIENT_PTY_ID" DataType="System.Int32"
                                                                                    FilterControlAltText="Filter RECIPIENT_PTY_ID column" HeaderText="Recipient"
                                                                                    SortExpression="RECIPIENT_PTY_ID" UniqueName="RECIPIENT_PTY_ID">
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblReceipentName" runat="server" SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                                                        Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="False" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="ENR_TRM_EVT_ID" DataType="System.Int32" FilterControlAltText="Filter ENR_TRM_EVT_ID column"
                                                                                    HeaderText="Event" SortExpression="ENR_TRM_EVT_ID" UniqueName="ENR_TRM_EVT_ID">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadComboBox ID="rcbCobraEnrollTermEvents" runat="server" AppendDataBoundItems="True"
                                                                                            Filter="StartsWith" DataSourceID="edsCobraEnrollEvents" DataTextField="EVENT_CODE"
                                                                                            DataValueField="ENR_TRM_EVT_ID" HighlightTemplatedItems="true" Width="110px"
                                                                                            TabIndex="21" DropDownWidth="380px" MarkFirstMatch="true" OnClientKeyPressing="rcbCobraEnrollTermEvents_OnClientKeyPressing"
                                                                                            AllowCustomText="true">
                                                                                            <HeaderTemplate>
                                                                                                <table width="350px">
                                                                                                    <tr>
                                                                                                        <td align="left" style="width: 100px">
                                                                                                            <asp:Label ID="lblEnentHdr" runat="server" Text="Event Code"></asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 250px">
                                                                                                            <asp:Label ID="lblDescHdr" runat="server" Text="Description"></asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </HeaderTemplate>
                                                                                            <ItemTemplate>
                                                                                                <table width="350px">
                                                                                                    <tr>
                                                                                                        <td align="left" style="width: 100px">
                                                                                                            <asp:Label ID="lblEnent" runat="server" Text='<%# Eval("EVENT_CODE") %>' SkinID="NoBold"></asp:Label>
                                                                                                        </td>
                                                                                                        <td align="left" style="width: 250px">
                                                                                                            <asp:Label ID="lblDesc" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                                                                                        </td>
                                                                                                    </tr>
                                                                                                </table>
                                                                                            </ItemTemplate>
                                                                                        </telerik:RadComboBox>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblEventCode" runat="server" SkinID="NoBold" Text='<%# Eval("ENROLL_TERM_EVENTS.EVENT_CODE") %>'></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                                                        Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="140px" Wrap="False" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="CBR_LET_ID" DataType="System.Int32" FilterControlAltText="Filter CBR_LET_ID column"
                                                                                    HeaderText="Letter" SortExpression="CBR_LET_ID" UniqueName="CBR_LET_ID">
                                                                                    <EditItemTemplate>
                                                                                        <asp:Label ID="lblEditLetter" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.COBRA_LETTER_TYPES.CBR_LET_CODE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblLetter" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.COBRA_LETTER_TYPES.CBR_LET_CODE") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                                        Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="False" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="SCHEDULED_DATE" DataType="System.DateTime"
                                                                                    FilterControlAltText="Filter SCHEDULED_DATE column" HeaderText="Schedule Date"
                                                                                    SortExpression="SCHEDULED_DATE" UniqueName="SCHEDULED_DATE">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadDatePicker ID="rdpScheduleDate" runat="server" Width="100px" MaxDate="01-01-3000"
                                                                                            MinDate="01-01-1800" DbSelectedDate='<%# Bind("SCHEDULED_DATE")%>'>
                                                                                            <DateInput ID="diScheduleDate" runat="server" DisplayDateFormat="MM-dd-yyyy" DateFormat="MM-dd-yyyy"
                                                                                                TabIndex="22">
                                                                                            </DateInput>
                                                                                        </telerik:RadDatePicker>
                                                                                        <asp:Label ID="lblScheduleDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                                        <br />
                                                                                        <asp:RequiredFieldValidator ID="rfvScheduleDate" runat="server" ControlToValidate="rdpScheduleDate"
                                                                                            ErrorMessage="Please Enter Schedule Date" Display="Dynamic" ForeColor="Red" ValidationGroup="vgCobraletters"></asp:RequiredFieldValidator>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblScheduldate" runat="server" Text='<%# Eval("SCHEDULED_DATE","{0:MM-dd-yyyy}") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="155px"
                                                                                        Wrap="False" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="155px" Wrap="False" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="PRINTED_DATE" DataType="System.DateTime" FilterControlAltText="Filter PRINTED_DATE column"
                                                                                    HeaderText="Printed Date" SortExpression="PRINTED_DATE" UniqueName="PRINTED_DATE">
                                                                                    <EditItemTemplate>
                                                                                        <asp:Label ID="lblEditPrintedDate" runat="server" Text='<%# Eval("PRINTED_DATE","{0:MM-dd-yyyy}") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblPrintedDate" runat="server" Text='<%# Eval("PRINTED_DATE","{0:MM-dd-yyyy}") %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="PRINT_STATUS" FilterControlAltText="Filter PRINT_STATUS column"
                                                                                    HeaderText="Print Status" SortExpression="PRINT_STATUS" UniqueName="PRINT_STATUS">
                                                                                    <EditItemTemplate>
                                                                                        <asp:Label ID="lblEditStatus" runat="server" Text='<%# IIF(Eval("PRINT_STATUS")="P","Printed",IIF(Eval("PRINT_STATUS")="S","Scheduled",IIF(Eval("PRINT_STATUS")="I","Incomplete",""))) %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </EditItemTemplate>
                                                                                    <InsertItemTemplate>
                                                                                        <telerik:RadComboBox ID="rcbPrintStatus" runat="server" Width="110px" MarkFirstMatch="true"
                                                                                            TabIndex="23">
                                                                                            <Items>
                                                                                                <telerik:RadComboBoxItem Text="Scheduled" Value="S" />
                                                                                                <telerik:RadComboBoxItem Text="Printed" Value="P" />
                                                                                                <telerik:RadComboBoxItem Text="Incomplete" Value="I" />
                                                                                            </Items>
                                                                                        </telerik:RadComboBox>
                                                                                    </InsertItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblStatus" runat="server" Text='<%# IIF(Eval("PRINT_STATUS")="P","Printed",IIF(Eval("PRINT_STATUS")="S","Scheduled",IIF(Eval("PRINT_STATUS")="I","Incomplete",""))) %>'
                                                                                            SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="ADDRESS_1" FilterControlAltText="Filter ADDRESS_1 column"
                                                                                    HeaderText="Addres 1" SortExpression="ADDRESS_1" UniqueName="ADDRESS_1">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" Text='<%# Bind("ADDRESS_1") %>'
                                                                                            TabIndex="24" Width="95%" MaxLength="60">
                                                                                        </telerik:RadTextBox>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblAddress1" runat="server" Text='<%# Eval("ADDRESS_1") %>' SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="150px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="ADDRESS_2" FilterControlAltText="Filter ADDRESS_2 column"
                                                                                    HeaderText="Address 2" SortExpression="ADDRESS_2" UniqueName="ADDRESS_2">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbAddress2" runat="server" Text='<%# Bind("ADDRESS_2") %>'
                                                                                            TabIndex="25" Width="95%" MaxLength="60">
                                                                                        </telerik:RadTextBox>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblAddress2" runat="server" Text='<%# Eval("ADDRESS_2") %>' SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="140px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="CITY" FilterControlAltText="Filter CITY column"
                                                                                    HeaderText="City" SortExpression="CITY" UniqueName="CITY">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbCity" runat="server" Text='<%# Bind("CITY") %>' Width="95%"
                                                                                            TabIndex="26" MaxLength="30">
                                                                                        </telerik:RadTextBox>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblCity" runat="server" Text='<%# Eval("CITY") %>' SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="STATE" FilterControlAltText="Filter STATE column"
                                                                                    HeaderText="State" SortExpression="STATE" UniqueName="STATE">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbState" runat="server" Text='<%# Bind("STATE") %>' Width="95%"
                                                                                            TabIndex="27" MaxLength="2">
                                                                                        </telerik:RadTextBox>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="100px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                                <telerik:GridTemplateColumn DataField="ZIP" FilterControlAltText="Filter ZIP column"
                                                                                    HeaderText="Zip" SortExpression="ZIP" UniqueName="ZIP">
                                                                                    <EditItemTemplate>
                                                                                        <telerik:RadTextBox ID="rtbZip" runat="server" Text='<%# Bind("ZIP") %>' Width="95%"
                                                                                            TabIndex="28" MaxLength="10">
                                                                                        </telerik:RadTextBox>
                                                                                    </EditItemTemplate>
                                                                                    <ItemTemplate>
                                                                                        <asp:Label ID="lblZip" runat="server" Text='<%# Eval("ZIP") %>' SkinID="NoBold"></asp:Label>
                                                                                    </ItemTemplate>
                                                                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="90px"
                                                                                        Wrap="false" />
                                                                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" Wrap="false" />
                                                                                </telerik:GridTemplateColumn>
                                                                            </Columns>
                                                                        </MasterTableView>
                                                                    </telerik:RadGrid>
                                                                    <asp:EntityDataSource ID="edsCobra" runat="server" ConnectionString="name=EnrollFlexEntities"
                                                                        DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                                                                        EnableInsert="True" EnableUpdate="True" EntitySetName="COBRA_OUTBOUND_LETTERS"
                                                                        Where="it.GRP_INS_ID=@GRP_INS_ID" Include="ENROLL_TERM_EVENTS,ENROLL_TERM_EVENTS.COBRA_LETTER_TYPES,COBRA_LETTER_TYPES">
                                                                        <WhereParameters>
                                                                            <asp:ControlParameter ControlID="hfCobraGrpInsID" Name="GRP_INS_ID" DbType="Int32"
                                                                                PropertyName="Value" />
                                                                        </WhereParameters>
                                                                        <UpdateParameters>
                                                                            <asp:Parameter Name="ENR_TRM_EVT_ID" DbType="Int32" />
                                                                        </UpdateParameters>
                                                                    </asp:EntityDataSource>
                                                                    <asp:EntityDataSource ID="edsCobraEnrollEvents" runat="server" ConnectionString="name=EnrollFlexEntities"
                                                                        DefaultContainerName="EnrollFlexEntities" EnableDelete="True" EnableFlattening="False"
                                                                        EnableInsert="True" EnableUpdate="True" EntitySetName="ENROLL_TERM_EVENTS" Where="it.SHOW_USER_FLAG='Y'">
                                                                    </asp:EntityDataSource>
                                                                </td>
                                                            </tr>
                                                            <tr>
                                                                <td align="right">
                                                                    <telerik:RadButton ID="rbPaymentHistroy" runat="server" Text="Payment History" AutoPostBack="false"
                                                                        OnClientClicked="rbPaymentHistroy_OnClientClicked">
                                                                    </telerik:RadButton>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </ContentTemplate>
                                    </asp:UpdatePanel>
                                    <asp:Button ID="rbViewReport" runat="server" Style="display: none" />
                                    <asp:Button ID="rdPaymentPrint" runat="server" Style="display: none" />
                                </ContentTemplate>
                            </telerik:RadWindow>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</div>
<table>
    <tr>
        <td>
            <telerik:RadWindow ID="rwPaymentHistory" runat="server" Title="Cobra Payment Histroy"
                Behaviors="Close,move,resize" Modal="true" Height="350px" Width="610px" VisibleStatusbar="false"
                OnClientShow="rwPaymentHistory_OnClientShow">
                <ContentTemplate>
                    <table width="580px">
                        <tr>
                            <td colspan="2">
                                <telerik:RadGrid ID="rgCobraPayments" runat="server" Width="580px" GroupPanelPosition="Top"
                                    AllowSorting="true" AllowPaging="false">
                                    <ClientSettings>
                                        <Selecting AllowRowSelect="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="function(){}" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Font-Bold="true" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                        <NoRecordsTemplate>
                                            <center>
                                                No Payments records to display.</center>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="BillDate" FilterControlAltText="Filter Date column"
                                                HeaderText="Date" SortExpression="Date" UniqueName="Date">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BillAmount" FilterControlAltText="Filter Premium column"
                                                HeaderText="Premium" SortExpression="Premium" UniqueName="Premium">
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="BillFlag" FilterControlAltText="Filter BillFlag column"
                                                HeaderText="Bill Flag" SortExpression="BillFlag" UniqueName="BillFlag">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="Received" FilterControlAltText="Filter Received column"
                                                HeaderText="Received" SortExpression="Received" UniqueName="Received">
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="90px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" Font-Bold="true" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="ReceivedFlag" FilterControlAltText="Filter RecivedFlag column"
                                                HeaderText="Received Flag" SortExpression="ReceivedFlag" UniqueName="ReceivedFlag">
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Font-Bold="true"
                                                    Wrap="false" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbCobarPrint" runat="server" Text="Print" AutoPostBack="false"
                                    Width="130px" OnClientClicked="rbCobarPrint_OnClientClicked">
                                </telerik:RadButton>
                                <telerik:RadNumericTextBox ID="rtbTotBillAmount" runat="server" Width="130px" Type="Number"
                                    NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Style="text-align: right">
                                </telerik:RadNumericTextBox>
                            </td>
                            <td align="left">
                                <telerik:RadNumericTextBox ID="rtbTotRecAmt" runat="server" Width="140px" Type="Number"
                                    NumberFormat-DecimalDigits="2" EnabledStyle-HorizontalAlign="Right" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Style="text-align: right">
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
        </td>
    </tr>
</table>
<telerik:RadAjaxLoadingPanel ID="ralpCobra" runat="server">
</telerik:RadAjaxLoadingPanel>
