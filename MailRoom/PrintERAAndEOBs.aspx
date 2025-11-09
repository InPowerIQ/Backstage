<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintERAAndEOBs.aspx.vb" Inherits="MailRoom_PrintERAAndEOBs" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmPrintERAEOB" runat="server">
        <telerik:RadScriptManager ID="rsmPrintERAEOB" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPrintERAEOB" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramERABatch" runat="server">
            <ClientEvents OnRequestStart="OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblERAEOB">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblERAEOB" LoadingPanelID="ralpPrintERAEOB" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
                <telerik:AjaxSetting AjaxControlID="tblERABatch">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblERABatch" LoadingPanelID="ralpPrintERAEOB" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPrintERAEOB" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    var decideHeight = 300;

                    if (sender.get_id() == "rgERAPayments" || sender.get_id() == "rgEOBPayments") {
                        if (decideHeight > dataHeight)
                            scrollArea.style.height = dataHeight + 17 + "px";
                        else
                            scrollArea.style.height = decideHeight + "px";
                    }

                    else if (sender.get_id() == "rwFndERABatch_C_rgFndERABatch") {
                        if (scrollArea != null) {
                            scrollArea.style.height = dataHeight + 20 + "px";
                        }
                        else {
                            scrollArea.style.height = (150 * 0.67) + "px";
                        }
                        if ($find("<%= rwFndERABatch.ClientID %>") != null) {
                            $find("<%= rwFndERABatch.ClientID %>").set_height(document.getElementById("<%= tblERABatch.ClientID %>").clientHeight + 70 + "px");
                        }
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

                function rwFndERABatch_OnClientShow() {
                    OnGridCreated($find("<%= rgFndERABatch.ClientID %>"), '');
                }

                function rwFndERABatch_OnClientClose() {
                    return false;
                }

                function rgFndERABatch_OnRowSelected(sender, args) {
                    $find("<%= rwFndERABatch.ClientID %>").close();
                    $find("<%= rntbEditBatch.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("era_bat_id"));
                    $find("<%= rtbEditBatName.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("description"));
                    $find("<%= rtbACHFileStatus.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("era_status"));
                    $find("<%= rtbPrintStatus.ClientID %>").set_value(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("era_print_status"));
                    $find("<%= rtbBatDate.ClientID %>").set_value(new Date(sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("batch_date")).format("MM-dd-yyyy"));
                    document.getElementById("<%= hfERABatID.ClientID %>").value = sender.get_masterTableView().get_selectedItems()[0].getDataKeyValue("era_bat_id");
                    $find("<%= rbBatch.ClientID %>").click();
                }

                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbFile") >= 0) || (args.get_eventTarget().indexOf("rbPrintEOB") >= 0))
                        args.set_enableAjax(false);
                        isAjax = true;
                }

                //ERA

                function ShowGeneratedReport() {
                    $find("<%= rbFile.ClientID %>").click();
                    document.getElementById("<%= hfERATxn.ClientID %>").value = "";
                }

                function rbPrntAllERA_OnClientClicking(sender, args) {
                    var selcount = $find("<%= rgERAPayments.ClientID %>").get_masterTableView().get_dataItems().length;
                    if (selcount == 0) {
                        alert("There is no printable ERA's");
                        args.set_cancel(true);
                    }
                    else {
                        document.getElementById("<%=rbPrntERA.ClientID %>").click();
                    }
                }

                function rbPrintERA_OnClientClicking(sender, args, Result) {
                    var selcnt = $find("<%= rgERAPayments.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (selcnt == 0) {
                        alert("Please select atleast one ERA");
                        args.set_cancel(true);
                    }
                    else {
                        document.body.style.cursor = 'wait';
                        var l_eraTxnID = "";
                        var era_txn_id = "";
                        var selcnt = $find("<%= rgERAPayments.ClientID %>").get_masterTableView().get_selectedItems().length;
                        for (var Item = 0; Item < selcnt; Item++) {
                            era_txn_id = $find("<%= rgERAPayments.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("era_txn_id");
                            if ((era_txn_id != null) && (l_eraTxnID != "")) {
                                l_eraTxnID += ",";
                            }
                            l_eraTxnID += era_txn_id;
                        }
                        document.getElementById("<%= hfERATxn.ClientID %>").value = l_eraTxnID;
                        document.getElementById("<%= rbPrntERA.ClientID %>").click();
                        document.body.style.cursor = 'default';
                    }
                }

                //EOB

                function rbPrntAllEOB_OnClientClicking(sender, args) {
                    var selcount = $find("<%= rgEOBPayments.ClientID %>").get_masterTableView().get_dataItems().length;
                    if (selcount == 0) {
                        alert("There is no printable EOB's");
                        args.set_cancel(true);
                    }
                    else {
                        var paramlist = "+p_era_bat_id=" + document.getElementById("<%=hfERABatID.ClientID%>").value + "+p_sel_ins_batch_id=" + "+p_send_eob_for_all_inel_code=N+p_send_eob_for_all_assignment=N" + "+p_mask_ssn=N";
                        var trdxReportName = "EobMed";
                        $find('<%= ralpPrintERAEOB.ClientID %>').show('<%= tblERAEOB.ClientID %>');
                        PageMethods.RunPrintERAsAndEOBs(paramlist, trdxReportName, GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                }

                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find('<%= ralpPrintERAEOB.ClientID %>').hide('<%= tblERAEOB.ClientID %>');
                }

                function GetReportFileNameFailure(retval) {
                    $find('<%= ralpPrintERAEOB.ClientID %>').hide('<%= tblERAEOB.ClientID %>');
                    alert(retval.get_message());
                }

                function rbPrintEOB_OnClientClicking(sender, args, Result) {
                    var selcount = $find("<%= rgEOBPayments.ClientID %>").get_masterTableView().get_selectedItems().length;
                    if (selcount == 0) {
                        alert("Please select atleast one EOB");
                        args.set_cancel(true);
                    }
                    else {
                        document.body.style.cursor = 'wait';
                        $find('<%= ralpPrintERAEOB.ClientID %>').show('<%= tblERAEOB.ClientID %>');
                        var l_InsuredPtyId = "";
                        var insured_pty_id = "";
                        var SelectCount = $find("<%= rgEOBPayments.ClientID %>").get_masterTableView().get_selectedItems().length;
                        for (var Item = 0; Item < SelectCount; Item++) {
                            insured_pty_id = $find("<%= rgEOBPayments.ClientID %>").get_masterTableView().get_selectedItems()[Item].getDataKeyValue("insured_pty_id");
                            if ((insured_pty_id != null) && (l_InsuredPtyId != "")) {
                                l_InsuredPtyId += ",";
                            }
                            l_InsuredPtyId += insured_pty_id;
                        }
                        PageMethods.InsertBatchPrint(l_InsuredPtyId, PrintEOBSuccess, PrintEOBFailure);
                    }
                }

                function PrintEOBSuccess(resultValue) {
                    document.body.style.cursor = 'default';
                    document.getElementById("<%= hfPrntBatId.ClientID %>").value = resultValue;
                    var paramlist = "+P_ERA_BAT_ID=" + document.getElementById("<%= hfERABatID.ClientID%>").value + "+P_SEL_INS_BATCH_ID=" + document.getElementById("<%= hfPrntBatId.ClientID%>").value + "+P_SEND_EOB_FOR_ALL_INEL_CODE=N+P_SEND_EOB_FOR_ALL_ASSIGNMENT=N" + "+P_MASK_SSN=N";
                    var trdxReportName = "EobMed";
                    PageMethods.RunPrintERAsAndEOBs(paramlist, trdxReportName, GetReportFileNameSuccess, GetReportFileNameFailure);
                }

                function PrintEOBFailure(resultValue) {
                    document.body.style.cursor = 'default';
                    $find('<%= ralpPrintERAEOB.ClientID %>').hide('<%= tblERAEOB.ClientID %>');
                    alert(resultValue.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div id="divPrintERA" runat="server">
            <table id="tblERAEOB" runat="server">
                <tr>
                    <td>
                        <table id="tblEFTBatHdr" width="100%" runat="server" cellpadding="0" cellspacing="0"
                            border="0">
                            <tr>
                                <td align="center" width="2%">
                                    <asp:ImageButton ID="imgEFTBatFnd" runat="server" ImageUrl="~/Picture/FindImage.jpg" Height="22px" Width="22px"
                                        ToolTip="Find" OnClick="imgEFTBatFnd_Click" />
                                </td>
                                <td width="98%" style="padding-left: 1%">
                                    <table id="tblEditEFTBat" runat="server" style="table-layout: fixed" width="100%">
                                        <tr>
                                            <td style="width: 10%">
                                                <asp:Label ID="lblChkBatch" runat="server" Text="EFT Batch ID"></asp:Label>
                                            </td>
                                            <td style="width: 15%">
                                                <asp:Label ID="lblChkBatName" runat="server" Text="Batch Name"></asp:Label>
                                            </td>
                                            <td style="width: 55%">
                                                <asp:Label ID="lblBatchDate" runat="server" Text="EFT Date"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <telerik:RadNumericTextBox ID="rntbEditBatch" runat="server" NumberFormat-DecimalDigits="0" Width="55%" ReadOnly="true"
                                                    NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadNumericTextBox>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbEditBatName" runat="server" ReadOnly="true" Width="75%"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbBatDate" runat="server" ReadOnly="true" Width="83px" EnabledStyle-PaddingRight="15px"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    EnabledStyle-HorizontalAlign="Center">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-top: 5px;">
                                                <asp:Label ID="lblACHFileStatus" runat="server" Text="ACH File Status"></asp:Label>
                                            </td>
                                            <td style="padding-top: 5px;">
                                                <asp:Label ID="lblPrintStatus" runat="server" Text="Print Status"></asp:Label>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <telerik:RadTextBox ID="rtbACHFileStatus" runat="server" ReadOnly="true" Width="55%"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbPrintStatus" runat="server" ReadOnly="true" Width="40%"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td style="padding-left: 3px; padding-top: 5px;">
                                                <telerik:RadButton ID="rbPrntAllERA" runat="server" Text="Print All ERA" AutoPostBack="false" ToolTip="Enter value for Print All ERA"
                                                    OnClientClicking="rbPrntAllERA_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                            <td style="padding-left: 2px; padding-top: 5px;">
                                                <telerik:RadButton ID="rbPrntAllEOB" runat="server" AutoPostBack="false" Text="Print All EOB" ToolTip="Enter value for Print All EOBs"
                                                    OnClientClicking="rbPrntAllEOB_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table id="tblPrintTabs" runat="server">
                            <tr>
                                <td style="padding-top: 5px;">
                                    <telerik:RadTabStrip ID="rtsPrintTabs" runat="server" MultiPageID="rmpPrintTabs"
                                        AutoPostBack="true">
                                        <Tabs>
                                            <telerik:RadTab Text="ERA" PageViewID="rpvPrintERA" Value="PrintERA"
                                                Selected="true">
                                            </telerik:RadTab>
                                            <telerik:RadTab Text="EOB" PageViewID="rpvPrintEOB" Value="PrintEOB">
                                            </telerik:RadTab>
                                        </Tabs>
                                    </telerik:RadTabStrip>
                                    <telerik:RadMultiPage ID="rmpPrintTabs" runat="server" SelectedIndex="0">
                                        <telerik:RadPageView ID="rpvPrintERA" runat="server">
                                            <table id="tblPrintERA" runat="server" width="100%" style="table-layout: fixed">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgERAPayments" runat="server" AutoGenerateColumns="false" Width="100%"
                                                            AllowSorting="true" AllowPaging="true" PagerStyle-AlwaysVisible="true" ItemStyle-VerticalAlign="Top"
                                                            PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageSizeLabelText="Page Size: "
                                                            DataSourceID="sdsERAPayments" PageSize="50" PagerStyle-PageSizes="10,20,50"
                                                            AllowAutomaticUpdates="true" AllowMultiRowSelection="true">
                                                            <ClientSettings>
                                                                <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                                <Selecting UseClientSelectColumnOnly="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView ClientDataKeyNames="era_txn_id, cli_bank_name, cli_acc_num, prov_tin, prov_name, prov_bank_name, prov_acc_num, era_amount, era_status,era_bat_date, era_ref_no, paid_date"
                                                                DataSourceID="sdsERAPayments" DataKeyNames="era_txn_id, cli_bank_name, cli_acc_num, prov_tin, prov_name, prov_bank_name, prov_acc_num, era_amount, era_status,era_bat_date,era_ref_no, paid_date"
                                                                AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                                                <CommandItemSettings AddNewRecordText="" />
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td align="left">
                                                                                <asp:Label ID="lblEFTPayments" runat="server" Text="EFT Transactions"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <NoRecordsTemplate>
                                                                    <div style="text-align: center">
                                                                        No records to display.
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <ColumnGroups>
                                                                    <telerik:GridColumnGroup HeaderText="Issuer" Name="Issuer" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridColumnGroup>
                                                                    <telerik:GridColumnGroup HeaderText="Recipient" Name="Recipient" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true">
                                                                    </telerik:GridColumnGroup>
                                                                </ColumnGroups>
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn UniqueName="selColumn">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" Width="40px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridBoundColumn UniqueName="cli_bank_name" HeaderText="Bank Name" SortExpression="cli_bank_name" DataField="cli_bank_name" ColumnGroupName="Issuer">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="cli_acc_num" HeaderText="Account#" SortExpression="cli_acc_num" DataField="cli_acc_num"
                                                                        ColumnGroupName="Issuer">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridTemplateColumn DataField="era_amount" HeaderText="Amount" SortExpression="era_amount"
                                                                        DataType="System.Decimal" UniqueName="era_amount">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblAmnt" runat="server" Text='<%#String.Format("{0:n2}", Eval("era_amount")) %>'
                                                                                SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Middle" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridBoundColumn UniqueName="prov_tin" HeaderText="SSN/TIN" SortExpression="prov_tin" DataField="prov_tin"
                                                                        ColumnGroupName="Recipient">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="prov_name" HeaderText="Name" SortExpression="prov_name" DataField="prov_name"
                                                                        ColumnGroupName="Recipient">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="prov_bank_name" HeaderText="Bank Name" SortExpression="prov_bank_name" DataField="prov_bank_name"
                                                                        ColumnGroupName="Recipient">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="250px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="250px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="prov_acc_num" HeaderText="Account#" SortExpression="prov_acc_num" DataField="prov_acc_num"
                                                                        ColumnGroupName="Recipient">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="150px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn UniqueName="paid_date" HeaderText="Paid Date" SortExpression="paid_date" DataField="paid_date"
                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" ColumnGroupName="Recipient" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Top" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridDateTimeColumn>
                                                                    <telerik:GridBoundColumn UniqueName="era_status" HeaderText="EFT Status" SortExpression="era_status" DataField="era_status">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="120px" VerticalAlign="Middle" />
                                                                        <ItemStyle HorizontalAlign="Left" Width="120px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridBoundColumn UniqueName="era_ref_no" HeaderText="EFT Ref#" SortExpression="era_ref_no" DataField="era_ref_no">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="100px" VerticalAlign="Middle" />
                                                                        <ItemStyle HorizontalAlign="Right" Width="100px" VerticalAlign="Top" />
                                                                    </telerik:GridBoundColumn>
                                                                    <telerik:GridDateTimeColumn UniqueName="era_bat_date" HeaderText="EFT Batch Date" SortExpression="era_bat_date" DataField="era_bat_date" DataFormatString="{0:MM-dd-yyyy}">
                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" Width="150px" VerticalAlign="Middle" />
                                                                        <ItemStyle HorizontalAlign="Center" Width="150px" VerticalAlign="Top" />
                                                                    </telerik:GridDateTimeColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                    </td>
                                                </tr>
                                                <tr align="right">
                                                    <td>
                                                        <telerik:RadButton ID="rbPrintERA" runat="server" Text="Print Selected ERA" AutoPostBack="false" OnClientClicking="rbPrintERA_OnClientClicking"
                                                            Style="text-align: left" Width="150px">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                        <telerik:RadPageView ID="rpvPrintEOB" runat="server" Width="100%">
                                            <table id="tblPrintEOB" runat="server">
                                                <tr>
                                                    <td>
                                                        <telerik:RadGrid ID="rgEOBPayments" runat="server" AutoGenerateColumns="false" PagerStyle-PageButtonCount="50" DataSourceID="sdsEOBPayments"
                                                            AllowPaging="true" PagerStyle-AlwaysVisible="true" PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageSizeLabelText="Page Size: " PageSize="50" PagerStyle-PageSizes="10,20,50"
                                                            Width="100%" AllowFilteringByColumn="false" GroupingSettings-CaseSensitive="false"
                                                            HeaderStyle-Font-Bold="true" ShowStatusBar="false" AllowSorting="true" AllowAutomaticInserts="true" AllowMultiRowSelection="true">
                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                <Selecting UseClientSelectColumnOnly="true" />
                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                <ClientEvents OnGridCreated="OnGridCreated" />
                                                            </ClientSettings>
                                                            <MasterTableView ClientDataKeyNames="era_bat_id, insured_pty_id, name, first_name, fid_ssn, member_id" DataSourceID="sdsEOBPayments" AutoGenerateColumns="false" AllowSorting="true" CommandItemDisplay="Top"
                                                                AllowMultiColumnSorting="true" DataKeyNames="era_bat_id, insured_pty_id, name, first_name, fid_ssn, member_id">
                                                                <CommandItemSettings AddNewRecordText="" />
                                                                <CommandItemTemplate>
                                                                    <table width="100%">
                                                                        <tr>
                                                                            <td align="left">
                                                                                <asp:Label ID="lblEOB" runat="server" Text="EOB"></asp:Label>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" ToolTip="ClearFilter"
                                                                                    CommandName="ClearFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" ToolTip="Show Filter"
                                                                                    CommandName="ShowFilter">
                                                                                </asp:LinkButton>
                                                                            </td>
                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </CommandItemTemplate>
                                                                <NoRecordsTemplate>
                                                                    <div style="text-align: center">
                                                                        No records to display.
                                                                    </div>
                                                                </NoRecordsTemplate>
                                                                <Columns>
                                                                    <telerik:GridClientSelectColumn UniqueName="selColumn">
                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Middle" Font-Bold="true" Width="40px" />
                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="40px" />
                                                                    </telerik:GridClientSelectColumn>
                                                                    <telerik:GridTemplateColumn UniqueName="fid_ssn" HeaderText="Fid SSN" SortExpression="fid_ssn" DataField="fid_ssn" FilterControlWidth="225px"
                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" FilterControlAltText="Filter fid_ssn column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblssn" runat="server" Text='<%# Eval("fid_ssn") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn UniqueName="member_id" HeaderText="Member ID" SortExpression="member_id" DataField="member_id" FilterControlWidth="225px"
                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" FilterControlAltText="Filter member_id column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblFirstName" runat="server" Text='<%# Eval("member_id") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn UniqueName="name" HeaderText="Name" SortExpression="name" DataField="name" FilterControlWidth="225px"
                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" FilterControlAltText="Filter name column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblBankAccName" runat="server" Text='<%# Eval("name") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                    </telerik:GridTemplateColumn>
                                                                    <telerik:GridTemplateColumn UniqueName="first_name" HeaderText="First Name" SortExpression="first_name" DataField="first_name" FilterControlWidth="225px"
                                                                        HeaderStyle-Font-Bold="true" HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" FilterControlAltText="Filter first_name column">
                                                                        <ItemTemplate>
                                                                            <asp:Label ID="lblAccNum" runat="server" Text='<%# Eval("first_name") %>' SkinID="NoBold"></asp:Label>
                                                                        </ItemTemplate>
                                                                    </telerik:GridTemplateColumn>
                                                                </Columns>
                                                            </MasterTableView>
                                                        </telerik:RadGrid>
                                                        <telerik:RadListBox ID="rlbPrintERA" runat="server" Style="display: none;">
                                                        </telerik:RadListBox>
                                                    </td>
                                                </tr>
                                                <tr align="right">
                                                    <td>
                                                        <telerik:RadButton ID="rbPrintEOB" runat="server" Text="Print Selected EOB" AutoPostBack="false" OnClientClicking="rbPrintEOB_OnClientClicking"
                                                            Style="text-align: left" Width="150px">
                                                        </telerik:RadButton>
                                                    </td>
                                                </tr>
                                            </table>
                                        </telerik:RadPageView>
                                    </telerik:RadMultiPage>
                                </td>
                            </tr>
                        </table>
                        <telerik:RadWindow ID="rwFndERABatch" runat="server" Title="List of ERA Batches" Modal="true" Behaviors="Move,Close"
                            Width="725px" VisibleStatusbar="false" OnClientShow="rwFndERABatch_OnClientShow" OnClientClose="rwFndERABatch_OnClientClose">
                            <ContentTemplate>
                                <table id="tblERABatch" runat="server" width="100%">
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgFndERABatch" runat="server" AutoGenerateColumns="false" AllowFilteringByColumn="true" DataSourceID="sdsFindBatch"
                                                AllowPaging="true" PagerStyle-Mode="NextPrevAndNumeric" PagerStyle-PageSizeLabelText="Page Size: " PagerStyle-PageSizes="10,20,50"
                                                PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="10" Width="700px" EnableLinqExpressions="false">
                                                <GroupingSettings CaseSensitive="false" />
                                                <ClientSettings>
                                                    <Selecting AllowRowSelect="true" EnableDragToSelectRows="false" />
                                                    <Scrolling AllowScroll="true" SaveScrollPosition="true" UseStaticHeaders="true" />
                                                    <ClientEvents OnGridCreated="OnGridCreated" OnRowSelected="rgFndERABatch_OnRowSelected" />
                                                </ClientSettings>
                                                <MasterTableView AutoGenerateColumns="false" Width="700px" ClientDataKeyNames="era_bat_id, description, era_status, era_print_status, batch_date"
                                                    CommandItemDisplay="None" TableLayout="Auto" AllowPaging="true" DataSourceID="sdsFindBatch" DataKeyNames="era_bat_id, description, era_status, era_print_status, batch_date" FilterExpression="([era_status] LIKE 'READY%')">
                                                    <NoRecordsTemplate>
                                                        <div style="text-align: left">
                                                            No Records to display.
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridClientSelectColumn UniqueName="SelectColumn">
                                                            <ItemStyle Width="10px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="10px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                        </telerik:GridClientSelectColumn>
                                                        <telerik:GridBoundColumn UniqueName="era_bat_id" DataField="era_bat_id" SortExpression="era_bat_id"
                                                            HeaderText="Batch ID" AutoPostBackOnFilter="true">
                                                            <ItemStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Right" />
                                                            <HeaderStyle Width="30px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridBoundColumn UniqueName="description" HeaderText="Batch Name" DataField="description"
                                                            SortExpression="description" AutoPostBackOnFilter="true" FilterControlWidth="88%">
                                                            <ItemStyle Width="60px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                            <HeaderStyle Width="60px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                                        </telerik:GridBoundColumn>
                                                        <telerik:GridDateTimeColumn DataField="batch_date" HeaderText="Batch Date" SortExpression="batch_date"
                                                            AutoPostBackOnFilter="true" UniqueName="batch_date" DataType="System.DateTime" FilterControlWidth="75%"
                                                            DataFormatString="{0:MM-dd-yyyy}" PickerType="None" FilterDateFormat="MM-dd-yyyy">
                                                            <ItemStyle Width="35px" VerticalAlign="Top" HorizontalAlign="Center" />
                                                            <HeaderStyle Width="35px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                                        </telerik:GridDateTimeColumn>
                                                        <telerik:GridBoundColumn UniqueName="era_status" HeaderText="Batch Status" SortExpression="era_status" DataField="era_status"
                                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" AndCurrentFilterFunction="StartsWith" CurrentFilterValue="READY">
                                                            <ItemStyle Width="35px" VerticalAlign="Top" HorizontalAlign="Left" />
                                                            <HeaderStyle Width="35px" VerticalAlign="Top" HorizontalAlign="Center" Font-Bold="true" />
                                                        </telerik:GridBoundColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:SqlDataSource ID="sdsFindBatch" runat="server" ProviderName="System.Data.OracleClient"
                                                SelectCommand=" SELECT     
                                                                             era_bat_id            
                                                                             ,  description          
                                                                             ,  era_status           
                                                                             ,  era_print_status     
                                                                             ,  TRUNC(era_bat_date)          batch_date        
                                                                         FROM 
                                                                              era_batches"></asp:SqlDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                        <asp:HiddenField ID="hfERABatID" runat="server" Value="0" />
                        <asp:HiddenField ID="hfPrntBatId" runat="server" Value="0" />
                        <asp:HiddenField ID="hfERATxn" runat="server" />
                        <asp:HiddenField ID="hfParam" runat="server" Value="" />
                        <telerik:RadButton ID="rbBatch" runat="server" Style="display: none;"></telerik:RadButton>
                        <telerik:RadButton ID="rbPrntERA" runat="server" Style="display: none;"></telerik:RadButton>
                    </td>
                </tr>
            </table>
            <asp:SqlDataSource ID="sdsERAPayments" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
            <asp:SqlDataSource ID="sdsEOBPayments" runat="server" ProviderName="System.Data.OracleClient"></asp:SqlDataSource>
        </div>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
    </form>
</body>
</html>