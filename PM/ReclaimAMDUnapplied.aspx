<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ReclaimAMDUnapplied.aspx.vb"
    Inherits="PM_ReclaimAMDUnapplied" %>

<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucClaimPosting.ascx" TagName="ClaimPosting" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmReclaimAMDUnapplied" runat="server">
    <telerik:RadScriptManager ID="rsmReclaimAMD" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpReclaimAMD" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramReclaimAMD" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblReclaimAMD">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblReclaimAMD" LoadingPanelID="ralpReclaimAMD" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpReclaimAMD" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClaimPost">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimPost" LoadingPanelID="ralpReclaimAMD" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="rbCancel">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="rgReceiptApplication" LoadingPanelID="ralpReclaimAMD" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbApproveInvoice" runat="server">
        <script type="text/javascript">
            //var browserWinHeight, browserWinWidth;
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

            function pageLoad(sender, args) {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function rgReclaim_OnGridCreated(sender, args) {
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
                var otherCtrlHt = 200;
                var decideHeight = (browserWinHeight - otherCtrlHt) * 0.92;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 0 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";
            }

            function rwClaimPosting_OnClientBeforeShow(sender, args) {
                var browserWinHeight, browserWinWidth;
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }

                $find("<%= rwClaimPosting.ClientID%>").set_width(browserWinWidth - 45);
                $find("<%= rwClaimPosting.ClientID%>").set_height(browserWinHeight - 70);
            }

            function ResizeClaimPostWindow() {
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }

            }

            function rwClaimPosting_OnClientShow(sender, args) {
                var size = screen.width;
                var width = size / 1.4;
                var height = size / 4.5;
                sender.setSize(width, height);
                sender.moveTo(height, sender.get_top());
            }

            function rwChargePosting_OnClientClose(sender, args) {
                sender.close();
                document.getElementById("<%=btnPostingClose.clientID %>").click();
                rgReclaim_OnGridCreated($find("<%= rgReclaim.ClientID %>"), '');
            }

            function lnkReclaim_OnClientClick(sender, carrier_name, rec_date, amount, school, pm_rec_id, grp_id, itemIndex) {
                $find("<%=rgReclaim.ClientID %>").clearSelectedItems();
                $find("<%=rgReclaim.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                document.getElementById("<%= hfPostingRowSelect.ClientID %>").value = pm_rec_id;

                $find("<%= rwClaimPosting.ClientID%>").set_title("Receipt Application - " + carrier_name + " ; " + rec_date + " ; $" + amount + " ; " + school)
                ucClaimPost(pm_rec_id, amount, $find("<%= rwClaimPosting.ClientID%>").get_id(), grp_id);
                return false;
            }

            function imgbtnAttach_OnClientClick(sender, selectIndex, pm_rec_id) {
                $find("<%=rgReclaim.ClientID %>").clearSelectedItems();
                $find("<%=rgReclaim.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                document.getElementById("<%= hfPostingRowSelect.ClientID %>").value = pm_rec_id;

                // Added by Karthik on 10-06-2016
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID";
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfPMRecId").value = pm_rec_id;
                document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";

                var masterTableView = $find("<%= rgReclaim.ClientID %>").get_masterTableView();
                var docNum = masterTableView.get_selectedItems()[0].getDataKeyValue("DOCUMENT_NUM");
                var batchDate = new Date(masterTableView.get_selectedItems()[0].getDataKeyValue("PM_REC_BCH_DATE")).format("MM-dd-yyyy");
                var carrName = masterTableView.get_selectedItems()[0].getDataKeyValue("carrier_Name");
                document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = " Attachments - Document #: " + docNum + " / Batch Date: " + batchDate + " / Carrier Name: " + carrName;

                $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                GetBindAttachments();
                return false;
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            // Added By Vignesh Babu.S.S on 12-23-2016 
            function rgReclaim_OnKeyDown(event) {
                if (event.keyCode == 119)
                    rbGetRecord.click()
            }

        </script>
    </telerik:RadScriptBlock>
    <table id="tblReclaimAMD" runat="server" width="100%" style="table-layout: fixed;">
        <tr>
            <td>
                <telerik:RadButton ID="rbGetRecord" Text="Get Record (F8)" runat="server" ToolTip="Get Record (F8)" >
                </telerik:RadButton>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadGrid ID="rgReclaim" runat="server" GroupingSettings-CaseSensitive="false"
                    OnKeyDown="rgReclaim_OnKeyDown(event);" DataSourceID="sdsReclaim" HeaderStyle-Font-Bold="true"
                    AllowSorting="true" AllowFilteringByColumn="true" AllowPaging="true" Width="100%"
                    AllowAutomaticUpdates="true" PagerStyle-AlwaysVisible="true">
                    <ClientSettings Selecting-AllowRowSelect="true">
                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" />
                        <ClientEvents OnGridCreated="rgReclaim_OnGridCreated" />
                    </ClientSettings>
                    <MasterTableView AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                        DataKeyNames="PM_REC_ID,DOCUMENT_NUM,carrier_Name,PM_REC_BCH_DATE,name,GRP_NUM,amount,grp_id"
                        AllowMultiColumnSorting="true" ClientDataKeyNames="DOCUMENT_NUM,carrier_Name,PM_REC_BCH_DATE">
                        <CommandItemSettings ShowAddNewRecordButton="false" />
                        <CommandItemTemplate>
                            <table id="tblCmItmTmplte" runat="server" width="100%">
                                <tr>
                                    <td style="white-space: nowrap;">
                                        <asp:Label ID="lblPostReceipt" runat="server" Text="Reclaim AMD Unapplied"></asp:Label>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                        <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                        </asp:LinkButton>
                                    </td>
                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                        <asp:LinkButton ID="lnkFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                    </td>
                                    <td align="right" width="20px" style="white-space: nowrap;">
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
                                    <asp:ImageButton ID="imgbtnPostingAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                        Width="18px" Height="18px" />
                                </ItemTemplate>
                                <HeaderStyle Width="30px" VerticalAlign="Top" />
                                <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="ERA_FLAG" FilterControlAltText="Filter ERA_FLAG column"
                                HeaderText="ERA?" SortExpression="ERA_FLAG" UniqueName="ERA_FLAG" FilterControlWidth="52%"
                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                <ItemTemplate>
                                    <asp:CheckBox ID="cbEraFlag" runat="server" Checked='<%# IIF(Eval("ERA_FLAG")="Y","True","False") %>'
                                        Enabled="false" />
                                </ItemTemplate>
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbPostingERA" runat="server" Width="50px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ERA_FLAG").CurrentFilterValue %>'
                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                            <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </FilterTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="70px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="70px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn HeaderText="Reclaim" UniqueName="Reclaim" AllowFiltering="false">
                                <ItemTemplate>
                                    <asp:LinkButton ID="lnkReclaim" runat="server" ForeColor="#0000ff" Text="Reclaim"
                                        ToolTip="Reclaim"></asp:LinkButton>
                                </ItemTemplate>
                                <HeaderStyle Font-Bold="True" VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="90px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="PM_REC_BCH_DATE" FilterControlAltText="Filter PM_REC_BCH_DATE column"
                                HeaderText="Batch Date" SortExpression="PM_REC_BCH_DATE" UniqueName="PM_REC_BCH_DATE"
                                DataType="System.DateTime" AutoPostBackOnFilter="false" FilterControlWidth="70%"
                                CurrentFilterFunction="EqualTo">
                                <ItemTemplate>
                                    <asp:Label ID="lblPostBchDate" runat="server" SkinID="NoBold" Text='<%# Bind("PM_REC_BCH_DATE","{0:MM-dd-yyyy}") %>'>  ></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="120px" />
                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="120px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="name" FilterControlAltText="Filter name column"
                                HeaderText="School" SortExpression="name" UniqueName="GRP_NAME" AutoPostBackOnFilter="false"
                                FilterControlWidth="80%" CurrentFilterFunction="StartsWith">
                                <ItemTemplate>
                                    <asp:Label ID="lblGroupName" runat="server" SkinID="NoBold" Text='<%# Eval("name") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="300px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                HeaderText="Receipt Amount" SortExpression="AMOUNT" UniqueName="AMOUNT" AutoPostBackOnFilter="false"
                                FilterControlWidth="80%">
                                <ItemTemplate>
                                    <asp:Label ID="lblAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("AMOUNT")) %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="120px" />
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="openamount" DataType="System.Decimal" FilterControlAltText="Filter openamount column"
                                HeaderText="Open Amount" SortExpression="openamount" UniqueName="OPEN_AMOUNT"
                                AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                <ItemTemplate>
                                    <asp:Label ID="lblOpenAmount" runat="server" SkinID="NoBold" Text='<%# String.Format("{0:n2}",Eval("openamount")) %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="120px" />
                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="carrier_Name" FilterControlAltText="Filter carrier_Name column"
                                HeaderText="Carrier" SortExpression="carrier_Name" UniqueName="INS_CARR_NAME"
                                AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                <ItemTemplate>
                                    <asp:Label ID="lblCarrierName" runat="server" SkinID="NoBold" Text='<%# Eval("carrier_Name") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="300px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter PAYMENT_TYPE column"
                                HeaderText="Payment Type" SortExpression="PAYMENT_TYPE" UniqueName="PAYMENT_TYPE"
                                AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                <ItemTemplate>
                                    <asp:Label ID="lblPayementType" runat="server" SkinID="NoBold" Text='<%# Eval("PAYMENT_TYPE") %>'></asp:Label>
                                </ItemTemplate>
                                <FilterTemplate>
                                    <telerik:RadComboBox ID="rcbPostPaymentType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue %>'
                                        OnClientKeyPressing="OnClientKeyPressing" Filter="StartsWith" MarkFirstMatch="true"
                                        ChangeTextOnKeyBoardNavigation="true">
                                        <Items>
                                            <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                            <telerik:RadComboBoxItem runat="server" Text="CHECK" Value="CHECK" />
                                            <telerik:RadComboBoxItem runat="server" Text="EFT" Value="EFT" />
                                            <telerik:RadComboBoxItem runat="server" Text="LOCKBOX" Value="LOCKBOX" />
                                            <telerik:RadComboBoxItem runat="server" Text="FORWARDED" Value="FORWARDED" />
                                            <telerik:RadComboBoxItem runat="server" Text="RETURNED" Value="RETURNED" />
                                            <telerik:RadComboBoxItem runat="server" Text="REFUND" Value="REFUND" />
                                            <telerik:RadComboBoxItem runat="server" Text="TRANSFER" Value="TRANSFER" />
                                            <telerik:RadComboBoxItem runat="server" Text="PATIENT" Value="PATIENT" />
                                            <telerik:RadComboBoxItem runat="server" Text="DOCTOR" Value="DOCTOR" />
                                            <telerik:RadComboBoxItem runat="server" Text="TRAINER" Value="TRAINER" />
                                            <telerik:RadComboBoxItem runat="server" Text="HEALTH" Value="HEALTH" />
                                            <telerik:RadComboBoxItem runat="server" Text="COUNSEL" Value="COUNSEL" />
                                            <telerik:RadComboBoxItem runat="server" Text="SCHOOL" Value="SCHOOL" />
                                            <telerik:RadComboBoxItem runat="server" Text="CREDITCARD" Value="CREDITCARD" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </FilterTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="120px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                HeaderText="Document Num" SortExpression="DOCUMENT_NUM" UniqueName="DOCUMENT_NUM"
                                AutoPostBackOnFilter="false" FilterControlWidth="80%">
                                <ItemTemplate>
                                    <asp:Label ID="lblDocumentNum" runat="server" SkinID="NoBold" Text='<%# Eval("DOCUMENT_NUM") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="120px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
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
                            <telerik:GridTemplateColumn DataField="address_1" FilterControlAltText="Filter address_1  column"
                                HeaderText="Carrier Address 1" SortExpression="address_1" UniqueName="INS_CARR_ADDRESS_1"
                                AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                <ItemTemplate>
                                    <asp:Label ID="lblPostAddr1" runat="server" Wrap="true" SkinID="NoBold" Text='<%# Eval("address_1") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="130px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="address_2" FilterControlAltText="Filter address_2 column"
                                HeaderText="Carrier Address 2" SortExpression="address_2" UniqueName="INS_CARR_ADDRESS_2"
                                AutoPostBackOnFilter="false" FilterControlWidth="70%">
                                <ItemTemplate>
                                    <asp:Label ID="lblPostAddr2" runat="server" SkinID="NoBold" Wrap="true" Text='<%# Eval("address_2") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="130px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="city" FilterControlAltText="Filter city column"
                                HeaderText="Carrier City" SortExpression="city" UniqueName="INS_CARR_CITY" AutoPostBackOnFilter="false"
                                FilterControlWidth="70%">
                                <ItemTemplate>
                                    <asp:Label ID="lblPostCity" runat="server" SkinID="NoBold" Text='<%# Eval("city") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="90px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="90px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="state" FilterControlAltText="Filter state column"
                                HeaderText="Carrier State" SortExpression="state" UniqueName="INS_CARR_STATE"
                                AutoPostBackOnFilter="false" FilterControlWidth="60%">
                                <ItemTemplate>
                                    <asp:Label ID="lblPostState" runat="server" SkinID="NoBold" Text='<%# Eval("state") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="60px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                            </telerik:GridTemplateColumn>
                            <telerik:GridTemplateColumn DataField="zip" FilterControlAltText="Filter zip column"
                                HeaderText="Carrier Zip" SortExpression="zip" UniqueName="INS_CARR_ZIP" AutoPostBackOnFilter="false"
                                FilterControlWidth="70%">
                                <ItemTemplate>
                                    <asp:Label ID="lblPostzip" runat="server" SkinID="NoBold" Text='<%# Eval("zip") %>'></asp:Label>
                                </ItemTemplate>
                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                    Width="60px" />
                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="60px" />
                            </telerik:GridTemplateColumn>
                        </Columns>
                    </MasterTableView>
                </telerik:RadGrid>
                <asp:SqlDataSource ID="sdsReclaim" runat="server" ProviderName="System.Data.OracleClient">
                    <%--  SelectCommand=" SELECT  
                                                     vpr.pm_rec_id  
                                                     , vpr.grp_id  
                                                     , vpr.pm_rec_bch_date  
                                                     , vpr.ins_carr_name                          carrier_Name  
                                                     , vpr.amount  
                                                     , vpr.status  
                                                     , vpr.open_amount                            openamount  
                                                     , vpr.payment_type  
                                                     , vpr.era_flag  
                                                     , vpr.document_num  
                                                     , vpr.billing_memo  
                                                     , vpr.grp_num  
                                                     , vpr.grp_name                               name  
                                                     , vpr.bill_through_amd_flag  
                                                     , vpr.edi_era_id                             EdiEraID  
                                                     , vpr.ins_car_id  
                                                     , vpr.pm_ins_car_id  
                                                     , vpr.ins_carr_address_1                    address_1    
                                                     , vpr.ins_carr_address_2                    address_2  
                                                     , vpr.ins_carr_city                         city  
                                                     , vpr.ins_carr_state                   	 state    
                                                     , vpr.ins_carr_zip                          zip  
                                             FROM  
                                                     vw_pm_receipts        vpr  
                                             WHERE  
                                                    vpr.status IN ('POSTED','VERIFIED')
                                                    AND EXISTS (
                                                        SELECT 1 FROM pm_receipt_applications pca WHERE pca.pm_rec_id = vpr.pm_rec_id 
                                                    )                                                       
                                             ORDER BY  
                                                     vpr.pm_rec_bch_date, vpr.grp_name ">--%>
                </asp:SqlDataSource>
            </td>
        </tr>
        <tr>
            <td>
                <asp:HiddenField ID="hfPostingRowSelect" runat="server" />
                <asp:HiddenField ID="hfAttchIDPosting" runat="server" />
                <asp:Button ID="btnPostingClose" runat="server" Style="display: none;" />
                <asp:HiddenField ID="hfPostERAComboValue" runat="server" />
                <asp:HiddenField ID="hfPostpaymentTypeComboValue" runat="server" />
            </td>
        </tr>
    </table>
    <div id="divAttachment" runat="server">
        <UC:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    <telerik:RadWindow ID="rwClaimPosting" EnableShadow="true" Behaviors="Move,Close,Resize"
        OnClientClose="rwChargePosting_OnClientClose" Title="Receipt Application - "
        Modal="true" Opacity="100" VisibleStatusbar="false" KeepInScreenBounds="true"
        runat="server" OnClientBeforeShow="rwClaimPosting_OnClientBeforeShow" OnClientShow="rwClaimPosting_OnClientShow">
        <ContentTemplate>
            <UC:ClaimPosting ID="ucClaimPost" runat="server" />
        </ContentTemplate>
    </telerik:RadWindow>
    </form>
</body>
</html>
