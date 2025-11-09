<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimAllocationCodes.aspx.vb"
    Inherits="ClaimAllocationCodes" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmClaimAllocationCodes" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div class="Container">
        <telerik:RadAjaxLoadingPanel ID="ralpClaimAllocationCodes" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClaimAllocationCodes" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblClaimAllocationCodes">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblClaimAllocationCodes" LoadingPanelID="ralpClaimAllocationCodes" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimAllocationCodes" runat="server">
            <script type="text/javascript" language="javascript">
                function rgClaimAllocationCodes_OnGridCreated(sender, args) {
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

                    var otherCtrlHt = 180;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                }

                // Resize the grid while resizing the window.
                window.onresize = function () {
                    rgClaimAllocationCodes_OnGridCreated($find("<%= rgClaimAllocationCodes.ClientID %>"), '');
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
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
                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }
                }

                function rgClaimAllocationCodes_OnKeyDown(e) {
                    if (e.keyCode == 119) {
                        rbGetClaimAllocationCodes.click();
                    }
                }

                function rgClaimAllocationCodes_OnCommand(sender, args) {
                    if (args.get_commandName() == "PerformInsert" || args.get_commandName() == "Update") {
                        if (!Page_ClientValidate("valClaimAllocCode")) {
                            args.set_cancel(true);
                        }
                    }
                    else if (args.get_commandName() == "CancelInsert" || args.get_commandName() == "CancelUpdate") {
                        Page_BlockSubmit = false;
                    }

                    if (args.get_commandName() == "Sort") {
                        if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "YES") {
                            alert("Please save or cancel the Changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function imgRefresh_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        return false;
                    }
                }

                function rbGetClaimAllocationCodes_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfSaveChanges.ClientID %>").value == "YES") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblClaimAllocationCodes" runat="server" width="100%">
            <tr>
                <td>
                    <table width="100%">
                        <telerik:RadButton ID="rbGetClaimAllocationCodes" runat="server" Text="Get Claim Allocation Codes(F8)"
                            OnClientClicking="rbGetClaimAllocationCodes_OnClientClicking">
                        </telerik:RadButton>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgClaimAllocationCodes" runat="server" CellSpacing="-1" DataSourceID="edsClaimAllocationCodes"
                        GridLines="None" GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowAutomaticDeletes="True"
                        AllowAutomaticInserts="True" AllowAutomaticUpdates="True" AllowFilteringByColumn="false"
                        AllowSorting="True" ShowStatusBar="true" OnKeyDown="rgClaimAllocationCodes_OnKeyDown(event);">
                        <ValidationSettings ValidationGroup="valClaimAllocCode" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <ClientEvents OnGridCreated="rgClaimAllocationCodes_OnGridCreated" OnCommand="rgClaimAllocationCodes_OnCommand" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataSourceID="edsClaimAllocationCodes"
                            AllowMultiColumnSorting="True" CommandItemDisplay="Top" DataKeyNames="CLM_ALLOC_ID"
                            AllowSorting="true" EditMode="Inplace">
                            <CommandItemSettings AddNewRecordText="Add Claim Allocation Code" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td style="width: 20px;">
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Claim Allocation Code" />
                                        </td>
                                        <td style="white-space: nowrap;">
                                            <asp:LinkButton ID="lnkClaimAllocationCodes" runat="server" Text="Add Claim Allocation Code"
                                                CommandName="InitInsert" SkinID="NoBold"></asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgRefresh_OnClientClick(this)" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UniqueName="ClaimAllocationCodesEditCmdClmn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="ALLOCATION_TYPE" FilterControlAltText="Filter ALLOCATION_TYPE column"
                                    HeaderText="Allocation Type" SortExpression="ALLOCATION_TYPE" AllowFiltering="true"
                                    AllowSorting="true" UniqueName="ALLOCATION_TYPE" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                    CurrentFilterFunction="EqualTo">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbALLOCATION_TYPE" MaxLength="10" TabIndex="2" runat="server"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ALLOCATION_TYPE").CurrentFilterValue %>'
                                            Width="90%" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="PAYMENT" Value="PAYMENT" />
                                                <telerik:RadComboBoxItem runat="server" Text="WRITEOFF" Value="WRITEOFF" />
                                                <telerik:RadComboBoxItem runat="server" Text="ALLOWED" Value="ALLOWED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <telerik:RadComboBox ID="rcbALLOCATION_TYPE" MaxLength="10" TabIndex="2" EmptyMessage="Select"
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true" runat="server" SelectedValue='<%# Bind("ALLOCATION_TYPE") %>'
                                            Width="90%">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="PAYMENT" Value="PAYMENT" />
                                                <telerik:RadComboBoxItem runat="server" Text="WRITEOFF" Value="WRITEOFF" />
                                                <telerik:RadComboBoxItem runat="server" Text="ALLOWED" Value="ALLOWED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblrfALLOCATION_TYPE" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvALLOCATION_TYPE" runat="server" ControlToValidate="rcbALLOCATION_TYPE"
                                            ValidationGroup="valClaimAllocCode" Wrap="True" ErrorMessage="Please enter Allocation Type"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblrfALLOCATION_TYPE" runat="server" SkinID="NoBold" Text='<%# Bind("ALLOCATION_TYPE") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblrALLOCATION_TYPELabel" runat="server" SkinID="NoBold" Text='<%# Eval("ALLOCATION_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ALLOCATION_CODE" FilterControlAltText="Filter ALLOCATION_CODE column"
                                    HeaderText="Allocation Code" SortExpression="ALLOCATION_CODE" UniqueName="ALLOCATION_CODE"
                                    AllowFiltering="true" AllowSorting="true" FilterControlWidth="70%" AutoPostBackOnFilter="false"
                                    CurrentFilterFunction="StartsWith">
                                    <InsertItemTemplate>
                                        <telerik:RadTextBox ID="rtbALLOCATION_CODE" runat="server" Width="86%" MaxLength="10"
                                            AllowFiltering="true" AllowSorting="true" Text='<%# Bind("ALLOCATION_CODE") %>'
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                            TabIndex="2">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="Label1" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvALLOCATION_CODE" runat="server" ControlToValidate="rtbALLOCATION_CODE"
                                            Wrap="True" ErrorMessage="Please enter Allocation Code" ForeColor="Red" ValidationGroup="valClaimAllocCode"></asp:RequiredFieldValidator>
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:Label ID="lblrfALLOCATION_CODE" runat="server" SkinID="NoBold" Text='<%# Bind("ALLOCATION_CODE") %>'></asp:Label>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblALLOCATION_CODELabel" runat="server" SkinID="NoBold" Text='<%# Eval("ALLOCATION_CODE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px"
                                        Wrap="False" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="110px" Wrap="true" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="Description" FilterControlAltText="Filter Description column"
                                    HeaderText="Description" SortExpression="Description" FilterControlWidth="80%"
                                    AllowSorting="true" AllowFiltering="true" AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith"
                                    UniqueName="Description">
                                    <EditItemTemplate>
                                        <telerik:RadTextBox ID="rtbDescription" runat="server" Width="90%" MaxLength="1000"
                                            AllowSorting="true" Text='<%# Bind("DESCRIPTION") %>' TabIndex="3" TextMode="MultiLine"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblDescription" runat="server" Text="*" Style="vertical-align: top"
                                            Height="30px" ForeColor="Red"></asp:Label>
                                        <br>
                                        <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="rtbDescription"
                                            Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="valClaimAllocCode"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:Label ID="lblDescription" runat="server" SkinID="NoBold" Text='<%# Eval("DESCRIPTION") %>'></asp:Label>
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="False"
                                        Width="50%" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="50%" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="PR_FLAG" FilterControlAltText="Filter PR_FLAG column"
                                    HeaderText="Patient Responsibility?" SortExpression="PR_FLAG" UniqueName="PR_FLAG"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="60%">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbPRFlag" runat="server" Width="70%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PR_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbPR_FLAG" runat="server" Checked='<%# If(Eval("PR_FLAG") Is DBNull.Value, "False", IIF(Eval("PR_FLAG")="Y","True","False")) %>'
                                            TabIndex="4" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbPR_FLAG" runat="server" SkinID="NoBold" Checked='<%# IIF(Eval("PR_FLAG")="Y","True","False") %>'
                                            Enabled="False" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbPR_FLAG" runat="server" Checked='<%# IIF(Eval("PR_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="100px" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ON_SCREEN_FLAG" FilterControlAltText="Filter ON_SCREEN_FLAG column"
                                    AllowFiltering="true" HeaderText="Show ON Screen?" SortExpression="ON_SCREEN_FLAG"
                                    UniqueName="ON_SCREEN_FLAG" AutoPostBackOnFilter="false" FilterControlWidth="60%"
                                    CurrentFilterFunction="StartsWith">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbONFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ON_SCREEN_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbON_SCREEN_FLAG" runat="server" Checked='<%# If(Eval("ON_SCREEN_FLAG") Is DBNull.Value, "False", IIF(Eval("ON_SCREEN_FLAG")="Y","True","False")) %>'
                                            TabIndex="5" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbON_SCREEN_FLAG" runat="server" SkinID="NoBold" Checked='<%# If(Eval("ON_SCREEN_FLAG") Is DBNull.Value, "False", IIF(Eval("ON_SCREEN_FLAG")="Y","True","False")) %>'
                                            Enabled="False" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="ON_SCREEN_FLAG" runat="server" Checked='<%# IIF(Eval("ON_SCREEN_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="70px"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="AR_FLAG" FilterControlAltText="Filter AR_FLAG column"
                                    AllowFiltering="true" HeaderText="AR?" SortExpression="AR_FLAG" UniqueName="AR_FLAG"
                                    AutoPostBackOnFilter="false" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbARFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("AR_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbAR_FLAG" runat="server" Checked='<%# If(Eval("AR_FLAG") Is DBNull.Value, "True", IIF(Eval("AR_FLAG")="Y","True","False")) %>'
                                            TabIndex="6" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbAR_FLAG" runat="server" SkinID="NoBold" Checked='<%# If(Eval("AR_FLAG") Is DBNull.Value, "False", IIF(Eval("AR_FLAG")="Y","True","False")) %>'
                                            Enabled="True" TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbAR_FLAGIt" runat="server" Checked='<%# IIF(Eval("AR_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="70px"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="CLIENT_EXCLUDE_REASON_FLAG" FilterControlAltText="Filter CLIENT_EXCLUDE_REASON_FLAG column"
                                    AllowFiltering="true" HeaderText="Exclude Reason?" SortExpression="CLIENT_EXCLUDE_REASON_FLAG" UniqueName="CLIENT_EXCLUDE_REASON_FLAG"
                                    AutoPostBackOnFilter="false" FilterControlWidth="60%" CurrentFilterFunction="StartsWith">
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbClientExcReaFlag" runat="server" Width="80%" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CLIENT_EXCLUDE_REASON_FLAG").CurrentFilterValue %>'
                                            OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                            ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </FilterTemplate>
                                    <InsertItemTemplate>
                                        <asp:CheckBox ID="cbClientExcRea_FLAG" runat="server" Checked='<%# If(Eval("CLIENT_EXCLUDE_REASON_FLAG") Is DBNull.Value, "False", IIF(Eval("CLIENT_EXCLUDE_REASON_FLAG")="Y","True","False")) %>'
                                            TabIndex="6" />
                                    </InsertItemTemplate>
                                    <EditItemTemplate>
                                        <asp:CheckBox ID="cbClientExcRea_FLAG" runat="server" SkinID="NoBold" Checked='<%# If(Eval("CLIENT_EXCLUDE_REASON_FLAG") Is DBNull.Value, "False", IIF(Eval("CLIENT_EXCLUDE_REASON_FLAG")="Y","True","False")) %>'
                                            Enabled="True" TabIndex="4" />
                                    </EditItemTemplate>
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbClientExcRea_FLAGIT" runat="server" Checked='<%# IIF(Eval("CLIENT_EXCLUDE_REASON_FLAG")="Y","True","False") %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="70px"
                                        Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" Wrap="True" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="ClaimAllocationCodesDelCmdClmn"
                                    ConfirmTextFormatString="Are you sure you want to delete this Claim Allocation Code - {0}?"
                                    ConfirmTextFields="ALLOCATION_TYPE" FilterControlAltText="Filter DelCmdClmn column">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="30px" Wrap="True" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="EDSClaimAllocationCodes" runat="server" DefaultContainerName="PMAdminEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="CLAIM_ALLOCATION_CODES" OrderBy="it.ALLOCATION_TYPE, it.ALLOCATION_CODE">
                        <InsertParameters>
                            <asp:Parameter Name="PR_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="PR_FLAG" DbType="String" />
                        </UpdateParameters>
                        <InsertParameters>
                            <asp:Parameter Name="ON_SCREEN_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="ON_SCREEN_FLAG" DbType="String" />
                        </UpdateParameters>
                        <InsertParameters>
                            <asp:Parameter Name="AR_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="AR_FLAG" DbType="String" />
                        </UpdateParameters>
                         <InsertParameters>
                            <asp:Parameter Name="CLIENT_EXCLUDE_REASON_FLAG" DbType="String" />
                        </InsertParameters>
                        <UpdateParameters>
                            <asp:Parameter Name="CLIENT_EXCLUDE_REASON_FLAG" DbType="String" />
                        </UpdateParameters>
                    </asp:EntityDataSource>
                    <asp:HiddenField ID="hfSaveChanges" runat="server" />
                </td>
            </tr>
            <tr align="center">
                <td>
                    <asp:Label ID="lblErrMsg" runat="server" ForeColor="Red"></asp:Label>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
