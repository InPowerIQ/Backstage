<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TrialBill.aspx.vb" Inherits="Bill_TrailBill" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmTrialBill" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmTrialBill" runat="server" EnablePageMethods="true"
            AsyncPostBackTimeout="600">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpTrialBill" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramTrialBill" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsTrialBill" runat="server">
            <script type="text/javascript" language="javascript">
                var alertFlag = "YES"; 

                function rcbGroup_OnClientItemsRequesting(sender, args) {
                    args.get_context()["match"] = sender.get_text();
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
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

                function rcbGroup_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    sender.get_items().clear();
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGrpDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        $find("<%= rtbRepLoc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("rep_loc_code"));
                        document.getElementById("<%= hfGrpId.ClientID %>").value = args.get_item().get_attributes().getAttribute("grp_id");
                        document.getElementById("cbRatebrk").checked = ((args.get_item().get_attributes().getAttribute("Bil_rate_break") == "Y") ? true : false);
                        document.getElementById("cbCensusBrk").checked = ((args.get_item().get_attributes().getAttribute("bil_census_break") == "Y") ? true : false);
                    }
                }

                function rbView_OnClientClicked(sender, args) {
                    if (($find("<% =rcbGroup.ClientID%>").get_value() != "") && ($find("<%= rtbBillMnth.ClientID %>").get_value() != "") && ($find("<%= rtbBillYear.ClientID %>").get_value() != "")) {
                        $find("<%= ralpTrialBill.ClientID %>").show("<%= tblTrialBill.ClientID %>");
                        var RateBreakUp = ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N");
                        PageMethods.Trial_bill_insert(document.getElementById("<%= hfGrpId.ClientID %>").value, $find("<% =rcbGroup.ClientID%>").get_value(),
                            $find("<%= rtbBillMnth.ClientID %>").get_value(), $find("<%= rtbBillYear.ClientID %>").get_value(),
                            function Trial_bill_insert_Success(ValUpdateResult) {
                                if (ValUpdateResult.split("|")[3] != "SUCCESS") {
                                    if (ValUpdateResult.split("|")[0] == "NO BILL INFO") {
                                        $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                                        alert("No Bill Information for this Period");
                                        return false;
                                    }
                                    else {
                                        $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                                        alert(ValUpdateResult);
                                        return false;
                                    }
                                }
                                else if (ValUpdateResult.split("|")[0] == "BILL_FORMAT") {
                                    if (document.getElementById("<%= rbBillFormPdf.ClientID %>").checked == true) {
                                        
                                        document.getElementById("<%= hfBillHdrId.ClientID %>").value = ValUpdateResult.split("|")[2];
                                        var paramlist = "";
                                        var buttonType = "";

                                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                                        // If NewTechnolgy and rdf radio buttons are created
                                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                            var i;
                                            for (i = 0; i < radioLength; i++) {
                                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                        buttonType = "TRDX";
                                                    }
                                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                        buttonType = "RDF";
                                                    }
                                                    break;
                                                }
                                            }
                                        }
                                        // If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                        else {
                                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "Y") {
                                                buttonType = "TRDX";
                                            }
                                            else if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                                buttonType = "RDF";
                                            }
                                        }

                                        if (buttonType == "TRDX") {
                                            PageMethods.GetBillRepLocId(ValUpdateResult.split("|")[2],
                                                ((document.getElementById("<%= cbCensusBrk.ClientID %>").checked == true) ? "Y" : "N"),
                                                GetBillRepLocSuccess, RunReportFailure);
                                        }
                                        else if (buttonType == "RDF") {
                                            if ((ValUpdateResult.split("|")[1] != null) && (ValUpdateResult.split("|")[1] == "PORTRAIT")) {
                                                paramlist = "+P_BIL_HDR_ID=" + ValUpdateResult.split("|")[2] +
                                                    "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                                    "+P_CENSUS_BREAKUP=" + ((document.getElementById("<%= cbCensusBrk.ClientID %>").checked == true) ? "Y" : "N") +
                                                    "+P_REVISED_FOR=" + $find("<%= rtbRevisedFor.ClientID %>").get_value() + "+P_TRIAL_BILL=Y";
                                                wsBackStage.GetReportFileName("employee_census_trial", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                            else {
                                                paramlist = "+P_BIL_HDR_ID=" + ValUpdateResult.split("|")[2] +
                                                    "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                                    "+P_CENSUS_BREAKUP=" + ((document.getElementById("<%= cbCensusBrk.ClientID %>").checked == true) ? "Y" : "N") +
                                                    "+P_REVISED_FOR=" + $find("<%= rtbRevisedFor.ClientID %>").get_value() + "+P_TRIAL_BILL=Y";
                                                wsBackStage.GetReportFileName("employee_census_landscape_trial", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                        }
                                    }
                                    else if (document.getElementById("<%= rbBillFormExc.ClientID %>").checked == true) {
                                        document.getElementById("<%= hfBillHdrId.ClientID %>").value = ValUpdateResult.split("|")[2];
                                        var paramlist = "+P_BIL_HDR_ID=" + ValUpdateResult.split("|")[2];
                                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                            var i;
                                            for (i = 0; i < radioLength; i++) {
                                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                        PageMethods.RunTrialBillReport(paramlist, "EcsTrialBillExcelFormat", "xlsx", RunReportSuccess, RunReportFailure);
                                                        break;
                                                    }
                                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                        wsBackStage.GetReportFileName("ecs_trial_bill_excel_format", "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportSuccess, RunReportFailure);
                                                        break;
                                                    }
                                                }
                                            }
                                        }
                                        else {
                                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                                wsBackStage.GetReportFileName("ecs_trial_bill_excel_format", "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                            else {
                                                PageMethods.RunTrialBillReport(paramlist, "EcsTrialBillExcelFormat", "xlsx", RunReportSuccess, RunReportFailure);
                                            }
                                        }
                                    }
                                }
                            }, Trial_bill_insert_Failure);
                        return false;
                    }
                }

                function Trial_bill_insert_Failure(ValUpdateResult) {
                    $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                    alert(ValUpdateResult.get_message());
                }

                function GetBillRepLocSuccess(result) {
                 
                    var reportname = "";
                    var paramResult = "";
                    var bil_hdr_id = "";

                    bil_hdr_id = result.split("^")[0];
                    var repLocAddList = result.split("^")[1];
                    
                    if (bil_hdr_id != "")
                    {
                        for (var i = 0; i < repLocAddList.split("|").length; i++)
                        {
                            // If BillingStatementDetailsTrial report is available
                            if (result.split("^")[2] != "")
                            {
                                // If BillingStatementBalFwdDetailsTrial report is available
                                if (result.split("^")[3] > 0)
                                {
                                    reportname = "BillingStatementSummaryTrial|BillingStatementDetailsTrial|BillingStatementBalFwdDetailsTrial";
                                    if (paramResult == "") {
                                        paramResult = "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i] + "|" + result.split("^")[2] + "|" + "+P_BIL_HDR_ID=" + bil_hdr_id;
                                    }
                                    else {
                                        paramResult = paramResult + "^" + "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i] + "|" + result.split("^")[2] + "|" + "+P_BIL_HDR_ID=" + bil_hdr_id;
                                    }
                                }
                                else {
                                    reportname = "BillingStatementSummaryTrial|BillingStatementDetailsTrial";
                                    if (paramResult == "") {
                                        paramResult = "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i] + "|" + result.split("^")[2];
                                    }
                                    else {
                                        paramResult = paramResult + "^" + "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i] + "|" + result.split("^")[2];
                                    }
                                }
                            }
                            // If BillingStatementDetailsTrial report is not available
                            else {
                                if (result.split("^")[3] > 0) {
                                    reportname = "BillingStatementSummaryTrial|BillingStatementBalFwdDetailsTrial";
                                    if (paramResult == "") {
                                        paramResult = "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i] + "|" + "+P_BIL_HDR_ID=" + bil_hdr_id;
                                    }
                                    else {
                                        paramResult = paramResult + "^" + "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i] + "|" + "+P_BIL_HDR_ID=" + bil_hdr_id;
                                    }
                                }
                                else {
                                    reportname = "BillingStatementSummaryTrial";
                                    if (paramResult == "") {
                                        paramResult = "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i];
                                    }
                                    else {
                                        paramResult = paramResult + "^" + "+P_BIL_HDR_ID=" + bil_hdr_id + "+P_SHOW_RATE_BREAKUP=" + ((document.getElementById("<%= cbRatebrk.ClientID %>").checked == true) ? "Y" : "N") +
                                            "+P_ADD_ID=" + repLocAddList.split("|")[i];
                                    }
                                }
                            }
                        }
                       

                        PageMethods.RunTrialBillReport(paramResult, reportname, "PDF", RunReportSuccess, RunReportFailure);
                    }
                    else {
                        alert(result.get_message());
                        $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                    }

                    return false;
                }

                function RunReportSuccess(retval) {
                    
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        PageMethods.Trial_bill_delete(document.getElementById("<%= hfBillHdrId.ClientID %>").value, Trial_bill_delete_Success, Trial_bill_delete_Failure);
                        return false;
                    }
                    else {
                        $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                        alert(retval.split("|")[1]);
                    }
                }

                function Trial_bill_delete_Success(Result) {
                    $find("<%=rbFile.ClientID %>").click();
                    bil_hdr_id = "";
                    $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                }

                function Trial_bill_delete_Failure(Result) {
                    $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                    alert(Result.get_message());
                }

                function RunReportFailure(retval) {
                    alert(retval.get_message());
                    $find("<%= ralpTrialBill.ClientID %>").hide("<%= tblTrialBill.ClientID %>");
                }

                function rcbGroup_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGrpDesc.ClientID %>").set_value("");
                        $find("<%= rtbRepLoc.ClientID %>").set_value("");
                        $find("<%= rtbRevisedFor.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpId.ClientID %>").value = "";
                        document.getElementById("cbRatebrk").checked = false;
                        document.getElementById("cbCensusBrk").checked = false;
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
        <table width="100%" id="tblTrialBill" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" width="120px">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadComboBox ID="rcbGroup" runat="server" EnableLoadOnDemand="true" MarkFirstMatch="true"
                                                Filter="StartsWith" Height="200px" OnClientKeyPressing="rcbGroup_OnClientKeyPressing"
                                                EnableVirtualScrolling="true" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                                DropDownWidth="370px" EmptyMessage="Select" OnClientSelectedIndexChanged="rcbGroup_OnClientSelectedIndexChanged"
                                                AutoPostBack="false" Width="170px" TabIndex="1" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                                OnClientItemsRequested="rcbGroup_OnClientItemsRequested">
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblHdrGroup" runat="server" Text="Group"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblHdrLocation" runat="server" Text="Location"> </asp:Label>
                                                            </td>
                                                            <td style="width: 100px;">
                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Description"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                    <table>
                                                        <tr>    
                                                        <td align="left" style="width: 100px; ">
                                                                 #= Text #
                                                            </td>    
                                                             <td align="left" style="width: 100px; " >
                                                                 #= Attributes.rep_loc_code #     
                                                            </td>                                                                                                                                                                   
                                                            <td  ID="tdGrpNum" runat="server" align="left" style="width:100px; " >
                                                                 #= Attributes.description #     
                                                           </td>
                                                           </tr>
                                                     </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="../wsBackStage.asmx" Method="GetTrialBillGenerate">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrcbGrpMan" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvGrpNum" runat="server" Text="Please select Group"
                                                ForeColor="Red" Display="Dynamic" ControlToValidate="rcbGroup" ValidationGroup="vgTrialBill"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbGrpDesc" runat="server" Width="250px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td valign="top" width="120px">
                                            <asp:Label ID="lblRepLoc" runat="server" Text="Reporting Location "></asp:Label>
                                        </td>
                                        <td valign="top" width="176px">
                                            <telerik:RadTextBox ID="rtbRepLoc" Width="170px" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top">
                                            <asp:CheckBox ID="cbRatebrk" runat="server" Text="Rate Break?" Checked="false" TabIndex="2" />
                                            <asp:CheckBox ID="cbCensusBrk" runat="server" Text="Census Break?" Checked="false"
                                                TabIndex="3" />
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td valign="top" width="120px">
                                            <asp:Label ID="lblBillYear" runat="server" Text="Bill Year "></asp:Label>
                                        </td>
                                        <td valign="top" width="180px">
                                            <telerik:RadTextBox ID="rtbBillYear" runat="server" Width="100px" Text='<%# DateTime.Now.ToString("yyyy") %>'
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="4" MaxLength="4">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblBillyr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvBillYr" runat="server" ControlToValidate="rtbBillYear"
                                                Display="Dynamic" ErrorMessage="Please enter Bill Year" ForeColor="Red" ValidationGroup="vgTrialBill"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" colspan="3" width="86">
                                            <asp:Label ID="lblBillMonth" runat="server" Text="Bill Month "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadTextBox ID="rtbBillMnth" runat="server" Width="100px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblBillmnth" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvBillMnth" runat="server" ControlToValidate="rtbBillMnth"
                                                Display="Dynamic" ErrorMessage="Please enter Bill Month" ForeColor="Red" ValidationGroup="vgTrialBill"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td valign="top" width="120px">
                                            <asp:Label ID="lblRevisedFor" runat="server" Text="Revised For"></asp:Label>
                                        </td>
                                        <td valign="top" width="180px">
                                            <telerik:RadTextBox ID="rtbRevisedFor" runat="server" Width="170px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                TabIndex="6" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                        <td valign="top" width="81px">
                                            <asp:Label ID="lblBillForm" runat="server" Text="Bill Format"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <asp:RadioButton ID="rbBillFormPdf" runat="server" Checked="true" GroupName="Export"
                                                Text="PDF" TabIndex="7" Font-Size="12px" Font-Names="Segoe UI" />
                                        </td>
                                        <td valign="top">
                                            <asp:RadioButton ID="rbBillFormExc" runat="server" GroupName="Export" Text="Excel"
                                                TabIndex="8" Font-Size="12px" Font-Names="Segoe UI" />
                                        </td>
                                    </tr>
                                </table>
                                <table>
                                    <tr>
                                        <td width="250px">
                                        </td>
                                        <td valign="top" colspan="8" align="center">
                                            <telerik:RadButton ID="rbView" runat="server" Text="View" AutoPostBack="false" ValidationGroup="vgTrialBill"
                                                TabIndex="9" Width="78px" OnClientClicked="rbView_OnClientClicked" ToolTip="Enter value for View">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfBillHdrId" runat="server" />
        <asp:HiddenField ID="hfGrpId" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
