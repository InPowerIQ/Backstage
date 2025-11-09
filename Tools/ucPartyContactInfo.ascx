<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPartyContactInfo.ascx.vb"
    Inherits="Tools_ucPartyContactInfo" %>
<asp:HiddenField ID="hfContactPtyId" runat="server" />
<telerik:RadScriptBlock ID="rsbContactInfo" runat="server">
    <script language="javascript" type="text/javascript">
        var EffDateFlag = "Y";

        function rgContactInfo_OnGridCreated(sender, agrs) {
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
            var otherCtrlHt = 135;
            var decideHt = browserWinHeight - otherCtrlHt;

            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (decideHt > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = decideHt + "px";
            }
            window.onresize = function () {
                rgContactInfo_OnGridCreated($find("<%= rgContactInfo.ClientID%>"), ' ');
            }

        }

        function PartyContactInsert_Click(sender) {
            var ContactGrid = $find("<%= rgContactInfo.ClientID %>")
            var ContactPtyID = document.getElementById("<%= hfContactPtyId.ClientID %>").value;
            if (ContactPtyID == "") {
                alert("Please select a Party or save if this is a new Party");
            }
            else {
                EffDateFlag = "N"
                ContactGrid.get_batchEditingManager().addNewRecord(ContactGrid.get_masterTableView());
            }
            return false;
        }

        function rgContactInfo_OnBatchEditOpened(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgContactInfo.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgContactInfo.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgContactInfo.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }

            if (args.get_columnUniqueName() === "EFFECTIVE_DATE") {
                var EffCell = args.get_cell();
                var EffCtrl = $telerik.findControl(EffCell, "rdpConEffDate")
                if (EffCtrl != null) {
                    if ((EffCtrl.get_selectedDate() == "") || (EffCtrl.get_selectedDate() == null)) {
                        if (EffDateFlag == "N") {
                            wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                EffCtrl.set_selectedDate(retDate);
                            }, function GetServerCurrentDateFailure(retVal) {
                                alert(retVal.get_message());
                            });   // Added by Santhi on 11-02-2016                              
                            EffDateFlag = "Y"
                        }
                    }
                }
            }
        }

        function rgContactInfo_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgContactInfo.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgContactInfo.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgContactInfo.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }

        }

        function rgContactInfo_OnBatchEditOpening(sender, args) {
            rgContactInfo_OnGridCreated(sender, '')
        }

        function rcbContactType_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }

        function ibSaveChanges_OnClientClick(sender) {
            var ContactInfoGrid = $find("<%= rgContactInfo.ClientID %>");
            ContactInfoGrid.get_batchEditingManager().saveChanges(ContactInfoGrid.get_masterTableView());
            return false;
        }


        function ibCancelChanges_OnClientClick(sender) {
            var ContactInfoGrid = $find("<%= rgContactInfo.ClientID %>");
            ContactInfoGrid.get_batchEditingManager().cancelChanges(ContactInfoGrid.get_masterTableView());
            return false;
        }


        function rgContactInfo_OnCommand(sender, args) {
            var ContactInfoChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (ContactInfoChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
        }


        function RebindGridButton_onClientClick(sender) {
            var ContactInfo = $find("<%= rgContactInfo.ClientID %>");
            var OthCvgChanges = ContactInfo.get_batchEditingManager().hasChanges(ContactInfo.get_masterTableView());

            if (OthCvgChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }


        function lnkContactInfoClearFilter_OnClientClick(sender) {
            var ContactInfo = $find("<%= rgContactInfo.ClientID %>");
            var ContactInfoChanges = ContactInfo.get_batchEditingManager().hasChanges(ContactInfo.get_masterTableView());


            if (ContactInfoChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

    </script>
</telerik:RadScriptBlock>
<table id="tblContactInfo" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgContactInfo" runat="server" CellSpacing="0" DataSourceID="edsContactInfo"
                AllowSorting="true" GridLines="None" AllowAutomaticInserts="true" AllowAutomaticUpdates="true"
                AllowAutomaticDeletes="true" Width="100%">
                <ValidationSettings ValidationGroup="vgContactType" />
                <ClientSettings>
                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="2" />
                    <Selecting AllowRowSelect="true" />
                    <ClientEvents OnGridCreated="rgContactInfo_OnGridCreated" OnBatchEditOpened="rgContactInfo_OnBatchEditOpened"
                        OnBatchEditClosed="rgContactInfo_OnBatchEditClosed" OnBatchEditOpening="rgContactInfo_OnBatchEditOpening"
                        OnCommand="rgContactInfo_OnCommand" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="CON_INF_ID,INF_TYP_ID"
                    DataSourceID="edsContactInfo" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    AllowMultiColumnSorting="true" BatchEditingSettings-OpenEditingEvent="Click">
                    <CommandItemSettings AddNewRecordText="Add  Contact Info" />
                    <CommandItemTemplate>
                        <table id="Table1" runat="server" width="100%" style="white-space: nowrap">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ToolTip="Add Contact Info" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return PartyContactInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Contact Info" OnClientClick="return PartyContactInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                </td>
                                <td style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 70px" align="right">
                                    <asp:LinkButton ID="lnkContactInfoClearFilter" runat="server" Text="Clear Filter"
                                        CommandName="ClearFilter" OnClientClick="return lnkContactInfoClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px">
                                    <asp:LinkButton ID="lnkContactInfoFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkContactInfoClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 20px">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="CONTACT_INFO_TYPES.INF_TYP_CODE" FilterControlAltText="Filter CONTACT_INFO_TYPES.INF_TYP_CODE column"
                            HeaderText="Type" SortExpression="CONTACT_INFO_TYPES.INF_TYP_CODE" UniqueName="CONTACT_INFO_TYPES.INF_TYP_CODE"
                            AutoPostBackOnFilter="true" FilterControlWidth="80%">
                            <EditItemTemplate>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <telerik:RadComboBox ID="rcbContactType" runat="server" EmptyMessage="Select" MarkFirstMatch="true"
                                    Filter="StartsWith" HighlightTemplatedItems="true" Width="90%" AllowCustomText="true"
                                    OnClientKeyPressing="rcbContactType_OnClientKeyPressing" TabIndex="21">
                                </telerik:RadComboBox>
                                <asp:Label ID="lblContactType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvContactType" runat="server" ControlToValidate="rcbContactType"
                                    ErrorMessage="Please select Contact Type" ForeColor="Red" ValidationGroup="vgContactType"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblContactType" runat="server" Text='<%# Eval("CONTACT_INFO_TYPES.INF_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="120px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="INFO" FilterControlAltText="Filter INFO column"
                            HeaderText="Info" SortExpression="INFO" UniqueName="INFO" AutoPostBackOnFilter="true"
                            FilterControlWidth="80%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbInfo" runat="server" TabIndex="22" Style="text-transform: uppercase"
                                    Width="90%" MaxLength="60" Text='<%# Bind("INFO") %>' ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblInfoImp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvInfo" runat="server" ControlToValidate="rtbInfo"
                                    ErrorMessage="Please enter Info" ForeColor="Red" ValidationGroup="vgContactType"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblInfo" runat="server" Text='<%# Eval("INFO") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="160px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="160px" Wrap="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpConEffDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="93%">
                                    <DateInput ID="diConEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="23">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblEffDateImportant" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpConEffDate"
                                    ErrorMessage="<br/>Please enter Eff Date" ForeColor="Red" ValidationGroup="vgContactType"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblConEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rapConTermDate" runat="server" MinDate="01-01-1800" MaxDate="01-01-3000"
                                    DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="93%">
                                    <DateInput ID="diConTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="24">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblConTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="110px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="QUALIFIER" FilterControlAltText="Filter QUALIFIER column"
                            HeaderText="Qualifier" SortExpression="QUALIFIER" UniqueName="QUALIFIER" AutoPostBackOnFilter="true"
                            FilterControlWidth="90%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbQualifier" Width="90%" TabIndex="25" Style="text-transform: uppercase"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" MaxLength="20" runat="server" Text='<%# Bind("QUALIFIER") %>'>
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblQualifier" runat="server" Text='<%# Eval("QUALIFIER") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="190px"
                                Wrap="false" />
                            <ItemStyle Font-Bold="False" HorizontalAlign="Left" VerticalAlign="Top" Width="190px"
                                Wrap="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="NOTES" FilterControlAltText="Filter NOTES column"
                            HeaderText="Notes" SortExpression="NOTES" UniqueName="NOTES" AutoPostBackOnFilter="true"
                            FilterControlWidth="90%">
                            <EditItemTemplate>
                                <telerik:RadTextBox ID="rtbNotes" runat="server" TabIndex="26" Style="text-transform: uppercase"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("NOTES") %>' MaxLength="80"
                                    Width="97%">
                                </telerik:RadTextBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblNotes" runat="server" Text='<%# Eval("NOTES") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="210px"
                                Wrap="false" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="210px" Wrap="true" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteCommandColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                        </telerik:GridButtonColumn>
                    </Columns>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsContactInfo" runat="server" DefaultContainerName="ucContactEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CONTACT_INFO" Include="CONTACT_INFO_TYPES" OrderBy="it.EFFECTIVE_DATE DESC, it.TERMINATION_DATE DESC">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfContactPtyId" Name="PTY_ID" DbType="Int32" PropertyName="Value" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:ControlParameter ControlID="rgContactInfo" Name="INF_TYP_ID" DbType="Int32"
                        PropertyName="SelectedValues['INF_TYP_ID']" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsContactInfoType" runat="server" DefaultContainerName="ucContactEntities"
                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                EntitySetName="CONTACT_INFO_TYPES" OrderBy="it.INF_TYP_CODE">
            </asp:EntityDataSource>
        </td>
    </tr>
</table>
