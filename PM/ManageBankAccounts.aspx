<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManageBankAccounts.aspx.vb"
    Inherits="PM_ManageBankAccounts" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmManageBankAccounts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewAPINV" runat="server">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpManageBankAccounts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramManageBankAccounts" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblManageBankAccounts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblManageBankAccounts" LoadingPanelID="ralpManageBankAccounts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbSelectStudent" runat="server">
            <script type="text/javascript">
                var alertFlag = "YES";

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                // Redirect to WelcomeScreen.aspx
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbGroupAmdBillngInfo_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function rcbGroupAmdBillngInfo_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroupAmdBillngInfo_OnClientItemsRequested(sender, args) {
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
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                }
                                sender.get_items().clear();
                                sender.hideDropDown();
                            }
                        }
                    }
                }

                function rcbGroupAmdBillngInfo_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        document.getElementById(sender.get_id().replace("rcbGroupAmdBillngInfo", "lblEdGrpName")).innerHTML = sender.get_selectedItem().get_attributes().getAttribute("name");
                        document.getElementById("<%= hfGrpAmdBilInfoID.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbGroupAmdBillngInfo_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById(sender.get_id().replace("rcbGroupAmdBillngInfo", "lblEdGrpName")).innerHTML = "";
                        document.getElementById("<%= hfGrpAmdBilInfoID.ClientID %>").value = "";
                    }
                }

                function rgPMGrpBankAccounts_OnGridCreated(sender, args) {
                    var browserWinHeight = document.body.clientHeight;

                    if (typeof (window.innerWidth) == 'number' && window.navigator.appName.indexOf("Microsoft") == -1) {
                        //Non-IE                  
                        browserWinHeight = window.innerHeight;
                    } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                        //IE 6+ in 'standards compliant mode'                   
                        browserWinHeight = document.documentElement.clientHeight;
                    } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                        //IE 4 compatible                  
                        browserWinHeight = document.body.clientHeight;
                    }

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = browserWinHeight - 150;
                    if (scrollArea != null) {
                        if (decideHeight > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = decideHeight + "px";
                        }
                    }
                }

                $(window).resize(function () {
                    rgPMGrpBankAccounts_OnGridCreated($find("<%= rgPMGrpBankAccounts.ClientID %>"), '');
                });

                function rgPMGrpBankAccounts_OnCommand(sender, args) {
                    if (args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (sender.get_masterTableView().get_editItems().length != 0 || sender.get_masterTableView().get_insertItem() != null) {
                            alert("There are unsaved changes. Please save or cancel");
                            args.set_cancel(true);
                        }
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblManageBankAccounts" runat="server" style="table-layout: fixed; width: 100%;">
            <tr>
                <td colspan="3">
                    <asp:HiddenField ID="hfGrpAmdBilInfoID" runat="server" Value="" />
                    <telerik:RadGrid ID="rgPMGrpBankAccounts" runat="server" CellSpacing="0" DataSourceID="edsPMGrpBankAcc"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowAutomaticDeletes="True"
                        AllowFilteringByColumn="false" AllowSorting="True" AllowPaging="true" Width="100%"
                        PagerStyle-AlwaysVisible="true">
                        <ValidationSettings ValidationGroup="vgPMGrpBankAccounts" />
                        <ClientSettings>
                            <ClientEvents OnGridCreated="rgPMGrpBankAccounts_OnGridCreated" OnCommand="rgPMGrpBankAccounts_OnCommand" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <Selecting AllowRowSelect="true" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_GRP_BNK_ACC_ID" DataSourceID="edsPMGrpBankAcc"
                            CommandItemDisplay="Top" EditMode="InPlace" AllowMultiColumnSorting="true" TableLayout="Fixed"
                            PageSize="20" InsertItemPageIndexAction="ShowItemOnCurrentPage">
                            <CommandItemTemplate>
                                <table id="tblCmdItemTemp" runat="server" width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Bank Account" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkAddBtn" runat="server" CommandName="InitInsert" Text="Add Bank Account"
                                                SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="10px" style="white-space: nowrap;">
                                            <asp:CheckBox ID="cbShowAll" runat="server" OnCheckedChanged="cbShowAll_OnCheckedChanged"
                                                AutoPostBack="true" />
                                        </td>
                                        <td align="left" width="40px" style="white-space: nowrap;">
                                            <asp:Label ID="lblShowAll" runat="server" Text="Show All" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td id="tdClearFilter" runat="server" style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 63px" align="right">
                                            <asp:LinkButton ID="lbShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <NoRecordsTemplate>
                                No records to display.
                            </NoRecordsTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UpdateText="Update" InsertText="Save"
                                    CancelText="Cancel" UniqueName="EditCommandColumn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="60px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="GROUP_AMD_BILLING_INFO.GROUPS.GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    HeaderText="Group Num" SortExpression="GROUP_AMD_BILLING_INFO.GROUPS.GRP_NUM"
                                    UniqueName="GRP_NUM" FilterControlWidth="105px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbGroupAmdBillngInfo" runat="server" AppendDataBoundItems="true"
                                            EmptyMessage="" Width="120px" DropDownWidth="400px" EnableLoadOnDemand="true"
                                            MarkFirstMatch="true" DataTextField="grp_num" OnClientItemsRequesting="rcbGroupAmdBillngInfo_OnClientItemsRequesting"
                                            OnClientKeyPressing="rcbGroupAmdBillngInfo_OnClientKeyPressing" Filter="StartsWith"
                                            OnClientItemsRequested="rcbGroupAmdBillngInfo_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbGroupAmdBillngInfo_OnClientSelectedIndexChanged"
                                            OnClientDropDownClosed="rcbGroupAmdBillngInfo_OnClientDropDownClosed" ChangeTextOnKeyBoardNavigation="true"
                                            AutoPostBack="false" TabIndex="1">
                                            <HeaderTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                            </asp:Label>
                                                        </td>
                                                        <td align="left">
                                                            <asp:Label ID="lblName" runat="server" Text="Name">
                                                            </asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </HeaderTemplate>
                                            <ClientItemTemplate>
                                                <table>
                                                      <tr>
                                                            <td align="left" style="width: 80px;">
                                                                #= Text #
                                                             </td>
                                                             <td align="left" >
                                                                    #= Attributes.name #     
                                                             </td>                                               
                                                       </tr>
                                                 </table>
                                            </ClientItemTemplate>
                                            <WebServiceSettings Path="ManageBankAccounts.aspx" Method="GetGroupAmdBillInfo">
                                            </WebServiceSettings>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblGrpNumMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvGrpNum" runat="server" ErrorMessage="Please select Group"
                                            ValidationGroup="vgPMGrpBankAccounts" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbGroupAmdBillngInfo">
                                        </asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpNum" runat="server" Text='<%# Eval("GROUP_AMD_BILLING_INFO.GROUPS.GRP_NUM") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="145px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="GROUP_AMD_BILLING_INFO.GROUPS.NAME" FilterControlAltText="Filter NAME column"
                                    HeaderText="School" SortExpression="GROUP_AMD_BILLING_INFO.GROUPS.NAME" UniqueName="NAME"
                                    FilterControlWidth="185px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <asp:Label ID="lblEdGrpName" runat="server" SkinID="NoBold"></asp:Label>
                                    </InsertItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblGrpName" runat="server" Text='<%# Eval("GROUP_AMD_BILLING_INFO.GROUPS.NAME") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="225px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ACCOUNT_HOLDER" FilterControlAltText="Filter ACCOUNT_HOLDER column"
                                    HeaderText="Acc Holder" SortExpression="ACCOUNT_HOLDER" UniqueName="ACCOUNT_HOLDER"
                                    FilterControlWidth="70px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbAccHolder" runat="server" Width="85px" MarkFirstMatch="true"
                                            Filter="StartsWith" OnClientKeyPressing="rcbGroupAmdBillngInfo_OnClientKeyPressing"
                                            TabIndex="2" SelectedValue='<%# Bind("ACCOUNT_HOLDER") %>'>
                                            <Items>
                                                <telerik:RadComboBoxItem Text="CLIENT" Value="CLIENT" />
                                                <telerik:RadComboBoxItem Text="VIVATURE" Value="VIVATURE" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblAccHolderMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAccHolder" runat="server" ErrorMessage="Please select Acc Holder"
                                            ValidationGroup="vgPMGrpBankAccounts" ForeColor="Red" Display="Dynamic" ControlToValidate="rcbAccHolder">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccHolder" runat="server" Text='<%# Eval("ACCOUNT_HOLDER") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_NAME" FilterControlAltText="Filter BANK_NAME column"
                                    HeaderText="Bank Name" SortExpression="BANK_NAME" UniqueName="BANK_NAME" FilterControlWidth="120px"
                                    AutoPostBackOnFilter="true">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbBankName" runat="server" Width="135px" MaxLength="128"
                                            Text='<%# Bind("BANK_NAME") %>' TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblBankNameMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvBankName" runat="server" ErrorMessage="Please enter Acc Name"
                                            ValidationGroup="vgPMGrpBankAccounts" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbBankName">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="AccName" runat="server" Text='<%# Eval("BANK_NAME") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="160px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="BANK_ACC_NUM" FilterControlAltText="Filter BANK_ACC_NUM column"
                                    HeaderText="Acc Num" SortExpression="BANK_ACC_NUM" UniqueName="BANK_ACC_NUM"
                                    FilterControlWidth="105px" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbAccNum" runat="server" Width="120px" MaxLength="20" Text='<%# Bind("BANK_ACC_NUM") %>'
                                            TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblAccNumMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvAccNum" runat="server" ErrorMessage="Please enter Acc Num"
                                            ValidationGroup="vgPMGrpBankAccounts" ForeColor="Red" Display="Dynamic" ControlToValidate="rtbAccNum">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("BANK_ACC_NUM") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="145px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="FROM_DATE" FilterControlAltText="Filter FROM_DATE column"
                                    HeaderText="Eff Date" SortExpression="FROM_DATE" UniqueName="FROM_DATE" FilterControlWidth="90px"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpFromDate" DbSelectedDate='<%# Bind("FROM_DATE") %>'
                                            runat="server" Width="100px">
                                            <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        <asp:Label ID="lblFromDateMand" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                        <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please enter From Date"
                                            ValidationGroup="vgPMGrpBankAccounts" ForeColor="Red" Display="Dynamic" ControlToValidate="rdpFromDate">
                                        </asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblFromDate" runat="server" Text='<%# Eval("FROM_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="130px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="TO_DATE" FilterControlAltText="Filter TO_DATE column"
                                    HeaderText="Term Date" SortExpression="TO_DATE" UniqueName="TO_DATE" FilterControlWidth="90px"
                                    AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith">
                                    <EditItemTemplate>
                                        <telerik:RadDatePicker ID="rdpToDate" DbSelectedDate='<%# Bind("TO_DATE") %>' runat="server"
                                            Width="100px">
                                            <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                        </br>
                                        <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                            Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgPMGrpBankAccounts"
                                            ControlToCompare="rdpFromDate" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblToDate" runat="server" Text='<%# Eval("TO_DATE","{0:MM-dd-yyyy}") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="True"
                                        Width="130px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" ConfirmTextFormatString="Are you sure you want to delete the Bank Account for - {0} ?"
                                    FilterControlAltText="Filter column column" UniqueName="Delete" ConfirmTextFields="GROUP_AMD_BILLING_INFO.GROUPS.GRP_NUM"
                                    CommandName="Delete">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPMGrpBankAcc" runat="server" DefaultContainerName="PMSoftcareClaimHoldsEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PM_GROUP_BANK_ACCOUNTS" Include="GROUP_AMD_BILLING_INFO.GROUPS"
                        OrderBy="it.GROUP_AMD_BILLING_INFO.GROUPS.NAME,it.FROM_DATE desc,it.TO_DATE desc">
                    </asp:EntityDataSource>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
