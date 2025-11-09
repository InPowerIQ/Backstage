<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreditCardRecon.aspx.vb"
    Inherits="Account_CreditCardRecon" %>

<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="fmCreditCardRecon" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCreditCardRecon" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCreditCardRecon" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayChkRecon" runat="server">
            <ClientEvents OnRequestStart="OnRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCreditCardRecon">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCreditCardRecon" LoadingPanelID="ralpCreditCardRecon" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCreditCardRecon" runat="server">
            <script type="text/javascript">
                var reportButton = "";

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

                function OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0) {
                        args.set_enableAjax(false);
                    }
                }

                function rcbBankAcc_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        if (confirm("There are Unsaved Changes. Are you sure you want to continue?") == false)
                            args.set_cancel(true);
                    }
                }

                function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                    if (args.get_item() != null) {
                        var bnk_acc_id = sender.get_value();
                        var desc = args.get_item().get_attributes().getAttribute("Description");
                        var bnk_acc_num = args.get_item().get_attributes().getAttribute("AccNum");
                        $find("<%= rtbDesc.ClientID %>").set_value(desc);
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;
                    }
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().dataBind();
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                }

                function rcbReconType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rdpDateFrom_OnKeyPress(sender, args) {
                    if (args.get_domEvent() != null) {
                        // when the keybord event is Enter key event             
                        if (args._keyCode == 13) {
                            args.set_cancel(true);
                        }
                    }
                }

                function rbScreen_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "0") {
                        alert("Please select a Bank Account");
                        args.set_cancel(true);
                    }
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        if (confirm("There are Unsaved Changes. Are you sure you want to continue?") == false)
                            args.set_cancel(true);
                    }
                }

                function rbPdf_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "0") {
                        alert("Please select a Bank Account");
                        return false;
                    }
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        if (confirm("There are Unsaved Changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    if (Page_ClientValidate("vgPrint") == false) {
                        return false;
                    }
                    $find("<%= ralpCreditCardRecon.ClientID %>").show("<%= tblCreditCardRecon.ClientID %>");
                    var p_bnk_acc_id = document.getElementById("<%= hfBnkAccId.ClientID %>").value;
                    var p_start_date = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_end_date = $find("<%= rdpDateTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    var p_recon_type = $find("<%= rcbReconType.ClientID %>").get_value();
                    var p_excel_flag;
                    var reportFormat;
                    if (sender.get_id().toString().indexOf("rbPdf") != -1) {
                        p_excel_flag = "N";
                        reportFormat = "PDF";
                    }
                    else {
                        p_excel_flag = "Y";
                        reportFormat = "DELIMITEDDATA";
                    }
                    var param = "+P_BNK_ACC_ID=" + p_bnk_acc_id + "+P_START_DATE=" + p_start_date + "+P_END_DATE=" + p_end_date + "+P_RECONCILE_TYPE=" + p_recon_type + "+P_EXCEL_FLAG=" + p_excel_flag;
                    wsBackStage.GetReportFileName("credit_card_reconciliation", reportFormat, param, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpCreditCardRecon.ClientID %>").hide("<%= tblCreditCardRecon.ClientID %>");
                    alert(result.get_message());
                }

                function rgChkRegister_OnGridCreated(sender, args) {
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

                function rgChkRegister_OnCommand(sender, args) {
                    if (sender.get_batchEditingManager().hasChanges(sender.get_masterTableView()) == true && (args.get_commandName() != "BatchEdit" && args.get_commandName() != "RebindGrid")) {
                        if (confirm("There are Unsaved Changes. Are you sure you want to continue?") == false)
                            args.set_cancel(true);
                    }
                }

                function ibSaveChanges_OnClientClick(sender) {
                    var grid = $find("<%= rgChkRegister.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView()) == true) {
                        grid.get_batchEditingManager().saveChanges(grid.get_masterTableView());
                    }
                    else {
                        alert("No changes to save");
                    }
                    return false;
                }

                function ibCancelChanges_OnClientClick(sender) {
                    var grid = $find("<%= rgChkRegister.ClientID %>");
                    if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                        var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                        if (res == false)
                            return false;
                    }
                    grid.get_batchEditingManager().cancelChanges(grid.get_masterTableView());
                    return false;
                }

                function lbRecClearFilter_OnClientClick(sender) {
                    var grid = $find("<%= rgChkRegister.ClientID %>");
                    if (grid.get_batchEditingManager() != null) {
                        if (grid.get_batchEditingManager().hasChanges(grid.get_masterTableView())) {
                            var res = confirm("There are Unsaved Changes. Are you sure you want to continue?");
                            if (res == false)
                                return false;
                        }
                    }
                }

                function ibSearchBnkAcc_OnClientClick(sender) {
                    if ($find("<%= rgChkRegister.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgChkRegister.ClientID %>").get_masterTableView()) == true) {
                        if (confirm("There are Unsaved Changes. Are you sure you want to continue?") == false)
                            return false;
                    }
                    ucSearchBank("ba.reconciliation_flag='Y' AND ba.account_type='CREDITCARD'");
                    return false;
                }

                function ucFindBnkAcctsReturn(bnk_acc_id, bnk_acc_code, desc) {
                    document.getElementById("<%= hfBnkAccId.ClientID %>").value = bnk_acc_id;
                    $find("<%= rtbDesc.ClientID %>").set_value(desc);
                    var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>_rcbBankAcc");
                    rcbBankAcc.set_text(bnk_acc_code);
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    $find("<%= rgChkRegister.ClientID %>").get_masterTableView().dataBind();
                    rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                }

                function rcbBankAcc_OnClientBlur(sender, args) {
                    if (sender.get_text() == "") {
                        $find("<%= rtbDesc.ClientID %>").set_value("");
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = "0";
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().set_dataSource(new Array());
                        $find("<%= rgChkRegister.ClientID %>").get_masterTableView().dataBind();
                        rgChkRegister_OnGridCreated($find("<%= rgChkRegister.ClientID %>"), '');
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charCode || evt.keyCode;
                            if (keyCode === 8 || keyCode === 13) {
                                if (evt.preventDefault) {
                                    evt.preventDefault();
                                } else {
                                    evt.returnValue = false;
                                }
                            }
                        }
                    }
                }
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCreditCardRecon" runat="server" width="100%">
            <tr>
                <td>
                    <table id="tblControls" runat="server" style="table-layout: fixed; white-space: nowrap;">
                        <tr>
                            <td style="width: 20px;">
                                <asp:ImageButton ID="ibSearchBnkAcc" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                    ToolTip="Search Bank" Width="18px" Height="18px" OnClientClick="return ibSearchBnkAcc_OnClientClick(this);" />
                                <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                            </td>
                            <td style="width: 115px">
                                <asp:Label ID="lblBnkAcc" runat="server" Text="Bank Code"></asp:Label>
                            </td>
                            <td style="width: 140px">
                                <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                                <asp:HiddenField ID="hfBnkAccId" runat="server" Value="0" />
                            </td>
                            <td colspan="7" style="width: 215px;">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" Width="300px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                                <asp:Label ID="lblDesc" runat="server" SkinID="NoBold"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td>
                                <asp:Label ID="lblReconType" runat="server" Text="Reconciliation Type"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbReconType" runat="server" MarkFirstMatch="true" EmptyMessage="Select"
                                    ValidationGroup="vgReconReport" HighlightTemplatedItems="true" Filter="StartsWith"
                                    TabIndex="3" OnClientKeyPressing="rcbReconType_OnClientKeyPressing" Width="130px">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CLEARED" Value="CLEARED" />
                                        <telerik:RadComboBoxItem runat="server" Text="OUTSTANDING" Value="OUTSTANDING" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="VOID" Value="VOID" />
                                        <telerik:RadComboBoxItem runat="server" Text="ALL TYPES" Value="ALLTYPES" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblReconMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 60px;">
                                <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                            </td>
                            <td style="width: 100px;">
                                <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px">
                                    <DateInput ID="diDateFrom" DateFormat="MM-dd-yyyy" runat="server" TabIndex="4">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateFromMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 20px;">
                                <asp:Label ID="lblDateTo" runat="server" Text="To"></asp:Label>
                            </td>
                            <td style="width: 110px;">
                                <telerik:RadDatePicker ID="rdpDateTo" runat="server" Width="100px">
                                    <DateInput DateFormat="MM-dd-yyyy" ID="diDateTo" runat="server" TabIndex="5">
                                        <ClientEvents OnKeyPress="rdpDateFrom_OnKeyPress" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblDateToMand" runat="server" Text="*" ForeColor="Red"></asp:Label>
                            </td>
                            <td style="width: 75px;">
                                <telerik:RadButton ID="rbScreen" Text="Screen" TabIndex="6" runat="server" Width="70px"
                                    ValidationGroup="vgPrint" OnClientClicking="rbScreen_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td style="width: 75px;">
                                <telerik:RadButton ID="rbPdf" Text="PDF" TabIndex="7" runat="server" Width="70px"
                                    ValidationGroup="vgPrint" OnClientClicking="rbPdf_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td colspan="2">
                                <telerik:RadButton ID="rbExcel" Text="Excel" TabIndex="8" runat="server" Width="70px"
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
                                    ControlToCompare="rdpDateFrom" ErrorMessage="To Date should be greater<br> than or equal to From Date"></asp:CompareValidator>
                            </td>
                            <td colspan="4">
                            </td>
                        </tr>
                    </table>
                    <table id="tblChkReg" runat="server" width="100%" style="table-layout: fixed;">
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgChkRegister" runat="server" GroupPanelPosition="Top" AllowSorting="true"
                                    AutoGenerateColumns="false" AllowFilteringByColumn="false" AllowAutomaticUpdates="true"
                                    Width="100%" AllowPaging="true" PageSize="25" ResolvedRenderMode="Classic">
                                    <GroupingSettings CaseSensitive="false" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgChkRegister_OnGridCreated" OnCommand="rgChkRegister_OnCommand" />
                                        <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="4" />
                                        <ClientEvents />
                                    </ClientSettings>
                                    <MasterTableView DataKeyNames="chk_reg_id" ClientDataKeyNames="chk_reg_id" EditMode="Batch"
                                        AllowAutomaticUpdates="true" Width="100%" CommandItemDisplay="Top" AllowMultiColumnSorting="true">
                                        <BatchEditingSettings EditType="Row" />
                                        <CommandItemTemplate>
                                            <table id="tblCmdItemTemp" width="100%" runat="server">
                                                <tr>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibSaveChanges" runat="server" ImageUrl="~\Picture\Save.gif"
                                                            OnClientClick="return ibSaveChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="width: 75px">
                                                        <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save Changes" OnClientClick="return ibSaveChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px">
                                                        <asp:ImageButton ID="ibCancelChanges" runat="server" ImageUrl="~\Picture\Cancel.gif"
                                                            OnClientClick="return ibCancelChanges_OnClientClick(this)" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lbCancelChanges" runat="server" Text="Cancel Changes" OnClientClick="return ibCancelChanges_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 70px" align="right">
                                                        <asp:LinkButton ID="lbRecClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                            OnClientClick="return lbRecClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 63px" align="right">
                                                        <asp:LinkButton ID="lbRecFilter" runat="server" Text="Show Filter" CommandName="ShowFilter"
                                                            OnClientClick="return lbRecClearFilter_OnClientClick(this)"></asp:LinkButton>
                                                    </td>
                                                    <td style="width: 20px" align="right">
                                                        <asp:ImageButton ID="ibRefreshButton" runat="server" ToolTip="Refresh" ImageUrl="~\Picture\Refresh.png"
                                                            OnClientClick="return lbRecClearFilter_OnClientClick(this)" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridBoundColumn DataField="CHK_DATE" FilterControlAltText="Filter CHK_DATE column"
                                                DataFormatString="{0:MM-dd-yyyy}" HeaderText="Check Date" SortExpression="CHK_DATE"
                                                ReadOnly="true" UniqueName="CHK_DATE" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="CHECK_AMOUNT" FilterControlAltText="Filter CHECK_AMOUNT column"
                                                DataFormatString="{0:N}" AutoPostBackOnFilter="true" HeaderText="Check Amount"
                                                ReadOnly="True" SortExpression="CHECK_AMOUNT" FilterControlWidth="80px" UniqueName="CHECK_AMOUNT">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="MEMO" FilterControlAltText="Filter MEMO column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="260px" HeaderText="Comments"
                                                ReadOnly="true" SortExpression="MEMO" UniqueName="MEMO">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="RECONCILIATION_DATE" FilterControlAltText="Filter RECONCILIATION_DATE column"
                                                HeaderText="Cleared Date" SortExpression="RECONCILIATION_DATE" UniqueName="RECONCILIATION_DATE"
                                                DataType="System.DateTime" AutoPostBackOnFilter="true" FilterControlWidth="70px">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpClearedDate" runat="server" Width="100px">
                                                        <DateInput DateFormat="MM-dd-yyyy" runat="server">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblClearedDate" runat="server" SkinID="NoBold" Text='<%# Eval("RECONCILIATION_DATE","{0:MM-dd-yyyy}") %>'></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn DataField="FID_SSN" FilterControlAltText="Filter FID_SSN column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="70px" HeaderText="TIN/SSN" SortExpression="FID_SSN"
                                                UniqueName="FID_SSN" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="110px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="NAME" FilterControlAltText="Filter NAME column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="260px" HeaderText="Name" SortExpression="NAME"
                                                UniqueName="NAME" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn DataField="FIRST_NAME" FilterControlAltText="Filter FIRST_NAME column"
                                                AutoPostBackOnFilter="true" FilterControlWidth="160px" HeaderText="First Name"
                                                SortExpression="FIRST_NAME" UniqueName="FIRST_NAME" ReadOnly="true">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr align="center">
                <td>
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
