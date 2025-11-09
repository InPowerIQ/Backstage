<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ViewDebitCreditMemoReport.aspx.vb"
    Inherits="ReportsMenu_ViewDebitCreditMemoReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmViewDebitCreditMemo" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmViewDebitCreditMemo" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpViewDebitCreditMemo" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbViewDebitCreditMemo" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES";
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

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        var rcbBillLocation = $find("<%= rcbBillLocation.ClientID %>");
                        rcbBillLocation.clearSelection();
                        rcbBillLocation.get_items().clear();
                        $find("<%= rtbLocDescription.ClientID %>").set_value("");
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbPtyName.ClientID %>").set_value("");
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        var rcbBillLocation = $find("<%= rcbBillLocation.ClientID %>");
                        rcbBillLocation.clearSelection();
                        rcbBillLocation.get_items().clear();
                        $find("<%= rtbLocDescription.ClientID %>").set_value("");
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbPtyName.ClientID %>").set_value("");
                    }
                }

                function rcbBillLocation_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                }

                function rcbBillLocation_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }

                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }

                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbBillLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbLocDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbPtyName.ClientID %>").set_value("");
                    }
                }

                function rcbBillLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbLocDescription.ClientID %>").set_value("");
                        var rcbSSN = $find("<%= rcbSSN.ClientID %>");
                        rcbSSN.clearSelection();
                        rcbSSN.get_items().clear();
                        $find("<%= rtbPtyName.ClientID %>").set_value("");
                    }
                }

                function rcbSSN_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["match"] = sender.get_text();
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    args.get_context()["rep_loc_id"] = $find("<%= rcbBillLocation.ClientID %>").get_value();
                }

                function rcbSSN_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            sender.commitChanges();
                        }

                        else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Session Expired");
                                return false;
                            }
                        }

                        else {
                            if (sender.get_items().getItem(0).get_text() == "Error") {
                                sender.hideDropDown();
                                if (alertFlag == "YES") {
                                    alertFlag = "NO";
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbSSN_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbPtyName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("ptyName"));
                    }
                }

                function rcbSSN_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbPtyName.ClientID %>").set_value("");
                    }
                }

                function rdpStatementFrom_OnValueChanged(sender, args) {
                    if (sender.get_selectedDate() != null) {
                        var CurrentStmtDate = new Date();
                        $find("<%= rdpStatementTo.ClientID%>").set_selectedDate(CurrentStmtDate);
                    }
                }

                function rdpGLDateFrom_OnValueChanged(sender, args)
                {
                    if (sender.get_selectedDate() != null)
                    {
                        var CurrentGlDate = new Date();
                        $find("<%= rdpGLDateTo.ClientID%>").set_selectedDate(CurrentGlDate);
                    }
                }

                function rbGeneratePDF_OnclientClicking(sender,args)
                {
                   
                    if (!Page_ClientValidate("vgViewDtcrMemos")) {
                        args.set_cancel(true);
                    }
                    else {
                        var grpId = document.getElementById("hfGrpID").value;
                        var grpName = document.getElementById("rtbGroupName").value;
                        var billLocation = $find("<%= rcbBillLocation.ClientID%>").get_value();
                        var ssn = $find("<%= rcbSSN.ClientID%>").get_value();
                        var glFromDate = $find("<%= rdpGLDateFrom.ClientID%>").get_selectedDate();
                        var glToDate = $find("<%=rdpGLDateTo.ClientID %>").get_selectedDate();
                        var stmtFromDate = $find("<%=rdpStatementFrom.ClientID %>").get_selectedDate();
                        var stmtToDate = $find("<%=rdpStatementTo.ClientID %>").get_selectedDate();
                        if (grpName == "" && billLocation == "" && ssn == "" && stmtFromDate == null && stmtToDate == null && glFromDate == null && glToDate == null) {
                            alert("Please Select a Parameter");
                            args.set_cancel(true);
                        }
                        else if (stmtFromDate == null && stmtToDate != null)
                        {
                            alert("Please choose Statement From Date");
                            args.set_cancel(true);
                        }
                        else if (glFromDate == null && glToDate != null)
                        {
                            alert("Please Choose GL From Date");
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%= ralpViewDebitCreditMemo.ClientID%>").show("<%= tblViewDebitCreditMemo.ClientID%>");
                            if (document.getElementById("rbTypeAll").checked) {
                                MemoType = "All";
                            }
                            else if (document.getElementById("rbDebit").checked) {
                                MemoType = "Debit";
                            }
                            else {
                                MemoType = "Credit";
                            }

                            if (document.getElementById("rbAll").checked) {
                                ApprovedFlag = "All";
                            }
                            else if (document.getElementById("rbApproved").checked) {
                                ApprovedFlag = "Approved";
                            }
                            else {
                                ApprovedFlag = "Unapproved";
                            }
                        }
                    }
                    
                }
              

                function rbGeneratePDF_OnClientClicked(sender, args) {
                    var grpId = document.getElementById("hfGrpID").value;
                    var grpName = document.getElementById("rtbGroupName").value;
                    var billLocation = $find("<%= rcbBillLocation.ClientID%>").get_value();
                    var ssn = $find("<%= rcbSSN.ClientID%>").get_value();
                    var glFromDate = $find("<%= rdpGLDateFrom.ClientID%>").get_selectedDate();
                    var glToDate = $find("<%=rdpGLDateTo.ClientID %>").get_selectedDate();
                    var stmtFromDate = $find("<%=rdpStatementFrom.ClientID %>").get_selectedDate();
                    var stmtToDate = $find("<%=rdpStatementTo.ClientID %>").get_selectedDate();
                    if (glFromDate != null) {
                        glFromDate = glFromDate.format("MM-dd-yyyy");
                    }
                    else {
                        glFromDate = "";
                    }

                    if ($find("<%=rdpGLDateTo.ClientID %>").get_selectedDate() != null) {
                        glToDate = glToDate.format("MM-dd-yyyy");
                    }
                    else {
                        glToDate = "";
                    }
                
                    if (stmtFromDate != null) {
                        stmtFromDate = stmtFromDate.format("MM-dd-yyyy");
                    }
                    else {
                        stmtFromDate = "";
                    }

                    if (stmtToDate != null) {
                        stmtToDate = stmtToDate.format("MM-dd-yyyy");
                    }
                    else {
                        stmtToDate = "";
                    }

                    if (sender._uniqueID == "rbGeneratePDF") {
                         var rdfParamList = "+P_grp_id=" + grpId + "+p_rep_loc_id=" + billLocation + "+p_pty_id=" + ssn + "+p_gl_from_date=" + glFromDate + "+p_gl_End_date=" + glToDate + "+p_stmt_from_date=" + stmtFromDate + "+p_stmt_End_date=" + stmtToDate + "+p_memo_type=" + MemoType + "+p_approve_flag=" + ApprovedFlag;
                         var trdxParamList = "+P_GRP_ID=" + grpId + "+P_REP_LOC_ID=" + billLocation + "+P_PTY_ID=" + ssn + "+P_GL_FROM_DATE=" + glFromDate + "+P_GL_END_DATE=" + glToDate + "+P_STMT_FROM_DATE=" + stmtFromDate + "+P_STMT_END_DATE=" + stmtToDate + "+P_MEMO_TYPE=" + MemoType + "+P_APPROVE_FLAG=" + ApprovedFlag + "+P_FOR_EXCEL=N";
                         var format = "PDF";
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunViewDtcrMemosReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("view_dtcr_memos", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("view_dtcr_memos", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunViewDtcrMemosReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }

                        if (sender._uniqueID == "rbGenerateExcel") {
                            var rdfParamList = "+P_grp_id=" + grpId + "+p_rep_loc_id=" + billLocation + "+p_pty_id=" + ssn + "+p_gl_from_date=" + glFromDate + "+p_gl_End_date=" + glToDate + "+p_stmt_from_date=" + stmtFromDate + "+p_stmt_End_date=" + stmtToDate + "+p_memo_type=" + MemoType + "+p_approve_flag=" + ApprovedFlag;
                            var trdxParamList = "+P_GRP_ID=" + grpId + "+P_REP_LOC_ID=" + billLocation + "+P_PTY_ID=" + ssn + "+P_GL_FROM_DATE=" + glFromDate + "+P_GL_END_DATE=" + glToDate + "+P_STMT_FROM_DATE=" + stmtFromDate + "+P_STMT_END_DATE=" + stmtToDate + "+P_MEMO_TYPE=" + MemoType + "+P_APPROVE_FLAG=" + ApprovedFlag + "+P_FOR_EXCEL=Y";
                            var format = "xlsx";
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunViewDtcrMemosReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("view_dtcr_memos_xls", "DELIMITEDDATA+DELIMITED_HDR=NO", rdfParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("view_dtcr_memos_xls", "DELIMITEDDATA+DELIMITED_HDR=NO", rdfParamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunViewDtcrMemosReport(format, trdxParamList, RunReportSuccess, RunReportFailure);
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

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= ralpViewDebitCreditMemo.ClientID%>").hide("<%= tblViewDebitCreditMemo.ClientID%>");
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        $find("<%= ralpViewDebitCreditMemo.ClientID%>").hide("<%= tblViewDebitCreditMemo.ClientID%>");
                        alert(retval.split("|")[1]);
                        return false;
                    }

                }

                function RunReportFailure(retval) {
                    $find("<%= ralpViewDebitCreditMemo.ClientID%>").hide("<%= tblViewDebitCreditMemo.ClientID%>");
                    alert(retval.get_message());
                }   
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblViewDebitCreditMemo" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table id="tblRadiFlag" runat="server" style="border-right: #cbdff2 1px solid; border-top: #cbdff2 1px solid;
                                    border-left: #cbdff2 1px solid; border-bottom: #cbdff2 1px solid; table-layout: fixed">
                                    <tr>
                                        <td style="width: 6px">
                                        </td>
                                        <td style="vertical-align: top; width: 50px">
                                            <asp:RadioButton ID="rbAll" runat="server" Checked="true" Text="All" TabIndex="1"
                                                GroupName="ApprovedFlag" Font-Size="12px" Font-Names="Segoe UI" />
                                        </td>
                                        <td style="vertical-align: top; width: 80px">
                                            <asp:RadioButton ID="rbApproved" runat="server" Text="Approved" TabIndex="2" Font-Size="12px"
                                                GroupName="ApprovedFlag" Font-Names="Segoe UI" />
                                        </td>
                                        <td style="vertical-align: top; width: 132px">
                                            <asp:RadioButton ID="rbUnapproved" runat="server" Text="Unapproved" TabIndex="3"
                                                GroupName="ApprovedFlag" Font-Size="12px" Font-Names="Segoe UI" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td>
                                <table id="tblMemoType" runat="server" style="border-right: #cbdff2 1px solid; border-top: #cbdff2 1px solid;
                                    border-left: #cbdff2 1px solid; border-bottom: #cbdff2 1px solid;">
                                    <tr>
                                        <td style="vertical-align: top; width: 50px">
                                            <asp:RadioButton ID="rbTypeAll" runat="server" Text="All" Checked="true" TabIndex="4"
                                                Font-Size="12px" GroupName="MemoType" Font-Names="Segoe UI" />
                                        </td>
                                        <td style="vertical-align: top; width: 60px">
                                            <asp:RadioButton ID="rbDebit" runat="server" Text="Debit" TabIndex="5" Font-Size="12px"
                                                GroupName="MemoType" Font-Names="Segoe UI" />
                                        </td>
                                        <td style="vertical-align: top">
                                            <asp:RadioButton ID="rbCredit" runat="server" Text="Credit" TabIndex="6" Font-Size="12px"
                                                GroupName="MemoType" Font-Names="Segoe UI" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 7px">
                                        </td>
                                        <td style="vertical-align: top; width: 110px">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 160px">
                                            <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 7px">
                                        </td>
                                        <td style="vertical-align: top">
                                            <asp:Label ID="lblBillLocation" runat="server" Text="Bill Location"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbBillLocation" runat="server" Width="150px" TabIndex="8"
                                                AppendDataBoundItems="true" EnableLoadOnDemand="true" Filter="StartsWith" MarkFirstMatch="true"
                                                ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" DropDownWidth="400px"
                                                EmptyMessage="" OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbBillLocation_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbBillLocation_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbBillLocation_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbBillLocation_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 120px">
                                                                <asp:Label ID="lblHdrLocation" runat="server" Text="Location"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 120px">
                                                    #= Text #
                                                </td>                                                
                                                <td align="left" valign="top">
                                                    #= Attributes.description #
                                                </td>
                                            </tr>
                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="ViewDebitCreditMemoReport.aspx" Method="GetBillLocation">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbLocDescription" runat="server" ReadOnly="true" Width="300px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 7px">
                                        </td>
                                        <td style="vertical-align: top">
                                            <asp:Label ID="lblSSN" runat="server" Text="SSN"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbSSN" runat="server" AppendDataBoundItems="true" DropDownWidth="600px"
                                                Width="150px" MarkFirstMatch="true" Filter="StartsWith" EmptyMessage="" EnableLoadOnDemand="true"
                                                HighlightTemplatedItems="true" TabIndex="9" OnClientKeyPressing="OnClientKeyPressing"
                                                OnClientItemsRequesting="rcbSSN_OnClientItemsRequesting" OnClientItemsRequested="rcbSSN_OnClientItemsRequested"
                                                OnClientSelectedIndexChanged="rcbSSN_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbSSN_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" valign="top" style="width: 130px">
                                                                <asp:Label ID="lblHdrSSN" runat="server" Text="SSN"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="width: 130px">
                                                                <asp:Label ID="lblHdrPartyNum" runat="server" Text="Party Num"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top" style="width: 200px">
                                                                <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                            </td>
                                                            <td align="left" valign="top">
                                                                <asp:Label ID="lblHdrName" runat="server" Text="Name"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" valign="top" style="width: 130px">
                                                    #= Text #
                                                </td>
                                                <td align="left" valign="top" style="width: 130px">
                                                    #= Attributes.pty_num #
                                                </td>
                                                <td align="left" valign="top" style="width: 200px">
                                                    #= Attributes.first_name #
                                                </td>                                                
                                                <td align="left" valign="top">
                                                    #= Attributes.name #
                                                </td>
                                            </tr>
                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="ViewDebitCreditMemoReport.aspx" Method="GetSSN">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbPtyName" runat="server" Width="300px" ReadOnly="true"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td style="width: 7px">
                                        </td>
                                        <td style="vertical-align: top; width: 110px">
                                            <asp:Label ID="lblStatementFrom" runat="server" Text="Statement From"></asp:Label>
                                        </td>
                                        <td style="width: 160px; vertical-align: top">
                                            <telerik:RadDatePicker ID="rdpStatementFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                                MaxDate="01-01-3000">
                                                <DateInput ID="diStatementFrom" ClientEvents-OnValueChanged="rdpStatementFrom_OnValueChanged"  runat="server" TabIndex="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 30px; vertical-align: top">
                                            <asp:Label ID="lblStatementTo" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpStatementTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                MaxDate="01-01-3000">
                                                <DateInput ID="diStatementTo" runat="server" TabIndex="11" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:CompareValidator ID="cvStatementDate" runat="server" ControlToCompare="rdpStatementFrom"
                                                ControlToValidate="rdpStatementTo" ForeColor="Red" Operator="GreaterThanEqual"
                                                Display="Dynamic" ValidationGroup="vgViewDtcrMemos" ErrorMessage="<br/> Please check the Date Range">
                                            </asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td style="width: 7px">
                                        </td>
                                        <td style="vertical-align: top">
                                            <asp:Label ID="lblGLDateFrom" runat="server" Text="GL Date From"></asp:Label>
                                        </td>
                                        <td style="width: 160px; vertical-align: top">
                                            <telerik:RadDatePicker ID="rdpGLDateFrom"  runat="server" Width="110px" MinDate="01-01-1900"
                                                MaxDate="01-01-3000">
                                                <DateInput ID="diGLDateFrom" runat="server" ClientEvents-OnValueChanged="rdpGLDateFrom_OnValueChanged" TabIndex="12" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td style="width: 30px; vertical-align: top">
                                            <asp:Label ID="lblGlDateTo" runat="server" Text="To"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpGLDateTo" runat="server" Width="110px" MinDate="01-01-1900"
                                                MaxDate="01-01-3000">
                                                <DateInput ID="diGLDateTo" runat="server" TabIndex="13" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                    DateFormat="MM-dd-yyyy">
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:CompareValidator ID="cvGLDate" runat="server" ControlToCompare="rdpGLDateFrom"
                                                ControlToValidate="rdpGLDateTo" ForeColor="Red" Operator="GreaterThanEqual" Display="Dynamic"
                                                ValidationGroup="vgViewDtcrMemos" ErrorMessage="<br/> Please check the Date Range">
                                            </asp:CompareValidator>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr align="center">
                                        <td style="width: 565px" valign="top">
                                            <telerik:RadButton ID="rbGeneratePDF" runat="server" Font-Bold="true" TabIndex="14"
                                                Text="Generate Report (PDF)" ToolTip="Enter value for Generate Report (PDF)"
                                                ValidationGroup="vgViewDtcrMemos" OnClientClicked="rbGeneratePDF_OnClientClicked" OnClientClicking="rbGeneratePDF_OnclientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbGenerateExcel" runat="server" Font-Bold="true" TabIndex="15"
                                                Text="Generate Report (Excel)" ToolTip="Enter value for Generate Report (Excel)"
                                                ValidationGroup="vgViewDtcrMemos" OnClientClicked="rbGeneratePDF_OnClientClicked" OnClientClicking="rbGeneratePDF_OnclientClicking">
                                            </telerik:RadButton>
                                        </td>
                                        <td>
                                            <asp:HiddenField ID="hfGrpID" runat="server" />
                                            <asp:HiddenField ID="hfParam" runat="server" />
                                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                            </telerik:RadButton>
                                            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
