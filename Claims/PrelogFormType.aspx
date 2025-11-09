<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrelogFormType.aspx.vb"
    Inherits="Claims_PrelogFormType" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPrelogFormType" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpPrelogFormType" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPrelogFormType" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="ramPrelogFormType" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblFormTypes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblFormTypes" LoadingPanelID="ralpPrelogFormType" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPrelogFormType" runat="server">
            <script type="text/javascript">
                var AllowRowSelect = "Y";
                var SelectedIndex = "";

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }
                function rgFormType_OnRowClick(sender, args) {
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                    }
                }
                function rgFormType_OnRowSelecting(sender, args) {
                    if (AllowRowSelect == "Y") {
                        if (document.getElementById("<%= hfRowSelect.ClientID%>").value == "yes") {
                            alert("Please save or cancel the Changes");
                            sender.ClientSettings.EnablePostBackOnRowClick = false;
                            args.set_cancel(true);
                            AllowRowSelect = "N";
                            sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
                            AllowRowSelect = "Y";
                        }
                    }
                }
                function rgPreloggerFormTypes_GridCreated(sender, args) {
                    var scrollArea = $find("<%= rgPreloggerFormTypes.ClientID %>").GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgPreloggerFormTypes.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 180) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                    }
                    if ($find("<%= rgPreloggerFormTypes.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgPreloggerFormTypes.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }
                function rgFormType_OnGridCreated(sender, args) {
                    var scrollArea = $find(sender.get_id()).GridDataDiv;
                    if (scrollArea != null) {
                        var dataHeight = $find(sender.get_id()).get_masterTableView().get_element().clientHeight;
                        if (dataHeight < 150) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                    }
                }
                function rcbOrgUsers_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById(sender.get_id().replace("rcbOrgUsers", "lblLastName")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItemLastName").innerHTML;
                        document.getElementById(sender.get_id().replace("rcbOrgUsers", "lblFirstName")).innerHTML = $telerik.findElement(args.get_item().get_element(), "lblItemFirstName").innerHTML;
                    }
                }
                function rcbOrgUsers_OnClientDropDownClosed(sender, args) {
                    if (sender.get_selectedItem() == null) {
                        document.getElementById(sender.get_id().replace("rcbOrgUsers", "lblLastName")).innerHTML = "";
                        document.getElementById(sender.get_id().replace("rcbOrgUsers", "lblFirstName")).innerHTML = "";
                    }
                }
                function RestrictEnterKey(sender, args) {
                    if (args.get_keyCode() == 13 || args.get_keyCode() == 10) {
                        args.set_cancel(true);
                    }
                }
                function rcbOrgUsers_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }
                function AddNewButton_OnClientClick(sender) {
                    if ($find('<%= rgFormType.ClientID %>').get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select Form Type before adding Prelogger");
                        return false;
                    }

                }
                function showHideClearFilter_OnClientClick(sender) {
                    if (document.getElementById("<%= hfRowSelect.ClientID%>").value == "yes") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblFormTypes" cellpadding="0" cellspacing="0" runat="server" width="100%"
            style="table-layout: fixed;">
            <tr>
                <td>
                    <telerik:RadGrid ID="rgFormType" runat="server" DataSourceID="edsClaimFormTypes"
                        AllowFilteringByColumn="false" GroupPanelPosition="Top" ResolvedRenderMode="Classic"
                        AllowSorting="True" Width="100%">
                        <ClientSettings EnablePostBackOnRowClick="true">
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" ScrollHeight="150px" />
                            <ClientEvents OnRowClick="rgFormType_OnRowClick" OnRowSelecting="rgFormType_OnRowSelecting"
                                OnGridCreated="rgFormType_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="FRM_TYP_ID" CommandItemDisplay="top"
                            AllowMultiColumnSorting="true">
                            <CommandItemSettings RefreshText="" />
                            <CommandItemTemplate>
                                <table id="tblCmItmTmplte" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                        </td>
                                        <td style="white-space: nowrap;">
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                OnClientClick="return showHideClearFilter_OnClientClick(this)"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridTemplateColumn DataField="FRM_TYP_CODE" FilterControlAltText="Filter FRM_TYP_CODE column"
                                    HeaderText="Form Type" SortExpression="FRM_TYP_CODE" UniqueName="FRM_TYP_CODE"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblFrmTypCode" runat="server" Text='<%# Eval("FRM_TYP_CODE") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="DESCRIPTION" FilterControlAltText="Filter DESCRIPTION column"
                                    HeaderText="Description" SortExpression="DESCRIPTION" UniqueName="DESCRIPTION"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" Text='<%# Eval("DESCRIPTION") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsClaimFormTypes" runat="server" ConnectionString="name=ClaimsImageEntities"
                        DefaultContainerName="ClaimsImageEntities" EnableFlattening="False" Where="EXISTS (SELECT cft.frm_typ_code FROM claim_form_types AS cft WHERE cft.frm_typ_id=it.frm_typ_id AND (cft.frm_typ_code = 'DENTAL' OR cft.frm_typ_code = 'DRUG' OR cft.frm_typ_code = 'HCFA' OR cft.frm_typ_code = 'SUPER' OR cft.frm_typ_code = 'UB92' OR cft.frm_typ_code = 'FLEX' OR cft.frm_typ_code = 'VISION' OR cft.frm_typ_code = 'FEE' OR cft.frm_typ_code = 'HRAPLUS'  OR cft.frm_typ_code = 'MEDVIV' ) ) "
                        EntitySetName="CLAIM_FORM_TYPES" OrderBy="it.FRM_TYP_CODE">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:Label ID="lblHdrPlan" runat="server" Text="Prelog Form Type Authorization"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <center>
                        <telerik:RadGrid ID="rgPreloggerFormTypes" runat="server" AllowAutomaticInserts="True"
                            AllowFilteringByColumn="false" AllowAutomaticDeletes="True" AllowAutomaticUpdates="True"
                            DataSourceID="edsPreloggerFormTypes" GroupPanelPosition="Top" AllowSorting="True"
                            Width="100%">
                            <ValidationSettings ValidationGroup="vgPreloggerFormTypes" />
                            <ClientSettings EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="True" UseStaticHeaders="true" ScrollHeight="190px" />
                                <ClientEvents OnGridCreated="rgPreloggerFormTypes_GridCreated" />
                            </ClientSettings>
                            <MasterTableView AutoGenerateColumns="False" DataKeyNames="PFT_ID" CommandItemDisplay="Top"
                                EditMode="InPlace" DataSourceID="edsPreloggerFormTypes" AllowMultiColumnSorting="true">
                                <CommandItemSettings AddNewRecordText="Add Prelogger" />
                                <CommandItemTemplate>
                                    <table id="tblCmdItmTmplate" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px;">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add New Prelogger" CommandName="InitInsert" OnClientClick="return AddNewButton_OnClientClick(this);" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddPrelogger" runat="server" Text="Add Prelogger" CommandName="InitInsert"
                                                    OnClientClick="return AddNewButton_OnClientClick(this);" ToolTip="Add New Prelogger"
                                                    SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkImgClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkImgShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgRecRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return showHideClearFilter_OnClientClick(this)" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                        CancelText="Cancel" UniqueName="PreloggerFormTypesEdit" HeaderStyle-Width="50px">
                                        <HeaderStyle Width="50px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.USERNAME" HeaderText="Username"
                                        UniqueName="USERNAME" FilterControlWidth="80%" AutoPostBackOnFilter="true" SortExpression="ORGANIZATION_USERS.USERNAME">
                                        <ItemTemplate>
                                            <asp:Label ID="lblUsername" runat="server" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <telerik:RadComboBox ID="rcbOrgUsers" runat="server" Height="200" Width="80%" DataTextField="username"
                                                DataValueField="org_usr_id" DropDownWidth="510" EmptyMessage="Choose a Username"
                                                TabIndex="1" HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbOrgUsers_OnClientSelectedIndexChanged"
                                                EnableLoadOnDemand="true" Filter="StartsWith" DataSourceID="sdsOrgUsers" MarkFirstMatch="true"
                                                OnClientKeyPressing="rcbOrgUsers_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                                                AppendDataBoundItems="true" OnClientDropDownClosed="rcbOrgUsers_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table style="width: 505px" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td style="width: 155px;" align="center">
                                                                <asp:Label ID="lblHeaderUsername" runat="server" Width="100px" Text="Username"></asp:Label>
                                                            </td>
                                                            <td style="width: 175px;" align="center">
                                                                <asp:Label ID="lblHeaderLastName" runat="server" Width="100px" Text="Last Name"></asp:Label>
                                                            </td>
                                                            <td style="width: 175px;" align="center">
                                                                <asp:Label ID="lblHeaderFirstName" runat="server" Width="100px" Text="Fist Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ItemTemplate>
                                                    <table style="width: 505px" cellspacing="0" cellpadding="0">
                                                        <tr>
                                                            <td style="width: 155px;">
                                                                <asp:Label ID="lblItemUsername" runat="server" SkinID="NoBold" Width="100px" Text='<%#Eval("username")%>'></asp:Label>
                                                            </td>
                                                            <td style="width: 175px;">
                                                                <asp:Label ID="lblItemLastName" runat="server" SkinID="NoBold" Width="100px" Text='<%#Eval("last_name")%>'></asp:Label>
                                                            </td>
                                                            <td style="width: 175px;">
                                                                <asp:Label ID="lblItemFirstName" runat="server" SkinID="NoBold" Width="100px" Text='<%#Eval("first_name")%>'></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </ItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManOrgUsers" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvOrgUsers" runat="server" ControlToValidate="rcbOrgUsers"
                                                InitialValue="" ErrorMessage="Please select Username" ForeColor="Red" ValidationGroup="vgPreloggerFormTypes"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblOrgUsrname" runat="server" Text='<%# Eval("ORGANIZATION_USERS.USERNAME") %>'
                                                SkinID="NoBold">
                                            </asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.LAST_NAME" HeaderText="Last Name"
                                        UniqueName="LAST_NAME" FilterControlWidth="80%" AutoPostBackOnFilter="true" SortExpression="ORGANIZATION_USERS.LAST_NAME">
                                        <ItemTemplate>
                                            <asp:Label ID="lblLastName" runat="server" Text='<%# Eval("ORGANIZATION_USERS.LAST_NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblLastName" runat="server" Text='<%# Eval("ORGANIZATION_USERS.LAST_NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblLastName" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="ORGANIZATION_USERS.FIRST_NAME" HeaderText="First Name"
                                        UniqueName="FIRST_NAME" FilterControlWidth="80%" AutoPostBackOnFilter="true"
                                        SortExpression="ORGANIZATION_USERS.FIRST_NAME">
                                        <ItemTemplate>
                                            <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("ORGANIZATION_USERS.FIRST_NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <InsertItemTemplate>
                                            <asp:Label ID="lblFirstName" runat="server" SkinID="NoBold"></asp:Label>
                                        </InsertItemTemplate>
                                        <EditItemTemplate>
                                            <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("ORGANIZATION_USERS.FIRST_NAME") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </EditItemTemplate>
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" HeaderText="Eff Date" SortExpression="EFFECTIVE_DATE"
                                        UniqueName="EFFECTIVE_DATE" HeaderStyle-Width="150px" AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpEffDate" runat="server" DbSelectedDate='<%# Bind("EFFECTIVE_DATE")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                                <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManLocation" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red" ValidationGroup="vgPreloggerFormTypes"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblEffectiveDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                        FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                        SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" HeaderStyle-Width="150px"
                                        AutoPostBackOnFilter="true">
                                        <EditItemTemplate>
                                            <telerik:RadDatePicker ID="rdpTermDate" runat="server" DbSelectedDate='<%# Bind("TERMINATION_DATE")%>'
                                                Width="100px" AutoPostBack="false" MinDate="01/01/1800" MaxDate="01/01/3000">
                                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </EditItemTemplate>
                                        <ItemTemplate>
                                            <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                SkinID="NoBold">
                                            </asp:Label>
                                        </ItemTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="Deletecolumn"
                                        ConfirmTextFields="ORGANIZATION_USERS.USERNAME" ConfirmTextFormatString="Are you sure you want to delete the Username - {0}?">
                                        <HeaderStyle Width="50px" Wrap="True" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="True" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </center>
                    <asp:SqlDataSource ID="sdsOrgUsers" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
	ou.org_usr_id
	 , ou.username
	, ou.last_name
	 , ou.first_name
 FROM 
	 organization_users ou  
 WHERE
	NVL(ou.termination_date,TRUNC(sysdate)) &gt;= TRUNC(sysdate) 
ORDER BY            
	ou.username"></asp:SqlDataSource>
                    <asp:EntityDataSource ID="edsPreloggerFormTypes" runat="server" ConnectionString="name=ClaimsImageEntities"
                        DefaultContainerName="ClaimsImageEntities" EnableDelete="True" EnableFlattening="False"
                        EnableInsert="True" EnableUpdate="True" EntitySetName="PRELOGGER_FORM_TYPES"
                        Include="ORGANIZATION_USERS" OrderBy="it.TERMINATION_DATE DESC, it.ORGANIZATION_USERS.USERNAME">
                        <InsertParameters>
                            <asp:Parameter Name="ORG_USR_ID" Type="Int32" />
                            <asp:ControlParameter ControlID="rgFormType" Name="FRM_TYP_ID" DbType="Int32" PropertyName="SelectedValue" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:HiddenField ID="hfRowSelect" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
