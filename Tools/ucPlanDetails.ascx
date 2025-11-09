<%@ Control Language="VB" AutoEventWireup="false" CodeFile="ucPlanDetails.ascx.vb"
    Inherits="Tools_ucPlanDetails" %>
<%@ Register Src="~/Tools/ucPlanSearch.ascx" TagName="ucPlanSearch" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucRulesNotes.ascx" TagName="ucRulesNotes" TagPrefix="UC" %>
<asp:HiddenField ID="hfEmpGrpInsID" runat="server" />
<asp:HiddenField ID="hfEmpGrpID" runat="server" />
<asp:HiddenField ID="hfPlnID" runat="server" />
<asp:HiddenField ID="hfSelPlanID" runat="server" />
<asp:HiddenField ID="hfCurrentRow" runat="server" />
<asp:HiddenField ID="hfOldTermDate" runat="server" />
<asp:HiddenField ID="hfPlnTermVal" runat="server" />
<asp:HiddenField ID="hfPlnEffDateVal" runat="server" />
<asp:HiddenField ID="hfplnCobraVal" runat="server" />
<asp:HiddenField ID="hfPlnCobraFlag" runat="server" />
<asp:HiddenField ID="hfPlanUserEdit" runat="server" />
<table id="tblPlans" runat="server" cellpadding="0" cellspacing="0" width="100%"
    style="table-layout: fixed">
    <tr>
        <td>
            <telerik:RadGrid ID="rgPlanDetails" runat="server" DataSourceID="edsPlanDetails"
                GridLines="None" AllowSorting="True" AllowAutomaticInserts="True" AllowAutomaticUpdates="True"
                AllowAutomaticDeletes="True" Width="100%">
                <ValidationSettings ValidationGroup="vgPlanParticipants" />
                <ClientSettings EnableRowHoverStyle="false" EnablePostBackOnRowClick="true">
                    <Selecting AllowRowSelect="true" />
                    <Scrolling AllowScroll="True" UseStaticHeaders="True" FrozenColumnsCount="2" />
                    <ClientEvents OnGridCreated="rgPlanDetails_OnGridCreated" OnBatchEditOpening="rgPlanDetails_OnBatchEditOpening"
                        OnRowClick="rgPlanDetails_OnRowClick" OnRowSelected="rgPlanDetails_OnRowSelected"
                        OnRowSelecting="rgPlanDetails_OnRowSelecting" OnCommand="rgPlanDetails_OnCommand"
                        OnBatchEditOpened="rgPlanDetails_OnBatchEditOpened" OnBatchEditClosed="rgPlanDetails_OnBatchEditClosed" />
                </ClientSettings>
                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PLN_PRT_ID,PLN_ID,TERMINATION_DATE,EFFECTIVE_DATE"
                    DataSourceID="edsPlanDetails" ClientDataKeyNames="PLN_ID,PLN_PRT_ID,TERMINATION_DATE,EFFECTIVE_DATE,ENR_TRM_EVT_ID,PLANS.PLN_NUM,PLANS.TERMINATION_DATE"
                    CommandItemDisplay="Top" EditMode="Batch" BatchEditingSettings-EditType="Row"
                    BatchEditingSettings-OpenEditingEvent="MouseUp">
                    <CommandItemSettings RefreshText="" AddNewRecordText="Add Plans" />
                    <CommandItemTemplate>
                        <table width="100%">
                            <tr>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                        OnClientClick="return PlanInsert_Click(this);" />
                                </td>
                                <td style="width: 70px; white-space: nowrap">
                                    <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Plans" OnClientClick="return PlanInsert_Click(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~/Picture/Update.gif"
                                        OnClientClick="return PlanSaveS_Click(this)" />
                                </td>
                                <td style="width: 75px; white-space: nowrap;">
                                    <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" OnClientClick="return PlanSaveS_Click(this)"></asp:LinkButton>
                                </td>
                                <td style="width: 20px">
                                    <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                        OnClientClick="return ibPlanCancelChanges_OnClientClick(this);" />
                                </td>
                                <td align="left" style="white-space: nowrap;">
                                    <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel changes" OnClientClick="return ibPlanCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                </td>
                                <td style="width: 70px; white-space: nowrap;" align="right">
                                    <asp:LinkButton ID="lnkPlnClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                        OnClientClick="return lnkPlnClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" style="width: 63px; white-space: nowrap;">
                                    <asp:LinkButton ID="lnkPlnFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                        OnClientClick="return lnkPlnClearFilter_OnClientClick(this)"></asp:LinkButton>
                                </td>
                                <td align="right" width="20px" style="white-space: nowrap;">
                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return RebindGridButton_onClientClick(this)" />
                                </td>
                            </tr>
                        </table>
                    </CommandItemTemplate>
                    <RowIndicatorColumn Visible="False">
                    </RowIndicatorColumn>
                    <ExpandCollapseColumn Created="True">
                    </ExpandCollapseColumn>
                    <Columns>
                        <telerik:GridTemplateColumn DataField="PLANS.PLN_NUM" FilterControlAltText="Filter PLANS.PLN_NUM column"
                            HeaderText="Plan Num" SortExpression="PLANS.PLN_NUM" UniqueName="PLANS.PLN_NUM"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditPlanNum" SkinID="NoBold" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>'
                                    Visible='<%# IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="FLEX","False",IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="LIFE","False","True")) %>' />
                                <asp:LinkButton ID="lbFlex" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>' Visible='<%# IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="FLEX","True","False") %>'
                                    ForeColor="#0000ff" ToolTip="Flex" OnClientClick="lbFlex_OnClick"></asp:LinkButton>
                                <asp:LinkButton ID="lbLife" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>' Visible='<%# IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="LIFE","True","False") %>'
                                    ForeColor="#0000ff" ToolTip="BenefiCiaries" OnClientClick="return lbLife_OnClick(this);"
                                    CommandName="LIFE"></asp:LinkButton>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <div id="divInsPlan" runat="server" style="table-layout: fixed">
                                    <table cellpadding="0" cellspacing="0">
                                        <tr>
                                            <td valign="top" style="border: 0px;">
                                                <telerik:RadComboBox ID="rcbPlans" runat="server" Width="100px" MarkFirstMatch="true"
                                                    TabIndex="11" AllowCustomText="true" AppendDataBoundItems="true" DropDownWidth="610px"
                                                    Filter="StartsWith" HighlightTemplatedItems="true" EmptyMessage="Select" Height="220px"
                                                    EnableLoadOnDemand="true" OnClientDropDownOpening="rcbPlans_OnClientDropDownOpening"
                                                    OnClientItemsRequesting="rcbPlans_OnClientItemsRequesting" ChangeTextOnKeyBoardNavigation="true"
                                                    OnClientItemsRequested="rcbPlans_OnClientItemsRequested" OnClientDropDownClosed="rcbPlans_OnClientDropDownClosed"
                                                    OnClientSelectedIndexChanged="rcbPlans_OnClientSelectedIndexChanged" OnClientDropDownOpened="rcbPlans_OnClientDropDownOpened"
                                                    OnClientKeyPressing="rcbPlans_OnClientKeyPressing" OnClientSelectedIndexChanging="OnClientSelectedIndexChanging">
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
                                                                <td style="width: 70px; min-width: 70px; max-width: 70px;">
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
                                                <asp:ImageButton ID="imgbtnFindPlan" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                    ToolTip="Search Plans" Width="20px" Height="20px" OnClientClick="return imgFindPlan_OnClientClick(this)" />
                                                <asp:Label ID="lblPlnNumReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                    <asp:RequiredFieldValidator ID="rfvPlnNum" runat="server" ControlToValidate="rcbPlans"
                                        Display="Dynamic" ErrorMessage="Please select Plan Num" ForeColor="Red" ValidationGroup="vgPlanParticipants"></asp:RequiredFieldValidator>
                                    <asp:CustomValidator ID="cvPlnNum" runat="server" ControlToValidate="rcbPlans" Display="Dynamic"
                                        ValidateEmptyText="true" ErrorMessage="Please select Valid Plans" ValidationGroup="vgPlanParticipants"
                                        Font-Size="11px" ForeColor="Red" ClientValidationFunction="cvPlnNum_ClientValidationFunction"></asp:CustomValidator>
                                </div>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPlanNum" SkinID="NoBold" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>'
                                    Visible='<%# IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="FLEX","False",IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="LIFE","False","True")) %>' />
                                <asp:LinkButton ID="lbFlex" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>' Visible='<%# IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="FLEX","True","False") %>'
                                    ForeColor="#0000ff" ToolTip="Flex" OnClientClick=" return lbFlex_OnClick(this);"></asp:LinkButton>
                                <asp:LinkButton ID="lbLife" runat="server" Text='<%# Eval("PLANS.PLN_NUM") %>' Visible='<%# IIF(Eval("PLANS.PLAN_TYPES.PLN_TYP_CODE")="LIFE","True","False") %>'
                                    ForeColor="#0000ff" ToolTip="BenefiCiaries" OnClientClick="return lbLife_OnClick(this);"
                                    CommandName="LIFE"></asp:LinkButton>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="180px" />
                            <ItemStyle HorizontalAlign="left" VerticalAlign="Top" Width="180px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                            UniqueName="EFFECTIVE_DATE" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="80%">
                            <EditItemTemplate>
                                <div id="divEditEffDate" runat="server" style="table-layout: fixed">
                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>' Width="100px">
                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            TabIndex="12">
                                            <ClientEvents OnValueChanged="rdpEffDate_OnValueChanged" OnKeyPress="rdpEffDate_OnKeyPress" />
                                        </DateInput>
                                        <ClientEvents OnPopupOpening="rdpEffDate_OnPopupOpening" />
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblreqplnEffDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvPlnEffDate" runat="server" ControlToValidate="rdpEffDate"
                                        Display="Dynamic" ErrorMessage="Please select Eff Date" ForeColor="Red" ValidationGroup="vgPlanParticipants"></asp:RequiredFieldValidator>
                                </div>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="145px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="145px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                            FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                            SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="EqualTo" FilterControlWidth="75%">
                            <EditItemTemplate>
                                <telerik:RadDatePicker ID="rdpTermDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                    DbSelectedDate='<%# Bind("TERMINATION_DATE") %>' Width="100px">
                                    <DateInput ID="diTermDae" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="13">
                                        <ClientEvents OnValueChanged="rdpTermDate_OnValueChanged" OnKeyPress="rdpTermDate_OnKeyPress" />
                                    </DateInput>
                                    <ClientEvents OnPopupOpening="rdpTermDate_OnPopupOpening" />
                                </telerik:RadDatePicker>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="120px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.GRAND_FATHERED_PLAN_FLAG" FilterControlAltText="Filter PLANS.GRAND_FATHERED_PLAN_FLAG column"
                            HeaderText="GFP?" SortExpression="PLANS.GRAND_FATHERED_PLAN_FLAG" UniqueName="PLANS.GRAND_FATHERED_PLAN_FLAG"
                            DataType="System.String" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="60%">
                            <EditItemTemplate>
                                <asp:CheckBox ID="cbGPF" runat="server" Checked='<%# IIF(Eval("PLANS.GRAND_FATHERED_PLAN_FLAG")="Y","True","False") %>'
                                    TabIndex="14" />
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:CheckBox ID="cbGPF" runat="server" Enabled="false" TabIndex="14" />
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:CheckBox ID="cbGPF" runat="server" Checked='<%# IIF(Eval("PLANS.GRAND_FATHERED_PLAN_FLAG")="Y","True","False") %>'
                                    Enabled="false" />
                            </ItemTemplate>
                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="60px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.EFFECTIVE_DATE" FilterControlAltText="Filter PLANS.EFFECTIVE_DATE column"
                            HeaderText="Plan Eff Date" SortExpression="PLANS.EFFECTIVE_DATE" UniqueName="PLANS.EFFECTIVE_DATE"
                            DataType="System.DateTime" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditplnEffdate" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblplnEffdate" runat="server" Text='<%# Eval("PLANS.EFFECTIVE_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="110px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.TERMINATION_DATE" FilterControlAltText="Filter PLANS.TERMINATION_DATE column"
                            HeaderText="Plan Term Date" SortExpression="PLANS.TERMINATION_DATE" UniqueName="PLANS.TERMINATION_DATE"
                            DataType="System.DateTime" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                            FilterControlWidth="70%">
                            <EditItemTemplate>
                                <asp:Label ID="lblInsplnTermdate" runat="server" Text='<%# Eval("PLANS.TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblplnTermdate" runat="server" Text='<%# Eval("PLANS.TERMINATION_DATE","{0:MM-dd-yyyy}") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="110px" />
                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" Wrap="False" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="PLANS.DESCRIPTION" DataType="System.string"
                            FilterControlAltText="Filter PLANS.DESCRIPTION column" HeaderText="Description"
                            SortExpression="PLANS.DESCRIPTION" UniqueName="PLANS.DESCRIPTION" AutoPostBackOnFilter="true"
                            CurrentFilterFunction="StartsWith" FilterControlWidth="80%">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditPlanDesc" runat="server" Text='<%# Eval("PLANS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblEditPlanDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPlanDesc" runat="server" Text='<%# Eval("PLANS.DESCRIPTION") %>'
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
                        <telerik:GridTemplateColumn DataField="PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE"
                            DataType="System.string" FilterControlAltText="Filter PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE column"
                            HeaderText="Funding" SortExpression="PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE"
                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="80%"
                            UniqueName="PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE">
                            <EditItemTemplate>
                                <asp:Label ID="lblEditPlanFunding" runat="server" SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <InsertItemTemplate>
                                <asp:Label ID="lblInsPlanFunding" runat="server" SkinID="NoBold"></asp:Label>
                            </InsertItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblPlanFunding" runat="server" Text='<%# Eval("PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE") %>'
                                    SkinID="NoBold"></asp:Label>
                            </ItemTemplate>
                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="False"
                                Width="120px" />
                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                        </telerik:GridTemplateColumn>
                        <telerik:GridTemplateColumn DataField="ENR_TRM_EVT_ID" DataType="System.String" FilterControlAltText="Filter ENR_TRM_EVT_ID column"
                            HeaderText="Event Code" SortExpression="ENR_TRM_EVT_ID" UniqueName="ENR_TRM_EVT_ID"
                            AllowFiltering="false" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                            FilterControlWidth="80%">
                            <EditItemTemplate>
                                <telerik:RadComboBox ID="rcbPlanEnrollTerm" runat="server" DropDownWidth="400px"
                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" TabIndex="15" MarkFirstMatch="true"
                                    AllowCustomText="true" Width="120px" AppendDataBoundItems="false" OnClientDropDownOpened="rcbPlanEnrollTerm_OnClientDropDownOpened"
                                    HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbPlanEnrollTerm_OnClientSelectedIndexChanged">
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
                                <asp:Label ID="lblEditEventDesc" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.DESCRIPTION") %>'
                                    SkinID="NoBold"></asp:Label>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:Label ID="lblEventDsec" runat="server" Text='<%# Eval("ENROLL_TERM_EVENTS.DESCRIPTION") %>'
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
                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                            HeaderText="Updated By" SortExpression="LAST_UPDATED_BY" UniqueName="LAST_UPDATED_BY">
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
            <asp:EntityDataSource ID="edsPlanDetails" runat="server" ConnectionString="name=EmploymentEntities"
                DefaultContainerName="EmploymentEntities" EnableDelete="True" EnableFlattening="False"
                EnableInsert="True" EnableUpdate="True" EntitySetName="PLAN_PARTICIPANTS" OrderBy="it.EFFECTIVE_DATE DESC , it.TERMINATION_DATE DESC"
                Include="ENROLL_TERM_EVENTS,PLANS,PLANS.PLAN_FUNDING_TYPES,PLANS.PLAN_TYPES,GROUP_INSURED">
                <%-- Where="it.PTY_ID=@PTY_ID AND it.GRP_INS_ID=@GRP_INS_ID"--%>
                <%-- <WhereParameters>
                    <asp:ControlParameter ControlID="hfSelPtyID" PropertyName="Value" DbType="Int32"
                        Name="PTY_ID" />
                    <asp:ControlParameter ControlID="hfEmpGrpInsID" PropertyName="Value" DbType="Int32"
                        Name="GRP_INS_ID" />
                </WhereParameters>--%>
                <InsertParameters>
                    <asp:ControlParameter ControlID="hfSelPtyID" PropertyName="Value" DbType="Int32"
                        Name="PTY_ID" />
                    <asp:ControlParameter ControlID="hfEmpGrpInsID" PropertyName="Value" DbType="Int32"
                        Name="GRP_INS_ID" />
                    <asp:ControlParameter ControlID="hfSelPlanID" PropertyName="Value" DbType="Int32"
                        Name="PLN_ID" />
                    <asp:Parameter Name="EMPLOYEE_FLAG" DbType="String" DefaultValue="Y" />
                    <asp:Parameter Name="BILLABLE_FLAG" DbType="String" DefaultValue="Y" />
                </InsertParameters>
                <UpdateParameters>
                    <asp:Parameter Name="EMPLOYEE_FLAG" DbType="String" DefaultValue="Y" />
                    <asp:Parameter Name="BILLABLE_FLAG" DbType="String" DefaultValue="Y" />
                </UpdateParameters>
            </asp:EntityDataSource>
            <asp:SqlDataSource ID="sdsPlnPrtEnrollTermEvents" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand="SELECT
	                                                                        ent.enr_trm_evt_id
	                                                                        , ent.event_code
	                                                                        , ent.description                                                                          
                                                                        FROM
	                                                                        Enroll_term_events ent                                                                           
                                                                        WHERE
	                                                                        (show_user_flag= 'Y' AND DECODE (:P_GROUP_COBRA_FLAG, 'N', show_user_pln_flag,show_user_pln_cbr_flag) = 'Y')">
                <SelectParameters>
                    <asp:ControlParameter ControlID="hfPlnCobraFlag" Name="P_GROUP_COBRA_FLAG" DbType="String"
                        PropertyName="value" />
                </SelectParameters>
            </asp:SqlDataSource>
        </td>
    </tr>
    <tr>
        <td align="right">
            <table>
                <tr>
                    <td>
                        <telerik:RadButton ID="rbRules" runat="server" Text="Rules" AutoPostBack="false"
                            OnClientClicked="rbRules_OnClientClicked">
                        </telerik:RadButton>
                        <UC:ucRulesNotes ID="ucRulesNotes" runat="server" />
                    </td>
                </tr>
            </table>
        </td>
    </tr>
    <tr>
        <td>
            <UC:ucPlanSearch ID="ucPlanSearch" runat="server" />
        </td>
    </tr>
</table>
<asp:HiddenField ID="hfPlanRow" runat="server" />
<telerik:RadButton ID="btnClick" runat="server" Style="display: none">
</telerik:RadButton>
<asp:HiddenField ID="hfPlaninsert" runat="server" />
<telerik:RadScriptBlock ID="rdbPlanDetails" runat="server">
    <script language="javascript" type="text/javascript">
        var LockEffError = ""
        var LockError = ""
        var LockInsert = "N"
        var EffFlag = "N"
        var TermEventFlag = "Y"
        var plnEffDate = ""
        var PlnTermDate = ""
        var PlnDesc = ""
        var plnNum = ""
        var plnFunding = ""
        var NotBill = ""
        var CurrentRow = ""
        var currEditRow = ""
        var FlxValFLag = "Y"
        var FlxConFlag = "Y"
        var EnrTrmOpenFlag = "N"
        var SelctPlnId = ""
        var OpenPlnNum
        var PlanSelectFlag = "Y";
        var PlandvCount

        function cvPlnNum_ClientValidationFunction(sender, args) {
            var rcbPlans = $find(sender.id.replace("cvPlnNum", "rcbPlans"));
            if (rcbPlans.get_value() == "") {
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function ibPlanCancelChanges_OnClientClick(sender) {
            var PlanGrid = $find("<%= rgPlanDetails.ClientID %>");
            var PlanChanges = PlanGrid.get_batchEditingManager().hasChanges(PlanGrid.get_masterTableView());

            PlanGrid.get_batchEditingManager().cancelChanges(PlanGrid.get_masterTableView());
            return false
        }

        function lnkPlnClearFilter_OnClientClick(sender) {
            var PlanGrid = $find("<%= rgPlanDetails.ClientID %>");
            var PlanChanges = PlanGrid.get_batchEditingManager().hasChanges(PlanGrid.get_masterTableView());
            if (PlanChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }

        function RebindGridButton_onClientClick(sender) {
            var PlanGrid = $find("<%= rgPlanDetails.ClientID %>");
            var PlanChanges = PlanGrid.get_batchEditingManager().hasChanges(PlanGrid.get_masterTableView());
            if (PlanChanges == true) {
                alert("Please Save or Cancel the Changes");
                return false;
            }
        }
        function PlanInsert_Click(sender) {
            var PlanGrid = $find("<%= rgPlanDetails.ClientID %>");
            var PlanChange = PlanGrid.get_batchEditingManager().hasChanges(PlanGrid.get_masterTableView());
            if (PlanChange == true) {
                alert("Please save or cancel the plan");
                return false;
            }
            if (document.getElementById("<%= hfEmpGrpInsID.clientID %>").value == "") {
                alert("Please select Employment before adding Plans");
                return false;
            }

            var plnGrid = $find("<%= rgPlanDetails.ClientID %>");



            if (document.getElementById("<%= hfPlaninsert.clientID %>").value == "") {

                document.getElementById("<%= hfPlanRow.clientID %>").value = "INSERT"

                plnGrid.get_masterTableView().rebind()
                document.getElementById("<%= hfPlaninsert.clientID %>").value = ""
            }

            return false;

        }
        var PlanDateVal = "Y";
        //        function PlnPrtDates() {
        //            var PlnGrid = $find("<%= rgPlanDetails.ClientID %>");
        //            var PlnEfftCtrl = $telerik.findControl((PlnGrid.get_masterTableView().get_dataItems()[0].get_cell("EFFECTIVE_DATE")), "rdpEffDate").get_id();
        //            var PlnPrtEffDate = $find(PlnEfftCtrl).get_selectedDate();
        //            var PlnPrtTermDate = $find(PlnEfftCtrl.replace("EFFECTIVE_DATE_rdpEffDate", "TERMINATION_DATE_rdpTermDate")).get_selectedDate();
        //            var PlnEffDate = document.getElementById(PlnEfftCtrl.replace("EFFECTIVE_DATE_rdpEffDate", "PLANS.EFFECTIVE_DATE_lblEditplnEffdate")).innerHTML
        //            var PlnTermDate = document.getElementById(PlnEfftCtrl.replace("EFFECTIVE_DATE_rdpEffDate", "PLANS.TERMINATION_DATE_lblInsplnTermdate")).innerHTML
        //            if (LockInsert == "Y") {
        //                if ((PlnPrtEffDate != "") && (PlnPrtEffDate != null) && (PlnTermDate != "") && (PlnEffDate != "")) {
        //                    wsBackStage.validate_part_dates(PlnPrtEffDate.format("MM-dd-yyyy"), PlnPrtTermDate, new Date(PlnEffDate).format("MM-dd-yyyy"), new Date(PlnTermDate).format("MM-dd-yyyy"), validate_part_datesSuccess, validate_part_datesFailure);
        //                }
        //            }


        //            function validate_part_datesSuccess(result) {

        //                if (result == "SUCCESS") {
        //                    PlanDateVal = "N"
        //                    PlanCommanValidations();
        //                }
        //                else {
        //                    alert(result);


        //                }
        //            }
        //            function validate_part_datesFailure(result) {
        //                alert(result.get_message());

        //            }

        //        }
        function ucPlansValidation() {

            var PlanGrid = $find("<%= rgPlanDetails.ClientID %>");
            var ExtractChanges = PlanGrid.get_batchEditingManager()._extractChangesString(PlanGrid.get_masterTableView());
            var Rows = ExtractChanges.split(";.;");
            var TermDate = ""
            var PlnPrtID = ""
            var TermEvent = ""
            var GrpID = document.getElementById("<%= hfEmpGrpID.clientID %>").value;

            for (var Item = 0; Item < Rows.length - 1; Item++) {
                if (PlanGrid.get_batchEditingManager()._changes.ucPlanDetails_rgPlanDetails_ctl00[Rows[Item].split(",.,")[0].split("(")[1]].TERMINATION_DATE != undefined) {
                    TermDate = PlanGrid.get_batchEditingManager()._changes.ucPlanDetails_rgPlanDetails_ctl00[Rows[Item].split(",.,")[0].split("(")[1]].TERMINATION_DATE.value
                }
                else if (PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)] != undefined) {
                    TermDate = PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)].getDataKeyValue("TERMINATION_DATE");
                }
                else {
                    TermDate = null
                }
                if (PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)].getDataKeyValue("PLN_PRT_ID") != undefined) {
                    PlnPrtID = PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)].getDataKeyValue("PLN_PRT_ID");
                }
                else {
                    PlnPrtID = document.getElementById("<%= hfPlnPartID.clientID %>").value;
                }

                if (PlanGrid.get_batchEditingManager()._changes.ucPlanDetails_rgPlanDetails_ctl00[Rows[Item].split(",.,")[0].split("(")[1]].ENR_TRM_EVT_ID != undefined) {

                    TermEvent = PlanGrid.get_batchEditingManager()._changes.ucPlanDetails_rgPlanDetails_ctl00[Rows[Item].split(",.,")[0].split("(")[1]].ENR_TRM_EVT_ID.value
                }

                else if (PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)] != undefined) {

                    if (PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)].getDataKeyValue("ENR_TRM_EVT_ID") != undefined) {
                        TermEvent = PlanGrid.get_masterTableView().get_dataItems()[Rows[0].substring(2, 3)].getDataKeyValue("ENR_TRM_EVT_ID");
                    }
                    else {
                        TermEvent = "";
                    }

                }
                else {
                    TermEvent = "";
                }
            }

            var TermDatevalue
            if ((TermDate != null) && (TermDate != "")) {
                TermDatevalue = (new Date(TermDate).format("MM-dd-yyyy"))
            }
            else {
                TermDatevalue = ""
            }

            if (TermEventFlag == "Y") {
                wsBackStage.validate_emp_pln_prt_cobra(TermDatevalue, GrpID, PlnPrtID, TermEvent,
                  function validate_emp_pln_prt_cobraSuccess(result) {
                      if (result == "SUCCESS") {
                          TermEventFlag = "N";
                          document.getElementById("<%= hfplnCobraVal.clientID %>").value = ""
                          PlanCommanValidations();

                      }
                      else {

                          alert(result);

                          if (result == "When you save this record, the system will terminate this plan for the dependants, if any") {
                              PlanCommanSave();
                              document.getElementById("<%= hfplnCobraVal.clientID %>").value = ""
                          }
                          else {
                              document.getElementById("<%= hfplnCobraVal.clientID %>").value = result;
                          }


                      }
                  }, function validate_emp_pln_prt_cobraFailure(result) {
                      alert(result.get_message());

                  });
                return false;

            }


        }
        function rdpEffDate_OnKeyPress(sender, args) {
            EffFlag = "Y"
            document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = ""

        }
        function rdpEffDate_OnPopupOpening(sender, args) {
            EffFlag = "Y"
            document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = ""

        }

        function rdpEffDate_OnValueChanged(sender, args) {
            if (EffFlag == "Y") {
                var PlnPrtEffDate = sender.get_selectedDate();
                ucLocationEffDate(sender.get_selectedDate());
                ucNetWorkEffDate(sender.get_selectedDate());
                ucCoverageEffDate(sender.get_selectedDate());
            }
            senderID = sender.get_id();
            var PlnPrtTermCtrl = senderID.replace("EFFECTIVE_DATE_rdpEffDate", "TERMINATION_DATE_rdpTermDate");
            var PlnEffCtrl = senderID.replace("EFFECTIVE_DATE_rdpEffDate", "PLANS.EFFECTIVE_DATE_lblEditplnEffdate");
            var PlnTermCtrl = senderID.replace("EFFECTIVE_DATE_rdpEffDate", "PLANS.TERMINATION_DATE_lblInsplnTermdate");

            var PlnPrtTermDate = $find(PlnPrtTermCtrl).get_selectedDate();
            var PlnEffDate = document.getElementById(PlnEffCtrl.replace("_dateInput", "")).innerHTML.replace(/-/g, "/");
            var PlnTermDate = document.getElementById(PlnTermCtrl.replace("_dateInput", "")).innerHTML.replace(/-/g, "/");
            var PlnUserEdit = document.getElementById("<%= hfPlanUserEdit.clientID %>").value
            if ((PlnPrtEffDate != "") && (PlnPrtEffDate != null)) {
                if (EffFlag == "Y") {
                    EffFlag = "N";
                    if (PlnPrtTermDate != null) {

                        if ((new Date(PlnPrtTermDate)) < (new Date(PlnPrtEffDate))) {
                            if (PlnUserEdit == "FALSE") {
                                alert("Can not enter date out of range of plan.  Please contact administrator");
                                document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = "Can not enter date out of range of plan.  Please contact administrator";

                            }

                            else {
                                if (PlnUserEdit == "TRUE") {
                                    document.getElementById("<%= hfPlnTermVal.clientID %>").value = "";
                                    document.getElementById("<%= hfPlnEffDateVal.clientID%>").value = "";
                                }
                            }
                        }

                        else if ((new Date(PlnPrtEffDate)) < (new Date(PlnEffDate))) {
                            alert("Effective date should be within the range of plan");
                            document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = "Effective date should be within the range of plan";

                        }
                        else {
                            if ((new Date(PlnPrtEffDate)) > (new Date(PlnTermDate))) {

                                alert("The participants dates should be effective and termed with in the plan dates");
                                document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = "The participants dates should be effective and termed with in the plan dates";

                            }


                        }
                    }
                    else if ((new Date(PlnPrtEffDate)) < (new Date(PlnEffDate))) {
                        alert("Effective date should be within the range of plan");
                        document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = "Effective date should be within the range of plan";

                    }
                    else {

                        if ((new Date(PlnPrtEffDate)) > (new Date(PlnTermDate))) {

                            alert("The participants dates should be effective and termed with in the plan dates");
                            document.getElementById("<%= hfPlnEffDateVal.clientID %>").value = "The participants dates should be effective and termed with in the plan dates";

                        }


                    }

                }

            }


        }
        function rdpTermDate_OnKeyPress(sender, args) {
            LockInsert = "Y"
        }
        function rdpTermDate_OnPopupOpening(sender, args) {
            LockInsert = "Y"
        }



        function rdpTermDate_OnValueChanged(sender, args) {
            var EnTermDate = sender.get_selectedDate();

            var senderID = sender.get_id();
            var PlnPrtEffDate = senderID.replace("TERMINATION_DATE_rdpTermDate", "EFFECTIVE_DATE_rdpEffDate");

            var plnEffDate = senderID.replace("TERMINATION_DATE_rdpTermDate", "PLANS.EFFECTIVE_DATE_lblEditplnEffdate");
            var PlnTermDate = senderID.replace("TERMINATION_DATE_rdpTermDate", "PLANS.TERMINATION_DATE_lblInsplnTermdate");
            var EnrEffDate = $find(PlnPrtEffDate).get_selectedDate();

            var PlnEffValue = document.getElementById(plnEffDate.replace("_dateInput", "")).innerHTML.replace(/-/g, "/");
            var PlnTermValue = document.getElementById(PlnTermDate.replace("_dateInput", "")).innerHTML.replace(/-/g, "/");
            
            ucLocationTermDate(sender.get_selectedDate());
            ucNetWorkTermDate(sender.get_selectedDate());
            ucCoverageTermDate(sender.get_selectedDate());
            if (LockInsert == "Y") {
                LockInsert = "N"
                if ((EnTermDate != "") && (EnTermDate != null) && (PlnEffValue != "") && (PlnTermValue != "") && (EnrEffDate != "")) {
                    wsBackStage.validate_part_dates(EnrEffDate.format("MM-dd-yyyy"), EnTermDate, new Date(PlnEffValue).format("MM-dd-yyyy"), new Date(PlnTermValue).format("MM-dd-yyyy"), validate_part_datesSuccess, validate_part_datesFailure);
                    return false;

                }
            }
            function validate_part_datesSuccess(result) {

                if (result == "SUCCESS") {
                    LockInsert = "N";
                    document.getElementById("<%= hfPlnTermVal.clientID %>").value = "";

                }
                else {
                    alert(result);
                    document.getElementById("<%= hfPlnTermVal.clientID %>").value = result;
                    LockInsert = "N";

                }
            }
            function validate_part_datesFailure(result) {
                alert(result.get_message());

            }
        }


        function rgPlanDetails_OnBatchEditOpening(sender, args) {

            var PlnGrid = $find("<%= rgPlanDetails.ClientID %>").get_masterTableView();
            rgPlanDetails_OnGridCreated(sender, '');


        }
        function rgPlanDetails_OnBatchEditOpened(sender, args) {
            rgPlanDetails_OnGridCreated(sender, '');
            EnrTrmOpenFlag = "N";
            if (args.get_columnUniqueName() === "ENR_TRM_EVT_ID") {
                var PlnCell = args.get_cell();
                var PlnEnrTrm = $telerik.findControl(PlnCell, "rcbPlanEnrollTerm")

                if (PlnEnrTrm.get_text() == "") {
                    PlnEnrTrm.clearSelection();
                }
            }
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgPlanDetails.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgPlanDetails.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgPlanDetails.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "hidden";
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
            if ($telerik.findElement(args.get_cell(), "divInsPlan") != null) {

                if (sender.MasterTableView._dataItems.length == 1) {
                    PlandvCount = 1;
                }
                else {
                    PlandvCount = 2;
                }

                if (PlandvCount == 1) {
                    $telerik.findElement(args.get_cell(), "divInsPlan").style.padding = "25px 1px 1px 1px";
                }
                else {
                    $telerik.findElement(args.get_cell(), "divInsPlan").style.padding = "1px 1px 1px 1px";
                }

            }


        }

        function rgPlanDetails_OnBatchEditClosed(sender, args) {
            if (args.get_row().id.indexOf("-") != -1) {
                for (var i = 0; i < $find('<%= rgPlanDetails.ClientID%>').get_masterTableView().get_dataItems().length; i++) {
                    var row = $find('<%= rgPlanDetails.ClientID%>').get_masterTableView().get_dataItems()[i];
                    if (row.get_itemIndexHierarchical().indexOf("-") != -1)
                        $find('<%= rgPlanDetails.ClientID%>').get_masterTableView().getCellByColumnUniqueName(row, "DeleteCommandColumn").style.visibility = "";
                    else
                        break;
                }
            }
        }
        function rgPlanDetails_OnRowClick(sender, eventArgs) {

            var PlnGrid = $find("<%= rgPlanDetails.ClientID %>").get_masterTableView();

            if (eventArgs.get_itemIndexHierarchical() > -1) {
                document.getElementById("<%= hfCurrentRow.ClientID %>").value = PlnGrid.get_selectedItems(0)[0]._itemIndex
            }
            if (eventArgs.get_itemIndexHierarchical() > -1) {

            }
            else {
                grpUsgGridMode = "Insert"


            }

        }


        function rgPlanDetails_OnCommand(sender, args) {

            var Grid = $find("<%= rgPlanDetails.ClientID %>");
            var rgPlanDetails = $find(sender.get_id());
            editedIndex = args.get_commandArgument();

            var PlanChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            if (args.get_commandName() == "Filter") {
                if (PlanChanges == true) {
                    alert("Please Save or Cancel the Changes");
                    args.set_cancel(true);
                }
            }

        }




        function rgPlanDetails_OnRowSelected(sender, args) {
            var Index = args.get_itemIndexHierarchical();


            CurrentRow = $find("<%= rgPlanDetails.ClientID%>").get_selectedItems()[0];
            $find("<%= rgPlanDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();

        }
        function rgPlanDetails_OnRowSelecting(sender, eventArgs) {
            var PlanGridChanges = sender.get_batchEditingManager().hasChanges(sender.get_masterTableView());
            var Row = eventArgs.get_itemIndexHierarchical();

            if (Row == -1) {
                eventArgs.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;
                eventArgs.set_cancel(true);

            }
            else if (Row == document.getElementById("<%= hfCurrentRow.ClientID %>").value) {
                eventArgs.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;

            }
            else if (PlanGridChanges == true) {
                eventArgs.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = false;

            }
            else {
                eventArgs.get_tableView().get_owner().ClientSettings.EnablePostBackOnRowClick = true;
            }

        }


        function rcbPlans_OnClientDropDownOpening(sender, args) {

        }
        function rcbPlans_OnClientItemsRequesting(sender, args) {
            args.get_context()["GrpID"] = document.getElementById("<%= hfEmpGrpID.ClientID %>").value;
            args.get_context()["matchStr"] = sender.get_text();


        }
        var KeyPersskey = "Y";
        function rcbPlans_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "38" || args.get_domEvent().keyCode == "40") {

                    sender.set_value(sender.get_highlightedItem().get_value());
                    KeyPersskey = "N"
                }
            }
        }
        function OnClientSelectedIndexChanging(sender, args) {
            args.get_item().set_text(args.get_item().get_attributes().getAttribute("plnNum"));
        }
        function rcbPlans_OnClientItemsRequested(sender, args) {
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
        function rcbPlans_OnClientDropDownClosed(sender, args) {
            PlanSelectFlag = "Y";

        }

        function rcbPlans_OnClientDropDownOpened(sender, args) {
            PlanSelectFlag = "N";
            if (sender.get_selectedItem() != null) {
                SelctPlnId = sender.get_selectedItem().get_value();
            }
            OpenPlnNum = "Y";
        }


        function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
            var rcbPlans = sender.get_id();
            var senderID = sender.get_id();


            if ((PlanSelectFlag == "N") || (KeyPersskey == "N")) {
                KeyPersskey = "Y";
                if (PlnId != sender.get_selectedItem().get_value()) {
                    var PlnValue
                    var EffDate
                    var Descrip
                    var PlnId
                    var BillableFlag
                    PlnValue = sender.get_selectedItem().get_attributes().getAttribute("plnNum");
                    EffDate = sender.get_selectedItem().get_attributes().getAttribute("EffDate");
                    Descrip = sender.get_selectedItem().get_attributes().getAttribute("Descrip");
                    TermDate = sender.get_selectedItem().get_attributes().getAttribute("TermDate");
                    BillableFlag = sender.get_selectedItem().get_attributes().getAttribute("BillFlag");
                    PlnId = sender.get_selectedItem().get_value();

                    var CtrlPlnEffDate = senderID.replace("PLANS.PLN_NUM_Insert_rcbPlans", "PLANS.EFFECTIVE_DATE_lblEditplnEffdate");
                    var CtrlPlnTermDate = senderID.replace("PLANS.PLN_NUM_Insert_rcbPlans", "PLANS.TERMINATION_DATE_lblInsplnTermdate");
                    var CtrlPlnDesc = senderID.replace("PLANS.PLN_NUM_Insert_rcbPlans", "PLANS.DESCRIPTION_Insert_lblEditPlanDesc");
                    var CtrlBillFlag = senderID.replace("PLANS.PLN_NUM_Insert_rcbPlans", "PLANS.NON_BILLABLE_FLAG_Insert_cbNotBill");
                    document.getElementById(CtrlPlnEffDate).innerHTML = EffDate;
                    document.getElementById(CtrlPlnTermDate).innerHTML = TermDate;
                    document.getElementById(CtrlPlnDesc).innerHTML = Descrip;
                    document.getElementById("<%= hfSelPlanID.ClientID %>").value = PlnId;
                    if (BillableFlag == "Y") {
                        document.getElementById(CtrlBillFlag).checked = true
                    }
                    else {
                        document.getElementById(CtrlBillFlag).checked = false
                    }
                    ucNetwork(PlnId);
                    ucCoverage(PlnId);
                    ucLocationPlnId(PlnId);
                    if (sender.get_text() != "") {
                        if (PlnId != SelctPlnId) {
                            if (OpenPlnNum == "Y") {
                                var PlnEffDate = sender.get_id().replace("PLANS.PLN_NUM_Insert_rcbPlans", "EFFECTIVE_DATE_rdpEffDate");
                                $find(PlnEffDate).clear()
                                OpenPlnNum = "N";
                            }
                        }
                    }
                }
            }
        }
        function rcbPlans_OnClientSelectedIndexChanging(sender, args) {
            args.get_item().set_text(args.get_item().get_attributes().getAttribute("plnNum"));
        }



        function ucPlanDetails() {
            $find("<%= rgPlanDetails.ClientID %>").get_masterTableView().rebind();
        }


        function rcbPlanEnrollTerm_OnClientSelectedIndexChanged(sender, eventArgs) {
            if (sender.get_text() != "") {
                if (EnrTrmOpenFlag == "Y") {
                    var rcbPlanEnrollTerm = sender.get_id();
                    var senderID = sender.get_id();
                    var SelValue = sender.get_value();
                    var lblTermDesc = eventArgs.get_item().get_element().getElementsByTagName("span")[1].innerHTML;
                    document.getElementById(sender.get_id().replace("ENR_TRM_EVT_ID_rcbPlanEnrollTerm", "ENROLL_TERM_EVENTS.DESCRIPTION_lblEditEventDesc")).innerHTML = lblTermDesc;
                    EnrTrmOpenFlag = "N";
                }
            }
        }

        function rcbPlanEnrollTerm_OnClientDropDownOpened(sender, args) {
            EnrTrmOpenFlag = "Y";

        }

        function OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_text(sender.get_highlightedItem().get_text());
                }
            }
        }
        function imgFindPlan_OnClientClick(sender) {
            var GrpId = document.getElementById("<%= hfEmpGrpID.ClientID %>").value;
            document.getElementById("<%= ucPlanSearch.ClientID %>" + "_hfPlanSeaGrpID").value = GrpId;
            currEditRow = $find("<%= rgPlanDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow();
            plnNum = sender.id.replace("imgbtnFindPlan", "rcbPlans");
            plnEffDate = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindPlan", "PLANS.EFFECTIVE_DATE_lblEditplnEffdate");
            PlnTermDate = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindPlan", "PLANS.TERMINATION_DATE_lblInsplnTermdate");
            PlnDesc = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindPlan", "PLANS.DESCRIPTION_Insert_lblEditPlanDesc");
            plnFunding = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindPlan", "FUNDINGTYPES_Insert_lblInsPlanFunding");
            NotBill = sender.id.replace("PLANS.PLN_NUM_Insert_imgbtnFindPlan", "PLANS.NON_BILLABLE_FLAG_Insert_cbNotBill");
            ucPlanSearch("<%= rgPlanDetails.ClientID %>");
            return false;
        }


        function rgPlanDetails_OnGridCreated(sender, args) {
            var scrollArea = sender.GridDataDiv;
            var dataHeight = sender.get_masterTableView().get_element().clientHeight;

            if (300 > dataHeight) {
                scrollArea.style.height = dataHeight + 12 + "px";
            }
            else {
                scrollArea.style.height = (350 * 0.67) + "px";
            }

        }
        function ucPlanSearchReturn(GridCtrlID, PlnID, PlanNum, PlanEff, PlanTerm, Desc, PlanFunding, cbNotBillValue) {
            if ($find("<%= rgPlanDetails.ClientID%>").get_batchEditingManager().get_currentlyEditedRow() == null) {
                $find("<%= rgPlanDetails.ClientID%>").get_batchEditingManager().openRowForEdit(currEditRow);
            }

            var PlanGrid = $find("<%= rgPlanDetails.ClientID%>").get_masterTableView();
            $find(plnNum).set_text(PlanNum);
            document.getElementById(plnEffDate).innerHTML = PlanEff;
            document.getElementById(PlnTermDate).innerHTML = PlanTerm;
            document.getElementById(PlnDesc).innerHTML = Desc;
            document.getElementById(plnFunding).innerHTML = PlanFunding;
            document.getElementById("<%= hfSelPlanID.ClientID %>").value = PlnID;

            if (cbNotBillValue == "Y") {
                document.getElementById(NotBill).checked = true
            }
            else {
                document.getElementById(NotBill).checked = false
            }
            ucNetwork(PlnID);
            ucCoverage(PlnID);
            ucLocationPlnId(PlnID)

        }




        function rbRules_OnClientClicked(sender) {
            ucRuleNotes()
            return false;
        }

    </script>
</telerik:RadScriptBlock>
<asp:HiddenField ID="hfSelPtyID" runat="server" />
<asp:HiddenField ID="hfPlnPartID" runat="server" />
<asp:HiddenField ID="hfBenPlnPrtId" runat="server" />
