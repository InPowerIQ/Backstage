<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CreateInterfaceRecords.aspx.vb"
    Inherits="Account_CreateInterfaceRecords" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCrtIntRec" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmCreateIntRec" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpCreateIntRec" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramCreateIntRec" runat="server">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblCreateIntRec">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblCreateIntRec" LoadingPanelID="ralpCreateIntRec" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbCreateIntRec" runat="server">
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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                function onRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbFile") >= 0)
                        args.set_enableAjax(false);
                }

                function diFrom_OnValueChanged(sender, args) {
                    var FromDate = sender.get_value();
                    if (document.getElementById("<%=cbShwUnprocessed.ClientID %>").checked) {
                        if (sender.get_value() == "") {
                            alert("Please select From Date");
                        }
                        else {
                            $find("<%= ralpCreateIntRec.ClientID %>").show("<%= tblCreateIntRec.ClientID %>");
                            PageMethods.FUND_ALLOC_BILL(FromDate, FUND_ALLOC_BILL_Success, FUND_ALLOC_BILL_Failure);
                            return false;
                        }
                    }
                }

                function FUND_ALLOC_BILL_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.BIL_HDR_EXP(result[1], BIL_HDR_EXP_Success, BIL_HDR_EXP_Failure);
                    }
                }

                function FUND_ALLOC_BILL_Failure(result) {
                    alert(result.get_message());
                }

                function BIL_HDR_EXP_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.REC_HDR_EXP(result[1], REC_HDR_EXP_Success, REC_HDR_EXP_Failure);
                    }
                }

                function BIL_HDR_EXP_Failure(result) {
                    alert(result.get_message());
                }

                function REC_HDR_EXP_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.BIL_APP_MEMO_EXP(result[1], BIL_APP_MEMO_EXP_Success, BIL_APP_MEMO_EXP_Failure);
                    }
                }

                function REC_HDR_EXP_Failure(result) {
                    alert(result.get_message());
                }

                function BIL_APP_MEMO_EXP_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.BIL_APP_REC_EXP(result[1], BIL_APP_REC_EXP_Success, BIL_APP_REC_EXP_Failure);
                    }
                }

                function BIL_APP_MEMO_EXP_Failure(result) {
                    alert(result.get_message());
                }

                function BIL_APP_REC_EXP_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.AP_INV_PTY(result[1], AP_INV_PTY_Success, AP_INV_PTY_Failure);
                    }
                }

                function BIL_APP_REC_EXP_Failure(result) {
                    alert(result.get_message());
                }

                function AP_INV_PTY_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        PageMethods.BILL_RECON_HDRS(result[1], BILL_RECON_HDRS_Success, BILL_RECON_HDRS_Failure);
                    }
                }

                function AP_INV_PTY_Failure(result) {
                    alert(result.get_message());
                }

                function BILL_RECON_HDRS_Success(result) {
                    if (result[0].split("|")[0] == "ERROR") {
                        alert(result[0].split("|")[1]);
                        $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    }
                    else {
                        if (result[0] != "SUCCESS")
                            alert(result[0]);
                        //Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  
                        //PageMethods.ASO_GL_TRANS(result[1], ASO_GL_TRANS_Success, ASO_GL_TRANS_Failure);
                    }
                }

                function BILL_RECON_HDRS_Failure(result) {
                    alert(result.get_message());
                }
                 //Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  
                <%--function ASO_GL_TRANS_Success(result) {
                    if (result[0].split("|")[0] == "ERROR")
                        alert(result[0].split("|")[1]);
                    else {
                        if (result[0] != "SUCCESS" && result[0] != null) {
                            $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                            alert(result[0]);
                        }
                    }
                    $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                }

                function ASO_GL_TRANS_Failure(result) {
                    alert(result.get_message());
                    $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                }--%>

                function rbExpBat_OnClientClicking(sender, args) {
                    if ($find("<%=rdpFromDate.ClientID %>").get_selectedDate() == null || $find("<%=rdpToDate.ClientID %>").get_selectedDate() == null) {
                        if (!(document.getElementById("<%= cbPMInvoices.ClientID %>").checked == true && document.getElementById("<%= cbFundAlloc.ClientID %>").checked == false && document.getElementById("<%= cbBillReceipt.ClientID %>").checked == false &&
                     document.getElementById("<%= cbBillApp.ClientID %>").checked == false && document.getElementById("<%= cbBillRecon.ClientID %>").checked == false &&
                            document.getElementById("<%= cbFlexReceipts.ClientID %>").checked == false &&
                            //document.getElementById("cbGLTrans.ClientID").checked == false &&
                     document.getElementById("<%= cbCbrReceipts.ClientID %>").checked == false)) {
                            alert("Both From and To Date must be provided");
                            args.set_cancel(true);
                        }
                    }
                }
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
                }

                function rbExpErr_OnClientClicking(sender, args) {

                    var p_from_date, p_to_date;
                    $find("<%= ralpCreateIntRec.ClientID %>").show("<%= tblCreateIntRec.ClientID %>");
                    if ($find("<%= rdpFromdate.ClientID %>").get_selectedDate() != null)
                        p_from_date = $find("<%= rdpFromdate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    else
                        p_from_date = ""; 
                    if ($find("<%= rdpToDate.ClientID %>").get_selectedDate() != null)
                        p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                    else
                        p_to_date = "";
                   var rdfparam = "+CG$P_P_BILLED_ONLY=Y+CG$P_P_FROM_DATE=" + p_from_date + "+CG$P_P_TO_DATE=" + p_to_date;
                   var trdxparam = "+P_BILLED_ONLY=Y" + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCreateInterfaceRecordsReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("ecs_export_err", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("ecs_export_err", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                        else {
                            PageMethods.RunCreateInterfaceRecordsReport(trdxparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                }

                function GetReportFileNameSuccess(retVal) {
                    retVal = retVal.split("|");
                    if (retVal[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal[1]);
                    }
                    $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                }

                function GetReportFileNameFailure(result) {
                    $find("<%= ralpCreateIntRec.ClientID %>").hide("<%= tblCreateIntRec.ClientID %>");
                    alert(result.get_message());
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
        <table id="tblCreateIntRec" runat="server" style="table-layout: fixed;">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblFromDate" runat="server" Text="From"></asp:Label>
                            </td>
                            <td width="100px">
                                <telerik:RadDatePicker ID="rdpFromdate" runat="server" Width="100px">
                                    <DateInput ID="diFrom" runat="server" ClientEvents-OnValueChanged="diFrom_OnValueChanged"
                                        TabIndex="1" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                            </td>
                            <td>
                                <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px">
                                    <DateInput ID="diTo" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:CheckBox ID="cbShwUnprocessed" runat="server" Checked="false" TabIndex="3" />
                            </td>
                            <td>
                                <asp:Label ID="lblShwUnprocessed" runat="server" Text="Show Unprocessed Items Messages?"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbFundAlloc" runat="server" Checked="false" TabIndex="4" />
                            </td>
                            <td width="236px">
                                <asp:Label ID="lblFundAlloc" runat="server" Text="Create Fund Allocations"></asp:Label>
                            </td>
                            <td>
                                <asp:CheckBox ID="cbSkipPercent" runat="server" Checked="false" TabIndex="5" />
                            </td>
                            <td>
                                <asp:Label ID="lblSkipPercent" runat="server" Text="Skip Percent <> 100 Fund Allocation Errors?"></asp:Label>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbBillReceipt" runat="server" Checked="false" TabIndex="6" />
                            </td>
                            <td>
                                <asp:Label ID="lblBillReceipt" runat="server" Text="Export Bills and Receipts"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbBillApp" runat="server" Checked="false" TabIndex="7" />
                            </td>
                            <td>
                                <asp:Label ID="lblBillApp" runat="server" Text="Export Bill Applications"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbBillRecon" runat="server" Checked="false" TabIndex="8" />
                            </td>
                            <td>
                                <asp:Label ID="lblBillRecon" runat="server" Text="Export Bill Reconciliations"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbFlexReceipts" runat="server" Checked="false" TabIndex="9" />
                            </td>
                            <td>
                                <asp:Label ID="lblFlexReceipts" runat="server" Text="Export FLEX Receipts"></asp:Label>
                            </td>
                        </tr>
                        <%--Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  --%>
                       <%-- <tr>
                            <td>
                                <asp:CheckBox ID="cbGLTrans" runat="server" Checked="false" TabIndex="10" />
                            </td>
                            <td>
                                <asp:Label ID="lblGLTrans" runat="server" Text="Export ASO GL Transaction"></asp:Label>
                            </td>
                        </tr>--%>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbCbrReceipts" runat="server" Checked="false" TabIndex="11" />
                            </td>
                            <td>
                                <asp:Label ID="lblCbrReceipts" runat="server" Text="Export Cobra Receipts"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:CheckBox ID="cbPMInvoices" runat="server" Checked="false" TabIndex="12" />
                            </td>
                            <td>
                                <asp:Label ID="lblPMInvoices" runat="server" Text="Export PM Invoices"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr align="center">
                            <td>
                                <telerik:RadButton ID="rbExpErr" runat="server" Text="Export Errors Report" TabIndex="13"
                                    OnClientClicking="rbExpErr_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton ID="rbExpBat" runat="server" Text="Prepare Export Batch" OnClientClicking="rbExpBat_OnClientClicking"
                                    TabIndex="14">
                                </telerik:RadButton>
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
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
