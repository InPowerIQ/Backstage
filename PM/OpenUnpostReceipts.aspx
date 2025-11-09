<%@ Page Language="VB" AutoEventWireup="false" CodeFile="OpenUnpostReceipts.aspx.vb"
    Inherits="OpenUnpostReceipts" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmOpenUnpostReceipts" runat="server">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpOpenUnpostReceipts" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramOpenUnpostReceipts" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblOpenUnpostReceipts">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblOpenUnpostReceipts" LoadingPanelID="ralpOpenUnpostReceipts" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpOpenUnpostReceipts" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbOpenUnpostReceipts" runat="server">
        <script type="text/javascript">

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

            function rgReceipts_GridCreated(sender, args) {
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

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (document.getElementById("<%= hfFiltering.ClientID %>").value == "Yes")
                    var decidedHt = browserWinHeight * 0.5;
                else
                    var decidedHt = browserWinHeight * 0.6;

                if (decidedHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decidedHt + 30 + "px";
                }
            }

            // Resize the grid while resizing the window.
            window.onresize = function () {
                rgReceipts_GridCreated($find("<%= rgReceipts.ClientID %>"), '');
            }

            function imgbtnAttach_OnClientClick(sender) {
                var rowindex = sender.parentNode.parentNode.rowIndex;
                var rgReceipts = $find("<%= rgReceipts.ClientID%>").get_masterTableView();

                if (rgReceipts.get_selectedItems().length != 0) {
                    if (rgReceipts.get_selectedItems()[0].get_itemIndex() != rowindex - 1) {
                        if (rgReceipts.get_dataItems().length > 0) {
                            rgReceipts.selectItem(rowindex - 1);
                        }
                    }
                } else {
                    if (rgReceipts.get_dataItems().length > 0) {
                        rgReceipts.selectItem(rowindex - 1);
                    }
                }

                BindEmptyAttachment();

                var hfPMRecID = document.getElementById(sender.id.replace("imgbtnAttach", "hfPMRecID")).value;

                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPMRecId").value = hfPMRecID;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "Y";
                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = "RECEIPT - Document #: " + $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[rowindex - 1].getDataKeyValue("document_num") + "/ Carrier Name: " + $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[rowindex - 1].getDataKeyValue("CarrierName");
                GetBindAttachments();
                return false;
            }

            // Added By Vignesh Babu.S.S on 12-23-2016 To Select Row when Clicking "Open" Link Button
            function lnkOpenUnpost_OnClientClick(sender, docNum, index) {
                var rgReceipts = $find("<%= rgReceipts.ClientID %>").get_masterTableView();
                rgReceipts.clearSelectedItems();
                rgReceipts.get_dataItems()[index].set_selected(true);
                if (!confirm("Are you sure you want to open this receipt with Doc Num- " + docNum + "?")) {
                    return false;
                }
            }

            // Added school combobox for filter records

            function rbGetRecord_OnClientClicking(sender, args) {
                var selGroupText = $find("rcbReceGroup").get_text();
                if (selGroupText == "") {
                    $find("<%= rcbReceGroup.ClientID %>").clearItems();
                    document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                }
                if (document.getElementById("<%= hfGroupId.ClientID %>").value != "" && selGroupText != "")
                    var selGroup = document.getElementById("<%= hfGroupId.ClientID %>").value;
                else
                    var selGroup = "";                                    
            }

            function rcbReceGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();

            }

            function rcbReceGroup_OnClientSelectedIndexChanged(sender, args) {

                if (sender.get_selectedItem() != null) {
                    document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                    var rcbReceGroup = $find("<%= rcbReceGroup.ClientID %>");
                    var grpName = sender.get_selectedItem().get_attributes().getAttribute("name");
                    rcbReceGroup.set_text(grpName);
                }
            }


            function rcbReceGroup_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
                        if (item != null) {
                            // item.select();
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
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            // Updated By Vignesh Babu.S.S on 11-30-2016 To add keycode 13 option
            function openUnRec_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_text(sender.get_highlightedItem().get_text());
                        sender.commitChanges();
                    }
                }
            }

            // Added by Vignesh Babu.S.S on 11-29-2016 To Get KeyCode 119 For F8
            function rgReceipts_OnKeyDown(e) {
                if (e.keyCode == 119) {
                    e.preventDefault();
                    document.activeElement.blur();
                    setTimeout(function () { rbGetRecord.click(); }, 50);                            
                }
            }
             
        </script>
    </telerik:RadScriptBlock>
    <table id="tblOpenUnpostReceipts" runat="server" width="100%" style="table-layout: fixed;">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <asp:Label ID="lblSchool" runat="server" Text="School: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbReceGroup" runat="server" AppendDataBoundItems="true"
                                Width="300px" EmptyMessage="" DropDownWidth="400px" EnableLoadOnDemand="true"
                                OnClientKeyPressing="openUnRec_OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                ChangeTextOnKeyBoardNavigation="true" DataTextField="grp_num" OnClientItemsRequesting="rcbReceGroup_OnClientItemsRequesting"
                                OnClientSelectedIndexChanged="rcbReceGroup_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbReceGroup_OnClientItemsRequested"
                                AutoPostBack="false">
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
                                                        #= Attributes.grpnum #  
                                                    </td>
                                                    <td align="left">
                                                        #= Text #     
                                                    </td>
                                                </tr>
                                             </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="../wsPMSystem.asmx" Method="GetGroups">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td style="padding-left: 3px;">
                            <telerik:RadButton ID="rbGetRecord" runat="server" Text="Get Receipts (F8)" OnClientClicking="rbGetRecord_OnClientClicking"
                                Width="120px">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
                <table width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgReceipts" runat="server" HeaderStyle-Font-Bold="true" AllowSorting="true"
                                DataSourceID="SDSReceipts" AllowFilteringByColumn="false" Width="100%" AllowAutomaticUpdates="true"
                                AllowPaging="true" OnKeyDown="rgReceipts_OnKeyDown(event);">
                                <GroupingSettings CaseSensitive="false" />
                                <ClientSettings>
                                    <Selecting AllowRowSelect="true" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                    <ClientEvents OnGridCreated="rgReceipts_GridCreated" />
                                </ClientSettings>
                                <MasterTableView AutoGenerateColumns="False" DataKeyNames="PM_REC_ID,bill_through_amd_flag"
                                    ClientDataKeyNames="document_num,CarrierName" DataSourceID="SDSReceipts" Width="100%"
                                    AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                    <CommandItemSettings ShowAddNewRecordButton="false" />
                                    <CommandItemTemplate>
                                        <table id="tblCmItmTmplte" runat="server" width="100%">
                                            <tr>
                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                    </asp:LinkButton>
                                                </td>
                                                <td align="right" width="80%" style="white-space: nowrap;">
                                                    <asp:LinkButton ID="lnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                                </td>
                                                <td align="right" width="95%" style="white-space: nowrap;">
                                                    <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                        Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                </td>
                                            </tr>
                                        </table>
                                    </CommandItemTemplate>
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display
                                        </center>
                                    </NoRecordsTemplate>
                                    <Columns>
                                        <telerik:GridTemplateColumn HeaderText="" AllowFiltering="false" AllowSorting="false">
                                            <ItemTemplate>
                                                <asp:ImageButton ID="imgbtnAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                    Width="18px" Height="18px" OnClientClick="return imgbtnAttach_OnClientClick(this);" />
                                                <asp:HiddenField ID="hfPMRecID" runat="server" Value='<%# Eval("PM_REC_ID") %>' />
                                            </ItemTemplate>
                                            <HeaderStyle Width="30px" />
                                            <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn HeaderText="Open" AutoPostBackOnFilter="false" AllowFiltering="false"
                                            FilterControlWidth="70%">
                                            <ItemTemplate>
                                                <asp:LinkButton ID="lnkOpenUnpost" runat="server" ForeColor="#0000ff" OnClick="lnkOpenUnpost_Click"
                                                    OnClientClick="return lnkOpenUnpost_OnClientClick(this);" Text="Open"></asp:LinkButton>
                                                <asp:HiddenField ID="hfGRPID" runat="server" Value='<%# Eval("GRP_ID") %>' />
                                                <asp:HiddenField ID="hfPMRecpID" runat="server" Value='<%# Eval("PM_REC_ID") %>' />
                                                <asp:HiddenField ID="hfCarrierName" runat="server" Value='<%# Eval("CarrierName") %>' />
                                                <asp:HiddenField ID="hfSchool" runat="server" Value='<%# Eval("GRP_NAME") %>' />
                                                <asp:HiddenField ID="hfBillThruAMDFlag" runat="server" Value='<%# Eval("bill_through_amd_flag") %>' />
                                            </ItemTemplate>
                                            <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="100px" />
                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridDateTimeColumn DataField="BatchDate" FilterControlAltText="Filter BatchDate column"
                                            FilterDateFormat="MM-dd-yyyy" HeaderText="Batch Date" SortExpression="BatchDate"
                                            UniqueName="BatchDate" AutoPostBackOnFilter="false" FilterControlWidth="70%"
                                            CurrentFilterFunction="EqualTo" PickerType="None" DataFormatString="{0:MM-dd-yyyy}"
                                            DataType="System.DateTime" AndCurrentFilterFunction="EqualTo">
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridDateTimeColumn>
                                        <telerik:GridTemplateColumn DataField="CarrierName" FilterControlAltText="Filter CarrierName column"
                                            HeaderText="Carrier Name" SortExpression="CarrierName" UniqueName="CarrierName"
                                            AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                            <ItemTemplate>
                                                <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold" Text='<%# Eval("CarrierName") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="300px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                            HeaderText="Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" AutoPostBackOnFilter="false"
                                            FilterControlWidth="80%">
                                            <ItemTemplate>
                                                <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter PAYMENT_TYPE column"
                                            HeaderText="Payment Type" SortExpression="PAYMENT_TYPE" UniqueName="PAYMENT_TYPE"
                                            AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                            <ItemTemplate>
                                                <asp:Label ID="lblPayementType" runat="server" SkinID="NoBold" Text='<%# Eval("PAYMENT_TYPE") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="ERA_FLAG" FilterControlAltText="Filter ERA_FLAG column"
                                            HeaderText="ERA?" SortExpression="ERA_FLAG" UniqueName="ERA_FLAG" FilterControlWidth="30px">
                                            <FilterTemplate>
                                                <telerik:RadComboBox ID="rcbERAFlag" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ERA_FLAG").CurrentFilterValue %>'
                                                    Width="50px" AutoPostBack="false" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false"
                                                    OnClientKeyPressing="openUnRec_OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                        <telerik:RadComboBoxItem Text="No" Value="N" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </FilterTemplate>
                                            <ItemTemplate>
                                                <asp:CheckBox ID="cbEraFlag" runat="server" Checked='<%# IIF(Eval("ERA_FLAG")="Y","True","False") %>'
                                                    onclick="javascript:return false;" />
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="80px" />
                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                            HeaderText="Doc Num" SortExpression="DOCUMENT_NUM" UniqueName="DOCUMENT_NUM"
                                            AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                            <ItemTemplate>
                                                <asp:Label ID="lblDocumentNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUM") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="GRP_NAME" FilterControlAltText="Filter GRP_NAME column"
                                            HeaderText="School" SortExpression="GRP_NAME" UniqueName="GRP_NAME" AutoPostBackOnFilter="false"
                                            FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NAME") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="300px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="BILLING_MEMO" FilterControlAltText="Filter BILLING_MEMO column"
                                            HeaderText="Memo" SortExpression="BILLING_MEMO" UniqueName="BILLING_MEMO" AutoPostBackOnFilter="false"
                                            FilterControlWidth="80%">
                                            <ItemTemplate>
                                                <asp:Label ID="lblBilling" runat="server" SkinID="NoBold" Text='<%# Eval("BILLING_MEMO") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="300px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridTemplateColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                            HeaderText="Group Num" SortExpression="GRP_NUM" UniqueName="GRP_NUM" AutoPostBackOnFilter="false"
                                            FilterControlWidth="80%">
                                            <ItemTemplate>
                                                <asp:Label ID="lblGroupNum" runat="server" SkinID="NoBold" Text='<%# Eval("GRP_NUM") %>'></asp:Label>
                                            </ItemTemplate>
                                            <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                                Width="120px" />
                                            <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                        </telerik:GridTemplateColumn>
                                        <telerik:GridBoundColumn DataField="Address_1" FilterControlAltText="Filter Address_1 column"
                                            AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Address 1" SortExpression="Address_1" UniqueName="Address_1">
                                            <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Address_2" FilterControlAltText="Filter Address_2 column"
                                            AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Address 2" SortExpression="Address_2" UniqueName="Address_2">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="City" FilterControlAltText="Filter City column"
                                            AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier City" SortExpression="City" UniqueName="City">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="State" FilterControlAltText="Filter State column"
                                            AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier State" SortExpression="State" UniqueName="State">
                                            <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Zip" FilterControlAltText="Filter Zip column"
                                            AutoPostBackOnFilter="false" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Zip" SortExpression="Zip" UniqueName="Zip">
                                            <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="SDSReceipts" runat="server" ProviderName="System.Data.OracleClient">
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:HiddenField ID="hfFiltering" runat="server" />
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <asp:HiddenField ID="hfGroupId" runat="server" />
    <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </form>
</body>
</html>
