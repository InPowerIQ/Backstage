<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionParties.aspx.vb"
    Inherits="Admin_CommissionParties" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCmsParties" runat="server">
    <telerik:RadScriptManager ID="rsmCommissionParties" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCommissionParties" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCommissionParties" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCommissionParties">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCommissionParties" LoadingPanelID="ralpCommissionParties" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbCommissionParties" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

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

                function rbFind_OnClientClicked(sender) {
                    $find("<%= rtbLastName.ClientID %>").set_value("");
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                    $find("<%=rtbrwPtyId.ClientID %>").set_value("")
                    $find("<%= rwParties.ClientID %>").show();
                    PartyEmptyGrid();
                    return false;
                }

                function rgParties_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                    var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                    var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                    var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                    var PtyId = $find("<%=rtbrwPtyId.ClientID %>").get_value();
                    if (lastname == "" && name == "" && SSN == ""  && PtyNum == "" && PtyId=="") {
                        PartyEmptyGrid();
                    }
                    else {
                        BindPartyGrid();
                    }
                }

                function rbPartyFind_OnClientClicking(sender, args) {
                    var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                    var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                    var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                    var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                    var PtyId = $find("<%=rtbrwPtyId.ClientID %>").get_value();
                    if (lastname == "" && name == "" && SSN == ""  && PtyNum == "" && PtyId=="") {
                        alert("Please enter Search Condition");
                    }
                    else {
                        BindPartyGrid();
                    }
                    args.set_cancel(true);
                }

                function rbClear_OnClientClicked(sender, args) {
                    $find("<%= rtbLastName.ClientID %>").set_value("");
                    $find("<%= rtbFirstName.ClientID %>").set_value("");
                    $find("<%= rtbSSN.ClientID %>").set_value("");
                    $find("<%=rtbrwPtyId.ClientID %>").set_value("");
                    $find("<%= rgParties.ClientID %>").get_masterTableView().clearSelectedItems();
                    $find("<%=rtbrwPtyNum.ClientID %>").set_value("");
                    PartyEmptyGrid();
                }

                function rgParties_OnRowSelected(sender, args) {
                    document.getElementById("<%= hfPtyID.ClientID %>").value = args.get_item().get_dataItem()["PtyID"]
                    $find("<%= btnComsnParties.ClientID %>").click()
                    $find("<%= rwParties.ClientID %>").close();
                }

                function PtytbKeyPress(sender, event) {
                    if (event.keyCode == 13 || event.keyCode == 10) {
                    }
                }

                function rwParties_OnClientClose(sender, args) {
                    $find("<%= rgParties.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgParties.ClientID %>").get_masterTableView().dataBind();
                }

                function BindPartyGrid() {
                    $find("<%= ralpCommissionParties.ClientID %>").show("<%= rgParties.ClientID %>");
                    var lastname = $find("<%= rtbLastName.ClientID %>").get_value();
                    var name = $find("<%= rtbFirstName.ClientID %>").get_value();
                    var SSN = $find("<%= rtbSSN.ClientID %>").get_value();
                    var PtyId = $find("<%=rtbrwPtyId.ClientID %>").get_value();
                    var PtyNum = $find("<%=rtbrwPtyNum.ClientID %>").get_value();
                    var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                    var filterCond = "";
                    if (lastname != "") {
                        filterCond = filterCond + " AND LastName like '" + lastname + "%'";
                    }
                    if (name != "") {
                        filterCond = filterCond + " AND FirstName like '" + name + "%'";
                    }
                    if (SSN != "") {
                        filterCond = filterCond + " AND SSN like '" + SSN + "%'";
                    }
                    if (PtyNum != "") {
                        filterCond = filterCond + "AND PtyNum like '" + PtyNum + "%'";
                    }
                    if (PtyId != "") {
                        filterCond = filterCond + "AND PtyID like '" + PtyId + "%'";
                    }

                    pageIndex = rgParties.get_currentPageIndex();
                    PageMethods.GetPtyList(rgParties.get_currentPageIndex(), rgParties.get_sortExpressions().toString(), filterCond, GetPtyListSuccess, GetPtyListFailure);
                    return false;
                }

                function GetPtyListSuccess(ptyList) {
                    var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                    if (ptyList.length > 0) {
                        if (ptyList[0].ErrMsg == "SUCCESS") {
                            rgParties.clearSelectedItems();
                            rgParties.set_virtualItemCount(ptyList[0].RowCount);
                            rgParties.set_dataSource(ptyList);
                            rgParties.dataBind();
                        }
                        else {
                            alert(ptyList[0].ErrMsg);
                        }
                    }
                    else {
                        PartyEmptyGrid();
                    }
                    $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                    $find("<%= rwParties.ClientID %>").set_width(document.getElementById("<%= rgParties.ClientID %>").clientWidth + 50 + "px");
                    $find("<%= ralpCommissionParties.ClientID %>").hide("<%= rgParties.ClientID %>");
                    return false;
                }

                function GetPtyListFailure(result) {
                    alert(result.get_message());
                }

                function PartyEmptyGrid() {
                    var rgParties = $find("<%= rgParties.ClientID %>").get_masterTableView();
                    rgParties.clearSelectedItems();
                    rgParties.set_virtualItemCount(0);
                    rgParties.set_dataSource(new Array());
                    rgParties.dataBind();
                    $find("<%= rwParties.ClientID %>").set_height(document.getElementById("<%= tblPartySearch.ClientID %>").clientHeight + 70 + "px");
                    $find("<%= rtbrwPtyNum.ClientID %>").focus();
                }

                function rgPartyUsage_OnGridCreated(sender, args) {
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
                    var otherCtrlHt = 250;
                    var decideHt = browserWinHeight - otherCtrlHt;

                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("rgPartyUsage").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("rgPartyUsage").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                window.onresize = function () {
                    rgPartyUsage_OnGridCreated($find("<%= rgPartyUsage.ClientID %>"), '');
                }

                function rcbPartyType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function lnkAddRcd_OnClientClick(sender) {
                    if (document.getElementById("<%= hfPtyID.ClientID %>").value == "") {
                        alert("Please select a Party or save if this is a new Party");
                        return false;
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

                function rbDelete_OnClientClicking(sender, args) {
                    if (confirm("Are you sure you want to delete this Party?") == true) {

                    }
                    else {
                        args.set_cancel(true);
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCommissionParties" runat="server">
            <tr>
                <td>
                    <telerik:RadDataForm ID="rdfCommissionParties" runat="server" DataKeyNames="PTY_ID"
                        DataSourceID="edsCommissionParties" ResolvedRenderMode="Classic" DataSourceCount="0">
                        <ItemTemplate>
                        </ItemTemplate>
                        <EditItemTemplate>
                            <table>
                                <tr>
                                    <td valign="top" style="width: 50px">
                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                            TabIndex="1" ToolTip="Search Party" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add New Party"
                                            TabIndex="2" ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgAddParty_OnClick" />
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbPartyNum" runat="server" MaxLength="12" Text='<%# Bind("PTY_NUM") %>'
                                            ReadOnly="true" TabIndex="3" Width="150px" Style="text-transform: uppercase"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblPartyErrMsg" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPartyNum" runat="server" ControlToValidate="rtbPartyNum"
                                            ValidationGroup="valCommissionParties" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Party Num"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' MaxLength="40"
                                            TabIndex="4" Width="260px" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            ValidationGroup="valCommissionParties" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Name"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center" colspan="5" valign="top" style="padding-top: 5px;">
                                        <telerik:RadButton ID="rbUpdate" runat="server" Text="Update" CommandName="Update"
                                            TabIndex="5" ToolTip="Update" ValidationGroup="valCommissionParties">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                            TabIndex="6" ToolTip="Cancel">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbDelete" runat="server" Text="Delete" CommandName="Delete"
                                            TabIndex="7" ToolTip="Delete" OnClientClicking="rbDelete_OnClientClicking">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </EditItemTemplate>
                        <EmptyDataTemplate>
                            <table style="table-layout: fixed">
                                <tr>
                                    <td valign="top" style="width: 50px">
                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                            TabIndex="1" ToolTip="Search Party" OnClientClick="return rbFind_OnClientClicked(this);" />
                                        <asp:ImageButton ID="imgAddParty" runat="server" Height="18px" Width="18px" ToolTip="Add New Party"
                                            TabIndex="2" ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgAddParty_OnClick" />
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbPartyNum" runat="server" MaxLength="12" Width="150px"
                                            TabIndex="3" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPartyNum" runat="server" ControlToValidate="rtbPartyNum"
                                            ValidationGroup="valCommissionParties" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Party Num"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td style="padding-left: 5px" valign="top">
                                        <telerik:RadTextBox ID="rtbName" runat="server" MaxLength="40" Width="260px" TabIndex="4"
                                            Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            ValidationGroup="valCommissionParties" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Name"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                            </table>
                        </EmptyDataTemplate>
                        <InsertItemTemplate>
                            <table>
                                <tr>
                                    <td valign="top" style="width: 30px">
                                        <asp:ImageButton ID="imgFind" runat="server" Height="18px" Width="18px" ImageUrl="~/Picture/FindImage.jpg"
                                            TabIndex="1" ToolTip="Search Party" OnClientClick="return rbFind_OnClientClicked(this);" />
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblPartyNum" runat="server" Text="Party Num">
                                        </asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbPartyNum" runat="server" MaxLength="12" Text='<%# Bind("PTY_NUM") %>'
                                            TabIndex="3" Width="150px" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNumErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPartyNum" runat="server" ControlToValidate="rtbPartyNum"
                                            ValidationGroup="valCommissionParties" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Party Num"></asp:RequiredFieldValidator>
                                    </td>
                                    <td valign="top">
                                        <asp:Label ID="lblName" runat="server" Text="Name"></asp:Label>
                                    </td>
                                    <td valign="top">
                                        <telerik:RadTextBox ID="rtbName" runat="server" Text='<%# Bind("NAME") %>' MaxLength="40"
                                            TabIndex="4" Width="260px" Style="text-transform: uppercase" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </telerik:RadTextBox>
                                        <asp:Label ID="lblNameErr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="rtbName"
                                            ValidationGroup="valCommissionParties" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter Name"></asp:RequiredFieldValidator>
                                    </td>
                                </tr>
                                <tr>
                                    <td align="center" colspan="5" valign="top" style="padding-top: 5px;">
                                        <telerik:RadButton ID="rbSave" runat="server" Text="Save" CommandName="PerformInsert"
                                            ValidationGroup="valCommissionParties" TabIndex="5" ToolTip="Save">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbCancel" runat="server" Text="Cancel" CommandName="Cancel"
                                            TabIndex="6" ToolTip="Cancel">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                            </table>
                        </InsertItemTemplate>
                    </telerik:RadDataForm>
                    <asp:EntityDataSource ID="edsCommissionParties" runat="server" DefaultContainerName="AdminBillCommissionEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EnableUpdate="True"
                        EntitySetName="PARTIES">
                        <InsertParameters>
                            <asp:Parameter Name="FID_SSN" DbType="String" />
                            <asp:Parameter Name="PTY_TYPE" DbType="String" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgPartyUsage" runat="server" DataSourceID="edsPartyUsage" Width="600px"
                        AllowAutomaticDeletes="True" AllowAutomaticInserts="True" GroupPanelPosition="Top"
                        ResolvedRenderMode="Classic" AllowFilteringByColumn="false" AllowSorting="true">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="True" UseStaticHeaders="True" />
                            <ClientEvents OnGridCreated="rgPartyUsage_OnGridCreated" />
                        </ClientSettings>
                        <ValidationSettings ValidationGroup="ValPartyTypes" />
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="PTY_USG_ID" CommandItemDisplay="Top"
                            EditMode="InPlace" DataSourceID="edsPartyUsage">
                            <CommandItemSettings AddNewRecordText="Add Party Type" />
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                            <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                CommandName="InitInsert" ToolTip="Add Party Type" OnClientClick="return lnkAddRcd_OnClientClick(this);" />
                                        </td>
                                        <td style="white-space: nowrap">
                                            <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Party Type" CommandName="InitInsert"
                                                SkinID="NoBold" OnClientClick="return lnkAddRcd_OnClientClick(this);"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" width="95%" style="white-space: nowrap">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap;" width="95%">
                                            <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="EditParties"
                                    InsertText="Save">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Font-Bold="True"
                                        Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridEditCommandColumn>
                                <telerik:GridTemplateColumn DataField="PARTY_TYPES.DESCRIPTION" FilterControlAltText="Filter PARTY_TYPES.DESCRIPTION column"
                                    HeaderText="Description" SortExpression="PARTY_TYPES.DESCRIPTION" UniqueName="PARTY_TYPES.DESCRIPTION"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:Label ID="lblPartyType" runat="server" Text='<%# Eval("PARTY_TYPES.DESCRIPTION") %>'
                                            SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <EditItemTemplate>
                                        <telerik:RadComboBox ID="rcbPartyType" runat="server" AppendDataBoundItems="true"
                                            ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="rcbPartyType_OnClientKeyPressing"
                                            Filter="StartsWith" HighlightTemplatedItems="true" MarkFirstMatch="true" DataSourceID="sdsPartyTypes"
                                            DataTextField="description" EmptyMessage="Select" DataValueField="pty_typ_id"
                                            AutoPostBack="false" SelectedValue='<%# Bind("PTY_TYP_ID") %>' Width="80%" TabIndex="11">
                                        </telerik:RadComboBox>
                                        <asp:Label ID="lblMandPartyType" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                        <br />
                                        <asp:RequiredFieldValidator ID="rfvPartyTypes" runat="server" ControlToValidate="rcbPartyType"
                                            Display="Dynamic" ValidationGroup="ValPartyTypes" ErrorMessage="Please select Description"
                                            ForeColor="Red"></asp:RequiredFieldValidator>
                                    </EditItemTemplate>
                                    <HeaderStyle Font-Bold="true" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                        Width="250px" />
                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="250px" Wrap="false" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DeleteParties"
                                    ConfirmTextFields="PARTY_TYPES.DESCRIPTION" ConfirmTextFormatString="Are you sure you want to delete the Party Type - {0}?">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                </telerik:GridButtonColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsPartyUsage" runat="server" DefaultContainerName="AdminBillCommissionEntities"
                        EnableDelete="True" EnableFlattening="False" EnableInsert="True" EntitySetName="PARTY_USAGES"
                        Include="PARTY_TYPES">
                        <InsertParameters>
                            <asp:ControlParameter ControlID="hfPtyID" DbType="Int32" Name="PTY_ID" PropertyName="Value" />
                        </InsertParameters>
                    </asp:EntityDataSource>
                    <asp:SqlDataSource ID="sdsPartyTypes" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT    		
                                pt.description
                              , pt.pty_typ_id
                         FROM 
                                party_types pt
                         WHERE
                                pt.pty_typ_code IN ('AGN', 'AGY', 'BRO', 'COMM_CARR')                               
                         ORDER BY
                               pt.description"></asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfPtyID" runat="server" />
                    <telerik:RadButton ID="btnComsnParties" AutoPostBack="true" runat="server" Style="display: none;">
                    </telerik:RadButton>
                  
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwParties" runat="server" Title="Persons" VisibleStatusbar="false"
            Width="760px" Height="290px" Modal="true" EnableShadow="true" Opacity="100" Behaviors="Move,Close"
            KeepInScreenBounds="true" OnClientClose="rwParties_OnClientClose">
            <ContentTemplate>
                <table id="tblPartySearch" runat="server">

                <tr>
                        <td>
                            <asp:Label ID="lblrwPtyNum" runat="server" Text="Party Num :"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbrwPtyNum" runat="server" Width="145px" MaxLength="20"
                                onkeydown="return PtytbKeyPress(this, event);" TabIndex="1">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        <asp:Label ID="lblrwPtyId" runat="server" Text="Party ID :"></asp:Label>
                        </td>
                        <td>
                        <telerik:RadTextBox ID="rtbrwPtyId" runat="server" Width="145px" MaxLength="20"
                                onkeydown="return PtytbKeyPress(this, event);" TabIndex="2">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblSSN" runat="server" Text="SSN : "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbSSN" runat="server" Width="145px" MaxLength="12" TabIndex="3"
                                onkeydown="return PtytbKeyPress(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <asp:Label ID="lblFirstName" runat="server" Text="First Name : "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbFirstName" runat="server" Width="150px" MaxLength="40"
                                TabIndex="4" onkeydown="return PtytbKeyPress(this, event);">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblLastName" runat="server" Text="Name : "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbLastName" runat="server" Width="145px" MaxLength="40"
                                TabIndex="5" onkeydown="return PtytbKeyPress(this, event);">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center">
                            <telerik:RadButton ID="rbPartyFind" runat="server" Text="Find" AutoPostBack="false"
                                OnClientClicking="rbPartyFind_OnClientClicking" TabIndex="6">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                                TabIndex="7" OnClientClicked="rbClear_OnClientClicked">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4">
                            <telerik:RadGrid ID="rgParties" runat="server" AllowSorting="true" AllowPaging="true"
                                Width="720px" Font-Size="8pt" EnableViewState="false" TabIndex="6" PagerStyle-AlwaysVisible="true"
                                PagerStyle-PageButtonCount="10" PageSize="50" PagerStyle-Mode="NumericPages">
                                <ClientSettings ClientEvents-OnCommand="rgParties_OnCommand" Selecting-AllowRowSelect="true"
                                    ClientEvents-OnRowSelected="rgParties_OnRowSelected" Scrolling-AllowScroll="true"
                                    Scrolling-UseStaticHeaders="true">
                                </ClientSettings>
                                <MasterTableView HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                    ClientDataKeyNames="pty_id" AllowMultiColumnSorting="true" CommandItemDisplay="None">
                                    <NoRecordsTemplate>
                                        <center>
                                            No Party records to display.</center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridClientSelectColumn ItemStyle-Width="30px" HeaderStyle-Width="30px">
                                        </telerik:GridClientSelectColumn>
                                        <telerik:GridBoundColumn HeaderText="Party Num" DataField="PtyNum" SortExpression="PtyNum"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                            HeaderStyle-Width="100px" ItemStyle-Width="100px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="First Name" DataField="FirstName" SortExpression="FirstName"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                            HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="MI" DataField="MI" SortExpression="MI" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="40px"
                                            ItemStyle-Width="40px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Name" DataField="LastName" SortExpression="LastName"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="true"
                                            HeaderStyle-Width="150px" ItemStyle-Width="150px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="SSN" DataField="SSN" SortExpression="SSN" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                            ItemStyle-Width="80px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="Suffix" DataField="Suffix" SortExpression="Suffix"
                                            HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                            HeaderStyle-Width="60px" ItemStyle-Width="60px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn HeaderText="DOB" DataField="DOB" SortExpression="DOB" HeaderStyle-Font-Bold="true"
                                            ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="80px"
                                            ItemStyle-Width="80px">
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn UniqueName="PtyID" Visible="false" DataField="PtyID">
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
