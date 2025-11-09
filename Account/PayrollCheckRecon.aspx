<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollCheckRecon.aspx.vb"
    Inherits="Account_PayrollCheckRecon" %>

<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmPayChkRecon" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayChkRecon" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayChkRecon" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayChkRecon" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayChkRecon">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayChkRecon" LoadingPanelID="ralpPayChkRecon" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPartySearch" runat="server">
            <script type="text/javascript">
                var restrictRadWindowOpen = "N";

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

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function rcbReconType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function validateRadUpload(source, e) {
                    e.IsValid = false;
                    var ruDownload = source.id.split("cvDownload")[0] + "ruDownload";
                    var upload = $find(ruDownload);
                    e.IsValid = upload.getUploadedFiles().length != 0;
                }

                function rgChkReconciliation_OnGridCreated(sender, args) {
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
                    if (browserWinHeight - decideHeight > dataHeight)
                        scrollArea.style.height = dataHeight + 17 + "px";
                    else
                        scrollArea.style.height = browserWinHeight - decideHeight + "px";
                }

                function rbPdf_OnClientClicking(sender, args) {
                    if (args.get_domEvent().keyCode == 13)
                        restrictRadWindowOpen = "Y";

                    var p_excel_flag;
                    var reportFormat;
                    var reportName;
                    if (sender.get_id().toString().indexOf("rbPdf") != -1) {
                        p_excel_flag = "N";
                        reportFormat = "PDF";
                        reportName = "pay_check_reconciliation";
                    }
                    else {
                        if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                            alert("Bank account must be selected before continuing");
                            return false;
                        }
                        if (Page_ClientValidate("vgPrint") == false) {
                            return false;
                        }
                        p_excel_flag = "Y";
                        reportFormat = "DELIMITEDDATA_ONLY";
                        reportName = "pay_check_recon_xls";
                    }

                    $find("<%= ralpPayChkRecon.ClientID %>").show("<%= tblPayChkRecon.ClientID %>");
                    var p_bnk_acc_id = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    var p_start_date;
                    if ($find("<%= rdpDateFrom.ClientID %>").get_selectedDate() == null)
                        p_start_date = "";
                    else
                        p_start_date = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_end_date;
                    if ($find("<%= rdpDateTo.ClientID %>").get_selectedDate() == null)
                        p_end_date = "";
                    else
                        p_end_date = $find("<%= rdpDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_recon_type = $find("<%= rcbReconType.ClientID %>").get_value();
                    var p_as_of_flag;
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").checked)
                        p_as_of_flag = "Y";
                    else
                        p_as_of_flag = "N";

                    var param = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_START_DATE=" + p_start_date + "+P_END_DATE=" + p_end_date + "+P_RECONCILE_TYPE=" + p_recon_type + "+P_EXCEL_FLAG=" + p_excel_flag + "+P_AS_OF_FLAG=" + p_as_of_flag + "+DELIMITED_HDR=YES";
                    wsBackStage.GetReportFileName(reportName, reportFormat, param, GetReportFileNameSuccess, GetReportFileNameFailure);
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[0]);
                    }
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpPayChkRecon.ClientID %>").hide("<%= tblPayChkRecon.ClientID %>");
                    alert(result.get_message());
                }

                function rbClearCheck_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Bank account must be selected before continuing");
                        args.set_cancel(true);
                    }
                    if (args.get_domEvent().keyCode == 13)
                        restrictRadWindowOpen = "Y";
                }

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                        var bnk_acc_id = sender.get_value();
                        var desc = args.get_item().get_attributes().getAttribute("Description");
                        var bnk_acc_num = args.get_item().get_attributes().getAttribute("AccNum");
                        $find("<%= rtbDesc.ClientID %>").set_value(desc);
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;

                        if (hfBnkAccId != "" && hfBnkAccId != bnk_acc_id) {
                            $find("<%= rdpStatementDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                            $find("<%= rdpQryCheckDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbQryStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbQryEndChkNo.ClientID %>").set_value("");

                            $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "ibRefreshButton").click();
                        }
                    }
                }

                function rcbBankAcc_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value;

                        if (hfBnkAccId != "") {
                            $find("<%= rtbDesc.ClientID %>").set_value("");
                            document.getElementById("<%= hfBnkAccId.ClientID %>").value = "";

                            $find("<%= rdpStatementDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                            $find("<%= rdpQryCheckDate.ClientID %>").set_selectedDate(null);
                            $find("<%= rntbQryStrtChkNo.ClientID %>").set_value("");
                            $find("<%= rntbQryEndChkNo.ClientID %>").set_value("");

                            $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "ibRefreshButton").click();
                        }
                    }
                }

                // To restrict using enter key
                function rdpDateFrom_OnKeyPress(sender, args) {
                    if (args.get_domEvent() != null) {
                        // when the keybord event is Enter key event             
                        if (args._keyCode == 13) {
                            args.set_cancel(true);
                        }
                    }
                }

                function cbAsOf_onkeydown(sender, args) {
                    return false;
                }

                function ibSearchBnkAcc_OnClientClick(sender) {
                    if (restrictRadWindowOpen == "N")
                        ucSearchBank("ba.reconciliation_flag='Y'");
                    else
                        restrictRadWindowOpen = "N";
                    return false;
                }

                function ucFindBnkAcctsReturn(bnk_acc_id, bnk_acc_code, desc) {
                    var hfBnkAccId = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;
                    $find("<%= rtbDesc.ClientID %>").set_value(desc);
                    var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>_rcbBankAcc");
                    rcbBankAcc.set_text(bnk_acc_code);

                    if (hfBnkAccId != "" && hfBnkAccId != bnk_acc_id) {
                        $find("<%= rdpStatementDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rntbStrtChkNo.ClientID %>").set_value("");
                        $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                        $find("<%= rdpQryCheckDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rntbQryStrtChkNo.ClientID %>").set_value("");
                        $find("<%= rntbQryEndChkNo.ClientID %>").set_value("");

                        $telerik.findElement($find("<%= rgPayChkRegister.ClientID %>").get_element(), "ibRefreshButton").click();
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayChkRecon" runat="server" width="100%" style="table-layout: fixed;">
            <tr valign="top">
                <td style="width: 20px;">
                    <asp:ImageButton ID="ibSearchBnkAcc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                        ToolTip="Search Bank" Width="18px" Height="18px" OnClientClick="return ibSearchBnkAcc_OnClientClick(this);" />
                    <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                </td>
                <td valign="middle" style="width: 115px">
                    <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Code"></asp:Label>
                </td>
                <td style="width: 140px">
                    <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                </td>
                <td style="width: 215px" colspan="2">
                    <telerik:RadTextBox ID="rtbDesc" runat="server" Width="212px" Enabled="false">
                    </telerik:RadTextBox>
                </td>
                <td colspan="2" style="width: 230px;">
                    <telerik:RadAsyncUpload ID="ruDownload" runat="server" MaxFileInputsCount="1" Height="15px"
                        Style="vertical-align: middle;">
                    </telerik:RadAsyncUpload>
                </td>
                <td style="width: 80px;">
                    <telerik:RadButton ID="rbImport" Text="Import" runat="server" TabIndex="3" AutoPostBack="true"
                        Width="70px" OnClientClicking="rbClearCheck_OnClientClicking" ValidationGroup="vgDownload">
                    </telerik:RadButton>
                </td>
                <td style="width: 75px;">
                </td>
                <td colspan="2">
                </td>
            </tr>
            <tr valign="top">
                <td colspan="5">
                </td>
                <td colspan="2">
                    <asp:CustomValidator ID="cvDownload" runat="server" ClientValidationFunction="validateRadUpload"
                        ErrorMessage="Please select a file" ValidationGroup="vgDownload" Style="font-size: small"
                        Display="Dynamic" ValidateEmptyText="true" ForeColor="Red">
                    </asp:CustomValidator>
                </td>
                <td colspan="4">
                </td>
            </tr>
            <tr valign="top">
                <td>
                </td>
                <td valign="middle">
                    <asp:Label ID="lblReconType" runat="server" Text="Reconciliation Type"></asp:Label>
                </td>
                <td>
                    <telerik:RadComboBox ID="rcbReconType" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                        ValidationGroup="vgReconReport" HighlightTemplatedItems="true" Filter="StartsWith"
                        TabIndex="4" OnClientKeyPressing="rcbReconType_OnClientKeyPressing" Width="130px">
                        <Items>
                            <telerik:RadComboBoxItem runat="server" Text="CLEARED" Value="CLEARED" />
                            <telerik:RadComboBoxItem runat="server" Text="OUTSTANDING" Value="OUTSTANDING" />
                            <telerik:RadComboBoxItem runat="server" Text="VOID" Value="VOID" />
                            <telerik:RadComboBoxItem runat="server" Text="ALL TYPES" Value="ALLTYPES" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
                <td valign="middle">
                    <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px">
                        <DateInput ID="diDateFrom" runat="server" TabIndex="5" DateFormat="MM-dd-yyyy">
                            <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td valign="middle">
                    <asp:Label ID="lblDateTo" runat="server" Text="To"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpDateTo" runat="server" Width="100px">
                        <DateInput ID="diDateTo" runat="server" TabIndex="6" DateFormat="MM-dd-yyyy">
                            <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td align="center" style="width: 10px;">
                    <asp:CheckBox ID="cbAsOf" runat="server" TabIndex="7" Text="As Of?" onkeydown="cbAsOf_onkeydown(this,event);" />
                </td>
                <td style="width: 80px;">
                    <telerik:RadButton ID="rbPdf" Text="PDF" TabIndex="8" runat="server" Width="70px"
                        OnClientClicking="rbPdf_OnClientClicking" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
                <td colspan="2">
                    <telerik:RadButton ID="rbExcel" Text="Excel" TabIndex="9" runat="server" Width="70px"
                        OnClientClicking="rbPdf_OnClientClicking" ValidationGroup="vgPrint" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="4">
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvDateFrom" runat="server" ControlToValidate="rdpDateFrom"
                        Display="Dynamic" ValidationGroup="vgPrint" ForeColor="Red" ErrorMessage="Please enter From Date"></asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" ControlToValidate="rdpDateTo"
                        Display="Dynamic" ValidationGroup="vgPrint" ForeColor="Red" ErrorMessage="Please enter To Date"></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvDateTo" runat="server" ControlToValidate="rdpDateTo"
                        Type="Date" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgPrint"
                        ControlToCompare="rdpDateFrom" ErrorMessage="To Date should be greater than or equal to From Date"></asp:CompareValidator>
                </td>
                <td colspan="4">
                </td>
            </tr>
            <tr valign="top">
                <td>
                </td>
                <td valign="middle">
                    <asp:Label ID="lblQryCheckDate" runat="server" Text="Check Date"></asp:Label>
                </td>
                <td>
                    <telerik:RadDatePicker ID="rdpQryCheckDate" runat="server" Width="100px">
                        <DateInput ID="diReconDate" runat="server" TabIndex="10" DateFormat="MM-dd-yyyy">
                            <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td valign="middle">
                    <asp:Label ID="lblQryStartChkNo" runat="server" Text="Starting Check No."></asp:Label>
                </td>
                <td>
                    <telerik:RadNumericTextBox ID="rntbQryStrtChkNo" runat="server" Width="100px" MinValue="0"
                        TabIndex="11" MaxLength="20">
                        <NumberFormat GroupSeparator="" DecimalDigits="0" />
                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                    </telerik:RadNumericTextBox>
                </td>
                <td valign="middle" style="width: 100px;">
                    <asp:Label ID="lblQryEndChkNo" runat="server" Text="Ending Check No."></asp:Label>
                </td>
                <td>
                    <telerik:RadNumericTextBox ID="rntbQryEndChkNo" runat="server" Width="100px" MinValue="0"
                        TabIndex="12" MaxLength="20">
                        <NumberFormat GroupSeparator="" DecimalDigits="0" />
                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                    </telerik:RadNumericTextBox>
                </td>
                <td colspan="4">
                    <telerik:RadButton ID="rbGetChecks" Text="Get Checks" runat="server" Width="70px"
                        ValidationGroup="vgGetChecks" TabIndex="13" OnClientClicking="rbClearCheck_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td colspan="2">
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvQryCheckDate" runat="server" ControlToValidate="rdpQryCheckDate"
                        Display="Dynamic" ValidationGroup="vgGetChecks" ForeColor="Red" ErrorMessage="Please enter Check Date"></asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvQryStrtChkNo" runat="server" ControlToValidate="rntbQryStrtChkNo"
                        Display="Dynamic" ValidationGroup="vgGetChecks" ForeColor="Red" ErrorMessage="Please enter Start Check No."></asp:RequiredFieldValidator>
                </td>
                <td>
                </td>
                <td>
                    <asp:RequiredFieldValidator ID="rfvQryEndChkNo" runat="server" ControlToValidate="rntbQryEndChkNo"
                        Display="Dynamic" ValidationGroup="vgGetChecks" ForeColor="Red" ErrorMessage="Please enter End Check No."></asp:RequiredFieldValidator>
                    <asp:CompareValidator ID="cvQryEndChkNo" runat="server" ControlToValidate="rntbQryEndChkNo"
                        Type="Double" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgGetChecks"
                        ControlToCompare="rntbQryStrtChkNo" ErrorMessage="Check End number must be greater than <br>or equal to Start check number"></asp:CompareValidator>
                </td>
                <td colspan="4">
                </td>
            </tr>
            <tr valign="top">
                <td colspan="11">
                    <telerik:RadGrid ID="rgPayChkRegister" runat="server" GroupPanelPosition="Top" AllowSorting="true"
                        AutoGenerateColumns="false" DataSourceID="sdsPayChkRegister" AllowFilteringByColumn="false"
                        Width="950px" AllowPaging="true" PageSize="10" ResolvedRenderMode="Classic">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgChkReconciliation_OnGridCreated" />
                        </ClientSettings>
                        <MasterTableView DataKeyNames="pay_chk_reg_id" ClientDataKeyNames="pay_chk_reg_id"
                            TableLayout="Fixed" AllowMultiColumnSorting="true" DataSourceID="sdsPayChkRegister"
                            CommandItemDisplay="Top">
                            <NoRecordsTemplate>
                                No records to display.
                            </NoRecordsTemplate>
                            <CommandItemTemplate>
                                <table width="100%">
                                    <tr>
                                        <td>
                                        </td>
                                        <td style="width: 70px" align="right">
                                            <asp:LinkButton ID="lbClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 65px" align="right">
                                            <asp:LinkButton ID="lnkShowHideFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"></asp:LinkButton>
                                        </td>
                                        <td style="width: 20px" align="right">
                                            <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png" />
                                        </td>
                                    </tr>
                                </table>
                            </CommandItemTemplate>
                            <Columns>
                                <telerik:GridBoundColumn DataField="CHECK_DATE" FilterControlAltText="Filter CHECK_DATE column"
                                    DataFormatString="{0:MM-dd-yyyy}" HeaderText="Check Date" SortExpression="CHECK_DATE"
                                    UniqueName="CHECK_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHECK_NUMBER" FilterControlAltText="Filter CHECK_NUMBER column"
                                    HeaderText="Check Number" SortExpression="CHECK_NUMBER" UniqueName="CHECK_NUMBER"
                                    FilterControlWidth="90px" AutoPostBackOnFilter="true">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="130px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="CHECK_AMOUNT" FilterControlAltText="Filter CHECK_AMOUNT column"
                                    DataFormatString="{0:N}" AutoPostBackOnFilter="true" HeaderText="Check Amount"
                                    ReadOnly="True" SortExpression="CHECK_AMOUNT" FilterControlWidth="80px" UniqueName="CHECK_AMOUNT">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="RECONCILIATION_DATE" FilterControlAltText="Filter RECONCILIATION_DATE column"
                                    DataFormatString="{0:MM-dd-yyyy}" HeaderText="Cleared Date" SortExpression="RECONCILIATION_DATE"
                                    UniqueName="RECONCILIATION_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="300px" HeaderText="Recipient Name"
                                    SortExpression="NAME" UniqueName="NAME">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="SSN" FilterControlAltText="Filter SSN column"
                                    AutoPostBackOnFilter="true" FilterControlWidth="70px" HeaderText="Recipient SSN"
                                    SortExpression="SSN" UniqueName="SSN">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsPayChkRegister" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand=" SELECT
                                               pcr.pay_chk_reg_id
	                                         , pcr.check_date
	                                         , pcr.check_number
	                                         , NVL(pcr.check_amount, 0)  check_amount
	                                         , pcr.reconciliation_date
	                                         , NVL2(pcr.pay_chk_txn_id,(SELECT
                                                                            pd.last_name || ', ' || pd.first_name
                                                                        FROM
                                                                            payroll_check_txns pct
                                                                            ,payroll_details pd
                                                                        WHERE
                                                                            pct.pay_chk_txn_id = pcr.pay_chk_txn_id
                                                                            AND pd.pay_det_id = pct.pay_det_id)
                                                                      ,NVL2(pcr.pay_gar_txn_id,
                                                                                (SELECT
                                                                                    pgt.payee_full_name
                                                                                 FROM
                                                                                    payroll_garnish_txns pgt
                                                                                 WHERE
                                                                                    pgt.pay_gar_txn_id = pcr.pay_gar_txn_id)
                                                                                    ,NULL)
                                                                            ) name
                                             , NVL2(pcr.pay_chk_txn_id,(SELECT
                                                                            pd.fid_ssn
                                                                        FROM
                                                                            payroll_check_txns pct
                                                                            ,payroll_details pd
                                                                        WHERE
                                                                            pct.pay_chk_txn_id = pcr.pay_chk_txn_id
                                                                            AND pd.pay_det_id = pct.pay_det_id)
                                                                            ,NULL
                                                    ) ssn
                                         FROM
	                                         payroll_check_register pcr 
                                        "></asp:SqlDataSource>
                    <asp:HiddenField ID="hfBnkAccId" runat="server" Value="" />
                </td>
            </tr>
            <tr valign="top">
                <td>
                </td>
                <td colspan="10">
                    <table>
                        <tr>
                            <td style="width: 90px">
                                <asp:Label ID="lblStmtDate" runat="server" Text="Statement Date"></asp:Label>
                            </td>
                            <td style="width: 103px">
                                <telerik:RadDatePicker ID="rdpStatementDate" runat="server" Width="100px">
                                    <DateInput ID="diStatementDate" runat="server" TabIndex="14" DateFormat="MM-dd-yyyy">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td style="width: 108px">
                                <asp:Label ID="lblStrtChkNo" runat="server" Text="Starting Check No."></asp:Label>
                            </td>
                            <td style="width: 110px">
                                <telerik:RadNumericTextBox ID="rntbStrtChkNo" runat="server" Width="100px" MinValue="0"
                                    TabIndex="15" MaxLength="20">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td style="width: 100px">
                                <asp:Label ID="lblEndChkNo" runat="server" Text="Ending Check No."></asp:Label>
                            </td>
                            <td style="width: 115px">
                                <telerik:RadNumericTextBox ID="rntbEndChkNo" runat="server" Width="100px" MinValue="0"
                                    TabIndex="16" MaxLength="20">
                                    <NumberFormat GroupSeparator="" DecimalDigits="0" />
                                    <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td colspan="4">
                                <telerik:RadButton ID="rbClearCheck" Text="Clear Check" runat="server" Width="90px"
                                    ValidationGroup="vgClearCheck" OnClientClicking="rbClearCheck_OnClientClicking"
                                    TabIndex="17">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbUnClearCheck" Text="Unclear Check" runat="server" Width="90px"
                                    ValidationGroup="vgClearCheck" OnClientClicking="rbClearCheck_OnClientClicking"
                                    TabIndex="18">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvStatementDate" runat="server" ControlToValidate="rdpStatementDate"
                                    Display="Dynamic" ValidationGroup="vgClearCheck" ForeColor="Red" ErrorMessage="Please enter Statement Date"></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvStrtChkNo" runat="server" ControlToValidate="rntbStrtChkNo"
                                    Display="Dynamic" ValidationGroup="vgClearCheck" ForeColor="Red" ErrorMessage="Please enter Start Check No."></asp:RequiredFieldValidator>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvEndChkNo" runat="server" ControlToValidate="rntbEndChkNo"
                                    Display="Dynamic" ValidationGroup="vgClearCheck" ForeColor="Red" ErrorMessage="Please enter End Check No."></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvEndChkNo" runat="server" ControlToValidate="rntbEndChkNo"
                                    Type="Double" ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgClearCheck"
                                    ControlToCompare="rntbStrtChkNo" ErrorMessage="Check End number must be greater than <br>or equal to Start check number"></asp:CompareValidator>
                            </td>
                            <td colspan="4">
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr align="center">
                <td colspan="10">
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
