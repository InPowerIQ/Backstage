<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CallFire.aspx.vb" Inherits="PM_CallFire" %>

<%@ Register Src="~/Tools/ucSelectStudent.ascx" TagName="SelectStudent" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucAddress.ascx" TagName="ucAddress" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfo.ascx" TagName="ucInsuranceCarrier" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />    
</head>
<body>
    <form id="form1" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCallFire" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCallFire" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCallFire" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCallFire">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCallFire" LoadingPanelID="ralpCallFire" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblBillOption">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblBillOption" LoadingPanelID="ralpCallFire" />
                        <telerik:AjaxUpdatedControl ControlID="lblError" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCallFire" runat="server">
            <script type="text/javascript">
                // For all textbox controls
                var SelectedIndex;
                var AllowRowSelect = "Y";
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function pageLoad() {
                    GridCreated();
                }

                function ibSearchCustomer_OnClientClick(sender) {
                    ucSelectStudents("");
                    return false;
                }

                function ucSelStudentWindowClose() {
                }

                function ucSelectedStudentDetails(SelStuID) {                         
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = "";
                    document.getElementById("<%= ucInsuranceCar.FindControl("hfStudentid").ClientID%>").value = "";
                    document.getElementById("<%= hfSelStuID.ClientID %>").value = SelStuID;
                    document.getElementById("<%= btnSelStudent.ClientID %>").click();
                }

                function rtsCallFire_OnClientTabSelected(sender, args) {
                    if (args.get_tab().get_value() == "Insurance") {
                        rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceCar.ClientID %>" + "_rgInsurance"), '');
                    }

                    if (args.get_tab().get_value() == "Calls") {
                        GridCreated();
                    }
                }

                function rpbStudents_OnClientItemCollapse(sender, args) {
                    if (document.getElementById("<%= hfSelStuID.ClientID %>").value != "")
                        args.get_item().set_text("Student - " + $find("<%= rtbStudentID.ClientID %>").get_value() + " / " + $find("<%= rtbLastName.ClientID %>").get_value() + "," + $find("<%= rtbFirstName.ClientID %>").get_value());
                }

                function GridCreated() {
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

                    var otherCtrlHt = 300;
                    var decidedHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = $find("<%= rgCallFire.ClientID %>").GridDataDiv;
                    var dataHeight = $find("<%= rgCallFire.ClientID %>").get_masterTableView().get_element().clientHeight;
                    var callHt = decidedHt * 0.50;
                    var callStatusHt = decidedHt * 0.50;

                    if (callHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgCallFire.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgCallFire.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = callHt + "px";
                        $find("<%= rgCallFire.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgCallFire.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgCallFire.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }

                    var scrollArea = $find("<%= rgCallStatus.ClientID %>").GridDataDiv;
                    var dataHeight = $find("<%= rgCallStatus.ClientID %>").get_masterTableView().get_element().clientHeight;

                    if (callStatusHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgCallStatus.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgCallStatus.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = callStatusHt + "px";
                        $find("<%= rgCallStatus.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if ($find("<%= rgCallStatus.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgCallStatus.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    GridCreated();
                    rgInsuranceInfo_OnGridCreated($find("<%= ucInsuranceCar.ClientID %>" + "_rgInsurance"), '');
                }


                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("lnkBackImg") >= 0)
                        || (args.get_eventTarget().indexOf("lnkFrontImg") >= 0)
                        )
                        args.set_enableAjax(false);

                }

             
                function radgrid_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }
                function radgrid_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y"
                        }
                    }
                }

                function AddNewButton_OnClientClick(sender, args) {
                    if (document.getElementById("<%= hfSelStuID.ClientID %>").value == "") {
                        alert("Please select Student");
                        return false;
                    }
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                        alert("Please Save or Cancel the changes");
                        return false;
                    }
                }
                function radgrid_OnCommand(sender, args) {
                    if (args.get_commandName() == "Edit") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "yes") {
                            alert("Please Save or Cancel the changes");
                            args.set_cancel(true);
                        }
                    }
                }
              
                
       
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCallFire" runat="server" width="100%">
            <tr>
                <td>
                    <telerik:RadPanelBar ID="rpbStudents" runat="server" Width="100%" OnClientItemCollapse="rpbStudents_OnClientItemCollapse">
                        <Items>
                            <telerik:RadPanelItem Text="Student" Value="0" Font-Bold="true" Expanded="true" Width="100%">
                                <ContentTemplate>
                                    <div>
                                        <table>
                                            <tr>
                                                <td rowspan="2" valign="top">
                                                    <asp:ImageButton ID="ibSearchCustomer" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                        Width="18px" Height="18px" OnClientClick="return ibSearchCustomer_OnClientClick(this);" />
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblStudentID" runat="server" Text="Student ID">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbStudentID" runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblLastName" runat="server" Text="Last Name">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbLastName" runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbFirstName" runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbDOB" runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <%-- <td>
                                                    <asp:Label ID="lblCell" runat="server" Text="Cell">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadMaskedTextBox ID="rmtCell" runat="server" Mask="###-###-####" PromptChar=" "
                                                        ReadOnly="true">
                                                    </telerik:RadMaskedTextBox>
                                                </td>--%>
                                            </tr>
                                            <tr>
                                                <td>
                                                    <asp:Label ID="lblCell" runat="server" Text="Cell">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadMaskedTextBox ID="rmtCell" runat="server" Mask="###-###-####" PromptChar=" "
                                                        ReadOnly="true">
                                                    </telerik:RadMaskedTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td>
                                                    <telerik:RadTextBox ID="rtbGrpNum" runat="server" ReadOnly="true">
                                                    </telerik:RadTextBox>
                                                </td>
                                                <td>
                                                    <asp:Label ID="lblGrpName" runat="server" Text="Group Name">
                                                    </asp:Label>
                                                </td>
                                                <td colspan="3">
                                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="350px">
                                                    </telerik:RadTextBox>
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </ContentTemplate>
                            </telerik:RadPanelItem>
                        </Items>
                    </telerik:RadPanelBar>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadTabStrip ID="rtsCallFire" runat="server" ResolvedRenderMode="Classic"
                        SelectedIndex="0" MultiPageID="rmpCallFire" Width="100%" OnClientTabSelected="rtsCallFire_OnClientTabSelected">
                        <Tabs>
                            <telerik:RadTab Text="Calls" Value="Calls" PageViewID="rpvCalls" Selected="True">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Demographics" Value="Demographics" PageViewID="rpvDemographics">
                            </telerik:RadTab>
                            <telerik:RadTab Text="Insurance" Value="Insurance" PageViewID="rpvInsurance">
                            </telerik:RadTab>
                        </Tabs>
                    </telerik:RadTabStrip>
                    <telerik:RadMultiPage ID="rmpCallFire" runat="server" SelectedIndex="0" Width="100%">
                        <telerik:RadPageView ID="rpvCalls" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblCallsLegend" runat="server" Text="Calls"></asp:Label>
                                            </legend>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCallFire" runat="server" AutoGenerateColumns="False" AllowAutomaticDeletes="True"
                                                            AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                                                            DataSourceID="edsCalls" Width="100%">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                            <ClientSettings EnablePostBackOnRowClick="true">
                                                                <ClientEvents OnCommand="radgrid_OnCommand" OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <MasterTableView DataSourceID="edsCalls" AllowSorting="true" DataKeyNames="MI_CALL_ID"
                                                                AllowMultiColumnSorting="true" CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                                <CommandItemSettings AddNewRecordText="Add Call" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblCallFire" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px;">
                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                    ToolTip="Add Call" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkAddUser" runat="server" Text="Add Call" CommandName="InitInsert"
                                                                                    ToolTip="Add Call" OnClientClick="return AddNewButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkClearFilterUser" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkShowHideFilterUser" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                        UniqueName="EditCommandColumn">
                                                                        <ItemStyle Width="45px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                        <HeaderStyle Width="45px" Wrap="false" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                                                        HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" FilterControlWidth="80%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadComboBox ID="rcbEStatus" runat="server" Width="80%" SelectedValue='<%# Bind("STATUS") %>'
                                                                                TabIndex="1">
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="NEW" Value="NEW" />
                                                                                    <telerik:RadComboBoxItem Text="CALLED" Value="CALLED" />
                                                                                    <telerik:RadComboBoxItem Text="CLOSED" Value="CLOSED" />
                                                                                    <telerik:RadComboBoxItem Text="UTAB" Value="UTAB" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblIStatus" SkinID="NoBold" runat="server" Text='<%# Eval("STATUS") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="15%" />
                                                                        <ItemStyle VerticalAlign="Top" Width="15%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="REASON" FilterControlAltText="Filter REASON column"
                                                                        HeaderText="Reason" SortExpression="REASON" UniqueName="REASON" FilterControlWidth="80%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbEReason" runat="server" Text='<%# Bind("REASON") %>' MaxLength="4000"
                                                                                TabIndex="2" TextMode="MultiLine" Height="40px" Width="95%">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblReasonStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvReason" runat="server" ControlToValidate="rtbEReason"
                                                                                ErrorMessage="Please enter Reason" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblIReason" runat="server" SkinID="NoBold" Text='<%# Eval("REASON") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="45%" />
                                                                        <ItemStyle VerticalAlign="Top" Width="45%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="PHONE_NUMBER" FilterControlAltText="Filter PHONE_NUMBER column"
                                                                        HeaderText="Phone" SortExpression="PHONE_NUMBER" UniqueName="PHONE_NUMBER" FilterControlWidth="80%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbEPhNumer" Width="80%" runat="server" Text='<%# Bind("PHONE_NUMBER") %>'
                                                                                TabIndex="3" MaxLength="20">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblPhNumberStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvPhNumber" runat="server" ControlToValidate="rtbEPhNumer"
                                                                                ErrorMessage="Please enter Phone" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblIPhNumber" runat="server" SkinID="NoBold" Text='<%# Eval("PHONE_NUMBER") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="15%" />
                                                                        <ItemStyle VerticalAlign="Top" Width="15%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="NO_OF_ATTEMPTS" DataType="System.Int32" FilterControlAltText="Filter NO_OF_ATTEMPTS column"
                                                                        HeaderText="Attempts" SortExpression="NO_OF_ATTEMPTS" UniqueName="NO_OF_ATTEMPTS"
                                                                        FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadNumericTextBox ID="rntbNoOfAttmpt" runat="server" Width="80%" text='<%# Bind("NO_OF_ATTEMPTS") %>'
                                                                                TabIndex="4" MaxLength="10" Style="text-align: right;">
                                                                                <NumberFormat DecimalDigits="0" />
                                                                            </telerik:RadNumericTextBox>
                                                                            <asp:Label ID="lblNoOfAttemptStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvNoOfAttempt" runat="server" ControlToValidate="rntbNoOfAttmpt"
                                                                                ErrorMessage="Please enter Attempts" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblINoOfAttmpt" runat="server" SkinID="NoBold" Text='<%# Eval("NO_OF_ATTEMPTS") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="15%" />
                                                                        <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="15%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                        UniqueName="DeleteColumn" ConfirmTextFields="REASON" ConfirmTextFormatString="Are you sure you want to delete this Call - '{0}'?">
                                                                        <ItemStyle Width="25px" HorizontalAlign="Center" CssClass="MyImageButton" VerticalAlign="Top"
                                                                            Wrap="false" />
                                                                        <HeaderStyle Width="25px" Wrap="false" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:EntityDataSource ID="edsCalls" runat="server" DefaultContainerName="PMAdminEntities"
                                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                            EntitySetName="MISSING_INFO_CALLS" OrderBy="it.MI_CALL_ID Desc">
                                                        </asp:EntityDataSource>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblCallStatusLegend" runat="server" Text="Call Status"></asp:Label>
                                            </legend>
                                            <table width="100%">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgCallStatus" runat="server" AutoGenerateColumns="False" AllowAutomaticDeletes="True"
                                                            AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowSorting="True"
                                                            DataSourceID="edsCallFireStatus" Width="100%" AllowFilteringByColumn="false">
                                                            <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                                                            <ClientSettings>
                                                                <ClientEvents OnCommand="radgrid_OnCommand" OnRowClick="radgrid_OnRowClick" OnRowSelecting="radgrid_OnRowSelecting" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <Selecting AllowRowSelect="true" />
                                                            </ClientSettings>
                                                            <MasterTableView DataSourceID="edsCallFireStatus" DataKeyNames="CALL_FIRE_STATUS_ID"
                                                                CommandItemDisplay="Top" EditMode="InPlace" Width="100%">
                                                                <CommandItemSettings AddNewRecordText="Add Call Status" />
                                                                <CommandItemTemplate>
                                                                    <table id="tblCallStatus" runat="server" width="100%">
                                                                        <tr>
                                                                            <td style="width: 20px;">
                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                    CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                                                            </td>
                                                                            <td style="white-space: nowrap;">
                                                                                <asp:LinkButton ID="lnkAddUser" runat="server" Text="Add Call Status" CommandName="InitInsert"
                                                                                    OnClientClick="return AddNewButton_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkClearFilterUser" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkShowHideFilterUser" runat="server" Text="Show Filter" CommandName="ShowFilter">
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
                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Save"
                                                                        UniqueName="EditCommandColumn">
                                                                        <ItemStyle Width="45px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                        <HeaderStyle Width="45px" Wrap="false" />
                                                                    </telerik:GridEditCommandColumn>
                                                                    <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                                                        HeaderText="Status" SortExpression="STATUS" UniqueName="STATUS" FilterControlWidth="80%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <InsertItemTemplate>
                                                                            <asp:Label ID="lblIStatus" runat="server" SkinID="NoBold" Text="TRANSFER"></asp:Label>
                                                                        </InsertItemTemplate>
                                                                        <EditItemTemplate>
                                                                            <asp:Label ID="lblEStatus" runat="server" SkinID="NoBold" Text='<%# Bind("STATUS") %>'></asp:Label>
                                                                            <%--                                                                            <telerik:RadComboBox ID="rcbEStatus" runat="server" SelectedValue='<%# Bind("STATUS") %>'>
                                                                                <Items>
                                                                                    <telerik:RadComboBoxItem Text="BUSY" Value="BUSY" />
                                                                                    <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" Selected="true" />
                                                                                    <telerik:RadComboBoxItem Text="AM" Value="AM" />
                                                                                    <telerik:RadComboBoxItem Text="NOANSWER" Value="NOANSWER" />
                                                                                    <telerik:RadComboBoxItem Text="ERROR" Value="ERROR" />
                                                                                    <telerik:RadComboBoxItem Text="REJECTED" Value="REJECTED" />
                                                                                    <telerik:RadComboBoxItem Text="LA" Value="LA" />
                                                                                </Items>
                                                                            </telerik:RadComboBox>
                                                                            --%>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblIStatus" runat="server" SkinID="NoBold" Text='<%# Eval("STATUS") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="15%" />
                                                                        <ItemStyle VerticalAlign="Top" Width="15%" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn DataField="CALL_MEMO" FilterControlAltText="Filter CALL_MEMO column"
                                                                        HeaderText="Call Memo" SortExpression="CALL_MEMO" UniqueName="CALL_MEMO" FilterControlWidth="80%"
                                                                        AutoPostBackOnFilter="true">
                                                                        <EditItemTemplate>
                                                                            <telerik:RadTextBox ID="rtbECallMemo" runat="server" Text='<%# Bind("CALL_MEMO") %>'
                                                                                TabIndex="1" MaxLength="2000" TextMode="MultiLine" Height="40px" Width="95%">
                                                                            </telerik:RadTextBox>
                                                                            <asp:Label ID="lblCallMemoStar" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                                            <asp:RequiredFieldValidator ID="rfvCallMemo" runat="server" ControlToValidate="rtbECallMemo"
                                                                                ErrorMessage="Please enter Call Memo" Display="Dynamic" ForeColor="Red"></asp:RequiredFieldValidator>
                                                                        </EditItemTemplate>
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblICallMemo" runat="server" SkinID="NoBold" Text='<%# Eval("CALL_MEMO") %>'></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle Width="50%" />
                                                                        <ItemStyle VerticalAlign="Top" Width="50%" />
                                                                    </telerik:GridTemplateColumn>                                                                    
                                                                    <telerik:GridDateTimeColumn DataField="CALL_TIME" DataType="System.DateTime" HeaderText="Call Time" SortExpression="CALL_TIME"
                                                                     UniqueName="CALL_TIME" FilterControlWidth="80%" AutoPostBackOnFilter="true" EnableTimeIndependentFiltering="true" ReadOnly="true" 
                                                                     DataFormatString="{0:MM-dd-yyyy hh:mm:ss tt}" FilterDateFormat="MM-dd-yyyy">
                                                                     </telerik:GridDateTimeColumn>
                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                        UniqueName="DeleteColumn" ConfirmTextFields="CALL_MEMO" ConfirmTextFormatString="Are you sure you want to delete this '{0}'?">
                                                                        <ItemStyle Width="25px" HorizontalAlign="Center" CssClass="MyImageButton" VerticalAlign="Top"
                                                                            Wrap="false" />
                                                                        <HeaderStyle Width="25px" Wrap="false" />
                                                                    </telerik:GridButtonColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <asp:EntityDataSource ID="edsCallFireStatus" runat="server" DefaultContainerName="PMAdminEntities"
                                                            EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                            EntitySetName="CALL_FIRE_STATUS">
                                                            <InsertParameters>
                                                                <asp:ControlParameter Name="MI_CALL_ID" ControlID="rgCallFire" PropertyName="SelectedValue"
                                                                    DbType="Int32" />
                                                            </InsertParameters>
                                                        </asp:EntityDataSource>
                                                    </td>
                                                </tr>
                                            </table>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvDemographics" runat="server" Width="100%">
                            <table width="100%">
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblDemographicsLegend" runat="server" Text="Demographics"></asp:Label>
                                            </legend>
                                            <telerik:RadDataForm ID="rdfDemographics" runat="server" DataKeyNames="PTY_ID" DataSourceCount="0"
                                                DataSourceID="edsDemographics" ResolvedRenderMode="Classic">
                                                <ItemTemplate>
                                                </ItemTemplate>
                                                <EditItemTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td valign="top" rowspan="2">
                                                                <asp:ImageButton ID="imgBtnSave" runat="server" CommandName="Update" ToolTip="Save"
                                                                    ImageUrl="~/Picture/Update.gif" />
                                                                <asp:ImageButton ID="imgBtnCancel" runat="server" CommandName="Cancel" ToolTip="Cancel the Changes"
                                                                    ImageUrl="~/Picture/Cancel.gif" />
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbFirstName" runat="server" Text='<%# Bind("FIRST_NAME") %>'
                                                                    Style="text-transform: uppercase;">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblFNStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvFirstName" runat="server" ControlToValidate="rtbFirstName"
                                                                    Display="Dynamic" ErrorMessage="Please enter First Name" ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblMI" runat="server" Text="MI">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbMI" runat="server" Text='<%# Bind("MIDDLE_INITIAL") %>'
                                                                    Style="text-transform: uppercase;">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' Style="text-transform: uppercase;">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblNameStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                                                    Display="Dynamic" ErrorMessage="Please enter Name" ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td valign="top">
                                                                <asp:Label ID="lblSuffix" runat="server" Text="Suffix">
                                                                </asp:Label>
                                                            </td>
                                                            <td valign="top">
                                                                <telerik:RadComboBox ID="rcbSuffix" runat="server" SelectedValue='<%# Bind("SUFFIX") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                        <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                        <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                        <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                        <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                        <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                        <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblMaritalStatus" runat="server" Text="Marital Status">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbMaritalStatus" runat="server" SelectedValue='<%# Bind("MARITAL_STATUS") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                        <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                        <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                        <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                        <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                        <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbGender" runat="server" SelectedValue='<%# Bind("GENDER") %>'>
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbSSN" runat="server" Text='<%# Bind("FID_SSN") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblSSNStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvSSN" runat="server" ControlToValidate="rtbSSN"
                                                                    Display="Dynamic" ErrorMessage="Please enter SSN" ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="edpDOB" runat="server" DbSelectedDate='<%# Bind("BIRTH_DATE") %>' MinDate="01-01-1900">
                                                                    <DateInput ID="diDOB" runat="server" DateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblDOBStar" runat="server" Text="*" ForeColor="Red"></asp:Label><br />
                                                                <asp:RequiredFieldValidator ID="rfvDOB" runat="server" ControlToValidate="edpDOB"
                                                                    Display="Dynamic" ErrorMessage="Please enter DOB" ForeColor="Red"></asp:RequiredFieldValidator>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </EditItemTemplate>
                                                <EmptyDataTemplate>
                                                    <table width="100%">
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblFirstName" runat="server" Text="First Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbFirstName" runat="server">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblMI" runat="server" Text="MI">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbMI" runat="server">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbName" runat="server">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblSuffix" runat="server" Text="Suffix">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbSuffix" runat="server">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Selected="true" Value="" />
                                                                        <telerik:RadComboBoxItem Text="II" Value="II" />
                                                                        <telerik:RadComboBoxItem Text="III" Value="III" />
                                                                        <telerik:RadComboBoxItem Text="IV" Value="IV" />
                                                                        <telerik:RadComboBoxItem Text="V" Value="V" />
                                                                        <telerik:RadComboBoxItem Text="SR" Value="SR" />
                                                                        <telerik:RadComboBoxItem Text="JR" Value="JR" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td>
                                                                <asp:Label ID="lblMaritalStatus" runat="server" Text="Marital Status">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbMaritalStatus" runat="server">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="SINGLE" Value="SINGLE" />
                                                                        <telerik:RadComboBoxItem Text="MARRIED" Value="MARRIED" />
                                                                        <telerik:RadComboBoxItem Text="WIDOWED" Value="WIDOWED" />
                                                                        <telerik:RadComboBoxItem Text="DIVORCED" Value="DIVORCED" />
                                                                        <telerik:RadComboBoxItem Text="SEPARATED" Value="SEPARATED" />
                                                                        <telerik:RadComboBoxItem Text="UNKNOWN" Value="UNKNOWN" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadComboBox ID="rcbGender" runat="server">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Text="MALE" Value="M" Selected="true" />
                                                                        <telerik:RadComboBoxItem Text="FEMALE" Value="F" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadTextBox ID="rtbSSN" runat="server">
                                                                </telerik:RadTextBox>
                                                            </td>
                                                            <td>
                                                                <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                                </asp:Label>
                                                            </td>
                                                            <td>
                                                                <telerik:RadDatePicker ID="RadDatePicker1" runat="server" MinDate="01-01-1900">
                                                                    <DateInput ID="DateInput3" runat="server" DateFormat="MM-dd-yyyy">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </EmptyDataTemplate>
                                            </telerik:RadDataForm>
                                            <asp:EntityDataSource ID="edsDemographics" runat="server" DefaultContainerName="PMAdminEntities"
                                                EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                                                EntitySetName="PARTIES" Where="it.PTY_ID=@P_PTY_ID">
                                                <WhereParameters>
                                                    <asp:ControlParameter Name="P_PTY_ID" ControlID="hfSelPtyID" PropertyName="Value"
                                                        DbType="Int32" />
                                                </WhereParameters>
                                            </asp:EntityDataSource>
                                        </fieldset>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <fieldset>
                                            <legend>
                                                <asp:Label ID="lblAddressLegend" runat="server" Text="Address"></asp:Label>
                                            </legend>
                                            <div id="divAddress" runat="server" style="width: 100%;">
                                                <UC:ucAddress ID="ucAddress" runat="server" />
                                            </div>
                                        </fieldset>
                                    </td>
                                </tr>
                            </table>
                        </telerik:RadPageView>
                        <telerik:RadPageView ID="rpvInsurance" runat="server" Width="100%">
                            <div id="divInsurance" runat="server">
                                <UC:ucInsuranceCarrier ID="ucInsuranceCar" runat="server" />
                            </div>
                        </telerik:RadPageView>
                    </telerik:RadMultiPage>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                    <asp:HiddenField ID="hfSelStuID" runat="server" />
                    <asp:HiddenField ID="hfSelPtyID" runat="server" />
                    <asp:HiddenField ID="hfSelGrpID" runat="server" />
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                    <asp:Button ID="btnSelStudent" runat="server" Style="display: none;" />
                </td>
            </tr>
        </table>
        <UC:SelectStudent ID="ucSelectStudent" runat="server" />
    </div>
    </form>
</body>
</html>
