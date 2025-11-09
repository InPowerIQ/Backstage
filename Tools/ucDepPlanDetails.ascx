<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucDepPlanDetails.ascx.vb"
    Inherits="Tools_ucDepPlanDetails" %>
<%@ Register Src="~/Tools/ucDepPlanSearch.ascx" TagName="ucDepPlanSearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAttachment.ascx" TagName="ucAttachment" TagPrefix="UC" %>
<asp:HiddenField ID="hfDepEmpGrpInsID" runat="server" />
<asp:HiddenField ID="hfDepEmpGrpID" runat="server" />
<asp:HiddenField ID="hfDepSelPlnID" runat="server" />
<asp:HiddenField ID="hfDepPlnCobraFlag" runat="server" />
<asp:HiddenField ID="hfDepRelCode" runat="server" />
<asp:HiddenField ID="hfOldTermDate" runat="server" />
<asp:HiddenField ID="hfDepPlnInsert" runat="server" />
<asp:HiddenField ID="hfDepPlnTermval" runat="server" />
<asp:HiddenField ID="hfDepEffVal" runat="server" />
<asp:HiddenField ID="hfDepPlnUserEdit" runat="server" />
<table id="tblDepPlanDetails" runat="server" width="100%" style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgDepPlanDetails" runat="server" CellSpacing="0" DataSourceID="edsDepPlanDetails"
                GridLines="None" AllowSorting="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                AllowAutomaticDeletes="True" Width="100%">
                <ClientSettings EnableRowHoverStyle="false" EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="1" />
                    <ClientEvents OnGridCreated="rgDepPlanDetails_OnGridCreated" OnRowClick="rgDepPlanDetails_OnRowClick"
                        OnCommand="rgDepPlanDetails_OnCommand" OnRowSelecting="rgDepPlanDetails_OnRowSelecting"
                        OnBatchEditOpened="rgDepPlanDetails_OnBatchEditOpened" OnBatchEditOpening="rgDepPlanDetails_OnBatchEditOpening"
                        OnBatchEditClosed="rgDepPlanDetails_OnBatchEditClosed" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_PRT_ID,PLN_ID,TERMINATION_DATE,EFFECTIVE_DATE"
                    DataSourceID="edsDepPlanDetails" ClientDataKeyNames="PLN_ID,PLN_PRT_ID,TERMINATION_DATE,EFFECTIVE_DATE,ENR_TRM_EVT_ID"
                    CommandItemDisplay="Top" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="MouseDown">
                    <CommandItemSettings AddNewRecordText="Add Plans" RefreshText="" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return DepPlanInsert(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Plans" OnClientClick="return DepPlanInsert(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return DepPlanSave_Click(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return DepPlanSave_Click(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibDepCanChangesChanges_OnClientClick(this)" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibDepCanChangesChanges_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 70px; white-space: nowrap;" align="right">
                                    <asp:LinkButton ID="lnkDepPlnClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return lnkDepPlnClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px; white-space: nowrap;">
                                    <asp:LinkButton ID="lnkDepPlnFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkDepPlnClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PLANS.PLN_NUM" FilterControlAltText="Filter PLANS.PLN_NUM column"
                            HeaderText="Plan Num" SortExpression="PLANS.PLN_NUM" UniqueName="PLANS.PLN_NUM"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditDepPlanNum" SkinID="NoBold" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>'></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <table cellpadding="0" cellspacing="0">
                                    <tr>
                                        <td valign="top" style="border: 0px;">
                                            <telerik:RadComboBox ID="rcbDepPlans" runat="server" Width="110px" MarkFirstMatch="true"
                                                TabIndex="31" DropDownWidth="600px" HighlightTemplatedItems="true" Height="220px"
                                                Filter="StartsWith" EnableLoadOnDemand="true" OnClientDropDownOpened="rcbDepPlans_OnClientDropDownOpened"
                                                OnClientItemsRequesting="rcbDepPlans_OnClientItemsRequesting" OnClientItemsRequested="rcbDepPlans_OnClientItemsRequested"
                                                OnClientDropDownClosed="rcbDepPlans_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbDepPlans_OnClientSelectedIndexChanged"
                                                OnClientSelectedIndexChanging="rcbDepPlans_OnClientSelectedIndexChanging" OnClientKeyPressing="rcbDepPlans_OnClientKeyPressing">
                                                <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetPlanDetails">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lblHdrPlnNum" runat="server" Text="Pln Num"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lblHdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                <asp:Label ID="lblHdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 220px; min-width: 220px; max-width: 220px;">
                                                                <asp:Label ID="lblHdrPlnDesc" runat="server" Text="Pln Desc"></asp:Label>
                                                            </td>
                                                            <td align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                <asp:Label ID="lblHdrNotBill" runat="server" Text="Not Bill?"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                #= Attributes.EffDate #     
                                                            </td>
                                                            <td align="left" style="width: 100px; min-width: 100px; max-width: 100px;">
                                                                #= Attributes.TermDate #     
                                                            </td>
                                                            <td align="left" style="width:  220px; min-width: 220px; max-width: 220px;">
                                                                #= Attributes.Descrip #     
                                                            </td>
                                                            <td align="left" style="width: 70px; min-width: 70px; max-width: 70px;">
                                                                #= Attributes.BillFlag #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" style="border: 0px;">
                                            <asp:ImageButton ID="imgbtnFindDepPlan" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                ToolTip="Search Plans" Width="20px" Height="20px" OnClientClick="return imgbtnFindDepPlan_OnClientClick(this)" />
                                            <asp:Label ID="lblreqplnNum" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                                <asp:RequiredFieldValidator ID="reqDepPlanNum" runat="server" ControlToValidate="rcbDepPlans"
                                    ForeColor="Red" ErrorMessage="Please select Plan Num" ValidationGroup="vgPlanParticipants"
                                    Display="Dynamic"></asp:RequiredFieldValidator>
                                <asp:CustomValidator ID="cvDepPlanNum" runat="server" ControlToValidate="rcbDepPlans"
                                    Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please select valid Plans"
                                    ValidationGroup="vgPlanParticipants" Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvDepPlanNum_ClientValidationFunction"></asp:CustomValidator>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepPlanNum" SkinID="NoBold" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>'></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="190px" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="190px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="80%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpDepPlnEffDate" runat="server" MaxDate="01-01-3000"
                                    MinDate="01-01-1800" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="110px">
                                    <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="32">
                                        <ClientEvents OnValueChanged="rdpDepPlnEffDate_OnValueChanged" OnKeyPress="rdpDepPlnEffDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rdpDepPlnEffDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblreqplnEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvDepPlnEffDate" runat="server" ControlToValidate="rdpDepPlnEffDate"
                                    Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgPlanParticipants"></asp:RequiredFieldValidator>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="150px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="75%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpDepPlanTermDate" runat="server" MaxDate="01-01-3000"
                                    MinDate="01-01-1800" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                    <DateInput ID="diTermDae" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="33">
                                        <ClientEvents OnValueChanged="rdpDepPlanTermDate_OnValueChanged" OnKeyPress="rdpDepPlanTermDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rdpDepPlanTermDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepPlanTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="125px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="125px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.GRAND_FATHERED_PLAN_FLAG" FilterControlAltText="Filter PLANS.GRAND_FATHERED_PLAN_FLAG column"
                            HeaderText="GFP?" SortExpression="PLANS.GRAND_FATHERED_PLAN_FLAG" UniqueName="PLANS.GRAND_FATHERED_PLAN_FLAG"
                            DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="60%">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbGFP" runat="server" Checked='<%# IIF(Eval("PLANS.GRAND_FATHERED_PLAN_FLAG")="Y","True","False") %>'
                                    TabIndex="34" />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="cbGFP" runat="server" Enabled="false" TabIndex="34" />
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbGFP" runat="server" Checked='<%# IIF(Eval("PLANS.GRAND_FATHERED_PLAN_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="55px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="55px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.EFFECTIVE_DATE" FilterControlAltText="Filter PLANS.EFFECTIVE_DATE column"
                            HeaderText="Plan Eff Date" SortExpression="PLANS.EFFECTIVE_DATE" UniqueName="PLANS.EFFECTIVE_DATE"
                            DataType="System.DateTime" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditDepPlnEffdate" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepPlnEffdate" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.TERMINATION_DATE" FilterControlAltText="Filter PLANS.TERMINATION_DATE column"
                            DataType="System.DateTime" HeaderText="Plan Term Date" SortExpression="PLANS.TERMINATION_DATE"
                            UniqueName="PLANS.TERMINATION_DATE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblInsDepplnTermdate" runat="server" Text='<%# Eval("PLANS.TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepplnTermdate" runat="server" Text='<%# Eval("PLANS.TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.DESCRIPTION" DataType="System.string"
                            FilterControlAltText="Filter PLANS.DESCRIPTION column" HeaderText="Description"
                            SortExpression="PLANS.DESCRIPTION" UniqueName="PLANS.DESCRIPTION" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditDepPlanDesc" runat="server" Text='<%# Eval("PLANS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepPlanDesc" runat="server" Text='<%# Eval("PLANS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="270px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.NON_BILLABLE_FLAG" FilterControlAltText="Filter PLANS.NON_BILLABLE_FLAG column"
                            HeaderText="Not Bill?" SortExpression="PLANS.NON_BILLABLE_FLAG" UniqueName="PLANS.NON_BILLABLE_FLAG"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="60%">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbNotBill" runat="server" Checked='<%# IIF(Eval("PLANS.NON_BILLABLE_FLAG")="Y","True","False") %>' />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="cbNotBill" runat="server" />
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbNotBill" runat="server" Checked='<%# IIF(Eval("PLANS.NON_BILLABLE_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="70px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ENR_TRM_EVT_ID" DataType="System.Int32" FilterControlAltText="Filter ENR_TRM_EVT_ID column"
                            HeaderText="Term Event" SortExpression="ENR_TRM_EVT_ID" UniqueName="ENR_TRM_EVT_ID"
                            AllowFiltering="false" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="80%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbDepPlanEnrollTerm" runat="server" DropDownWidth="400px"
                                    TabIndex="35" MarkFirstMatch="true" AllowCustomText="true" DataTextField="event_code"
                                    OnClientKeyPressing="rcbDepPlanEnrollTerm_OnClientKeyPressing" Filter="StartsWith"
                                    DataValueField="enr_trm_evt_id" DataSourceID="sdsDepPlnEnrollTermEvents" OnClientDropDownOpened="rcbDepPlanEnrollTerm_OnClientDropDownOpened"
                                    Width="120px" AppendDataBoundItems="false" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbDepPlanEnrollTerm_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="left" width="100px">
                                                    <asp:Label ID="lblEventCodeHdr" runat="server" Text="Event Code"></asp:Label>
                                                </td>
                                                <td align="left" width="300px">
                                                    <asp:Label ID="lblEventDesctHdr" runat="server" Text="Description"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ItemTemplate>
                                        <table width="400px">
                                            <tr>
                                                <td align="left" width="100px">
                                                    <asp:Label ID="lblCBEventCode" runat="server" Text='<%# Eval("event_code") %>' SkinID="NoBold"></asp:Label>
                                                </td>
                                                <td align="left" width="300px">
                                                    <asp:Label ID="lblCBEventDesc" runat="server" Text='<%# Eval("description") %>' SkinID="NoBold"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </ItemTemplate>
                                </telerik:RadComboBox>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEventCode" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.EVENT_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="140px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="140px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ENROLL_TERM_EVENTS.DESCRIPTION" DataType="System.string"
                            FilterControlAltText="Filter ENROLL_TERM_EVENTS.DESCRIPTION column" HeaderText="Event Description"
                            SortExpression="ENROLL_TERM_EVENTS.DESCRIPTION" UniqueName="ENROLL_TERM_EVENTS.DESCRIPTION"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditDepEventDesc" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblDepEventDsec" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="230px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="230px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CREATED_BY" FilterControlAltText="Filter CREATED_BY column"
                            HeaderText="Created By" SortExpression="CREATED_BY" UniqueName="CREATED_BY" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="70%">
                            <ItemTemplate>
                                <asp:Label ID="lblCreateBy" runat="server" Text='<%# Eval("CREATED_BY") %>' SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="100px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="CREATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter CREATION_DATE column" HeaderText="Creation Date"
                            SortExpression="CREATION_DATE" UniqueName="CREATION_DATE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="80%">
                            <ItemTemplate>
                                <asp:Label ID="lblCreationDate" runat="server" Text='<%# Eval("CREATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="120px" />
                            <ItemStyle Font-Bold="False" HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LAST_UPDATED_BY" FilterControlAltText="Filter LAST_UPDATED_BY column"
                            HeaderText="Updated By" SortExpression="LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%">
                            <ItemTemplate>
                                <asp:Label ID="lblLastUpdatedBy" runat="server" Text='<%# Eval("LAST_UPDATED_BY") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="90px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="LAST_UPDATE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter LAST_UPDATE_DATE column" HeaderText="Update Date"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                            SortExpression="LAST_UPDATE_DATE" UniqueName="LAST_UPDATE_DATE">
                            <ItemTemplate>
                                <asp:Label ID="lblLastUpdateDate" runat="server" Text='<%# Eval("LAST_UPDATE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="110px" />
                            <ItemStyle HorizontalAlign="center" VerticalAlign="Top" Width="110px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter DeleteCommandColumn column"
                            UniqueName="DeleteCommandColumn">
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                        </telerik:GridButtonColumn>
                    </Columns>
                    <EditFormSettings>
                        <EditColumn UniqueName="EditCommandColumn1" FilterControlAltText="Filter EditCommandColumn1 column">
                        </EditColumn>
                    </EditFormSettings>
                </MasterTableView>
            </telerik:RadGrid>
            <asp:EntityDataSource ID="edsDepPlanDetails" runat="server" ConnectionString="name=EmploymentEntities"
                DefaultContainerName="EmploymentEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_PARTICIPANTS" OrderBy="it.EFFECTIVE_DATE DESC , it.TERMINATION_DATE DESC"
                Include="ENROLL_TERM_EVENTS,PLANS,PLANS.PLAN_FUNDING_TYPES,PLANS.PLAN_TYPES,GROUP_INSURED.GROUPS">
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfDepPlnPtyID" PropertyName="Value" DbType="Int32"
                        Name="PTY_ID" />
                    <asp:ControlParameter ControlID="hfDepEmpGrpInsID" PropertyName="Value" DbType="Int32"
                        Name="GRP_INS_ID" />
                    <asp:Parameter Name="EMPLOYEE_FLAG" DbType="String" DefaultValue="N" />
                    <asp:Parameter Name="BILLABLE_FLAG" DbType="String" DefaultValue="N" />
                    <asp:ControlParameter ControlID="hfDepSelPlnID" PropertyName="Value" DbType="Int32"
                        Name="PLN_ID" />
                </InsertParameters>
            </asp:EntityDataSource>
            <asp:EntityDataSource ID="edsEnrollTermEvents" runat="server" ConnectionString="name=EmploymentEntities"
                DefaultContainerName="EmploymentEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="ENROLL_TERM_EVENTS">
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsDepPlnEnrollTermEvents" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	                                                                        ent.enr_trm_evt_id
	                                                                        , ent.event_code
	                                                                        , ent.description                                                                          
                                                                        FROM
	                                                                        Enroll_term_events ent                                                                           
                                                                        WHERE
	                                                                        (show_user_flag= 'Y' AND DECODE (:P_GROUP_COBRA_FLAG, 'N', show_user_Dep_flag,show_user_dep_cbr_flag) = 'Y')">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfDepPlnCobraFlag" PropertyName="Value" DbType="String"
                        Name="P_GROUP_COBRA_FLAG" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td>
            <UC:ucDepPlanSearch ID="ucDepPlanSearch" runat="server" />
        </td>
    </tr>
</table>
<telerik:RadScriptBlock ID="rdbPlanDetails" runat="server">
    <script language="javascript" type="text/javascript">
        var TermFlag = "Y"
        var EffFlag = "Y";
        var ValTermFlag
        var PlnEffCtrl
        var PlnTermCtrl
        var DepEditedRow
        var DepPlnDesc
        var DepNonBill
        var OpenFlag = "N"
        function ucDepPlanDetails() {
            $find("<%= rgDepPlanDetails.ClientID %>").get_masterTableView().rebind();
        }
        function cvDepPlanNum_ClientValidationFunction(sender, args) {
            var rcbDepPlans = $find(sender.id.replace("cvDepPlanNum", "rcbDepPlans"));
            if (rcbDepPlans.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function rgDepPlanDetails_OnCommand(sender, args) {
            var DepPlanChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (DepPlanChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }
        }
        function rcbDepPlanEnrollTerm_OnClientSelectedIndexChanged(sender, eventArgs) {
            //            sender._setSelectedItem = false
            if (sender.get_text() != "") {
                if (OpenFlag == "Y") {
                    var rcbDepPlnEnrollTerm = sender.get_id();
                    DepPlnDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                    document.getElementById(sender.get_id().replace("ENR_TRM_EVT_ID_rcbDepPlanEnrollTerm", "ENROLL_TERM_EVENTS.DESCRIPTION_lblEditDepEventDesc")).innerHTML = DepPlnDesc;

                    OpenFlag = "N";
                }
            }

        }

        function rcbDepPlanEnrollTerm_OnClientDropDownOpened(sender, args) {
            OpenFlag = "Y"

            if (sender.get_text() == "") {
                sender.clearSelection();


            }
        }



        function rgDepPlanDetails_OnBatchEditOpening(sender, args) {
            rgDepPlanDetails_OnGridCreated(sender, '');
        }

        function rgDepPlanDetails_OnBatchEditOpened(sender, args) {
            OpenFlag = "N";
            if (args.get_columnUniqueName() === "ENR_TRM_EVT_ID") {
                var Cell = args.get_cell();
                var Rcb = $telerik.findControl(Cell, "rcbDepPlanEnrollTerm")
                var combo = Rcb.get_id();
                if (Rcb.get_text() == "") {
                    Rcb.clearSelection();

                }
            }

            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgDepPlanDetails.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgDepPlanDetails.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgDepPlanDetails.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
                    else
                        break;
                }
            }

            if (args.get_columnUniqueName() == "PLANS.NON_BILLABLE_FLAG") {
                if (args.get_cell().getElementsByTagName("div")[0].childNodes[1] == undefined) {
                    var element = document.createElement("input");
                    element.setAttribute("type", "checkbox");
                    element.setAttribute("disabled", "true");
                    element.style.textAlign = "center";
                    args.get_cell().getElementsByTagName("div")[0].appendChild(element);
                    args.get_cell().getElementsByTagName("div")[0].style.textAlign = "center";

                }
            }
        }

        function rgDepPlanDetails_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgDepPlanDetails.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgDepPlanDetails.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgDepPlanDetails.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }
        }
        function imgbtnFindDepPlan_OnClientClick(sender) {
            var GrpId = document.getElementById("<%= hfDepEmpGrpID.ClientID %>").value;
            document.getElementById("<%= ucDepPlanSearch.ClientID %>" + "_hfDepPlanGrpID").value = GrpId;
            DepEditedRow = $find("<%= rgDepPlanDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
            plnNum = sender.id.replace("imgbtnFindDepPlan", "rcbDepPlans");
            plnEffDate = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindDepPlan", "PLANS.EFFECTIVE_DATE_lblEditDepPlnEffdate");
            PlnTermDate = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindDepPlan", "PLANS.TERMINATION_DATE_lblInsDepplnTermdate");
            PlnDesc = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindDepPlan", "PLANS.DESCRIPTION_lblEditDepPlanDesc");
            PlnEffCtrl = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindDepPlan", "EFFECTIVE_DATE_rdpDepPlnEffDate");
            PlnTermCtrl = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindDepPlan", "TERMINATION_DATE_rdpDepPlanTermDate");
            DepNonBill = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindDepPlan", "PLANS.NON_BILLABLE_FLAG_Insert_cbNotBill");
            ucDepPlanSearch("<%= rgDepPlanDetails.ClientID %>");
            return false;



        }



        function ucDepPlanSearchReturn(GridCtrlID, PlnID, PlanNum, PlanEff, PlanTerm, Desc, cbNotBillValue) {

            if ($find("<%= rgDepPlanDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null) {
                $find("<%= rgDepPlanDetails.ClientID%>").get_batchEditingManager().openRowForEdit(DepEditedRow);
            }

            var PlanGrid = $find("<%= rgDepPlanDetails.ClientID%>").get_masterTableView();
            $find(plnNum).set_text(PlanNum);
            document.getElementById(plnEffDate).innerHTML = PlanEff;
            document.getElementById(PlnTermDate).innerHTML = PlanTerm;
            document.getElementById(PlnDesc).innerHTML = Desc;
            document.getElementById("<%= hfDepSelPlnID.ClientID %>").value = PlnID;

            if (cbNotBillValue == "Y") {
                document.getElementById(DepNonBill).checked = true
            }
            else {
                document.getElementById(DepNonBill).checked = false
            }




            var DepPtyId = document.getElementById("<%= hfDepPlnPtyID.clientID %>").value;

           
            if (PlnID != "") {
                wsBackStage.DepDatesDefault(PlnID, DepPtyId, DepDatesDefaultSuccess, DepDatesDefaultFailure)
            }
            function DepDatesDefaultSuccess(result) {
            
                if (result.length > 0) {
                    if (result[0].Errors == "SUCCESS") {
                        if (result[0].EffDate != "") {
                            $find(PlnEffCtrl).set_selectedDate(new Date(result[0].EffDate));
                            if (result[0].TermDate != "") {
                                $find(PlnTermCtrl).set_selectedDate(new Date(result[0].TermDate));
                            }
                        }


                    }
                }
                else {
                    $find(PlnEffCtrl).set_selectedDate(new Date(PlanEff));
                    $find(PlnTermCtrl).set_selectedDate(new Date(PlanTerm));
                }
            }
            function DepDatesDefaultFailure(result) {
                alert(result.get_message());
            }

        }

        function rgDepPlanDetails_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;
            var compareHt = window.innerHeight;
            if (400 > dataHeight) {
                scrollArea.style.height = dataHeight + 17 + "px";
            }
            else {
                scrollArea.style.height = (400 * 0.67) + "px";
            }

        }


        var DepPlanSelFlag = "Y"
        function rcbDepPlans_OnClientDropDownOpened(sender, args) {
            DepPlanSelFlag = "N";
        }
        function rcbDepPlans_OnClientItemsRequesting(sender, args) {
            args.get_context()["GrpID"] = document.getElementById("<%= hfDepEmpGrpID.ClientID %>").value;
            args.get_context()["matchStr"] = sender.get_text();
        }
        var DepkeyPress = "Y"
        var DateKeyvalue = "Y"
        function rcbDepPlans_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                    EffValue = sender.get_highlightedItem().get_attributes().getAttribute("EffDate")
                    Termvalue = sender.get_highlightedItem().get_attributes().getAttribute("TermDate")
                    DepkeyPress = "N"
                    DateKeyvalue = "N"
                }
            }
        }

        function rcbDepPlans_OnClientItemsRequested(sender, args) {
            if (sender.get_items().get_count() != 0) {
                if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                    var item = sender.findItemByValue(sender.get_value());
                    if (item != null) {
                        item.set_selected(true);
                        item.select();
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
                            alert("Problem in getting Plans. Please contact administrator");
                            return false;
                        }
                    }
                }
            }
        }

        var EffValue
        var Termvalue
        function rcbDepPlans_OnClientDropDownClosed(sender, args) {
            var senderID = sender.get_id()
            var comboItem = new Telerik.Web.UI.RadComboBoxItem();
            DepPlanSelFlag = "Y";


            var PlnId = document.getElementById("<%= hfDepSelPlnID.ClientID %>").value
            var PtyId = document.getElementById("<%= hfEmpPtyId.clientID %>").value;

            if ((sender.get_selectedItem() != null) || (DateKeyvalue == "N")) {
                DateKeyvalue = "Y"
                if (sender.get_selectedItem() != null) {
                    EffValue = sender.get_selectedItem().get_attributes().getAttribute("EffDate");
                    Termvalue = sender.get_selectedItem().get_attributes().getAttribute("TermDate");
                }
                var DepEffDateCtrl = senderID.replace("PLANS.PLN_NUM_Insert_rcbDepPlans", "EFFECTIVE_DATE_rdpDepPlnEffDate");
                var DepTermCtrl = senderID.replace("PLANS.PLN_NUM_Insert_rcbDepPlans", "TERMINATION_DATE_rdpDepPlanTermDate");

                if (PlnId != "") {

                    wsBackStage.DepDatesDefault(PlnId, PtyId, DepDatesDefaultSuccess, DepDatesDefaultFailure)
                }
                function DepDatesDefaultSuccess(result) {
                    
                    if (result.length > 0) {
                        if (result[0].Errors == "SUCCESS") {
                            if (result[0].EffDate != "") {
                                $find(DepEffDateCtrl).set_selectedDate(new Date(result[0].EffDate));
                                if ((result[0].TermDate != "") && (result[0].TermDate != null)) {
                                    $find(DepTermCtrl).set_selectedDate(new Date(result[0].TermDate));
                                }
                            }


                        }
                    }
                    else {
                        $find(DepEffDateCtrl).set_selectedDate(new Date(EffValue));
                        $find(DepTermCtrl).set_selectedDate(new Date(Termvalue));
                    }
                }
                function DepDatesDefaultFailure(result) {
                    alert(result.get_message());
                }
            }
        }

        function rcbDepPlans_OnClientSelectedIndexChanged(sender, args) {
            var rcbDepPlans = sender.get_id();
            var senderID = sender.get_id();

            if ((DepPlanSelFlag == "N") || (DepkeyPress == "N")) {
                DepkeyPress = "Y";
                if (PlnId != sender.get_selectedItem().get_value()) {
                    var PlnValue
                    var EffDate
                    var Descrip
                    var PlnId
                    var NotBillFlag
                    PlnValue = sender.get_selectedItem().get_attributes().getAttribute("plnNum");
                    EffDate = sender.get_selectedItem().get_attributes().getAttribute("EffDate");
                    Descrip = sender.get_selectedItem().get_attributes().getAttribute("Descrip");
                    TermDate = sender.get_selectedItem().get_attributes().getAttribute("TermDate");
                    NotBillFlag = sender.get_selectedItem().get_attributes().getAttribute("BillFlag");
                    PlnId = sender.get_selectedItem().get_value();

                    var CtrlPlnEffDate = senderID.replace("PLANS.PLN_NUM_Insert_rcbDepPlans", "PLANS.EFFECTIVE_DATE_lblEditDepPlnEffdate");
                    var CtrlPlnTermDate = senderID.replace("PLANS.PLN_NUM_Insert_rcbDepPlans", "PLANS.TERMINATION_DATE_lblInsDepplnTermdate");
                    var CtrlPlnDesc = senderID.replace("PLANS.PLN_NUM_Insert_rcbDepPlans", "PLANS.DESCRIPTION_lblEditDepPlanDesc");
                    var CtrlCbNonBill = senderID.replace("PLANS.PLN_NUM_Insert_rcbDepPlans", "PLANS.NON_BILLABLE_FLAG_Insert_cbNotBill");
                    document.getElementById(CtrlPlnEffDate).innerHTML = EffDate;
                    document.getElementById(CtrlPlnTermDate).innerHTML = TermDate;
                    document.getElementById(CtrlPlnDesc).innerHTML = Descrip;
                    document.getElementById("<%= hfDepSelPlnID.ClientID %>").value = PlnId;

                    if (NotBillFlag == "Y") {
                        document.getElementById(CtrlCbNonBill).checked = true
                    }
                    else {
                        document.getElementById(CtrlCbNonBill).checked = false
                    }
                }
            }
        }
        function rcbDepPlans_OnClientSelectedIndexChanging(sender, args) {
            if (args.get_item() != null) {
                args.get_item().set_text(args.get_item().get_attributes().getAttribute("plnNum"));
            }

        }

        function rgDepPlanDetails_OnRowClick(sender, args) {
            var rgDepPlanDetails = $find("<%= rgDepPlanDetails.ClientID %>").get_masterTableView();

            if (args.get_itemIndexHierarchical() != -1) {
                if (rgDepPlanDetails.get_selectedItems(0).length > 0) {
                    document.getElementById("<%= hfDepPlanRow.ClientID %>").value = rgDepPlanDetails.get_selectedItems(0)[0]._itemIndex

                }

            }


        }

        function rgDepPlanDetails_OnRowSelecting(sender, args) {
            var Row = args.get_itemIndexHierarchical();
            var DepPlnChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());

            if (Row == -1) {
                args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;
                args.set_cancel(true);

            }

            else if (Row == document.getElementById("<%= hfDepPlanRow.ClientID %>").value) {
                args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;

            }
            else if (DepPlnChanges == true) {
                args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;

            }
            else {
                args.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = true;
            }
        }

        function DepPlanSave_Click(sender) {
        
            var DepPlngrid = $find("<%= rgDepPlanDetails.ClientID %>");
            var PlnTermVal = document.getElementById("<%= hfDepPlnTermval.clientID %>").value;
            var DepPlnInsert = document.getElementById("<%= hfDepPlnInsert.clientID %>").value;
            var DepEffVal = document.getElementById("<%= hfDepEffVal.clientID %>").value
            var DepChanges = DepPlngrid.get_batchEditingManager().hasChanges(DepPlngrid.get_masterTableView());
            if (DepEffVal != "") {
                alert(DepEffVal);
            }
            else if (PlnTermVal != "") {
                alert(PlnTermVal);
            }
            else if ((DepPlnInsert == "") && (DepChanges == true)) {
                DepPlanCobraVal();
            }
            else {
                DepPlngrid.get_batchEditingManager().saveChanges(DepPlngrid.get_masterTableView());
            }
            document.getElementById("<%= hfDepPlnInsert.clientID %>").value = ""

            return false;
        }

        function DepPlanInsert(sender) {
            var DepPlanGrid = $find("<%= rgDepPlanDetails.ClientID %>");
            var DepPlnChange = DepPlanGrid.get_batchEditingManager().hasChanges(DepPlanGrid.get_masterTableView());

            document.getElementById("<%= hfDepPlnInsert.clientID %>").value = "INSERT"

            if (document.getElementById("<%= hfDepEmpGrpInsID.clientID %>").value == "") {
                alert("Please select Dependents before adding Plans");
                return false;
            }
            else {
                DepPlanGrid.get_batchEditingManager().addNewRecord(DepPlanGrid.get_masterTableView())
            }

            return false;
        }

        function DepPlanCobraVal() {

            var DepPlanGrid = $find("<%= rgDepPlanDetails.ClientID %>");
            var ExtractChange = DepPlanGrid.get_batchEditingManager()._extractChangesString(DepPlanGrid.get_masterTableView());
            var DepRows = ExtractChange.split(";.;");
            var TermDate = ""
            var PlnPrtID = ""
            var TermEvent = ""

            var GrpID = document.getElementById("<%= hfDepEmpGrpID.clientID %>").value;
            var DepRelCode = document.getElementById("<%= hfDepRelCode.clientID %>").value;
            var DepPtyId = document.getElementById("<%= hfDepPlnPtyID.clientID %>").value;

            for (var Item = 0; Item < DepRows.length - 1; Item++) {
                if (DepPlanGrid.get_batchEditingManager()._changes.ctl33_rgDepPlanDetails_ctl00[DepRows[Item].split(",.,")[0].split("(")[1]].TERMINATION_DATE != undefined) {

                    TermDate = DepPlanGrid.get_batchEditingManager()._changes.ctl33_rgDepPlanDetails_ctl00[DepRows[Item].split(",.,")[0].split("(")[1]].TERMINATION_DATE.value
                }
                else if (DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)] != undefined) {
                    TermDate = DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)].getDataKeyValue("TERMINATION_DATE");
                }
                else {
                    TermDate = null
                }
                if (DepPlanGrid.get_batchEditingManager()._changes.ctl33_rgDepPlanDetails_ctl00[DepRows[Item].split(",.,")[0].split("(")[1]].PLN_PRT_ID != undefined) {

                    PlnPrtID = DepPlanGrid.get_batchEditingManager()._changes.ctl33_rgDepPlanDetails_ctl00[DepRows[Item].split(",.,")[0].split("(")[1]].PLN_PRT_ID.value
                }
                else if (DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)].getDataKeyValue("PLN_PRT_ID") != undefined) {
                    PlnPrtID = DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)].getDataKeyValue("PLN_PRT_ID");
                }

                if (DepPlanGrid.get_batchEditingManager()._changes.ctl33_rgDepPlanDetails_ctl00[DepRows[Item].split(",.,")[0].split("(")[1]].ENR_TRM_EVT_ID != undefined) {

                    TermEvent = DepPlanGrid.get_batchEditingManager()._changes.ctl33_rgDepPlanDetails_ctl00[DepRows[Item].split(",.,")[0].split("(")[1]].ENR_TRM_EVT_ID.value
                }

                else if (DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)] != undefined) {

                    if (DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)].getDataKeyValue("ENR_TRM_EVT_ID") != undefined) {
                        TermEvent = DepPlanGrid.get_masterTableView().get_dataItems()[DepRows[0].substring(2, 3)].getDataKeyValue("ENR_TRM_EVT_ID");
                    }
                    else {
                        TermEvent = ""
                    }

                }
                else {
                    TermEvent = ""
                }
            }
            if (TermFlag == "Y") {

                wsBackStage.validate_dep_pln_prt_cobra(new Date(TermDate).format("MM-dd-yyyy"), GrpID, PlnPrtID, TermEvent, DepRelCode, DepPtyId, validate_dep_pln_prt_cobraSuccess, validate_dep_pln_prt_cobraFailure)

            }
            function validate_dep_pln_prt_cobraSuccess(Result) {

                if (Result == "SUCCESS") {
                    DepPlanGrid.get_batchEditingManager().saveChanges(DepPlanGrid.get_masterTableView())
                }
                else {
                    alert(Result);
                }
            }
            function validate_dep_pln_prt_cobraFailure(result) {
                alert(result.get_message());
            }
        }


        function rdpDepPlnEffDate_OnKeyPress(senedr, args) {
            EffFlag = "N";
            document.getElementById("<%= hfDepEffVal.clientID %>").value = ""
        }
        function rdpDepPlnEffDate_OnValueChanged(sender, args) {

            var DepPlnPrtEffDate = sender.get_selectedDate();
            var DepPlnPrtTermCtrl = sender.get_id().replace("EFFECTIVE_DATE_rdpDepPlnEffDate", "TERMINATION_DATE_rdpDepPlanTermDate");
            var DepPlnEffCtrl = sender.get_id().replace("EFFECTIVE_DATE_rdpDepPlnEffDate_dateInput", "PLANS.EFFECTIVE_DATE_lblEditDepPlnEffdate");
            var DepPlnTermCtrl = sender.get_id().replace("EFFECTIVE_DATE_rdpDepPlnEffDate_dateInput", "PLANS.TERMINATION_DATE_lblInsDepplnTermdate");

            var DepPlnPrtTermDate = $find(DepPlnPrtTermCtrl).get_selectedDate();
            var DepPlnEffDate = document.getElementById(DepPlnEffCtrl).innerHTML
            var DepPlnTermDate = document.getElementById(DepPlnTermCtrl).innerHTML
            var DepPlnUserEdit = document.getElementById("<%= hfDepPlnUserEdit.clientID %>").value

            if (EffFlag == "N") {
                EffFlag = "Y";
                if (DepPlnPrtTermDate != null) {

                    if ((new Date(DepPlnPrtTermDate)) < (new Date(DepPlnPrtEffDate))) {
                        if (DepPlnUserEdit == "FALSE") {
                            alert("Can not enter date out of range of plan.  Please contact administrator");
                            document.getElementById("<%= hfDepEffVal.clientID %>").value = "Can not enter date out of range of plan.  Please contact administrator";

                        }

                        else {
                            if (DepPlnUserEdit == "TRUE") {
                                document.getElementById("<%= hfDepPlnTermval.clientID %>").value = "";
                                document.getElementById("<%= hfDepEffVal.clientID%>").value = "";
                            }
                        }

                    }

                    else if ((new Date(DepPlnPrtEffDate)) < (new Date(DepPlnEffDate))) {
                        alert("Effective date should be within the range of plan");
                        document.getElementById("<%= hfDepEffVal.clientID %>").value = "Effective date should be within the range of plan";

                    }

                    else if ((new Date(DepPlnPrtEffDate)) > (new Date(DepPlnTermDate))) {
                        alert("The participants dates should be effective and termed with in the plan dates");
                        document.getElementById("<%= hfDepEffVal.clientID %>").value = "The participants dates should be effective and termed with in the plan dates";

                    }


                }

                else if ((DepPlnPrtEffDate != "") || (DepPlnPrtEffDate != null)) {
                    if ((new Date(DepPlnPrtEffDate)) < (new Date(DepPlnEffDate))) {
                        alert("Effective date should be within the range of plan");
                        document.getElementById("<%= hfDepEffVal.clientID %>").value = "Effective date should be within the range of plan"

                    }
                    else {

                        if ((new Date(DepPlnPrtEffDate)) > (new Date(DepPlnTermDate))) {

                            alert("The participants dates should be effective and termed with in the plan dates");
                            document.getElementById("<%= hfDepEffVal.clientID %>").value = "The participants dates should be effective and termed with in the plan dates";

                        }

                    }
                }
            }
        }
        function rdpDepPlnEffDate_OnPopupOpening(seneder, args) {
            EffFlag = "N";
            document.getElementById("<%= hfDepEffVal.clientID %>").value = ""
        }


        function rdpDepPlanTermDate_OnValueChanged(sender, args) {
            var DepPlnTermDate = sender.get_selectedDate();

            var senderID = sender.get_id();
            var DepPlnPrtEffCtrl = sender.get_id().replace("TERMINATION_DATE_rdpDepPlanTermDate_dateInput", "EFFECTIVE_DATE_rdpDepPlnEffDate");

            var PlnEffCtrl = senderID.replace("TERMINATION_DATE_rdpDepPlanTermDate_dateInput", "PLANS.EFFECTIVE_DATE_lblEditDepPlnEffdate");
            var PlntermCtrl = senderID.replace("TERMINATION_DATE_rdpDepPlanTermDate_dateInput", "PLANS.TERMINATION_DATE_lblInsDepplnTermdate");
            var DepPlnPrtEffDate = $find(DepPlnPrtEffCtrl).get_selectedDate();

            var PlnEffDate = document.getElementById(PlnEffCtrl).innerHTML;
            var PlnTermDate = document.getElementById(PlntermCtrl).innerHTML;

            if (ValTermFlag == "Y") {
                ValTermFlag = "N"
                if ((DepPlnTermDate != "") && (DepPlnTermDate != null) && (PlnEffDate != "") && (PlnTermDate != "") && (DepPlnPrtEffDate != "")) {
                    wsBackStage.validate_part_dates(DepPlnPrtEffDate.format("MM-dd-yyyy"), DepPlnTermDate.format("MM-dd-yyyy"), new Date(PlnEffDate).format("MM-dd-yyyy"), new Date(PlnTermDate).format("MM-dd-yyyy"), validate_part_datesSuccess, validate_part_datesFailure);
                    return false;

                }
            }
            function validate_part_datesSuccess(result) {

                if (result == "SUCCESS") {
                    ValTermFlag = "N";
                    document.getElementById("<%= hfDepPlnTermval.clientID %>").value = "";
                    document.getElementById("<%= hfDepEffVal.clientID%>").value = "";
                }
                else {
                    alert(result);
                    document.getElementById("<%= hfDepPlnTermval.clientID %>").value = result;
                    ValTermFlag = "N";

                }
            }
            function validate_part_datesFailure(result) {
                alert(result.get_message());

            }
        }

        function rdpDepPlanTermDate_OnKeyPress(sender, args) {
            ValTermFlag = "Y";
        }
        function rdpDepPlanTermDate_OnPopupOpening(sender, args) {
            ValTermFlag = "Y";
        }

        function rcbDepPlanEnrollTerm_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }


        function ibDepCanChangesChanges_OnClientClick(sender) {
            
            document.getElementById("<%= hfDepPlnTermval.clientID %>").value = ""
            document.getElementById("<%= hfDepEffVal.clientID%>").value = ""
            var DepPlanGrid = $find("<%= rgDepPlanDetails.ClientID %>");
            DepPlanGrid.get_batchEditingManager().cancelChanges(DepPlanGrid.get_masterTableView());
            
            return false
        }

        function lnkDepPlnClearFilter_OnClientClick(sender) {
            var DepPlanGrid = $find("<%= rgDepPlanDetails.ClientID %>");
            var DepPlanChanges = DepPlanGrid.get_batchEditingManager().hasChanges(DepPlanGrid.get_masterTableView());
            if (DepPlanChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }

        function RebindGridButton_onClientClick(sender) {
            var DepPlanGrid = $find("<%= rgDepPlanDetails.ClientID %>");
            var DepPlanChanges = DepPlanGrid.get_batchEditingManager().hasChanges(DepPlanGrid.get_masterTableView());
            if (DepPlanChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }
    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfDepPlnPtyID" runat="server" />
<asp:HiddenField ID="hfDepPlanRow" runat="server" />
<asp:HiddenField ID="hfEmpPtyId" runat="server" />
