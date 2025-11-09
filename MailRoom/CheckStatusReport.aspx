<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CheckStatusReport.aspx.vb"
    Inherits="MailRoom_CheckStatusReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmChkStatusRept" runat="server">
    <telerik:RadScriptManager ID="rsmChkStaRep" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpChkStatusRep" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbChkStatusRep" runat="server">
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


            function rcbBankCode_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    // Added By Vignesh Babu.S.S on 11-14-2016
                    var lblBnkAccDesDtl = $telerik.findElement(args.get_item().get_element(), "lblBnkAccDesDtl").textContent;
                    $find(sender.get_id().replace("rcbBankCode", "rtbDesc")).set_value(lblBnkAccDesDtl.replace("<em>", "").replace("</em>", ""));
                }
            }

            function rcbCheckStatus_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    // Added By Vignesh Babu.S.S on 11-14-2016
                    var lblDesItm = $telerik.findElement(args.get_item().get_element(), "lblDesItm").textContent;
                    $find(sender.get_id().replace("rcbCheckStatus", "rtbDescription")).set_value(lblDesItm.replace("<em>", "").replace("</em>", ""));
                }
            }

            function rcbCheckStatus_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbDescription.ClientID %>").set_value("");
                }
            }

            function rcbBankCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbDesc.ClientID %>").set_value("");
                }
            }

            function OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            // Added By Vignesh Babu.S.S on 11-14-2016 -- Begin            
            function get_where_clause() {

                var l_where = "1=1";

                var rcbBankCode = $find("<%= rcbBankCode.ClientID %>").get_value();

                if (rcbBankCode != "") {
                    l_where = l_where + "~AND~NVL(chk_reg.bnk_acc_id,~chk_pkg.get_bnk_for_chk_reg(chk_reg.chk_reg_id))=" + rcbBankCode;
                }

                var rcbCheckStatus = $find("<%= rcbCheckStatus.ClientID %>").get_value();
                if (rcbCheckStatus != "") {
                    l_where = l_where + "~AND~chk_reg.chk_status_id=" + rcbCheckStatus;
                }

                var rdpPrintFromDate = $find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate();
                if (rdpPrintFromDate != null) {
                    l_where = l_where + "~AND~chk_reg.chk_date>=TO_DATE(''" + rdpPrintFromDate.format("dd-MM-yyyy").toString() + "~00:00:00'',''DD-MM-YYYY~HH24:MI:SS'')";
                }

                var rdpPrintToDate = $find("<%= rdpPrintToDate.ClientID %>").get_selectedDate();
                if (rdpPrintToDate != null) {
                    l_where = l_where + "~AND~chk_reg.chk_date<=TO_DATE(''" + rdpPrintToDate.format("dd-MM-yyyy").toString() + "~23:59:59'',''DD-MM-YYYY~HH24:MI:SS'')";
                }

                var rdpVoidFromDate = $find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate();
                if (rdpVoidFromDate != null) {
                    l_where = l_where + "~AND~chk_reg.chk_void_date>=TO_DATE(''" + rdpVoidFromDate.format("dd-MM-yyyy").toString() + "~00:00:00'',''DD-MM-YYYY~HH24:MI:SS'')";
                }

                var rdpVoidToDate = $find("<%= rdpVoidToDate.ClientID %>").get_selectedDate();
                if (rdpVoidToDate != null) {
                    l_where = l_where + "~AND~chk_reg.chk_void_date<=TO_DATE(''" + rdpVoidToDate.format("dd-MM-yyyy").toString() + "~23:59:59'',''DD-MM-YYYY~HH24:MI:SS'')";
                }

                return l_where;
            }

            function rbReport_OnClientClicking(sender, args) {
                if (($find("<%= rcbBankCode.ClientID %>").get_value() == "") && ($find("<%= rcbCheckStatus.ClientID %>").get_value() == "") && ($find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate() == null) && ($find("<%= rdpPrintToDate.ClientID %>").get_selectedDate() == null) && ($find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate() == null) && ($find("<%= rdpVoidToDate.ClientID %>").get_selectedDate() == null)) {
                    alert("Please Enter some mandatory fields");
                    args.set_cancel(true);
                    return false;
                }

                if (($find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate() == null && $find("<%= rdpPrintToDate.ClientID %>").get_selectedDate() != null) || ($find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpPrintToDate.ClientID %>").get_selectedDate() == null)) {
                    alert("Please check the Printed Date Range");
                    args.set_cancel(true);
                    return false;
                }
                if (($find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate() == null && $find("<%= rdpVoidToDate.ClientID %>").get_selectedDate() != null) || ($find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpVoidToDate.ClientID %>").get_selectedDate() == null)) {
                    alert("Please check the Void Date Range");
                    args.set_cancel(true);
                    return false;
                }

                if (!Page_ClientValidate("vgChkStatusRep")) {
                    args.set_cancel(true);
                }

                else {
                    $find("<%= ralpChkStatusRep.ClientID %>").show("<%= tblChkStausRep.ClientID %>");
                    var result = get_where_clause();
                    var rdfparam = "";
                    var paramvalue = "";
                    var trdxparam = "";
                    var BankCode = "";
                    var CheckStatus = "";
                    var PrintFromDate = "";
                    var PrintToDate = "";
                    var VoidFromDate = "";
                    var VoidToDate = "";

                    if ($find("<%= rcbBankCode.ClientID %>").get_value() != null) {
                        BankCode = $find("<%= rcbBankCode.ClientID %>").get_value();
                    }
                    if ($find("<%= rcbCheckStatus.ClientID %>").get_value() != null) {
                        CheckStatus = $find("<%= rcbCheckStatus.ClientID %>").get_value();
                    }
                    if ($find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate() != null) {
                        PrintFromDate = $find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    if ($find("<%= rdpPrintToDate.ClientID %>").get_selectedDate() != null) {
                        PrintToDate = $find("<%= rdpPrintToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    if ($find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate() != null) {
                        VoidFromDate = $find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    if ($find("<%= rdpVoidToDate.ClientID %>").get_selectedDate() != null) {
                        VoidToDate = $find("<%= rdpVoidToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    paramvalue = "+P_BNK_ACC_ID=" + BankCode + "+P_CHK_STATUS_ID=" + CheckStatus + "+P_PRN_FROM_DATE=" + PrintFromDate + "+P_PRN_TO_DATE=" + PrintToDate +
                                 "+P_VOID_FROM_DATE=" + VoidFromDate + "+P_VOID_TO_DATE=" + VoidToDate;
                    if (sender.get_id() == "rbGenerateReport") {
                        if (result != "") {
                            var rdfparam = "+cg$p_P_WHERE=" + result +
                                           "+cg$p_p_FOR_EXCEL=" + "N" +
                                           (($find("<%= rcbBankCode.ClientID %>").get_text() == "Select") ? "" : "+cg$p_P_bnk_acc_code=" + $find("<%= rcbBankCode.ClientID %>").get_text()) +
                                           (($find("<%= rcbCheckStatus.ClientID %>").get_text() == "Select") ? "" : "+cg$p_P_chk_status=" + $find("<%= rcbCheckStatus.ClientID %>").get_text()) +
                                           (($find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_prn_from_date=" + $find("<%= rdpPrintFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "") +
                                           (($find("<%= rdpPrintToDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_prn_to_date=" + $find("<%= rdpPrintToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "") +
                                           (($find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_void_from_date=" + $find("<%= rdpVoidFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "") +
                                           (($find("<%= rdpVoidToDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_void_to_date=" + $find("<%= rdpVoidToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "");
                        }

                        var trdxparam = "+P_FOR_EXCEL=N" + paramvalue;

                        // Added by Azhagu Subramaniyan K R On (30-Sep-2019) - Calling TelerikReport (ChkStatusRep) From ReportsWS

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunChkStatusRep01Report("pdf", trdxparam, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("chk_status_rep_01", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("chk_status_rep_01", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunChkStatusRep01Report("pdf", trdxparam, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
                            }
                        }
                    }

                    if (sender.get_id() == "rbGenerateExcel") {
                        if (result != "") {
                            var rdfparam = "+cg$p_P_WHERE=" + result +
                                                            "+cg$p_p_FOR_EXCEL=" + "Y" +
                                                            (($find("<%= rcbBankCode.ClientID %>").get_text() == "Select") ? "" : "+cg$p_P_bnk_acc_code=" + $find("<%= rcbBankCode.ClientID %>").get_text()) +
                                                            (($find("<%= rcbCheckStatus.ClientID %>").get_text() == "Select") ? "" : "+cg$p_P_chk_status=" + $find("<%= rcbCheckStatus.ClientID %>").get_text()) +
                                                            (($find("<%= rdpPrintFromDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_prn_from_date=" + $find("<%= rdpPrintFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "") +
                                                            (($find("<%= rdpPrintToDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_prn_to_date=" + $find("<%= rdpPrintToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "") +
                                                            (($find("<%= rdpVoidFromDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_void_from_date=" + $find("<%= rdpVoidFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "") +
                                                            (($find("<%= rdpVoidToDate.ClientID %>").get_selectedDate() != null) ? "+cg$p_P_void_to_date=" + $find("<%= rdpVoidToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "");
                        }

                        var trdxparam = "+P_FOR_EXCEL=Y" + paramvalue;

                        // Added by Azhagu Subramaniyan K R On (30-Sep-2019) - Calling TelerikReport (ChkStatusRep) From ReportsWS

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunChkStatusRep01Report("xlsx", trdxparam, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("chk_status_rep_01", "DELIMITEDDATA+DELIMITED_HDR=NO", rdfparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("chk_status_rep_01", "DELIMITEDDATA+DELIMITED_HDR=NO", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunChkStatusRep01Report("xlsx", trdxparam, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
                            }
                        }
                    }
                }
            }

            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                    $find('<%=rbfile.ClientID %>').click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpChkStatusRep.ClientID%>").hide("<%= tblChkStausRep.ClientID%>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpChkStatusRep.ClientID%>").hide("<%= tblChkStausRep.ClientID%>");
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

            // Added By Vignesh Babu.S.S on 11-14-2016 -- End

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

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblChkStausRep" runat="server" width="60%" style="table-layout: fixed">
            <tr valign="top">
                <td valign="top" style="width: 120px">
                    <asp:Label ID="lblBankCode" runat="server" Text="Bank Code"></asp:Label>
                </td>
                <td valign="top" style="width: 200px;">
                    <telerik:RadComboBox ID="rcbBankCode" runat="server" AppendDataBoundItems="True"
                        MarkFirstMatch="true" DataValueField="BNK_ACC_ID" DataTextField="BNK_ACC_CODE"
                        AutoPostBack="false" HighlightTemplatedItems="true" TabIndex="1" Filter="StartsWith"
                        DataSourceID="sdsBankAccounts" OnClientKeyPressing="OnClientKeyPressing"
                        DropDownWidth="470px" ChangeTextOnKeyBoardNavigation="true" OnClientSelectedIndexChanged="rcbBankCode_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbBankCode_OnClientDropDownClosed"
                        EnableLoadOnDemand="true" EmptyMessage="Select">
                        <HeaderTemplate>
                            <table>
                                <tr valign="top">
                                    <td align="left" style="width: 130px" valign="top">
                                        <asp:Label ID="lblBnkAccHdr" runat="server" Text="Bank Account"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 140px" valign="top">
                                        <asp:Label ID="lblbnkAccNumhdr" runat="server" Text="Account Num"></asp:Label>
                                    </td>
                                    <td align="left" style="width: 160px" valign="top">
                                        <asp:Label ID="lblBnkAccDesHdr" runat="server" Text="Description"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <table>
                                <tr valign="top">
                                    <td align="left" style="width: 130px; vertical-align: top">
                                        <asp:Label ID="lblBnkAccDtl" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_code") %>'></asp:Label>
                                    </td>
                                    <td align="left" style="width: 140px; vertical-align: top">
                                        <asp:Label ID="lblBnkAccNumDtl" runat="server" SkinID="NoBold" Text='<%# Eval("bnk_acc_num") %>'></asp:Label>
                                    </td>
                                    <td align="left" style="width: 160px; vertical-align: top">
                                        <asp:Label ID="lblBnkAccDesDtl" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ItemTemplate>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbDesc" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="true" Width="100%">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr valign="top">
                <td valign="top">
                    <asp:Label ID="lblCheckStatus" runat="server" Text="Check Status"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadComboBox ID="rcbCheckStatus" runat="server" AppendDataBoundItems="True"
                        DataSourceID="sdsCheckStatus" DataValueField="CHK_STATUS_ID" DataTextField="CHK_STATUS"
                        HighlightTemplatedItems="true" EnableLoadOnDemand="true" TabIndex="2" MarkFirstMatch="true"
                        Filter="StartsWith" AutoPostBack="false"
                        OnClientKeyPressing="OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                        DropDownWidth="550px" OnClientSelectedIndexChanged="rcbCheckStatus_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbCheckStatus_OnClientDropDownClosed"
                        EmptyMessage="Select" ResolvedRenderMode="Classic">
                        <HeaderTemplate>
                            <table width="500px">
                                <tr valign="top">
                                    <td align="left" style="width: 150px" valign="top">
                                        <asp:Label ID="lblChkStusHdr" runat="server" Text="Check Status"></asp:Label>
                                    </td>
                                     <td style="width: 70px" valign="top" >
                                    </td>
                                    <td align="left" style="width: 550px" valign="top">
                                        <asp:Label ID="lblDesHdr" runat="server" Text="Description"></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ItemTemplate>
                            <table width="500px">
                                <tr valign="top">
                                    <td align="left" style="width: 150px" valign="top">
                                        <asp:Label ID="lblChkStusItm" runat="server" SkinID="NoBold" Text='<%# Eval("chk_status") %>'></asp:Label>
                                    </td>
                                    <td style="width: 70px" valign="top">
                                    </td>
                                    <td align="left" style="width: 550px" valign="top">
                                        <asp:Label ID="lblDesItm" runat="server" SkinID="NoBold" Text='<%# Eval("description") %>'></asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </ItemTemplate>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbDescription" ClientEvents-OnKeyPress="RestrictEnterKey"
                        onkeydown="PreventBackSpaceTemp(this, event);" runat="server" Width="100%"
                        ReadOnly="true">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr> 
                <td valign="top">
                    <asp:Label ID="lblPrintFrmDate" runat="server" Text="Printed From Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpPrintFromDate" runat="server" MinDate="01-01-1900"
                        Width="100px" MaxDate="01/01/3000">
                        <DateInput ID="diPrintkDate" runat="server" DateFormat="MM-dd-yyyy" onkeydown="PreventBackSpaceTemp(this, event);"
                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" DisplayDateFormat="MM-dd-yyyy">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td valign="top">
                    <asp:Label ID="lblToDate" runat="server" Text="To Date" Width="50px"></asp:Label>
                    <telerik:RadDatePicker ID="rdpPrintToDate" runat="server" MinDate="01-01-1900" Width="100px"
                        MaxDate="01/01/3000">
                        <DateInput ID="diPrintToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                            DisplayDateFormat="MM-dd-yyyy">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:CompareValidator ID="cvPrintedTodate" runat="server" ControlToValidate="rdpPrintToDate"
                        ForeColor="Red" Operator="GreaterThanEqual" ValidationGroup="vgChkStatusRep"
                        Display="Dynamic" ControlToCompare="rdpPrintFromDate" ErrorMessage="<br>Please check the Printed Date Range "></asp:CompareValidator>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblVoidFrmDat" runat="server" Text="Void From Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpVoidFromDate" runat="server" MinDate="01-01-1900" Width="100px"
                        onkeydown="PreventBackSpaceTemp(this, event);" MaxDate="01/01/3000">
                        <DateInput ID="diVoidFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5"
                            ClientEvents-OnKeyPress="RestrictEnterKey" DisplayDateFormat="MM-dd-yyyy">
                        </DateInput>
                    </telerik:RadDatePicker>
                </td>
                <td valign="top">
                    <asp:Label ID="lblVoidToDate" runat="server" Text="To Date" Width="50px"></asp:Label>
                    <telerik:RadDatePicker ID="rdpVoidToDate" runat="server" MinDate="01-01-1900" Width="100px"
                        MaxDate="01/01/3000">
                        <DateInput ID="diVoidToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                            DisplayDateFormat="MM-dd-yyyy">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:CompareValidator ID="cvVoidToDate" runat="server" ControlToValidate="rdpVoidToDate"
                        ForeColor="Red" Operator="GreaterThanEqual" ValidationGroup="vgChkStatusRep"
                        Display="Dynamic" ControlToCompare="rdpVoidFromDate" ErrorMessage="<br>Please check the void Date Range"></asp:CompareValidator>
                </td>
            </tr>
            <tr height="5px">
            </tr>
            <tr>
                <td style="width: 50px" valign="top">
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" ToolTip="Enter value for Generate Report"
                        Text="Generate Report" TabIndex="7" ValidationGroup="vgChkStatusRep" OnClientClicking="rbReport_OnClientClicking"
                        AutoPostBack="false">
                    </telerik:RadButton>
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbGenerateExcel" runat="server" ToolTip="Enter value for Generate Excel"
                        OnClientClicking="rbReport_OnClientClicking" Text="Generate Excel" TabIndex="8"
                        ValidationGroup="vgChkStatusRep" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <asp:SqlDataSource ID="sdsBankAccounts" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand=" SELECT
                                    bnk_acc_id
                                ,   bnk_acc_code
                                ,   bnk_acc_num
                                ,   description
                            FROM 
                                    bank_accounts
                            ORDER BY
                                    bnk_acc_code    "></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsCheckStatus" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand=" SELECT 
                                    chk_status_id
                                ,   chk_status
                                ,   description
                            FROM
                                    check_status "></asp:SqlDataSource>
    </div>
    </form>
</body>
</html>
