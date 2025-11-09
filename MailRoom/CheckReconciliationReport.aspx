<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckReconciliationReport.aspx.vb"
    Inherits="MailRoom_CheckReconciliationReport" %>

<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucReportingLocation.ascx" TagName="ucReportingLocation"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmChkReconReport" runat="server">
    <telerik:RadScriptManager ID="rsmChkReconReprt" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpChkReconReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbChkReconReprt" runat="server">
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

            // choose the bankcode & Redirect the description
            function rcbBankAcc_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                }
            }

            //Remove the Bankcode clear the Textbox
            function rcbBankAcc_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                }
            }

            //Choose the GroupNum & Redirect the GrpName
            function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    var rcbReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                    document.getElementById("<%= ucReportingLocation.ClientID  %>" + "_hfGroupID").value = sender.get_value();
                    rcbReportingLocation.clearSelection();
                    rcbReportingLocation.set_value("");
                    rcbReportingLocation.get_items().clear();
                    $find("<%= rtbLocation.ClientID %>").set_value("");
                }
            }           
           
            //Remove the GroupNum clear the Description
            function Group_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrpName.ClientID %>").set_value("");
                    var rcbReportingLocation = $find("<%= ucReportingLocation.ClientID %>" + "_rcbReportingLocation");
                    document.getElementById("<%= ucReportingLocation.ClientID  %>" + "_hfGroupID").value = sender.get_value();
                    rcbReportingLocation.clearSelection();
                    rcbReportingLocation.set_value("");
                    rcbReportingLocation.get_items().clear();
                    $find("<%= rtbLocation.ClientID %>").set_value("");
                }
            }

            //Choose the Group & Redirect the Location
            function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbLocation.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                }               
            }

            //Remove the Group &  clear rtbLocation
            function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "")
                    $find("<%= rtbLocation.ClientID %>").set_value("");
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

            // Added by Vignesh Babu.S.S on 10-11-2016 To Generate the Report File and Client Validation Checking -- Start
            function rbView_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgBankAccount")) {
                    args.set_cancel(true);
                }
                else {
                    $find('<%= ralpChkReconReport.ClientID %>').show('<%= tblChkReconciliationReprt.ClientID %>');
                    var paidDateFrom = ($find("<%= rdbPaidDtForm.ClientID %>").get_selectedDate() != null) ? $find("<%= rdbPaidDtForm.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var paidToDate = ($find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var paramList = "+P_BNK_ACC_ID=" + $find("<%= ucBankAccForGrid.ClientID  %>" + "_rcbBankAcc").get_value() +
                        "+P_FROM_DATE=" + paidDateFrom +
                        "+P_TO_DATE=" + paidToDate +
                        (($find("<%= ucGroupForGrid.ClientID  %>" + "_rcbGroup").get_value() != "") ? "+P_GRP_NUM=" + $find("<%= ucGroupForGrid.ClientID  %>" + "_rcbGroup").get_text() : "") +
                        "+P_MASK_SSN=" + ((document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true) ? "Y" : "N") +
                        (($find("<%= ucReportingLocation.ClientID  %>" + "_rcbReportingLocation").get_value() != "") ? "+P_DIV_CODE=" + $find("<%= ucReportingLocation.ClientID  %>" + "_rcbReportingLocation").get_text() : "");                     
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    paramList = paramList + "+P_FOR_EXCEL=N";
                                    PageMethods.RunCheckReconciliationReport(paramList, "PDF", RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsBackStage.GetReportFileName("chk_recon", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsBackStage.GetReportFileName("chk_recon", "PDF", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            paramList = paramList + "+P_FOR_EXCEL=N";
                            PageMethods.RunCheckReconciliationReport(paramList, "PDF", RunReportSuccess, RunReportFailure);
                        }
                        // To call new trdx report via webservice call                            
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
                $find('<%= ralpChkReconReport.ClientID %>').hide('<%= tblChkReconciliationReprt.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpChkReconReport.ClientID %>').hide('<%= tblChkReconciliationReprt.ClientID %>');
                alert(retval.get_message())
            }
            // -- End

            function rbPrintXL_OnClientClicking(sender, args) {
                if (!Page_ClientValidate("vgBankAccount")) {
                    args.set_cancel(true);
                }
                else {
                    $find('<%= ralpChkReconReport.ClientID %>').show('<%= tblChkReconciliationReprt.ClientID %>');
                    var paidDateFrom = ($find("<%= rdbPaidDtForm.ClientID %>").get_selectedDate() != null) ? $find("<%= rdbPaidDtForm.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var paidToDate = ($find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var paramList = "+P_BNK_ACC_ID=" + $find("<%= ucBankAccForGrid.ClientID  %>" + "_rcbBankAcc").get_value() +
                        "+P_FROM_DATE=" + paidDateFrom +
                        "+P_TO_DATE=" + paidToDate +
                        (($find("<%= ucGroupForGrid.ClientID  %>" + "_rcbGroup").get_value() != "") ? "+P_GRP_NUM=" + $find("<%= ucGroupForGrid.ClientID  %>" + "_rcbGroup").get_text() : "") +
                        "+P_MASK_SSN=" + ((document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true) ? "Y" : "N") +
                        (($find("<%= ucReportingLocation.ClientID  %>" + "_rcbReportingLocation").get_value() != "") ? "+P_DIV_CODE=" + $find("<%= ucReportingLocation.ClientID  %>" + "_rcbReportingLocation").get_text() : "");                    
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    paramList = paramList + "+P_FOR_EXCEL=Y";
                                    PageMethods.RunCheckReconciliationReport(paramList, "xlsx", RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    // To Call  rdf report
                                    wsBackStage.GetReportFileName("chk_recon", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            // To Call  rdf report
                            wsBackStage.GetReportFileName("chk_recon", "DELIMITEDDATA_ONLY", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            paramList = paramList + "+P_FOR_EXCEL=Y";
                            PageMethods.RunCheckReconciliationReport(paramList, "xlsx", RunReportSuccess, RunReportFailure);
                        }
                        // To call new trdx report via webservice call                            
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
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblChkReconciliationReprt" runat="server" cellpadding="0" cellspacing="0">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblMandatoryParam" runat="server" Text="Mandatory Parameters"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr valign="top">
                            <td style="width: 10px">
                            </td>
                            <td valign="top" style="width: 100px">
                                <asp:Label ID="lblBank" runat="server" Text="Bank"></asp:Label>
                            </td>
                            <td valign="top" style="width: 170px;">
                                <uc:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                                <asp:Label ID="lblcvBank" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvBank" runat="server" Display="Dynamic" ControlToValidate="rtbDesc"
                                    ValidationGroup="vgBankAccount" ErrorMessage="<br />Please choose a bank" ForeColor="Red"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);" Width="320px" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr valign="top">
                            <td style="width: 10px">
                            </td>
                            <td valign="top" style="width: 100px;">
                                <asp:Label ID="lblpaidDtfrom" runat="server" Text="Paid Dt from"></asp:Label>
                            </td>
                            <td valign="top" style="width: 170px">
                                <telerik:RadDatePicker ID="rdbPaidDtForm" runat="server" MinDate="01-01-1900" Width="100px"
                                    MaxDate="01-01-3000" DbSelectedDate='<%# Bind("PAD_DATE_FROM") %>'>
                                    <DateInput ID="diPaidDt" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        runat="server">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvPaidDtFrm" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPaidDtForm" runat="server" ControlToValidate="rdbPaidDtForm"
                                    ErrorMessage="<br/>Please enter Paid date FROM" Font-Size="12px" ForeColor="Red"
                                    ValidationGroup="vgBankAccount"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblToDate" runat="server" Text="To"></asp:Label>
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" MinDate="01-01-1900" Width="100px"
                                    MaxDate="01-01-3000" DbSelectedDate='<%# Bind("TO_DATE") %>'>
                                    <DateInput ID="diToDt" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblrfvToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvTodate" ForeColor="Red" runat="server" ControlToValidate="rdpToDate"
                                    ValidationGroup="vgBankAccount" ErrorMessage="<br/> Please enter Paid date TO" Display="Dynamic">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToCompare="rdbPaidDtForm" ControlToValidate="rdpToDate"
                                    Operator="GreaterThanEqual" Type="Date" ForeColor="Red" Display="Dynamic" ErrorMessage="<br/>To Date should be greater than or equal to From Date"
                                    ValidationGroup="vgBankAccount">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr valign="top">
                            <td>
                                <asp:Label ID="lblOptionalParam" runat="server" Text="Optional Parameters"></asp:Label>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 10px">
                            </td>
                            <td valign="top" style="width: 100px;">
                                <asp:Label ID="lblGrouping" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td valign="top" style="width: 170px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true" Width="320px">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 10px">
                            </td>
                            <td valign="top" style="width: 100px;">
                                <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                            </td>
                            <td valign="top" style="width: 170px">
                                <uc:ucReportingLocation ID="ucReportingLocation" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbLocation" runat="server" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="320px" ReadOnly="true">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 10px">
                            </td>
                            <td valign="top">
                                <asp:CheckBox ID="cbMaskSSN" runat="server" TabIndex="6" Text="Mask SSN?" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" align="right" style="width : 610px">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print (Pdf)" TabIndex="7" ValidationGroup="vgBankAccount"
                                    AutoPostBack="false" OnClientClicking="rbView_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbPrintXL" runat="server" Text="Print (Excel)" TabIndex="8" ValidationGroup="vgBankAccount"
                                    AutoPostBack="false" OnClientClicking="rbPrintXL_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
    </form>
</body>
</html>
