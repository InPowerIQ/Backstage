<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UnknownPymtRcpts.aspx.vb"
    Inherits="PM_UnknownPymtRcpts" %>

<%@ Register Src="~/Tools/ucSearchReceiptBatch.ascx" TagPrefix="UC" TagName="ReceiptBatch" %>
<%@ Register Src="~/Tools/ucVWAttachments.ascx" TagName="ucVWAttachments" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmUnknownPymtRcpts" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmUnknownPymtRcpts" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpUnknownPymtRcpts" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramUnknownPymtRcpts" runat="server" ClientEvents-OnRequestStart="ramUnknownPymtRcpts_OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblUnknownPymtRcpts">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblUnknownPymtRcpts" LoadingPanelID="ralpUnknownPymtRcpts" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbUnknownPymtRcpts" runat="server">
            <script type="text/javascript">
                var browserWinHeight;

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                    rgReceipts_OnGridCreated($find("<%= rgReceipts.ClientID %>"), '');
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

                function rgReceipts_OnGridCreated(sender, args) {
                    var scrollArea = $find("<%= rgReceipts.ClientID %>").GridDataDiv;
                    provdecidedHt = browserWinHeight - 200;

                    if (scrollArea != null) {
                        var dataHeight = $find("<%= rgReceipts.ClientID %>").get_masterTableView().get_element().clientHeight;
                        if (provdecidedHt > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }

                        else {
                            scrollArea.style.height = provdecidedHt + "px";
                        }
                    }
                }

                function imgQuerySearchRcptBatch_OnClientClick(sender) {
                    $find("<%= ralpUnknownPymtRcpts.ClientID %>").show("<%= tblUnknownPymtRcpts.ClientID %>");
                    ucSearchReceipts();
                    return false;

                }

                function ucSearchReceiptsReturn(ReceBatchID, batchDate, Desc) {
                    document.getElementById("<%= hfRcptBatID.clientID %>").value = ReceBatchID;
                    $find("<%= rtbQueryDate.ClientID %>").set_value(batchDate);
                    $find("<%= rtbQueryDescription.ClientID %>").set_value(Desc);
                    document.getElementById("<%=btnRebind.ClientID %>").click();
                }

                function hideAjax() {
                    $find("<%= ralpUnknownPymtRcpts.ClientID %>").hide("<%= tblUnknownPymtRcpts.ClientID %>");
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
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function imgbtnAttach_OnClientClick(sender, selectIndex, pm_rec_id) {
                    $find("<%=rgReceipts.ClientID %>").clearSelectedItems();
                    $find("<%=rgReceipts.ClientID %>").get_masterTableView().get_dataItems()[selectIndex].set_selected(true);
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "PM_REC_ID"
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfPMRecId").value = pm_rec_id;
                    document.getElementById("<%= ucVWAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";
                    ucVWAttachments()
                    return false;
                }

                function ramUnknownPymtRcpts_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("btnVwAttach") >= 0)
                        args.set_enableAjax(false);
                }

                function rbCreateUnknownPymtRcpt_OnClientClicking(sender, args) {
                    if ($find("<%=rgReceipts.ClientId %>").get_masterTableView().get_selectedItems().length == 0) {
                        alert("Please select the receipt ");
                        args.set_cancel(true);
                    }
                }

                function rbCreateUnknownPymtRcpt_OnClientClicked(sender, args) {
                    var index = $find("rgReceipts").get_masterTableView().get_selectedItems()[0].get_itemIndex();

                    document.getElementById("<%= lblBatchDate.ClientID %>").innerHTML = $find("rtbQueryDate").get_value();
                    document.getElementById("<%= lblBatchDesc.ClientID %>").innerHTML = $find("<%= rtbQueryDescription.ClientID %>").get_value();
                    document.getElementById("<%= lblDocNumValue.ClientID %>").innerHTML = $find("rgReceipts").get_masterTableView().get_dataItems()[index].getDataKeyValue("DOCUMENT_NUM");
                    document.getElementById("<%= lblOpenAmount.ClientID %>").innerHTML = $find("rgReceipts").get_masterTableView().get_dataItems()[index].getDataKeyValue("OPEN_AMOUNT");
                    $find("<%=rntbSepAmt.ClientID %>").set_value($find("rgReceipts").get_masterTableView().get_dataItems()[index].getDataKeyValue("OPEN_AMOUNT"));

                    $find("<%= rwCreateUnknownPymtRcpt.ClientID %>").show();
                }



                function rbCreateRec_OnClientClicking(sender, args) {
                    var index = $find("rgReceipts").get_masterTableView().get_selectedItems()[0].get_itemIndex();                    

                    if ($find("<%=rntbSepAmt.ClientID %>").get_value() > $find("rgReceipts").get_masterTableView().get_dataItems()[index].getDataKeyValue("OPEN_AMOUNT")) {
                        alert("Separate amount cannot be greater than open amount");
                    }
                    else if ($find("<%=rntbSepAmt.ClientID %>").get_value() == "" || $find("<%=rntbSepAmt.ClientID %>").get_value() == "0") {
                        alert("Please enter seperate amount");
                    }
                    else {
                        if (!confirm("This process can not be reverted. Are you sure you want to continue?")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= rwCreateUnknownPymtRcpt.ClientID %>").close();
                            document.getElementById("<%= hfMode.ClientID %>").value = "Create_Record";
                            document.getElementById("<%=btnRebind.ClientID %>").click();
                        }
                    }
                }
              
            </script>
        </telerik:RadScriptBlock>
        <table id="tblUnknownPymtRcpts" runat="server" width="100%" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="imgQuerySearchRcptBatch" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Receipt Batch" Width="18px" Height="18px" OnClientClick="return imgQuerySearchRcptBatch_OnClientClick(this);" />
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblQueryDate" runat="server" Text="Date">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbQueryDate" runat="server" Style="text-transform: uppercase"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Width="80px">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblQueryDescription" runat="server" Text="Description">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbQueryDescription" runat="server" Style="text-transform: uppercase"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Width="300px">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgReceipts" runat="server" AllowFilteringByColumn="True" AllowSorting="true"
                        Width="100%" DataSourceID="edsReceipts">
                        <HeaderStyle Font-Bold="true" HorizontalAlign="Center" />
                        <ClientSettings Selecting-AllowRowSelect="true">
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                            <ClientEvents OnGridCreated="rgReceipts_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" ClientDataKeyNames="OPEN_AMOUNT,DOCUMENT_NUM"
                            AllowMultiColumnSorting="true" DataKeyNames="PM_REC_ID" DataSourceID="edsReceipts">
                            <CommandItemTemplate>
                                <table id="tblQueCmdItmTmplate" runat="server" width="100%">
                                    <tr>
                                        <td style="white-space: nowrap;">
                                            <asp:Label ID="lblQueryReceipts" runat="server" Text="Query"></asp:Label>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 70px;">
                                            <asp:LinkButton ID="lnkQueClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                            </asp:LinkButton>
                                        </td>
                                        <td align="right" style="white-space: nowrap; width: 63px;">
                                            <asp:LinkButton ID="lnkQueShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td align="right" width="20px" style="white-space: nowrap;">
                                            <asp:ImageButton ID="imgQueRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridClientSelectColumn UniqueName="ClientSelectColumn">
                                    <HeaderStyle HorizontalAlign="center" Width="50px" />
                                    <ItemStyle HorizontalAlign="Center" Width="50px" VerticalAlign="Top" />
                                </telerik:GridClientSelectColumn>
                                <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" Display="true"
                                    AllowFiltering="false" AllowSorting="false">
                                    <ItemTemplate>
                                        <asp:ImageButton ID="imgbtnAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                            Width="18px" Height="18px" />
                                    </ItemTemplate>
                                    <HeaderStyle Width="30px" VerticalAlign="Top"></HeaderStyle>
                                    <ItemStyle HorizontalAlign="Center" Width="30px" VerticalAlign="Top" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter AMOUNT column"
                                    AutoPostBackOnFilter="true" HeaderText="Amount" ReadOnly="True" SortExpression="AMOUNT"
                                    FilterControlWidth="70%" DataFormatString="{0:n2}" UniqueName="AMOUNT">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="OPEN_AMOUNT" DataType="System.Decimal" FilterControlAltText="Filter OPEN_AMOUNT column"
                                    FilterControlWidth="70%" HeaderText="Open Amount" SortExpression="OPEN_AMOUNT"
                                    UniqueName="OPEN_AMOUNT" DataFormatString="{0:n2}" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PM_REC_BCH_DATE" DataType="System.Datetime" FilterControlAltText="Filter PM_REC_BCH_DATE column"
                                    HeaderText="Batch Date" SortExpression="PM_REC_BCH_DATE" UniqueName="PM_REC_BCH_DATE"
                                    FilterControlWidth="70%" DataFormatString="{0:MM-dd-yyyy}" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="110px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INS_CARR_NAME" FilterControlAltText="Filter INS_CARR_NAME column"
                                    FilterControlWidth="80%" AutoPostBackOnFilter="true" HeaderText="Carrier" SortExpression="INS_CARR_NAME"
                                    CurrentFilterFunction="StartsWith" UniqueName="INS_CARR_NAME">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="270px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GRP_NAME" FilterControlAltText="Filter GRP_NAME column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%" HeaderText="School" SortExpression="GRP_NAME"
                                    UniqueName="GRP_NAME">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="270px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="270px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="PAYMENT_TYPE" FilterControlAltText="Filter PAYMENT_TYPE column"
                                    HeaderText="Payment Type" SortExpression="PAYMENT_TYPE" UniqueName="PAYMENT_TYPE"
                                    AutoPostBackOnFilter="true" FilterControlWidth="80%">
                                    <ItemTemplate>
                                        <asp:Label ID="lblQuePayementType" runat="server" SkinID="NoBold" Text='<%# Eval("PAYMENT_TYPE") %>'></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbQuePaymentType" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbQuePaymentType_OnClientSelectedIndexChanged"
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
                                        <telerik:RadScriptBlock ID="rsbPaymentType" runat="server">
                                            <script type="text/javascript">
                                                function rcbQuePaymentType_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("PAYMENT_TYPE", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("PAYMENT_TYPE", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridTemplateColumn DataField="ERA_FLAG" FilterControlAltText="Filter ERA_FLAG column"
                                    HeaderText="ERA?" SortExpression="ERA_FLAG" UniqueName="ERA_FLAG" FilterControlWidth="50%"
                                    CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                    <ItemTemplate>
                                        <asp:CheckBox ID="cbQueEraFlag" runat="server" Checked='<%# If(Eval("ERA_FLAG") Is DBNull.Value, "True", IIF(Eval("ERA_FLAG")="Y","True","False")) %>'
                                            Enabled="false" />
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbQueryERA" runat="server" Width="60px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("ERA_FLAG").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbQueryERA_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="Yes " Value="Y" />
                                                <telerik:RadComboBoxItem runat="server" Text="No" Value="N" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbQuotingERA" runat="server">
                                            <script type="text/javascript">
                                                function rcbQueryERA_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("ERA_FLAG", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("ERA_FLAG", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="80px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="80px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="DOCUMENT_NUM" FilterControlAltText="Filter DOCUMENT_NUM column"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Doc Num" ReadOnly="True"
                                    SortExpression="DOCUMENT_NUM" UniqueName="DOCUMENT_NUM">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridTemplateColumn DataField="STATUS" FilterControlAltText="Filter STATUS column"
                                    AutoPostBackOnFilter="true" HeaderText="Status" ReadOnly="True" SortExpression="STATUS"
                                    UniqueName="STATUS">
                                    <ItemTemplate>
                                        <asp:Label ID="lblStatus" runat="server" Text='<%# Bind("STATUS") %>' SkinID="NoBold"></asp:Label>
                                    </ItemTemplate>
                                    <FilterTemplate>
                                        <telerik:RadComboBox ID="rcbQueStatus" runat="server" Width="100px" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("STATUS").CurrentFilterValue %>'
                                            OnClientSelectedIndexChanged="rcbQueStatus_OnClientSelectedIndexChanged" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="All" Value="All" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" />
                                                <telerik:RadComboBoxItem runat="server" Text="VERIFIED" Value="VERIFIED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                        <telerik:RadScriptBlock ID="rsbStatus" runat="server">
                                            <script type="text/javascript">
                                                function rcbQueStatus_OnClientSelectedIndexChanged(sender, args) {
                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                    if (args.get_item().get_value() == "All")
                                                        tableView.filter("STATUS", args.get_item().get_value(), "NoFilter");
                                                    else
                                                        tableView.filter("STATUS", args.get_item().get_value(), "EqualTo");

                                                }
                                            </script>
                                        </telerik:RadScriptBlock>
                                    </FilterTemplate>
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridTemplateColumn>
                                <telerik:GridBoundColumn DataField="ACCOUNTING_MEMO" FilterControlAltText="Filter ACCOUNTING_MEMO column"
                                    AutoPostBackOnFilter="true" HeaderText="Accounting Memo" SortExpression="ACCOUNTING_MEMO"
                                    FilterControlWidth="80%" UniqueName="ACCOUNTING_MEMO">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="BILLING_MEMO" FilterControlAltText="Filter BILLING_MEMO column"
                                    AutoPostBackOnFilter="true" HeaderText="Billing Memo" SortExpression="BILLING_MEMO"
                                    FilterControlWidth="80%" UniqueName="BILLING_MEMO">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="GRP_NUM" FilterControlAltText="Filter GRP_NUM column"
                                    AutoPostBackOnFilter="true" HeaderText="Group Num" SortExpression="GRP_NUM" UniqueName="GRP_NUM">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="PM_REC_BCH_DESC" FilterControlAltText="Filter PM_REC_BCH_DESC column"
                                    AutoPostBackOnFilter="true" HeaderText="Batch Description" SortExpression="PM_REC_BCH_DESC"
                                    FilterControlWidth="80%" UniqueName="PM_REC_BCH_DESC">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INS_CARR_ADDRESS_1" FilterControlAltText="Filter INS_CARR_ADDRESS_1 column"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Carrier Address 1"
                                    SortExpression="INS_CARR_ADDRESS_1" CurrentFilterFunction="StartsWith" UniqueName="INS_CARR_ADDRESS_1">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="300px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INS_CARR_ADDRESS_2" FilterControlAltText="Filter INS_CARR_ADDRESS_2 column"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Carrier Address 2"
                                    SortExpression="INS_CARR_ADDRESS_2" CurrentFilterFunction="StartsWith" UniqueName="INS_CARR_ADDRESS_2">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="200px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INS_CARR_CITY" FilterControlAltText="Filter INS_CARR_CITY column"
                                    FilterControlWidth="70%" AutoPostBackOnFilter="true" HeaderText="Carrier City"
                                    SortExpression="INS_CARR_CITY" CurrentFilterFunction="StartsWith" UniqueName="INS_CARR_CITY">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INS_CARR_STATE" FilterControlAltText="Filter INS_CARR_STATE column"
                                    FilterControlWidth="60%" AutoPostBackOnFilter="true" HeaderText="Carrier State"
                                    SortExpression="INS_CARR_STATE" CurrentFilterFunction="StartsWith" UniqueName="INS_CARR_STATE">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="70px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="70px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="INS_CARR_ZIP" FilterControlAltText="Filter INS_CARR_ZIP column"
                                    FilterControlWidth="65%" AutoPostBackOnFilter="true" HeaderText="Carrier Zip"
                                    SortExpression="INS_CARR_ZIP" CurrentFilterFunction="StartsWith" UniqueName="INS_CARR_ZIP">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Wrap="true"
                                        Width="120px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:EntityDataSource ID="edsReceipts" runat="server" ConnectionString="name=EntitiesPMReceipt"
                        DefaultContainerName="EntitiesPMReceipt" EnableFlattening="False" EntitySetName="VW_PM_RECEIPTS"
                        EntityTypeFilter="VW_PM_RECEIPTS">
                    </asp:EntityDataSource>
                </td>
            </tr>
            <tr>
                <td align="center">
                    <telerik:RadButton ID="rbCreateUnknownPymtRcpt" runat="server" Text="Create Unknown Payment"
                        AutoPostBack="false" OnClientClicking="rbCreateUnknownPymtRcpt_OnClientClicking"
                        OnClientClicked="rbCreateUnknownPymtRcpt_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <UC:ReceiptBatch ID="ucReceiptBatch" runat="server" />
                    <asp:HiddenField ID="hfRcptBatID" runat="server" />
                    <UC:ucVWAttachments ID="ucVWAttachments" runat="server" />
                    <asp:Button ID="btnRebind" runat="server" Style="display: none;" />
                    <asp:HiddenField ID="hfMode" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadWindow ID="rwCreateUnknownPymtRcpt" Title="Create Unknown Payment" runat="server"
            Width="600px" Height="150px" Behaviors="Close, Move" Modal="true" VisibleStatusbar="false"
            DestroyOnClose="true" KeepInScreenBounds="true">
            <ContentTemplate>
                <table id="tblCreateUnknownPymtRcpt" runat="server" width="100%">
                    <tr>
                        <td style="white-space: nowrap;" width="100px">
                            <asp:Label ID="lblBtchDate" runat="server" Text="Batch Date:"></asp:Label>
                        </td>
                        <td style="white-space: nowrap;">
                            <asp:Label ID="lblBatchDate" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="white-space: nowrap;" width="100px">
                            <asp:Label ID="lblBtchDesc" runat="server" Text="Description:">
                            </asp:Label>
                        </td>
                        <td>
                            <asp:Label ID="lblBatchDesc" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap;">
                            <asp:Label ID="lblDocNum" runat="server" Text="Doc Num:"></asp:Label>
                        </td>
                        <td style="white-space: nowrap;">
                            <asp:Label ID="lblDocNumValue" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                        <td style="white-space: nowrap;">
                            <asp:Label ID="lblOpenAmt" runat="server" Text="Open Amount:"></asp:Label>
                        </td>
                        <td style="white-space: nowrap;">
                            <asp:Label ID="lblOpenAmount" runat="server" SkinID="NoBold"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap;">
                            <asp:Label ID="lblSepAmt" runat="server" Text="Forward Amount:"></asp:Label>
                        </td>
                        <td colspan="3">
                            <telerik:RadNumericTextBox ID="rntbSepAmt" NumberFormat-DecimalDigits="2" runat="server"
                                MinValue="0" MaxLength="10" EnabledStyle-HorizontalAlign="Right" Width="100px"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadNumericTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="4" align="center">
                            <telerik:RadButton ID="rbCreateRec" runat="server" AutoPostBack="false" Text="Forward Request"
                                OnClientClicking="rbCreateRec_OnClientClicking" ToolTip="Forward Request">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </ContentTemplate>
        </telerik:RadWindow>
    </div>
    </form>
</body>
</html>
