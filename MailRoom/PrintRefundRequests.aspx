<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintRefundRequests.aspx.vb"
    Inherits="MailRoom_PrintRefundRequests" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
     <style type="text/css">
        div.RadGrid .rgRow > td, div.RadGrid .rgAltRow > td, div.RadGrid .rgEditRow > td, div.RadGrid .rgFooter > td
        {
            padding-top: 2px;
            padding-bottom: 2px;
        }
    </style>
</head>
<body>
    <form id="frmPrintRefndReq" runat="server">
    <telerik:RadScriptManager ID="rsmPrintRefndReq" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrintRefndReq" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbPrintRefndReq" runat="server">
        <script language="javascript" type="text/javascript">

            var CheckAjax = 'N';

            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                PrintPayEventHistoryEmptyGrid();
            }

            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":")
                    refloc = "/" + urlparts[3];
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13))
                    args.set_cancel(true);
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode == 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            }
                            else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }

            function imgbtnFind_OnClientClick() {
                $find("<%= rcbBatStatus.ClientID %>").get_items().getItem(0).select();
                $find("<%= rtbRefBatchId.ClientID %>").set_value("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                $find("<%= rdpBatchDate.ClientID %>").set_selectedDate("");
                $find("<%= rtbRefBatchId.ClientID %>").focus();
                $find("<%= rwRefundFind.ClientID %>").show();
                EmptyGrid();
                return false;
            }

            function OnGridCreated(sender, args) {
                if (typeof (window.innerWidth) == 'number') {       //Non-IE
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {       //IE 6+
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {            //IE 4
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }
                var OtherCtrlHT = 100;
                var GridHt = (browserWinHeight - OtherCtrlHT) * 0.82;
                if (sender != null) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                    if (GridHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        sender.GridHeaderDiv.style.marginRight = "0px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = GridHt + "px";
                        sender.GridHeaderDiv.style.marginRight = "17px";
                        sender.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    if (sender.get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = sender.get_masterTableView().get_selectedItems()[0].get_element();
                    }
                }
            }

            function BindRefndBatches() {
                if (document.getElementById("<%= hfRefBatID.ClientID %>").value != "") {
                    if (CheckAjax == 'N') {
                        $find("<%= ralpPrintRefndReq.ClientID %>").show("<%= tblPrintRefndReqNew.ClientID %>");
                    }
                    CheckAjax = 'Y';
                    PageMethods.GetRefundBatches(document.getElementById("<%= hfRefBatID.ClientID %>").value, GetRefundBatchesSuccess, GetRefundBatchesFailure);
                    return false;
                }
            }

            function GetRefundBatchesSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    $find("<%= rtbBatch.ClientID %>").set_value(result.split("|")[1]);
                    $find("<%= rdiBatchDate.ClientID %>").set_selectedDate(result.split("|")[2] != "" ? new Date(result.split("|")[2]) : null);
                    $find("<%= rtbDescription.ClientID %>").set_value(result.split("|")[3]);
                    $find("<%= rtbStatus.ClientID %>").set_value(result.split("|")[4]);
                    $find("<%= rtbCreatedBy.ClientID %>").set_value(result.split("|")[5]);
                }
                else {
                    alert(result.split("|")[1]);
                }
                return false;
            }

            function GetRefundBatchesFailure(result) {
                $find("<%= ralpPrintRefndReq.ClientID %>").hide("<%= tblPrintRefndReqNew.ClientID %>");
                alert(result.get_message());
            }

            function rbPrintRefund_OnClientClicking(sender, args) {
                var BatchStatus = $find("<%= rtbStatus.ClientID %>").get_value();
                if ($find("<%= rgPrtPayEveHistory.ClientID %>").get_masterTableView().length > 0 || BatchStatus != "") {
                    if (BatchStatus == "PRINTED") {
                        if (!confirm("Letter(s) Already Printed. Do you want to Print again?")) {
                            return false;
                        }
                        $find('<%= ralpPrintRefndReq.ClientID %>').show('<%= tblPrintRefndReqNew.ClientID %>');
                        printpdf();
                    }
                    else {
                        args.set_cancel(true);
                        //  called this UpdateStatus page method to update the status to PRINTED
                        // Added By Vignesh Babu.S.S on 11-17-2016      
                        $find('<%= ralpPrintRefndReq.ClientID %>').show('<%= tblPrintRefndReqNew.ClientID %>');
                        CheckAjax = 'Y';
                        PageMethods.UpdateStatus(document.getElementById("<%= hfRefBatID.ClientID %>").value, UpdateSuccess, UpdateFailure);
                    }
                }
                else
                    alert("Please select Batch");
                return false;
            }

            function UpdateSuccess(Result) {
                if (Result == "SUCCESS") {
                    BindRefndBatches();
                    CheckAjax = 'N';
                    printpdf();
                }

                return false;
            }

            function UpdateFailure(Result) {
                $find('<%= ralpPrintRefndReq.ClientID %>').hide('<%= tblPrintRefndReqNew.ClientID %>');
                alert(Result.get_message());
            }

            // print button clicked event
            function printpdf() {
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunPrintRefundRequestsReport("+P_REF_BAT_ID=" + document.getElementById("<%= hfRefBatID.ClientID %>").value, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("rpt_ref_req_new", "PDF", "+p_ref_bat_id=" + document.getElementById("<%= hfRefBatID.ClientID %>").value, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("rpt_ref_req_new", "PDF", "+p_ref_bat_id=" + document.getElementById("<%= hfRefBatID.ClientID %>").value, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunPrintRefundRequestsReport("+P_REF_BAT_ID=" + document.getElementById("<%= hfRefBatID.ClientID %>").value, RunReportSuccess, RunReportFailure);
                    }
                }
                return false;
            }

            function RunReportSuccess(retval) {

                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else
                    alert(retval.split("|")[1]);
                $find('<%= ralpPrintRefndReq.ClientID %>').hide('<%= tblPrintRefndReqNew.ClientID %>');
                return false;
            }

            function RunReportFailure(retval) {
                $find('<%= ralpPrintRefndReq.ClientID %>').hide('<%= tblPrintRefndReqNew.ClientID %>');
                alert(retval.get_message())
            }

            function rwRefundFind_OnClientClose(sender, args) {
                $find("<%= rgRefundFind.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgRefundFind.ClientID %>").get_masterTableView().dataBind();
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13"))
                        sender.set_value(sender.get_highlightedItem().get_value());
                }
            }

            function rbPaybatchFind_OnClientClicked(sender, args) {
                BindGrpGrid();
            }

            function rbClear_OnClientClicked(sender, args) {
                $find("<%= rcbBatStatus.ClientID %>").get_items().getItem(0).select();
                $find("<%= rtbRefBatchId.ClientID %>").set_value("");
                $find("<%= rtbDesc.ClientID %>").set_value("");
                $find("<%= rdpBatchDate.ClientID %>").set_selectedDate("");
                $find("<%= rgRefundFind.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rtbRefBatchId.ClientID %>").focus();
                EmptyGrid();
            }

            function rgRefundFind_OnCommand(sender, args) {
                BindGrpGrid();
                args.set_cancel(true);
            }

            function rgRefundFind_OnRowSelected(sender, args) {
                document.getElementById("<%= hfRefBatID.ClientID  %>").value = $find("<%= rgRefundFind.ClientID %>").get_masterTableView().get_dataItems()[args.get_itemIndexHierarchical()].getDataKeyValue("ref_bat_id");
                BindRefndBatches();
                BindPrintPayEventHistory();
                $find("<%= rwRefundFind.ClientID %>").close();
            }

            function rgPrtPayEveHistory_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Sort")
                    BindPrintPayEventHistory();
                return false;
            }

            function BindPrintPayEventHistory() {
                if (CheckAjax == 'N') {
                    $find("<%= ralpPrintRefndReq.ClientID %>").show("<%= tblPrintRefndReqNew.ClientID %>");
                }
                if (document.getElementById("<%= hfRefBatID.ClientID %>").value != "") {
                    PageMethods.GetPrintPayEventHistory(document.getElementById("<%= hfRefBatID.ClientID %>").value,
                                                            $find("<%= rgPrtPayEveHistory.ClientID %>").get_masterTableView().get_sortExpressions().toString(),
                                                                       PrintPayEventHistorySuccess, PrintPayEventHistoryFailure);
                }
                else {
                    PrintPayEventHistoryEmptyGrid();
                    $find("<%= ralpPrintRefndReq.ClientID %>").hide("<%= tblPrintRefndReqNew.ClientID %>");
                }
            }

            function PrintPayEventHistorySuccess(result) {
                if (result.length > 0) {
                    if (result[0].errMsg == "SUCCESS") {
                        $find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().set_virtualItemCount(result[0].rows_count);
                        $find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().set_dataSource(result);
                        $find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().dataBind();

                        if ($find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().get_selectedItems().length == 0) {
                            $find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().selectItem($find("<%= rgPrtPayEveHistory.ClientID%>").get_masterTableView().get_dataItems()[0].get_element());
                        }
                    }
                    else
                        alert(result[0].errMsg);
                }
                else
                    PrintPayEventHistoryEmptyGrid();
                CheckAjax = 'N';
                OnGridCreated($find("<%= rgPrtPayEveHistory.ClientID %>"), '');
                $find("<%= ralpPrintRefndReq.ClientID %>").hide("<%= tblPrintRefndReqNew.ClientID %>");
                return false;
            }

            function PrintPayEventHistoryFailure(result) {
                $find("<%= ralpPrintRefndReq.ClientID %>").hide("<%= tblPrintRefndReqNew.ClientID %>");
                alert(result.get_message());
            }

            function PrintPayEventHistoryEmptyGrid() {
                $find("<%= rgPrtPayEveHistory.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgPrtPayEveHistory.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgPrtPayEveHistory.ClientID %>").get_masterTableView().dataBind();
                OnGridCreated($find("<%= rgPrtPayEveHistory.ClientID%>", ''));
                return false;
            }

            function BindGrpGrid() {
                $find("<%= ralpPrintRefndReq.ClientID %>").show("<%= rgRefundFind.ClientID %>");
                var filterCond = "";

                if ($find("<%= rtbRefBatchId.ClientID %>").get_value() != "")
                    filterCond = filterCond + " AND ref_bat_id like '" + $find("<%= rtbRefBatchId.ClientID %>").get_value() + "%'";

                if ($find("<%= rdpBatchDate.ClientID %>").get_selectedDate() != null)
                    filterCond = filterCond + " AND batch_date like '" + new Date($find("<%= rdpBatchDate.ClientID %>").get_selectedDate()).format("dd-MMM-yy") + "%'";

                if ($find("<%= rcbBatStatus.ClientID %>").get_value() != "")
                    filterCond = filterCond + " AND batch_status like '" + $find("<%= rcbBatStatus.ClientID %>").get_value() + "%'";

                if ($find("<%= rtbDesc.ClientID %>").get_value() != "")
                    filterCond = filterCond + " AND UPPER (Description) like UPPER ('" + $find("<%= rtbDesc.ClientID %>").get_value() + "%' )";

                wsMailRoom.GetRefundBatchList($find("<%= rgRefundFind.ClientID %>").get_masterTableView().get_sortExpressions().toString(), filterCond, GetfindRefundListSuccess, GetRefundFindListFailure);
                return false;
            }

            function GetfindRefundListSuccess(RefundList) {
                if (RefundList.length > 0) {
                    if (RefundList[0].Description != "SUCCESS") {
                        $find("<%= rgRefundFind.ClientID %>").get_masterTableView().set_virtualItemCount(RefundList[0].RowCount);
                        $find("<%= rgRefundFind.ClientID %>").get_masterTableView().set_dataSource(RefundList);
                        $find("<%= rgRefundFind.ClientID %>").get_masterTableView().clearSelectedItems();
                        $find("<%= rgRefundFind.ClientID %>").get_masterTableView().dataBind();
                    }
                    else
                        alert(RefundList[0].ErrMsg);
                }
                else
                    EmptyGrid();

                $find("<%= rwRefundFind.ClientID %>").set_height(document.getElementById("<%= tblRefReqFind.ClientID %>").clientHeight + 50 + "px");
                $find("<%= rtbRefBatchId.ClientID %>").focus();
                $find("<%= ralpPrintRefndReq.ClientID %>").hide("<%= rgRefundFind.ClientID %>");
                return false;
            }

            function GetRefundFindListFailure(result) {
                $find("<%= ralpPrintRefndReq.ClientID %>").hide("<%= rgRefundFind.ClientID %>");
                alert(result.get_message());
            }

            function EmptyGrid() {
                $find("<%= rgRefundFind.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rgRefundFind.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rwRefundFind.ClientID %>").set_height(document.getElementById("<%= tblRefReqFind.ClientID %>").clientHeight + 50);
                $find("<%= rtbRefBatchId.ClientID %>").focus();
            }

            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblPrintRefndReqNew" runat="server" style="table-layout: fixed" width="100%">
            <tr>
                <td>
                    <table id="tblRefundRequestsNew" runat="server">
                        <tr>
                            <td valign="top">
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblBatch" runat="server" Text="Batch">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblDescription" runat="server" Text="Description">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblStatus" runat="server" Text="Status">
                                </asp:Label>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblCreatedBy" runat="server" Text="Created By">
                                </asp:Label>
                            </td>
                            <td>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    Height="20px" Width="20px" OnClientClick="return imgbtnFind_OnClientClick(this)"
                                    TabIndex="1" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbBatch" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="60px" TabIndex="2" EnabledStyle-HorizontalAlign="right">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadDateInput ID="rdiBatchDate" runat="server" Width="90px" DateFormat="MM-dd-yyyy"
                                    ReadOnly="true" onkeydown="PreventBackSpaceTemp(this,event);" TabIndex="3" EnabledStyle-HorizontalAlign="Center">
                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                </telerik:RadDateInput>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="300px" TabIndex="4">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbStatus" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="70px" TabIndex="5">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbCreatedBy" runat="server" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="140px" TabIndex="6">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbPrintRefund" runat="server" Text="Print Letters" AutoPostBack="false"
                                    OnClientClicking="rbPrintRefund_OnClientClicking" TabIndex="7">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 10px">
                    <telerik:RadGrid ID="rgPrtPayEveHistory" runat="server" AllowSorting="true" Width="100%"
                        AllowFilteringByColumn="false" GroupPanelPosition="Top">
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="OnGridCreated" OnCommand="rgPrtPayEveHistory_OnCommand" />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" ClientDataKeyNames="ref_bat_id,pay_eve_hist_id,EventType,RecipientName,RecipientAddress,refundamt"
                            AllowMultiColumnSorting="true">
                            <Columns>
                                <telerik:GridBoundColumn DataField="EventType" FilterControlAltText="Filter EventType column"
                                    HeaderText="Event Type" SortExpression="EventType" UniqueName="EventType">
                                    <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="10%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RecipientName" FilterControlAltText="Filter RecipientName column"
                                    HeaderText="Recipient Name" SortExpression="RecipientName" UniqueName="RecipientName">
                                    <HeaderStyle HorizontalAlign="Center" Width="35%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="35%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RecipientAddress" FilterControlAltText="Filter RecipientAddress column"
                                    HeaderText="Recipient Address" SortExpression="RecipientAddress" UniqueName="RecipientAddress">
                                    <HeaderStyle HorizontalAlign="Center" Width="35%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Left" Width="35%" VerticalAlign="Top" Wrap="false" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="refundamt" FilterControlAltText="Filter refundamt column"
                                    HeaderText="Amount" SortExpression="refundamt" UniqueName="refundamt" DataFormatString="{0:n2}">
                                    <HeaderStyle HorizontalAlign="Center" Width="10%" VerticalAlign="Top" Font-Bold="true" />
                                    <ItemStyle HorizontalAlign="Right" Width="10%" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                </td>
            </tr>
        </table>
        <table id="tblrwPrinRefndReq" runat="server" width="100%" height="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <telerik:RadWindow ID="rwRefundFind" runat="server" Behaviors="Close, Move" Width="700px"
                        Height="300px" Opacity="100" Modal="true" Title="Refund Batch" VisibleStatusbar="false"
                        KeepInScreenBounds="true" OnClientClose="rwRefundFind_OnClientClose">
                        <ContentTemplate>
                            <table id="tblRefReqFind" runat="server">
                                <tr style="white-space: nowrap">
                                    <td width="75px">
                                        <asp:Label ID="lblRefBatchId" runat="server" Text="Ref Batch ID: "></asp:Label>
                                    </td>
                                    <td width="180px">
                                        <telerik:RadTextBox ID="rtbRefBatchId" runat="server" Width="150px" MaxLength="10"
                                            TabIndex="1">
                                        </telerik:RadTextBox>
                                    </td>
                                    <td width="75px">
                                        <asp:Label ID="lblrwBatchDate" runat="server" Text="Batch Date: "></asp:Label>
                                    </td>
                                    <td width="300px">
                                        <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="120px">
                                            <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                TabIndex="2">
                                            </DateInput>
                                        </telerik:RadDatePicker>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <asp:Label ID="lblBatStatus" runat="server" Text="Batch Status: "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadComboBox ID="rcbBatStatus" runat="server" Width="150px" OnClientKeyPressing="OnClientKeyPressing"
                                            Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                            TabIndex="3">
                                            <Items>
                                                <telerik:RadComboBoxItem runat="server" Text="NEW" Value="NEW" Selected="true" />
                                                <telerik:RadComboBoxItem runat="server" Text="PRINTED" Value="PRINTED" />
                                            </Items>
                                        </telerik:RadComboBox>
                                    </td>
                                    <td>
                                        <asp:Label ID="lblDesc" runat="server" Text="Description: "></asp:Label>
                                    </td>
                                    <td>
                                        <telerik:RadTextBox ID="rtbDesc" runat="server" Width="95%" MaxLength="60" TabIndex="4">
                                        </telerik:RadTextBox>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4" align="center" style="padding-top: 10px">
                                        <telerik:RadButton ID="rbPayBatchFind" runat="server" Text="Find" AutoPostBack="false"
                                            OnClientClicked="rbPaybatchFind_OnClientClicked" TabIndex="5">
                                        </telerik:RadButton>
                                        <telerik:RadButton ID="rbClear" runat="server" Text="Clear" AutoPostBack="false"
                                            TabIndex="6" OnClientClicked="rbClear_OnClientClicked">
                                        </telerik:RadButton>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="4">
                                        <telerik:RadGrid ID="rgRefundFind" runat="server" AllowSorting="true" Width="670px"
                                            Height="250px">
                                            <ClientSettings ClientEvents-OnCommand="rgRefundFind_OnCommand" ClientEvents-OnRowSelected="rgRefundFind_OnRowSelected">
                                                <Selecting AllowRowSelect="true" />
                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" ScrollHeight="100px" FrozenColumnsCount="0" />
                                            </ClientSettings>
                                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="None" AutoGenerateColumns="false"
                                                TableLayout="Auto" ClientDataKeyNames="ref_bat_id" Width="100%">
                                                <NoRecordsTemplate>
                                                    <center>
                                                        No record to display.
                                                    </center>
                                                </NoRecordsTemplate>
                                                <Columns>
                                                    <telerik:GridClientSelectColumn UniqueName="Select">
                                                        <HeaderStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                        <ItemStyle Width="30px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridClientSelectColumn>
                                                    <telerik:GridBoundColumn DataField="ref_bat_id" FilterControlAltText="Filter ref_bat_id column"
                                                        HeaderText="Ref Batch ID" ReadOnly="True" SortExpression="ref_bat_id" UniqueName="ref_bat_id">
                                                        <HeaderStyle Width="100px" HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                        <ItemStyle Width="100px" HorizontalAlign="Right" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="batch_date" FilterControlAltText="Filter batch_date column"
                                                        CurrentFilterFunction="EqualTo" DataType="System.DateTime" HeaderText="Batch Date"
                                                        SortExpression="batch_date" UniqueName="batch_date">
                                                        <HeaderStyle Width="110px" HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                        <ItemStyle Width="110px" HorizontalAlign="Center" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="batch_status" FilterControlAltText="Filter batch_status column"
                                                        HeaderText="Batch Status" SortExpression="batch_status" UniqueName="batch_status">
                                                        <HeaderStyle Width="150px" HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                    <telerik:GridBoundColumn DataField="Description" FilterControlAltText="Filter Description column"
                                                        HeaderText="Description" SortExpression="Description" UniqueName="Description">
                                                        <HeaderStyle Width="250px" HorizontalAlign="Center" Font-Bold="True" VerticalAlign="Top" />
                                                        <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="Top" />
                                                    </telerik:GridBoundColumn>
                                                </Columns>
                                            </MasterTableView>
                                        </telerik:RadGrid>
                                    </td>
                                </tr>
                            </table>
                        </ContentTemplate>
                    </telerik:RadWindow>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfRefBatID" runat="server" />
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
