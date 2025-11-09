<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckReconciliation.aspx.vb"
    Inherits="MailRoom_CheckReconciliation" %>

<%@ Register Src="~/Tools/ucFindBnkAccnts.ascx" TagName="ucFindBnkAccnts" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmChkRecon" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmChkReconciliation" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpChkRecon" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramChkRecon" runat="server" ClientEvents-OnRequestStart="OnRequestStart">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblChkReconciliation">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblChkReconciliation" LoadingPanelID="ralpChkRecon" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbChkRecon" runat="server">
            <script language="javascript" type="text/javascript">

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


                function rgChkReconciliation_OnGridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (250 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = (250 * 0.67) + "px";
                    }
                }


                function imgbtnFind_OnClientClick(sender) {
                    var WhereStr = "reconciliation_flag='Y'";
                    ucSearchBank(WhereStr);
                    return false;
                }

                function RadButton_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Please choose a bank");
                        args.set_cancel(true);
                    }
                }

                // Added by  M.Ushanandhini on 11-10-2016 To Generate the Report --- Begin

                function rbFormat_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Please choose a bank");
                        args.set_cancel(true);
                    }
                    if (($find("<%=rdpToDate.ClientID%>").get_selectedDate()) < ($find("<%=rdpFromDate.ClientID%>").get_selectedDate())) {
                        alert("To date should be greater than From date")
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                            $find("<%= ralpChkRecon.ClientID %>").show("<%= tblChkReconciliation.ClientID %>");
                            var inRateFlag = document.getElementById("<%=cbAsOF.ClientID %>").checked == true ? "Y" : "N";
                            var paramlist = "+P_BNK_ACC_ID=" + document.getElementById("<%= hfBnkAccId.ClientID %>").value +
                                "+P_START_DATE=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_END_DATE=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_RECONCILE_TYPE=" + $find("<%= rcbReconciliation.ClientID%>").get_value();

                            if (sender.get_id() == "rbPDFFormat") {
                                paramlist = paramlist + "+P_EXCEL_FLAG=N";
                                format = "PDF";
                            }
                            else if (sender.get_id() == "rbExcelFormat") {
                                paramlist = paramlist + "+P_EXCEL_FLAG=Y";
                                format = "xlsx";
                            }

                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunCheckReconciliationReport(paramlist, format, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            if (sender.get_id() == "rbPDFFormat") {
                                                paramlist = paramlist + "+P_AS_OF_FLAG= " + inRateFlag;
                                                wsBackStage.GetReportFileName("check_reconciliation", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                            else if (sender.get_id() == "rbExcelFormat") {
                                                paramlist = paramlist + "+P_AS_OF_FLAG= " + inRateFlag;
                                                wsBackStage.GetReportFileName("check_recon_excel", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    if (sender.get_id() == "rbPDFFormat") {
                                        paramlist = paramlist + "+P_AS_OF_FLAG= " + inRateFlag;
                                        wsBackStage.GetReportFileName("check_reconciliation", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                    else if (sender.get_id() == "rbExcelFormat") {
                                        paramlist = paramlist + "+P_AS_OF_FLAG= " + inRateFlag;
                                        wsBackStage.GetReportFileName("check_recon_excel", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                }
                                else {
                                    PageMethods.RunCheckReconciliationReport(paramlist, format, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpChkRecon.ClientID %>").hide("<%= tblChkReconciliation.ClientID %>");
                }

                 function RunReportFailure(retval) {
                    $find("<%= ralpChkRecon.ClientID %>").hide("<%= tblChkReconciliation.ClientID %>");
                    alert(retval.get_message());
                }

                function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                // End 

                function rbClrChk_OnClientClicking(sender, args) {
                    if (document.getElementById("<%= hfBnkAccId.ClientID %>").value == "") {
                        alert("Bank account must be selected before continuing");
                        args.set_cancel(true);
                    }
                }


                function validateRadUpload(source, e) {
                    e.IsValid = false;
                    var ruDownload = source.id.split("cvLoadInter")[0] + "ruDownload";
                    var upload = $find(ruDownload);
                    e.IsValid = upload.getUploadedFiles().length != 0;
                }

                function rcbBank_OnClientSelectedIndexChanged(sender, eventArgs) {
                    var rtbDescription = $find("<%= rtbDescription.ClientID %>");
                    if (sender.get_selectedItem() != null) {
                        rtbDescription.set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                    }
                    else {
                        rtbDescription.set_value("");
                    }
                    document.getElementById("<%= hfBnkAccId.ClientID %>").value = sender.get_value();

                    $find("<%= rcbBankFidility.ClientID %>").set_text("CITI")
                    $find("<%= rdpChkDate.ClientID %>").clear();
                    $find("<%= rntbFrmChkNo.ClientID %>").set_value("");
                    $find("<%= rntbToChkNo.ClientID %>").set_value("");
                    $find("<%= rdpStatementDate.ClientID %>").clear();
                    $find("<%= rntbStartChkNo.ClientID %>").set_value("");
                    $find("<%= rntbEndChkNo.ClientID %>").set_value("");

                    if ($find("<%= rgChkRegister.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        document.getElementById("<%= btnEmptyGrid.ClientID %>").click();
                    }
                }


                function rcbBank_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDescription.ClientID %>").set_value("");
                        document.getElementById("<%= hfBnkAccId.ClientID %>").value = "";
                    }
                }

                function ucFindBnkAcctsReturn(BnkAccountId, BankCode, Description) {
                    document.getElementById("<%= hfBnkAccId.ClientID %>").value = BnkAccountId;
                    $find("<%= ucBankAccForGrid.ClientID %>" + "_rcbBankAcc").set_text(BankCode);
                    $find("<%= rtbDescription.ClientID%>").set_value(Description);
                }


                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                            sender.commitChanges();
                        }
                    }
                }

                function OnRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbFile") >= 0))
                        args.set_enableAjax(false);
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


                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function ruDownload_OnClientFileUploadFailed(sender, args) {
                    alert("Problem while uploading. Please contact Administrator");
                }

                function rgChkRegister_OnCommand(sender, args) {
                    var CheckDate = $find("<%= rdpChkDate.ClientID %>").get_selectedDate();
                    var FromChkNo = $find("<%= rntbFrmChkNo.ClientID %>").get_value();
                    var ToChkNo = $find("<%= rntbToChkNo.ClientID %>").get_value();

                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize" || args.get_commandName() == "Sort") {
                        if (FromChkNo == "") {
                            alert("Please enter From Check No");
                            document.getElementById("<%= btnEmptyGrid.ClientID %>").click();
                            args.set_cancel(true);
                        }
                        else if (ToChkNo == "") {
                            alert("Please enter To Check No");
                            document.getElementById("<%= btnEmptyGrid.ClientID %>").click();
                            args.set_cancel(true);
                        }
                        else if (CheckDate == null) {
                            alert("Please enter Check Date");
                            document.getElementById("<%= btnEmptyGrid.ClientID %>").click();
                            args.set_cancel(true);
                        }
                    }
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblChkReconciliation" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td style="width: 100%">
                    <table id="tblBankDtls" runat="server">
                        <tr>
                            <td valign="top" style="width: 20px">
                                <asp:ImageButton ID="imgbtnFind" runat="server" TabIndex="0" ImageUrl="~/Picture/FindImage.jpg"
                                    Height="18px" Width="18px" OnClientClick="return imgbtnFind_OnClientClick(this);" />
                            </td>
                            <td style="width: 140px">
                                <asp:Label ID="lblBnkCode" runat="server" Text="Bank Code"></asp:Label>
                            </td>
                            <td valign="top" style="width: 360px">
                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                            </td>
                            <td style="width: 110px">
                                <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" style="width: 20px">
                            </td>
                            <td valign="top" style="width: 130px">
                                <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                            </td>
                            <td valign="top" style="width: 360px">
                                <telerik:RadTextBox ID="rtbDescription" runat="server" MaxLength="60" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="350px">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top" style="white-space: nowrap; width: 110px">
                                <telerik:RadComboBox ID="rcbBankFidility" runat="server" MarkFirstMatch="true" HighlightTemplatedItems="true"
                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing" ValidationGroup="vgBank"
                                    TabIndex="2" Width="100px">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CITI" Value="CITI" Selected="true" />
                                        <telerik:RadComboBoxItem runat="server" Text="FIDELITY" Value="FIDELITY" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td style="width: 224px">
                                <telerik:RadAsyncUpload ID="ruDownload" runat="server" TabIndex="3" MaxFileInputsCount="1"
                                    Style="vertical-align: middle" Width="100%" OnClientFileUploadFailed="ruDownload_OnClientFileUploadFailed">
                                </telerik:RadAsyncUpload>
                                <asp:CustomValidator ID="cvLoadInter" runat="server" ForeColor="Red" ErrorMessage="Please Choose Excel"
                                    ControlToValidate="" ClientValidationFunction="validateRadUpload" ValidationGroup="vgBank"
                                    Style="font-size: small" Display="Dynamic" ValidateEmptyText="true">
                                </asp:CustomValidator>
                            </td>
                            <td valign="top" style="width: 80px;">
                                <telerik:RadButton ID="rbImport" TabIndex="4" runat="server" OnClientClicking="RadButton_OnClientClicking"
                                    ValidationGroup="vgBank" Text="Import" ToolTip="Enter value for Import">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table id="tblRecpntDtls" runat="server" style="table-layout: fixed">
                        <tr>
                            <td style="width: 20px">
                            </td>
                            <td style="width: 140px">
                                <asp:Label ID="lblRecon" runat="server" Text="Reconciliation Type"></asp:Label>
                            </td>
                            <td style="width: 125px">
                                <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                            </td>
                            <td>
                                <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbReconciliation" runat="server" MarkFirstMatch="true"
                                    Width="130px" EmptyMessage="Select" ValidationGroup="vgReconReport" HighlightTemplatedItems="true"
                                    TabIndex="5" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="CLEARED" Value="CLEARED" />
                                        <telerik:RadComboBoxItem runat="server" Text="OUTSTANDING" Value="OUTSTANDING" />
                                        <telerik:RadComboBoxItem runat="server" Text="VOID" Value="VOID" />
                                        <telerik:RadComboBoxItem runat="server" Text="ALLTYPES" Value="ALLTYPES" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                    Width="100px" DateInput-DateFormat="MM-dd-yyyy" MaxDate="01-01-3000" DateInput-AutoPostBack="false">
                                    <DateInput ID="diDateFrm" runat="server" TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvPaidDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPaidDate" ForeColor="Red" runat="server" ControlToValidate="rdpFromDate"
                                    Display="Dynamic" ValidationGroup="vgReconReport" ErrorMessage="<br/>Please enter From Date"></asp:RequiredFieldValidator>
                            </td>
                            <td style="table-layout: fixed; width: 128px" valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                    Width="100px" DateInput-DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diToChkNo" runat="server" TabIndex="7" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ValidationGroup="vgReconReport" ForeColor="Red" ErrorMessage="<br/>Please enter To Date"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgClrChk"
                                    ControlToCompare="rdpFromDate" ErrorMessage="<br>To date should be greater than From date"></asp:CompareValidator>
                            </td>
                            <td style="width: 102px" valign="top">
                                <asp:CheckBox ID="cbAsOF" runat="server" Text="AS OF?" TabIndex="8" />
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbPDFFormat" runat="server" Text="PDF " OnClientClicking="rbFormat_OnClientClicking"
                                    TabIndex="9" ValidationGroup="vgReconReport" AutoPostBack="false" ToolTip="Enter value for PDF Format">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbExcelFormat" runat="server" TabIndex="10" OnClientClicking="rbFormat_OnClientClicking"
                                    Text="Excel" ValidationGroup="vgReconReport" AutoPostBack="false" ToolTip="Enter value for Excel Format">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table runat="server" id="tblChkDetails" style="table-layout: fixed">
                        <tr>
                            <td style="width: 20px">
                            </td>
                            <td style="width: 140px">
                                <asp:Label ID="lblChkDate" runat="server" Text="Check Date"></asp:Label>
                            </td>
                            <td style="width: 126px">
                                <asp:Label ID="lblFromChkNo" runat="server" Text="From Check No."></asp:Label>
                            </td>
                            <td style="width: 133px">
                                <asp:Label ID="lblToChkNo" runat="server" Text="To Check No."></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 20px">
                            </td>
                            <td style="width: 140px;" valign="top">
                                <telerik:RadDatePicker ID="rdpChkDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                    MaxDate="01-01-3000" Width="100px">
                                    <DateInput ID="diChkDate" runat="server" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvChkDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvChkDate" runat="server" ControlToValidate="rdpChkDate"
                                    ValidationGroup="vgGetCheck" ErrorMessage="Please enter Check Date" Display="Dynamic"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadNumericTextBox ID="rntbFrmChkNo" MaxLength="20" TabIndex="12" NumberFormat-DecimalDigits="0"
                                    NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey" runat="server"
                                    Width="100px">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvFromChkNo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvFrmChkNo" runat="server" ControlToValidate="rntbFrmChkNo"
                                    Display="Dynamic" ValidationGroup="vgGetCheck" ForeColor="Red" ErrorMessage="<br/>Please enter From Check No"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadNumericTextBox ID="rntbToChkNo" MaxLength="20" TabIndex="13" NumberFormat-DecimalDigits="0"
                                    NumberFormat-GroupSeparator="" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="100px">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvToChkNo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToChkNo" runat="server" ControlToValidate="rntbToChkNo"
                                    Display="Dynamic" ValidationGroup="vgGetCheck" ForeColor="Red" ErrorMessage="<br/>Please enter To Check No "></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvrntbToChkNo" runat="server" ControlToValidate="rntbToChkNo"
                                    ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgGetCheck"
                                    Type="Integer" ControlToCompare="rntbFrmChkNo" ErrorMessage="<br/>To Check No. must be greater than or equal to From Check No."></asp:CompareValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbGetChk" runat="server" Text="Get Check" OnClientClicking="RadButton_OnClientClicking"
                                    TabIndex="14" ValidationGroup="vgGetCheck">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <telerik:RadGrid ID="rgChkRegister" runat="server" GroupPanelPosition="Top" Width="100%"
                        AllowFilteringByColumn="true" AllowPaging="true" PageSize="25" AllowMultiRowSelection="true"
                        ResolvedRenderMode="Classic" PagerStyle-AlwaysVisible="true" PagerStyle-PageButtonCount="15"
                        PagerStyle-Mode="NextPrevAndNumeric">
                        <GroupingSettings CaseSensitive="false" />
                        <ClientSettings>
                            <Selecting AllowRowSelect="true" UseClientSelectColumnOnly="true" />
                            <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                            <ClientEvents OnGridCreated="rgChkReconciliation_OnGridCreated" OnCommand="rgChkRegister_OnCommand" />
                            <ClientEvents />
                        </ClientSettings>
                        <MasterTableView AutoGenerateColumns="False" DataKeyNames="chk_reg_id" ClientDataKeyNames="chk_reg_id">
                            <Columns>
                                <telerik:GridBoundColumn DataField="check_date" FilterControlAltText="Filter check_date column"
                                    DataFormatString="{0:MM-dd-yyyy}" HeaderText="Check Date" SortExpression="check_date"
                                    UniqueName="check_date" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="chk_number" HeaderText="Check No." SortExpression="chk_number"
                                    FilterControlAltText="Filter check_date column" UniqueName="chk_number" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" CurrentFilterFunction="EqualTo">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="120px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="120px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="amount_chk" DataType="System.Decimal" HeaderText="Check Amount"
                                    FilterControlAltText="Filter amount_chk column" ReadOnly="True" SortExpression="amount_chk"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="70%" UniqueName="amount_chk">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px" />
                                    <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="reconciliation_date" FilterControlAltText="Filter reconciliation_date column"
                                    DataFormatString="{0:MM-dd-yyyy}" HeaderText="Cleared Date" SortExpression="reconciliation_date"
                                    UniqueName="reconciliation_date" AutoPostBackOnFilter="true" FilterControlWidth="70%">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="90px" />
                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="90px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="fid_ssn" FilterControlAltText="Filter fid_ssn column"
                                    AllowFiltering="true" HeaderText="TIN/SSN" SortExpression="fid_ssn" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="fid_ssn">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                 <telerik:GridBoundColumn DataField="member_id" FilterControlAltText="Filter member_id column"
                                    AllowFiltering="true" HeaderText="Member ID" SortExpression="member_id" AutoPostBackOnFilter="true"
                                    FilterControlWidth="70%" UniqueName="member_id">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="100px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" />
                                </telerik:GridBoundColumn>
                                <telerik:GridBoundColumn DataField="name" HeaderText="Recipient Name" SortExpression="name"
                                    AllowFiltering="true" AutoPostBackOnFilter="true" FilterControlWidth="80%" FilterControlAltText="Filter name column"
                                    UniqueName="name">
                                    <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="250px" />
                                    <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" />
                                </telerik:GridBoundColumn>
                            </Columns>
                        </MasterTableView>
                    </telerik:RadGrid>
                    <asp:SqlDataSource ID="sdsChkRegister" runat="server" ProviderName="System.Data.OracleClient">
                    </asp:SqlDataSource>
                    <asp:SqlDataSource ID="sdsEmpty" runat="server" ProviderName="System.Data.OracleClient"
                        SelectCommand="SELECT 
                                               cr.chk_number                                chk_number 
                                        FROM
                                              check_register cr
                                        WHERE 
                                            chk_reg_id = :P_CHK_REG_ID">
                        <SelectParameters>
                            <asp:Parameter Name="P_CHK_REG_ID" DbType="Int32" DefaultValue="0" />
                        </SelectParameters>
                    </asp:SqlDataSource>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 20px">
                            </td>
                            <td valign="top" style="width: 230px">
                                <asp:Label ID="lblStateDate" runat="server" Text="Statement Date"></asp:Label>
                                <telerik:RadDatePicker ID="rdpStatementDate" runat="server" DbSelectedDate='<%# Bind("STATEMENT_DATE") %>'
                                    AutoPostBack="false" Width="110px">
                                    <DateInput ID="diStatmentDate" runat="server" TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvStatementDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvStatementDate" runat="server" ControlToValidate="rdpStatementDate"
                                    Display="Dynamic" ValidationGroup="vgClrChk" ErrorMessage="Bank Statement date must be entered"
                                    ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 230px">
                                <asp:Label ID="lblStartChkNo" runat="server" Text="Starting Check No."></asp:Label>
                                <telerik:RadNumericTextBox ID="rntbStartChkNo" MaxLength="20" TabIndex="16" NumberFormat-DecimalDigits="0"
                                    NumberFormat-GroupSeparator="" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    Width="100px">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvStatChkNo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvStartChkNo" runat="server" ControlToValidate="rntbStartChkNo"
                                    Display="Dynamic" ValidationGroup="vgClrChk" ForeColor="Red" ErrorMessage="<br>Check Start number must be entered"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" style="width: 230px">
                                <asp:Label ID="lblEndChkNo" runat="server" Text="Ending Check No."></asp:Label>
                                <telerik:RadNumericTextBox ID="rntbEndChkNo" TabIndex="17" NumberFormat-DecimalDigits="0"
                                    MaxLength="20" NumberFormat-GroupSeparator="" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    runat="server" Width="100px">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfvEnding" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvEndingDate" runat="server" ValidationGroup="vgClrChk"
                                    Display="Dynamic" ControlToValidate="rntbEndChkNo" ForeColor="Red" ErrorMessage="<br>Check End number must be entered"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvEndChkNo" runat="server" ControlToValidate="rntbEndChkNo"
                                    ForeColor="Red" Display="Dynamic" Operator="GreaterThanEqual" ValidationGroup="vgClrChk"
                                    Type="Integer" ControlToCompare="rntbStartChkNo" ErrorMessage="<br>Check End number must be entered greater <br>or equal to Start check number"></asp:CompareValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbClrChk" runat="server" TabIndex="18" Text="Clear Check"
                                    ToolTip="Enter value for Clear Check" ValidationGroup="vgClrChk" OnClientClicking="rbClrChk_OnClientClicking"
                                    AutoPostBack="true">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbUnClrChk" TabIndex="19" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    Text="UnClear Check" ValidationGroup="vgClrChk" OnClientClicking="RadButton_OnClientClicking"
                                    ToolTip="Enter value for UnClear Check" AutoPostBack="true">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfBnkAccId" runat="server" />
                    <asp:HiddenField runat="server" ID="hfParam" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                    <asp:Button ID="btnEmptyGrid" runat="server" Style="display: none" />
                    <UC:ucFindBnkAccnts ID="ucFindBnkAccnts" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
