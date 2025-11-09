<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PrintPaperClaims.aspx.vb"
    Inherits="PM_PrintPaperClaims" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmPrintPaperClaims" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpPrintPaperClaims" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramApproveInvoice" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblClaimBatches">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblClaimBatches" LoadingPanelID="ralpPrintPaperClaims" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbPrintPaperClaims" runat="server">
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

            function rgClaimBatches_OnGridCreated(sender, args) {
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
                var decideHeight = 250;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";

            }

            function rgViewClaims_OnGridCreated(sender, args) {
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
                var decideHeight = 390;
                if (decideHeight > dataHeight)
                    scrollArea.style.height = dataHeight + 17 + "px";
                else
                    scrollArea.style.height = decideHeight + "px";

            }

            function onRequestStart(sender, args) {
                if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                    args.set_enableAjax(false);
                }

                //                if (args.get_eventTarget().indexOf("rbPrint") >= 0) {
                //                    args.set_enableAjax(false);
                //                }

                //                else if (args.get_eventTarget().indexOf("rbPreview") >= 0) {
                //                    args.set_enableAjax(false);
                //                }
            }

            function ibSearchClaimBatch_OnClientClick(sender) {
                $find("<%=rwClaimBatch.ClientID %>").set_title("Paper Claim Batches");
                $find("<%= rdpBatchDate.ClientID%>").set_selectedDate("");
                $find("<%= rcbStatus.ClientID%>").set_text("NEW");
                $find("<%= rdpPrintedDate.ClientID%>").set_selectedDate("");
                $find("<%=rwClaimBatch.ClientID %>").show();
                EmptyGrid();
                return false;
            }

            function rgClaimBatches_OnCommand(sender, args) {
                BindClaimBatches();
                args.set_cancel(true);
            }

            function rbFind_OnClientClicked(sender, args) {
                $find("<%= ralpPrintPaperClaims.ClientID %>").show("<%= rgClaimBatches.ClientID %>");
                BindClaimBatches();
            }

            function BindClaimBatches() {
                $find("<%= ralpPrintPaperClaims.ClientID %>").show("<%= rgClaimBatches.ClientID %>");
                var filterCond = "";
                var masterTableView = $find("<%= rgClaimBatches.ClientID%>").get_masterTableView();
                if ($find("<%= rdpBatchDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND ebcb.creation_date  = '" + $find("<%= rdpBatchDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }

                if ($find("<%= rcbStatus.ClientID%>").get_value() != "ALL") {
                    filterCond = filterCond + " AND ebcb.status like '" + $find("<%= rcbStatus.ClientID %>").get_text() + "%'";
                }

                if ($find("<%= rdpPrintedDate.ClientID%>").get_selectedDate() != null) {
                    filterCond = filterCond + " AND TO_DATE (ebcb.date_submitted, 'DD-MON-YY')  = '" + $find("<%= rdpPrintedDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") + " ' ";
                }

                PageMethods.GetClaimBatches(masterTableView.get_sortExpressions().toString(), filterCond, GetClaimBatchesSuccess, GetClaimBatchesFailure);
                $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= rgClaimBatches.ClientID %>");
            }

            function EmptyGrid() {
                $find("<%= rgClaimBatches.ClientID %>").get_masterTableView().set_virtualItemCount(0);
                $find("<%= rgClaimBatches.ClientID %>").get_masterTableView().set_dataSource(new Array());
                $find("<%= rwClaimBatch.ClientID %>").set_height(200);
                $find("<%= rgClaimBatches.ClientID %>").get_masterTableView().dataBind();
                $find("<%= rdpBatchDate.ClientID%>").get_dateInput().focus();
            }

            function GetClaimBatchesSuccess(BatchList) {
                var masterTableView = $find("<%= rgClaimBatches.ClientID%>").get_masterTableView();
                if (BatchList.length > 0) {
                    if (BatchList[0].ErrMsg == "SUCCESS") {
                        masterTableView.set_dataSource(BatchList);
                        masterTableView.dataBind();
                    }
                    else {
                        alert(BatchList[0].ErrMsg);
                    }
                } else {
                    EmptyGrid();
                }
                rgClaimBatches_OnGridCreated($find("<%=rgClaimBatches.ClientID %>"), '');
                $find("<%=rwClaimBatch.ClientID %>").show();
                $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= rgClaimBatches.ClientID %>");
                return false;
            }

            function GetClaimBatchesFailure() {
                alert("Problem in getting Batches. Please contact Administrator");
            }

            function rgClaimBatches_OnRowSelected(sender, args) {
                document.getElementById("<%= hfClmBatID.ClientID %>").value = args.get_item().get_dataItem()["EdiClmBatID"];
                document.getElementById("<%=hfBatchDateValue.ClientID %>").value = args.get_item().get_dataItem()["BatchDate"];
                document.getElementById("<%=hfStatusValue.ClientID %>").value = args.get_item().get_dataItem()["Status"];
                document.getElementById("<%=hfPrintedDateValue.ClientID %>").value = args.get_item().get_dataItem()["SubmittedDate"];
                $find("<%=rwClaimBatch.ClientID%>").close();
                document.getElementById("<%=btnClick.ClientID %>").click();
                $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= rgClaimBatches.ClientID %>");
            }


            function rbPrint_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfClmBatID.ClientID %>").value == "") {
                    alert("Please select a Batch");
                    args.set_cancel(true);
                }
                ///Added by Freeda.S.N(12-Oct-16) for Ajax Loading Panel
                if (document.getElementById("<%= hfClmBatID.ClientID %>").value != "") {
                    $find("<%= ralpPrintPaperClaims.ClientID %>").show("<%= tblClaimBatches.ClientID %>");
                    if ($find("<%=rtbStatus.ClientID %>").get_value() == "NEW") {
                        PageMethods.PrintClaim(document.getElementById("<%= hfClmBatID.ClientID %>").value, PrintClaimSuccess, PrintClaimFailure);
                    }
                    else {
                        GenerateReport('N');
                    }
                }
            }

            function PrintClaimSuccess(result) {
                if (result == "SUCCESS") {
                    $find("<%=rtbStatus.ClientID %>").set_value("SUBMITTED");
                    GenerateReport('N');
                }
                else if (result.split("|")[0] == "ERROR") {
                    $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= tblClaimBatches.ClientID %>");
                    alert(result.split("|")[1]);
                }
            }

            function PrintClaimFailure(result) {
                $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= tblClaimBatches.ClientID %>");
                alert(result.get_message());
            }

            function GenerateReport(isPreview) { 
                var param = "+P_PREVIEW_ONLY=" + isPreview +"+P_EDI_CLM_BAT_ID=" + document.getElementById("<%= hfClmBatID.ClientID %>").value;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                // To call new trdx report via webservice call                                
                                PageMethods.RunPrintPaperClaimsReport(document.getElementById("<%= hfClmBatID.ClientID %>").value, param, RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                // To Call rdf report
                                param = param + "+P_EDI_CLM_HDR_ID=";
                                wsBackStage.GetReportFileName("hcfa_claim_paper", "PDF", param, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call rdf report
                        param = param + "+P_EDI_CLM_HDR_ID=";
                        wsBackStage.GetReportFileName("hcfa_claim_paper", "PDF", param, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        // To call new trdx report via webservice call
                        PageMethods.RunPrintPaperClaimsReport(document.getElementById("<%= hfClmBatID.ClientID %>").value, param, RunReportSuccess, RunReportFailure);                       
                    }
                }
            }
            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                    $find("<%= rbFile.ClientID %>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= tblClaimBatches.ClientID %>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpPrintPaperClaims.ClientID %>").hide("<%= tblClaimBatches.ClientID %>");
                alert(retval.get_message());
            }
            ////Print 
            
            function rbPreview_OnClientClicking(sender, args) {
                if (document.getElementById("<%= hfClmBatID.ClientID %>").value == "") {
                    alert("Please select a Batch");
                    args.set_cancel(true);
                }
                //Added by Freeda.S.N(25-Oct-16) for Ajax Loading Panel
                else {
                    $find("<%= ralpPrintPaperClaims.ClientID %>").show("<%= tblClaimBatches.ClientID %>");
                    GenerateReport('Y');
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function TextBoxKeyPress(sender, event) {
                if (event.keyCode == 13 || event.keyCode == 10) {
                    if (sender.innerHTML != "") {
                        $find("<%=rbFind.ClientID %>").click();
                        sender.focus();
                    }
                    else {
                        EmptyReceiptBatches();
                        sender.focus();
                    }

                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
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
            function getRadWindow() {
                var oWindow = null;
                if (window.radWindow)
                    oWindow = window.radWindow;
                else if (window.frameElement.radWindow)
                    oWindow = window.frameElement.radWindow;
                return oWindow;
            }

            //            function GenerateReport() {
            //                var param = document.getElementById("<%=hfParam.ClientID %>").value;
            //                document.getElementById("<%=rbPrint.ClientID %>").style.visibility = "hidden";
            //                document.getElementById("<%=rbPreview.ClientID %>").style.visibility = "hidden";
            //                document.getElementById("<%=lblWaitMsg.ClientID %>").innerHTML = "Please wait for Report generation...";
            //                PageMethods.RunReport("hcfa_claim_paper", "PDF", param, RunReportSuccess, RunReportFailure);
            //            }

            //            function RunReportSuccess(retval) {
            //                var filename, desname, fileextension;
            //                if (retval.split("|")[0] != "") {
            //                    document.getElementById("<%=hffilename.ClientID %>").value = retval.split("|")[0];
            //                    document.getElementById("<%=hfdesname.ClientID %>").value = retval.split("|")[1];
            //                    document.getElementById("<%=hffileextension.ClientID %>").value = retval.split("|")[2];
            //                    alert("Report generated successfully. Press OK to continue");
            //                    document.getElementById("<%=hfClmBatID.ClientID %>").value = "";
            //                    $find("<%=rbFind.ClientID %>").set_value("");
            //                    $find("<%=hfParam.ClientID %>").set_value("");
            //                    $find("<%=rbPrint.ClientID %>").set_value("");
            //                    $find("<%=rbPreview.ClientID %>").set_value("");
            //                    $find("<%=lblWaitMsg.ClientID %>").set_value("");
            //                    document.getElementById("<%=hffilename.ClientID %>").innerHTML = "";
            //                    document.getElementById("<%=hfdesname.ClientID %>").style.visibility = "visible";
            //                    document.getElementById("<%=hffileextension.ClientID %>").style.visibility = "visible";
            //                    $find("<%= rgViewClaims.ClientID %>").get_masterTableView().set_virtualItemCount(0);
            //                    $find("<%= rgViewClaims.ClientID %>").get_masterTableView().set_dataSource(new Array());
            //                    $find("<%= rgViewClaims.ClientID %>").get_masterTableView().dataBind();
            //                    rgViewClaims_OnGridCreated($find("<%=hfClmBatID.ClientID %>"), '');
            //                    $find("<%=rtbBatchID.ClientID %>").click();
            //                }
            //                else {
            //                    alert(retval.split("|")[0]);
            //                }
            //            }

            //            function RunReportFailure() {
            //                alert("Generate Report method failed");
            //            }

            //            function GeneratePreview() {
            //                var param = document.getElementById("<%=rtbBatchDate.ClientID %>").value;
            //                document.getElementById("<%=rtbStatus.ClientID %>").style.visibility = "hidden";
            //                document.getElementById("<%=rtbPrintedDate.ClientID %>").style.visibility = "hidden";
            //                document.getElementById("<%=rtbCount.ClientID %>").innerHTML = "Please wait for Preview the report...";
            //                PageMethods.RunReport("hcfa_claim_paper", "PDF", param, PreviewSuccess, PreviewFailure);
            //            }

            //            function PreviewSuccess(retval) {
            //                var filename, desname, fileextension;
            //                if (retval.split("|")[0] != "") {
            //                    document.getElementById("<%=hffilename.ClientID %>").value = retval.split("|")[0];
            //                    document.getElementById("<%=hfdesname.ClientID %>").value = retval.split("|")[1];
            //                    document.getElementById("<%=hffileextension.ClientID %>").value = retval.split("|")[2];
            //                    alert(" Preview Report generated successfully. Press OK to continue");
            //                    document.getElementById("<%=lblWaitMsg.ClientID %>").innerHTML = "";
            //                    document.getElementById("<%=rbPrint.ClientID %>").style.visibility = "visible";
            //                    document.getElementById("<%=rbPreview.ClientID %>").style.visibility = "visible";
            //                    $find("<%=rbFile.ClientID %>").click();
            //                }
            //                else {
            //                    alert(retval.split("|")[0]);
            //                }
            //            }
            //            function PreviewFailure() {
            //                alert("Generate Preview method failed")
            //            }
        </script>
    </telerik:RadScriptBlock>
    <table id="tblClaimBatches" runat="server" width="100%" style="table-layout: fixed">
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                            <asp:ImageButton ID="ibSearchClaimBatch" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                ToolTip="Search Batches" OnClientClick="return ibSearchClaimBatch_OnClientClick(this);"
                                Width="18px" Height="18px" />
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblBatchID" runat="server" Text="Batch ID: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbBatchID" runat="server" Width="100px" ReadOnly="true"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblBatchDate" runat="server" Text="Batch Date: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbBatchDate" runat="server" Width="100px" ReadOnly="true"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblStatus" runat="server" Text="Status: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbStatus" runat="server" Width="100px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblPrintedDate" runat="server" Text="Printed Date: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbPrintedDate" runat="server" Width="100px" ReadOnly="true"
                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:Label ID="lblClaimsCount" runat="server" Text="Claims Count: "></asp:Label>
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbCount" runat="server" Width="60px" ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey"
                                onkeydown="PreventBackSpaceTemp(this, event);">
                            </telerik:RadTextBox>
                        </td>
                        <td>
                            <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ToolTip="Print Paper Claims"
                                OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                        <td>
                            <telerik:RadButton ID="rbPreview" runat="server" Text="Preview" ToolTip="Preview Paper Claims"
                                OnClientClicking="rbPreview_OnClientClicking" AutoPostBack="false">
                            </telerik:RadButton>
                        </td>
                        <td>
                            <asp:Label ID="lblWaitMsg" runat="server" ForeColor="Red"></asp:Label>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <table runat="server" width="100%" style="table-layout: fixed;">
                    <tr>
                        <td>
                            <telerik:RadGrid ID="rgViewClaims" runat="server" CellSpacing="-1" GridLines="None"
                                GroupPanelPosition="Top" ResolvedRenderMode="Classic" Width="100%" AllowSorting="true"
                                AllowFilteringByColumn="false">
                                <ClientSettings Selecting-AllowRowSelect="true">
                                    <ClientEvents OnGridCreated="rgViewClaims_OnGridCreated" />
                                    <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" SaveScrollPosition="true" />
                                </ClientSettings>
                                <GroupingSettings CaseSensitive="false" />
                                <MasterTableView AutoGenerateColumns="False" Width="100%" CommandItemDisplay="Top"
                                    AllowMultiColumnSorting="true">
                                    <NoRecordsTemplate>
                                        <center>
                                            No records to display.</center>
                                    </NoRecordsTemplate>
                                    <CommandItemSettings />
                                    <CommandItemTemplate>
                                        <table width="100%">
                                            <tr>
                                                <td>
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
                                        <telerik:GridBoundColumn DataField="PayerName" FilterControlAltText="Filter PayerName column"
                                            AllowFiltering="true" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                            FilterControlWidth="70%" HeaderText="Payer Name" SortExpression="PayerName" UniqueName="PayerName">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="GrpName" FilterControlAltText="Filter GrpName column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="School Name" SortExpression="GrpName" UniqueName="GrpName">
                                            <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="StudName" FilterControlAltText="Filter StudName column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Student Name" SortExpression="StudName" UniqueName="StudName">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="DOS" FilterControlAltText="Filter DOS column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                            HeaderText="Date of Service" SortExpression="DOS" UniqueName="DOS" DataFormatString="{0:MM-dd-yyyy}">
                                            <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="100px" HorizontalAlign="Center" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ChargeAmount" FilterControlAltText="Filter ChargeAmount column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" FilterControlWidth="70%"
                                            HeaderText="Charged Amount" DataFormatString="{0:n}" SortExpression="ChargeAmount"
                                            UniqueName="ChargeAmount">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="150px" HorizontalAlign="Right" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="ProvName" FilterControlAltText="Filter ProvName column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Provider Name" SortExpression="ProvName" UniqueName="ProvName">
                                            <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="CarrierName" FilterControlAltText="Filter CarrierName column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Name" SortExpression="CarrierName" UniqueName="CarrierName">
                                            <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Address_1" FilterControlAltText="Filter Address_1 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Address 1" SortExpression="Address_1" UniqueName="Address_1">
                                            <HeaderStyle Width="250px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="250px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Address_2" FilterControlAltText="Filter Address_2 column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Address 2" SortExpression="Address_2" UniqueName="Address_2">
                                            <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="City" FilterControlAltText="Filter City column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier City" SortExpression="City" UniqueName="City">
                                            <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="State" FilterControlAltText="Filter State column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier State" SortExpression="State" UniqueName="State">
                                            <HeaderStyle Width="90px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="90px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                        <telerik:GridBoundColumn DataField="Zip" FilterControlAltText="Filter Zip column"
                                            AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="70%"
                                            HeaderText="Carrier Zip" SortExpression="Zip" UniqueName="Zip">
                                            <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                            <ItemStyle Width="120px" HorizontalAlign="Left" VerticalAlign="top" />
                                        </telerik:GridBoundColumn>
                                    </Columns>
                                </MasterTableView>
                            </telerik:RadGrid>
                            <asp:SqlDataSource ID="sdsClaims" runat="server" ProviderName="System.Data.OracleClient">
                            </asp:SqlDataSource>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
            </td>
        </tr>
        <tr>
            <td>
                <telerik:RadWindow ID="rwClaimBatch" runat="server" Behaviors="Close ,Move,Resize"
                    EnableShadow="true" Width="620px" Modal="true" VisibleStatusbar="false" Opacity="100"
                    Title="Paper Claim Batches" KeepInScreenBounds="true" AutoSize="true">
                    <ContentTemplate>
                        <table id="tblClaimBatch" runat="server">
                            <tr>
                                <td>
                                    <table runat="server">
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblrwBatchDate" runat="server" Text="Batch Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpBatchDate" runat="server" Width="100px">
                                                    <DateInput ID="diBatchDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" onkeydown="return TextBoxKeyPress(this, event);">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblrwStatus" runat="server" Text="Status"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadComboBox ID="rcbStatus" runat="server" MaxLength="10" Filter="StartsWith"
                                                    TabIndex="2" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientKeyPressing="OnClientKeyPressing"
                                                    Width="150px">
                                                    <Items>
                                                        <telerik:RadComboBoxItem Text="NEW" Value="NEW" Selected="true" />
                                                        <telerik:RadComboBoxItem Text="SUBMITTED" Value="SUBMITTED" />
                                                        <telerik:RadComboBoxItem Text="ALL" Value="ALL" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblrwPrintedDate" runat="server" Text="Printed Date"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadDatePicker ID="rdpPrintedDate" runat="server" Width="100px">
                                                    <DateInput ID="diPrintedDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                                        onkeydown="return TextBoxKeyPress(this, event);">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                            </td>
                                        </tr>
                                    </table>
                                    <table runat="server">
                                        <tr>
                                            <td align="center" colspan="6">
                                                <telerik:RadButton ID="rbFind" runat="server" AutoPostBack="false" Text="Find" TabIndex="4"
                                                    OnClientClicked="rbFind_OnClientClicked">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td>
                                                <telerik:RadGrid ID="rgClaimBatches" runat="server" AllowSorting="true" Width="550px"
                                                    GroupPanelPosition="Top" AutoGenerateColumns="false" AllowMultiRowSelection="false"
                                                    AllowFilteringByColumn="false" ResolvedRenderMode="Classic">
                                                    <ClientSettings>
                                                        <Selecting AllowRowSelect="true" />
                                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                        <ClientEvents OnGridCreated="rgClaimBatches_OnGridCreated" OnCommand="rgClaimBatches_OnCommand"
                                                            OnRowSelected="rgClaimBatches_OnRowSelected" />
                                                    </ClientSettings>
                                                    <GroupingSettings CaseSensitive="false" />
                                                    <MasterTableView AllowMultiColumnSorting="true" DataKeyNames="EdiClmBatID, SubmittedDate, Status, BatchDate">
                                                        <NoRecordsTemplate>
                                                            <center>
                                                                No records to display.
                                                            </center>
                                                        </NoRecordsTemplate>
                                                        <Columns>
                                                            <telerik:GridClientSelectColumn>
                                                                <HeaderStyle Width="40px" HorizontalAlign="Center" />
                                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="40px" />
                                                            </telerik:GridClientSelectColumn>
                                                            <telerik:GridBoundColumn DataField="EdiClmBatID" FilterControlAltText="Filter column column"
                                                                HeaderText="EdiClmBatID" UniqueName="EdiClmBatID" SortExpression="EdiClmBatID">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="0px" />
                                                                <ItemStyle VerticalAlign="Top" Width="0px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="BatchDate" FilterControlAltText="Filter column column"
                                                                AutoPostBackOnFilter="true" HeaderText="Batch Date" UniqueName="BatchDate" CurrentFilterFunction="EqualTo"
                                                                SortExpression="BatchDate" DataFormatString="{0:MM-dd-yyyy}">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="Status" FilterControlAltText="Filter column column"
                                                                AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Status"
                                                                SortExpression="Status" UniqueName="Status" FilterControlWidth="60px">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" />
                                                                <ItemStyle VerticalAlign="Top" Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                            <telerik:GridBoundColumn DataField="SubmittedDate" FilterControlAltText="Filter column column"
                                                                AutoPostBackOnFilter="true" HeaderText="Printed Date" UniqueName="SubmittedDate"
                                                                CurrentFilterFunction="EqualTo" SortExpression="SubmittedDate" DataFormatString="{0:MM-dd-yyyy}">
                                                                <HeaderStyle Font-Bold="True" HorizontalAlign="Center" Width="150px" Wrap="false" />
                                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="150px" />
                                                            </telerik:GridBoundColumn>
                                                        </Columns>
                                                    </MasterTableView>
                                                </telerik:RadGrid>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfClmBatID" runat="server" />
                                    <asp:HiddenField ID="hfBatchDateValue" runat="server" />
                                    <asp:HiddenField ID="hfStatusValue" runat="server" />
                                    <asp:HiddenField ID="hfPrintedDateValue" runat="server" />
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hffilename" runat="server" />
                                    <asp:HiddenField ID="hfdesname" runat="server" />
                                    <asp:HiddenField ID="hffileextension" runat="server" />
                                    <asp:HiddenField ID="HiddenField1" runat="server" />
                                    <asp:HiddenField ID="hfLBatchID" runat="server" />                                    
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                    <telerik:RadButton ID="RadButton1" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </ContentTemplate>
                </telerik:RadWindow>
                <asp:Button ID="btnClick" runat="server" Style="display: none" />
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                </telerik:RadButton>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
