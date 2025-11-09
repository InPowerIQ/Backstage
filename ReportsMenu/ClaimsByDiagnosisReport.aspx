<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsByDiagnosisReport.aspx.vb"
    Inherits="Support_ClaimsByDiagnosisReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<telerik:RadScriptBlock ID="rsbClaimsByDiagnosisReport" runat="server">
    <script type="text/javascript">
        var alertFlag = "YES";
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

        function rcbDiagReportSSN_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["GrpID"] = document.getElementById("<%= hfGrpID.clientID %>").value;
        }


        function rcbDiagReportSSN_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbLname.clientID %>").set_value(args.get_item().get_attributes().getAttribute("first_name"));
                $find("<%= rtbFname.clientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));

            }
        }

        function rcbDiagReportSSN_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbDiagReportSSN_OnClientItemsRequested(sender, args) {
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

        function rcbGroupSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                document.getElementById("<%= hfGrpID.clientID %>").value = sender.get_value();
                $find("<%= rtbGroupName.clientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
            }
        }

        function rcbGroupOnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                document.getElementById("<%= hfGrpID.clientID %>").value = "";
                $find("<%= rtbGroupName.clientID %>").clear();
                $find("<%= rcbDiagReportSSN.ClientID %>").clearSelection();
                $find("<%= rcbDiagReportSSN.ClientID %>").clearItems();
                $find("<%= rtbLname.clientID %>").clear();
                $find("<%= rtbFname.clientID %>").clear();
            }
        }

        function rcbDiagReportSSN_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbLname.clientID %>").set_value("");
                $find("<%= rtbFname.clientID %>").set_value("");
            }
        }

        function cvGroupForGrid_ClientValidationFunction(sender, args) {
            var rcbGroups = $find(sender.id.replace("cvGroupForGrid", "ucGroupForGrid_rcbGroup"));
            if (rcbGroups.get_text() == "" || rcbGroups.get_text() == "Select") {
                document.getElementById("<%= hfGrpID.clientID%>").value = "";
                args.IsValid = false;
            }
            else {
                args.IsValid = true;
            }
        }

        function rbPrint_OnClientClicking(sender, args) {
            if (!Page_ClientValidate("valDiagReport")) {
                args.set_cancel(true);
            }
            else {
                $find("<%= ralpClaimsbyDiagnosisreport.ClientID %>").show("<%=tblDiagReport.ClientID %>");
                var rcbgroup = $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var todate = $find("<%=rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurredfromdate = $find("<%= rdpIncurredFrmDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurrredtodate = $find("<%= rdpIncurredToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var diagreportssn = $find("<%=rcbDiagReportSSN.ClientID %>").get_value();
                var threshold = $find("<%=rntbThershold.ClientID %>").get_value();
                var maskSSN;
                if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                    maskSSN = "Y";
                else
                    maskSSN = "N";
                paramlist = "+P_GRP_ID=" + rcbgroup + "+P_PTY_ID=" + diagreportssn + "+P_PAID_FROM_DATE=" + fromdate + "+P_PAID_TO_DATE=" + todate + "+P_INCURRED_FROM_DATE=" + incurredfromdate + "+P_INCURRED_TO_DATE=" + incurrredtodate + "+P_THRESHOLD_AMOUNT=" + threshold + "+P_MASK_SSN=" + maskSSN;
                // Report Conversion
                // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                // If NewTechnolgy and rdf radio buttons are created
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunClaimsByDiagnosisReport("ClmByDiagRep", paramlist, "PDF", RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call  
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("clm_by_diag_rep", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call  rdf report
                        wsBackStage.GetReportFileName("clm_by_diag_rep", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunClaimsByDiagnosisReport("ClmByDiagRep", paramlist, "PDF", RunReportSuccess, RunReportFailure);
                        // To call new trdx report via webservice call
                    }
                }
            }
        }
        function rbPrintReinsClaims_OnClientClicking(sender, args) {
            if (!Page_ClientValidate("valDiagReport")) {
                args.set_cancel(true);
            }
            else {
                $find("<%= ralpClaimsbyDiagnosisreport.ClientID %>").show("<%=tblDiagReport.ClientID %>");
                var rcbgroup = $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var todate = $find("<%=rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurredfromdate = $find("<%= rdpIncurredFrmDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurrredtodate = $find("<%= rdpIncurredToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var diagreportssn = $find("<%=rcbDiagReportSSN.ClientID %>").get_value();
                var threshold = $find("<%=rntbThershold.ClientID %>").get_value();
                var maskSSN;
                if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                    maskSSN = "Y";
                else
                    maskSSN = "N";
                paramlist = "+P_GRP_ID=" + rcbgroup + "+P_PTY_ID=" + diagreportssn + "+P_PAID_FROM_DATE=" + fromdate + "+P_PAID_TO_DATE=" + todate + "+P_INCURRED_FROM_DATE=" + incurredfromdate + "+P_INCURRED_TO_DATE=" + incurrredtodate + "+P_THRESHOLD_AMOUNT=" + threshold + "+P_MASK_SSN=" + maskSSN;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunClaimsByDiagnosisReport("ReinsClmByDiagnosis", paramlist, "PDF", RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call  
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("reins_clm_by_diagnosis", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        // To Call  rdf report
                        wsBackStage.GetReportFileName("reins_clm_by_diagnosis", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunClaimsByDiagnosisReport("ReinsClmByDiagnosis", paramlist, "PDF", RunReportSuccess, RunReportFailure);
                        // To call new trdx report via webservice call
                    }
                }
            }
        }

        function RunReportSuccess(retval) {
            if (retval.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                $find("<%=rbFile.ClientID %>").click();
            }
            else {
                alert(retval.split("|")[1]);
                return false;
            }
            $find('<%= ralpClaimsbyDiagnosisreport.ClientID %>').hide('<%= tblDiagReport.ClientID %>');
        }

        function RunReportFailure(retval) {
            $find('<%= ralpClaimsbyDiagnosisreport.ClientID %>').hide('<%= tblDiagReport.ClientID %>');
            alert(retval.get_message());
        }

        function rbPrintReinsClaimsXLS_OnClientClicking(sender, args) {
            if (!Page_ClientValidate("valDiagReport")) {
                args.set_cancel(true);
            } else {
                $find("<%= ralpClaimsbyDiagnosisreport.ClientID %>").show("<%=tblDiagReport.ClientID %>");
                var rcbgroup = $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var todate = $find("<%=rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurredfromdate = $find("<%= rdpIncurredFrmDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurrredtodate = $find("<%= rdpIncurredToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var diagreportssn = $find("<%=rcbDiagReportSSN.ClientID %>").get_value();
                var threshold = $find("<%=rntbThershold.ClientID %>").get_value();
                var maskSSN;
                if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                    maskSSN = "Y";
                else
                    maskSSN = "N";
                var paramlist = "+P_DX_CODE=+P_GRP_ID=" + rcbgroup + "+P_PTY_ID=" + diagreportssn + "+P_PAID_FROM_DATE=" + fromdate + "+P_PAID_TO_DATE=" + todate + "+P_INCURRED_FROM_DATE=" + incurredfromdate + "+P_INCURRED_TO_DATE=" + incurrredtodate + "+P_TYPE=REINS+P_THERSHOLD_AMOUNT=" + threshold + "+P_MASK_SSN=" + maskSSN;
                PageMethods.RunClaimsByDiagnosisReport("ClaimsByDia_Reins", paramlist, "xlsx", RunReportSuccess, RunReportFailure);
            }
        }


        function rbPrintXLS_OnClientClicking(sender, args) {
            if (!Page_ClientValidate("valDiagReport")) {
                args.set_cancel(true);
            } else {
                $find("<%= ralpClaimsbyDiagnosisreport.ClientID %>").show("<%=tblDiagReport.ClientID %>");
                var rcbgroup = $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                var fromdate = $find("<%=rdpFromDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var todate = $find("<%=rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurredfromdate = $find("<%= rdpIncurredFrmDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var incurrredtodate = $find("<%= rdpIncurredToDate.ClientID%>").get_selectedDate().format("MM-dd-yy").toString();
                var diagreportssn = $find("<%=rcbDiagReportSSN.ClientID %>").get_value();
                var threshold = $find("<%=rntbThershold.ClientID %>").get_value();
                var maskSSN;
                if (document.getElementById("<%= cbMaskSSN.ClientID %>").checked == true)
                    maskSSN = "Y";
                else
                    maskSSN = "N";
                var paramlist = "+P_DX_CODE=+P_GRP_ID=" + rcbgroup + "+P_PTY_ID=" + diagreportssn + "+P_PAID_FROM_DATE=" + fromdate + "+P_PAID_TO_DATE=" + todate + "+P_INCURRED_FROM_DATE=" + incurredfromdate + "+P_INCURRED_TO_DATE=" + incurrredtodate + "+P_TYPE=DIA+P_THERSHOLD_AMOUNT=" + threshold + "+P_MASK_SSN=" + maskSSN;
                PageMethods.RunClaimsByDiagnosisReport("ClaimsByDia_Reins", paramlist, "xlsx", RunReportSuccess, RunReportFailure);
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
<body>
    <form id="frmDiagReport" runat="server">
        <telerik:RadAjaxLoadingPanel ID="ralpClaimsbyDiagnosisreport" runat="server" BackgroundPosition="Center"
            IsSticky="false" />
        <telerik:RadScriptManager ID="rsmDiagReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpDiagReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramDiagReport" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblDiagReport">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblDiagReport" LoadingPanelID="ralpDiagReport" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <table id="tblDiagReport" runat="server">
            <tr>
                <td>
                    <asp:HiddenField runat="server" ID="hfGrpID" />
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label runat="server" ID="lblGrp" Width="80px" Text="Group"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <table cellpadding="0">
                                    <tr>
                                        <td>
                                            <uc:ucGroupForGrid runat="server" ID="ucGroupForGrid" />
                                        </td>
                                        <td>
                                            <asp:Label ID="lblrfvGrp" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top" colspan="2">
                                <telerik:RadTextBox runat="server" ID="rtbGroupName" Width="350px" ReadOnly="true"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>
                                <asp:CustomValidator ID="cvGroupForGrid" runat="server" ErrorMessage="Please select group"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rtbGroupName"
                                    ValidateEmptyText="true" ClientValidationFunction="cvGroupForGrid_ClientValidationFunction"
                                    ForeColor="Red" ValidationGroup="valDiagReport" Display="Dynamic"></asp:CustomValidator>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label runat="server" ID="lblSSN" Width="60px" Text="SSN"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadComboBox ID="rcbDiagReportSSN" runat="server" AppendDataBoundItems="true"
                                    HighlightTemplatedItems="true" TabIndex="2" Width="152px" EmptyMessage="Select"
                                    MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="520px" DataTextField="ssn"
                                    AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbDiagReportSSN_OnClientItemsRequesting"
                                    OnClientKeyPressing="rcbDiagReportSSN_OnClientKeyPressing" OnClientItemsRequested="rcbDiagReportSSN_OnClientItemsRequested"
                                    OnClientDropDownClosed="rcbDiagReportSSN_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbDiagReportSSN_OnClientSelectedIndexChanged"
                                    ChangeTextOnKeyBoardNavigation="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td valign="top" align="left" style="width: 100px;">
                                                    <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                    </asp:Label>
                                                </td>
                                                <td valign="top" align="left" style="width: 200px;">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                                <td valign="top" align="left" style="width: 200px;">
                                                    <asp:Label ID="lblFname" runat="server" Text="First Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 100px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td  valign="top"align="left" style="width: 200px;" >
                                                                                   #= Attributes.name #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 200px;" >
                                                                                    #= Attributes.first_name #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ClaimsByDiagnosisReport.aspx" Method="Get_Report_Claim_ClaimByDiag_SSN">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td>
                                <telerik:RadTextBox runat="server" ID="rtbLname" Width="170px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                            <td>
                                <telerik:RadTextBox runat="server" ID="rtbFname" Width="170px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="2"></td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label runat="server" ID="lblThershold" Width="60px" Text="Threshold Amount"></asp:Label>
                            </td>
                            <td>
                                <telerik:RadNumericTextBox ID="rntbThershold" NumberFormat-DecimalDigits="2" runat="server"
                                    MaxLength="10" TabIndex="3" EnabledStyle-HorizontalAlign="Right" Width="152px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadNumericTextBox>
                                <asp:Label ID="lblrfThershold" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvThershold" runat="server" ErrorMessage="Please enter Threshold Amount"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rntbThershold"
                                    ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valDiagReport" Display="Dynamic"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="height: 30px">
                    <asp:Label runat="server" ID="lblPaidPeriod" Text="Paid Period"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="20%">
                        <tr>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label runat="server" ID="lblFromDate" Width="80px" Text="From Date"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap; width: 140px">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                                    <DateInput ID="diFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblrfvFromDate" runat="server" Width="20px" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label runat="server" ID="lblToDate" Text="To Date"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap; width: 140px">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Width="100px">
                                    <DateInput ID="diToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblrfvToDate" runat="server" Width="20px" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td colspan="2">
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ErrorMessage="Please enter pay period from date"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpFromDate"
                                    ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valDiagReport" Display="Dynamic"></asp:RequiredFieldValidator>
                            </td>
                            <td></td>
                            <td>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ErrorMessage="Please enter pay period to date"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpToDate"
                                    ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valDiagReport" Display="Dynamic"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvPaidDtTo" runat="server" ControlToCompare="rdpFromDate"
                                    ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="valDiagReport"
                                    ControlToValidate="rdpToDate" Operator="GreaterThanEqual" ErrorMessage="Pay Date From should be greater than Pay Date To"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="height: 30px">
                    <asp:Label runat="server" ID="lblIncurredPeriod" Text="Incurred Period"></asp:Label>
                </td>
            </tr>
            <tr>
            </tr>
            <tr>
                <td>
                    <table width="20%">
                        <tr>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label runat="server" ID="lblIncurredFrmDate" Width="80px" Text="From Date"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <telerik:RadDatePicker ID="rdpIncurredFrmDate" runat="server" Width="100px">
                                    <DateInput ID="diIncurredFrmDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblrfvCurredFrmDate" runat="server" Width="20px" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label runat="server" ID="lblIncurredToDate" Text="To Date"></asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <telerik:RadDatePicker ID="rdpIncurredToDate" runat="server" Width="100px">
                                    <DateInput ID="diIncurredToDate" runat="server" MaxDate="01-01-3000" TabIndex="7"
                                        MinDate="01-01-1800" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DateInput-DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td>
                                <asp:Label ID="lblrfvCurredToDate" runat="server" Width="20px" ForeColor="Red" Text="*"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td></td>
                            <td colspan="2">
                                <asp:RequiredFieldValidator ID="rfvIncurredFrmDate" runat="server" ErrorMessage="Please enter Incurred period from date"
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpIncurredFrmDate"
                                    ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valDiagReport" Display="Dynamic"></asp:RequiredFieldValidator>
                            </td>
                            <td></td>
                            <td colspan="2">
                                <asp:RequiredFieldValidator ID="rfvIncurredToDate" runat="server" ErrorMessage="Please enter Incurred period to date "
                                    Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpIncurredToDate"
                                    ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valDiagReport" Display="Dynamic"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvIncurred" runat="server" ControlToCompare="rdpIncurredFrmDate"
                                    ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="valDiagReport"
                                    ControlToValidate="rdpIncurredToDate" Operator="GreaterThanEqual" ErrorMessage="Incurred Date From should be greater than Incurred Date To"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <asp:CheckBox ID="cbMaskSSN" runat="server" Checked="false" TabIndex="8" Text=" Mask SSN ?" />
                        </tr>
                        <tr>
                            <td></td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadButton runat="server" ID="rbPrint" Text="Print" AutoPostBack="false"
                                    ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking" ValidationGroup="valDiagReport"
                                    TabIndex="9">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton runat="server" ID="rbPrintReinsClaims" TabIndex="10" Text="Print Reins claims"
                                    ToolTip="Enter value for Print Reins claims" AutoPostBack="false" ValidationGroup="valDiagReport"
                                    OnClientClicking="rbPrintReinsClaims_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton runat="server" ID="rbPrintXLS" Text="Print ( xls )" AutoPostBack="false"
                                    ToolTip="Enter value for Print ( xls )" OnClientClicking="rbPrintXLS_OnClientClicking"
                                    ValidationGroup="valDiagReport" TabIndex="11">
                                </telerik:RadButton>
                            </td>
                            <td>
                                <telerik:RadButton runat="server" ID="rbPrintReinsClaimsXLS" TabIndex="12" Text="Print Reins claims ( xls )"
                                    ToolTip="Enter value for Print Reins claims ( xls )" AutoPostBack="false" ValidationGroup="valDiagReport"
                                    OnClientClicking="rbPrintReinsClaimsXLS_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <div id="HiddenButtons" style="display: none">
            <asp:Button ID="btnPrint" runat="server" />
            <asp:Button ID="btnReinsPrint" runat="server" />
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </form>
</body>
</html>
