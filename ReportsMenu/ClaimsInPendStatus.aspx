<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsInPendStatus.aspx.vb"
    Inherits="ReportsMenu_ClaimsInPendStatus" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<telerik:RadScriptBlock ID="rsbClmPendStatus" runat="server">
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

        function ClmPendStatus_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rcbTreaty_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
        }

        function ClmPendStatus_OnClientItemsRequested(sender, args) {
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
                $find("<%= rcbLocation.ClientID %>").clearItems();
                $find("<%= rcbLocation.ClientID %>").clearSelection();
                $find("<%= rtbLocation.ClientID %>").clear();
                $find("<%= rcbPlanType.ClientID %>").clearItems();
                $find("<%= rcbPlanType.ClientID %>").clearSelection();
                $find("<%= rcbEmpSSN.ClientID %>").clearItems();
                $find("<%= rcbEmpSSN.ClientID %>").clearSelection();
                $find("<%= rtbEmpSSN.ClientID %>").clear();
            }
        }

        function rcbGroupOnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                document.getElementById("<%= hfGrpID.clientID %>").value = "";
                $find("<%= rtbGroupName.clientID %>").set_value("");
                $find("<%= rcbLocation.ClientID %>").clearItems();
                $find("<%= rcbLocation.ClientID %>").clearSelection();
                $find("<%= rtbLocation.ClientID %>").clear();
                $find("<%= rcbPlanType.ClientID %>").clearItems();
                $find("<%= rcbPlanType.ClientID %>").clearSelection();
                $find("<%= rcbEmpSSN.ClientID %>").clearItems();
                $find("<%= rcbEmpSSN.ClientID %>").clearSelection();
                $find("<%= rtbEmpSSN.ClientID %>").clear();
            }
        }

        function rbPrint_OnClientClicking(sender, args) {
            var rdpFromDate = $find("<%= rdpFromDate.clientID %>").get_dateInput().get_selectedDate();
            var rdpToDate = $find("<%= rdpToDate.clientID %>").get_dateInput().get_selectedDate();

            if ((rdpFromDate == null && rdpToDate != null) || (rdpFromDate != null && rdpToDate == null) || (rdpFromDate > rdpToDate)) {
                alert("Please enter both Recevied date FROM and TO");
                args.set_cancel(true);
            }
        }

        function rbPrintXls_OnClientClicking(sender, args) {
            var rdpFromDate = $find("<%= rdpFromDate.clientID %>").get_dateInput().get_selectedDate();
            var rdpToDate = $find("<%= rdpToDate.clientID %>").get_dateInput().get_selectedDate();

            if ((rdpFromDate == null && rdpToDate != null) || (rdpFromDate != null && rdpToDate == null) || (rdpFromDate > rdpToDate)) {
                alert("Please enter both Recevied date FROM and TO");
                args.set_cancel(true);
            }
        }

        function rcbLocation_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["GrpID"] = document.getElementById("<%=hfGrpID.clientID %>").value;
        }

        function rcbLocation_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbLocation.clientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
            }
        }

        function rcbLocation_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbLocation.clientID %>").set_value("");
            }
        }

        function rcbNoteType_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
        }

        function rcbNoteType_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbNoteType.clientID %>").set_value(args.get_item().get_attributes().getAttribute("description"));
            }
        }

        function rcbPlanType_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["GrpID"] = document.getElementById("<%=hfGrpID.clientID %>").value;
        }

        function rcbEmpSSN_OnClientItemsRequesting(sender, args) {
            args.get_context()["matchStr"] = sender.get_text();
            args.get_context()["GrpID"] = document.getElementById("<%=hfGrpID.clientID %>").value;
        }

        function rcbEmpSSN_OnClientSelectedIndexChanged(sender, args) {
            if (sender.get_value() != "") {
                $find("<%= rtbEmpSSN.clientID %>").set_value(args.get_item().get_attributes().getAttribute("pty_name"));
            }
        }

        function rcbEmpSSN_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbEmpSSN.clientID %>").set_value("");
            }
        }

        function rcbNoteType_OnClientDropDownClosed(sender, args) {
            if (sender.get_value() == "") {
                $find("<%= rtbNoteType.clientID %>").set_value("");
            }
        }

        function rbPrint_OnClientClicking(sender, args) {
            if (!Page_ClientValidate("valClmPendStatus")) {
                args.set_cancel(true);
            }
            else {
                if ($find("<%=rdpIncurredFrmDate.ClientID %>").get_selectedDate() != null) {
                    if ($find("<%=rdpIncurredToDate.ClientID %>").get_selectedDate() != null) {
                        $find('<%= ralpClmPendStatus.ClientID %>').show('<%= tblClmPendStatus.ClientID %>');
                        var param = "";
                        var rcbtreaty = $find("<%= rcbTreaty.ClientID %>")
                        var rcbLocation = $find("<%= rcbLocation.ClientID %>")
                        var rcbNoteType = $find("<%= rcbNoteType.ClientID %>")
                        var rcbPlanType = $find("<%= rcbPlanType.ClientID %>")
                        var rcbEmpSSN = $find("<%= rcbEmpSSN.ClientID %>")
                        var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;

                        if (rcbtreaty.get_value() != "") {
                            param = param + "+P_treaty_id=" + rcbtreaty.get_value();
                        }

                        if (rcbLocation.get_value() != "") {
                            param = param + "+P_REP_LOC_ID=" + rcbLocation.get_value();
                        }

                        if (rcbNoteType.get_value() != "") {
                            param = param + "+P_NOT_TYP_ID=" + rcbNoteType.get_value();
                        }

                        if (rcbPlanType.get_value() != "") {
                            param = param + "+P_PLN_TYP_ID=" + rcbPlanType.get_value();
                        }

                        if (rcbEmpSSN.get_value() != "") {
                            param = param + "+P_EMP_PTY_ID=" + rcbEmpSSN.get_value();
                        }

                        if ((document.getElementById("<%= hfGrpID.ClientID %>").value != "")) {
                            param = param + "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value;
                        }

                        if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                            param = param + "+P_RESV_DATE_FROM=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                            param = param + "+P_RESV_DATE_TO=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                        }

                        if ($find("<%= rdpIncurredFrmDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpIncurredToDate.ClientID %>").get_selectedDate() != null) {
                            param = param + "+P_INCURRED_DATE_FROM=" + $find("<%= rdpIncurredFrmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                            param = param + "+P_INCURRED_DATE_TO=" + $find("<%= rdpIncurredToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                        }
                        var trdxParam = param + "+P_FOR_EXCEL=N";

                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created                        
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimsInPendStatusReport(trdxParam, "PDF", GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("claim_pending_detail", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claim_pending_detail", "PDF", param, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.RunClaimsInPendStatusReport(trdxParam, "PDF", GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                }
            }
        }

        // Added by Sarulatha T S on 03-Jun-2020 for calling excel report(ClaimPendingDetail)
        function rbPrintXls_OnClientClicking(sender, args) {
            if (!Page_ClientValidate("valClmPendStatus")) {
                args.set_cancel(true);
            }
            else {
                if ($find("<%=rdpIncurredFrmDate.ClientID %>").get_selectedDate() != null) {
                    if ($find("<%=rdpIncurredToDate.ClientID %>").get_selectedDate() != null) {
                        $find('<%= ralpClmPendStatus.ClientID %>').show('<%= tblClmPendStatus.ClientID %>');
                        var param = "";
                        var rcbtreaty = $find("<%= rcbTreaty.ClientID %>")
                        var rcbLocation = $find("<%= rcbLocation.ClientID %>")
                        var rcbNoteType = $find("<%= rcbNoteType.ClientID %>")
                        var rcbPlanType = $find("<%= rcbPlanType.ClientID %>")
                        var rcbEmpSSN = $find("<%= rcbEmpSSN.ClientID %>")
                        var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;

                        if (rcbtreaty.get_value() != "") {
                            param = param + "+P_treaty_id=" + rcbtreaty.get_value();
                        }

                        if (rcbLocation.get_value() != "") {
                            param = param + "+P_REP_LOC_ID=" + rcbLocation.get_value();
                        }

                        if (rcbNoteType.get_value() != "") {
                            param = param + "+P_NOT_TYP_ID=" + rcbNoteType.get_value();
                        }

                        if (rcbPlanType.get_value() != "") {
                            param = param + "+P_PLN_TYP_ID=" + rcbPlanType.get_value();
                        }

                        if (rcbEmpSSN.get_value() != "") {
                            param = param + "+P_EMP_PTY_ID=" + rcbEmpSSN.get_value();
                        }

                        if ((document.getElementById("<%= hfGrpID.ClientID %>").value != "")) {
                            param = param + "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value;
                        }

                        if ($find("<%= rdpFromDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                            param = param + "+P_RESV_DATE_FROM=" + $find("<%= rdpFromDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                            param = param + "+P_RESV_DATE_TO=" + $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                        }

                        if ($find("<%= rdpIncurredFrmDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpIncurredToDate.ClientID %>").get_selectedDate() != null) {
                            param = param + "+P_INCURRED_DATE_FROM=" + $find("<%= rdpIncurredFrmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                            param = param + "+P_INCURRED_DATE_TO=" + $find("<%= rdpIncurredToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy")
                        }
                        param = param + "+P_FOR_EXCEL=Y";
                        PageMethods.RunClaimsInPendStatusReport(param, "xlsx", GetReportFileNameSuccess, GetReportFileNameFailure);
                    }
                }
            }
        }

        function GetReportFileNameSuccess(retVal) {
            if (retVal.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                $find("<%= rbFile.ClientID %>").click();
            }
            else {
                alert(retVal.split("|")[1]);
                return false;
            }
            $find('<%= ralpClmPendStatus.ClientID %>').hide('<%= tblClmPendStatus.ClientID %>');
        }

        function GetReportFileNameFailure(retVal) {
            $find('<%= ralpClmPendStatus.ClientID %>').hide('<%= tblClmPendStatus.ClientID %>');
            alert(retVal.get_message());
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
    <form id="frmClmPendStatus" runat="server">
    <telerik:RadScriptManager ID="rsmClmPendStatus" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpClmPendStatus" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <table id="tblClmPendStatus" runat="server" width="100%">
        <tr>
            <td>
                <asp:Label runat="server" ID="lblMandatoryParameters" Text="Mandatory Parameters"></asp:Label>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top" style="white-space: nowrap; padding-left: 25px">
                            <asp:Label runat="server" ID="lblIncurredFrmDate" Text="DOS Incurred Date From"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap; width: 120px">
                            <telerik:RadDatePicker ID="rdpIncurredFrmDate" runat="server" MaxDate="01-01-3000"
                                DateInput-TabIndex="1" MinDate="01-01-1800" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" runat="server">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblrfvCurredFrmDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap">
                            <asp:Label runat="server" ID="lblIncurredToDate" Width="20px" Text="To"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap">
                            <telerik:RadDatePicker ID="rdpIncurredToDate" runat="server" MaxDate="01-01-3000"
                                DateInput-TabIndex="2" MinDate="01-01-1800" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" runat="server">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblrfvCurredToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </td>
                    </tr>
                    <tr>
                        <td>
                        </td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvIncurredFrmDate" runat="server" ErrorMessage="Please enter DOS incurred date FROM"
                                Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpIncurredFrmDate"
                                ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valClmPendStatus" Display="Dynamic"></asp:RequiredFieldValidator>
                        </td>
                        <td>
                        </td>
                        <td>
                            <asp:RequiredFieldValidator ID="rfvIncurredToDate" runat="server" ErrorMessage="Please enter DOS incurred date TO"
                                Font-Names="Verdana" Font-Size="8pt" Font-Bold="false" ControlToValidate="rdpIncurredToDate"
                                ValidateEmptyText="true" ForeColor="Red" ValidationGroup="valClmPendStatus" Display="Dynamic"></asp:RequiredFieldValidator>
                            <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpIncurredToDate"
                                Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valClmPendStatus"
                                ForeColor="Red" Type="Date" ControlToCompare="rdpIncurredFrmDate" ErrorMessage="Please enter both Correct incurred date FROM and TO"></asp:CompareValidator>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td valign="top">
                <asp:Label runat="server" ID="lblOptionalParameters" Text="Optional Parameters"></asp:Label>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top" style="white-space: nowrap; padding-left: 25px">
                            <asp:Label runat="server" ID="lblFromDate" Text="Received Date From"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap; width: 120px">
                            <telerik:RadDatePicker ID="rdpFromDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                DateInput-TabIndex="3" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" runat="server">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                        <td valign="top" style="white-space: nowrap">
                            <asp:Label runat="server" Width="20px" ID="lblToDate" Text="To"></asp:Label>
                        </td>
                        <td valign="top" style="white-space: nowrap">
                            <telerik:RadDatePicker ID="rdpToDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                DateInput-TabIndex="4" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput ClientEvents-OnKeyPress="RestrictEnterKey" runat="server">
                                </DateInput>
                            </telerik:RadDatePicker>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td style="padding-left: 25px">
                <table>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblTreaty" Width="110px" Text="Treaty"></asp:Label>
                        </td>
                        <td colspan="2">
                            <telerik:RadComboBox ID="rcbTreaty" runat="server" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                TabIndex="5" Width="510px" EmptyMessage="Select" MarkFirstMatch="true" Filter="StartsWith"
                                DropDownWidth="720px" DataTextField="ssn" AutoPostBack="false" EnableLoadOnDemand="true"
                                OnClientItemsRequesting="rcbTreaty_OnClientItemsRequesting" OnClientKeyPressing="ClmPendStatus_OnClientKeyPressing"
                                OnClientItemsRequested="ClmPendStatus_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 500px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblEffDate" runat="server" Text="Eff Date">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblTermDate" runat="server" Text="Term Date">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 500px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td  valign="top"align="left" style="width: 100px;" >
                                                                                   #= Attributes.effective_date #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Attributes.termination_date #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="ClaimsInPendStatus.aspx" Method="Get_Treaties">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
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
                        <td>
                            <asp:Label runat="server" ID="lblLocation" Width="80px" Text="Location"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbLocation" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="7" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="520px" DataTextField="ssn"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbLocation_OnClientItemsRequesting"
                                OnClientKeyPressing="ClmPendStatus_OnClientKeyPressing" OnClientItemsRequested="ClmPendStatus_OnClientItemsRequested"
                                OnClientSelectedIndexChanged="rcbLocation_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true"
                                OnClientDropDownClosed="rcbLocation_OnClientDropDownClosed">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblLocation" runat="server" Text="Location">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 300px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       <td  valign="top"align="left" style="width: 150px;">
                                                                               #= Text #
                                                                         </td>
                                                                             <td  valign="top"align="left" style="width: 300px;" >
                                                                                   #= Attributes.description #     
                                                                                  </td>
                                                                                  
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="ClaimsInPendStatus.aspx" Method="GetLocation">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox runat="server" ID="rtbLocation" Width="350px" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblPlanType" Width="80px" Text="Plan Type"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbPlanType" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="8" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="152px" DataTextField="ssn"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbPlanType_OnClientItemsRequesting"
                                OnClientKeyPressing="ClmPendStatus_OnClientKeyPressing" OnClientItemsRequested="ClmPendStatus_OnClientItemsRequested"
                                ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblPlnType" runat="server" Text="Code">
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
                                                                        
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="ClaimsInPendStatus.aspx" Method="GetPlanType">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                    <tr>
                        <td style="white-space: nowrap">
                            <asp:Label runat="server" ID="lblEmpSSN" Width="80px" Text="Employee SSN"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbEmpSSN" runat="server" AppendDataBoundItems="true" HighlightTemplatedItems="true"
                                TabIndex="9" Width="152px" EmptyMessage="Select" MarkFirstMatch="true" Filter="StartsWith"
                                DropDownWidth="620px" DataTextField="ssn" AutoPostBack="false" EnableLoadOnDemand="true"
                                OnClientItemsRequesting="rcbEmpSSN_OnClientItemsRequesting" OnClientKeyPressing="ClmPendStatus_OnClientKeyPressing"
                                OnClientItemsRequested="ClmPendStatus_OnClientItemsRequested" OnClientDropDownClosed="rcbEmpSSN_OnClientDropDownClosed"
                                OnClientSelectedIndexChanged="rcbEmpSSN_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblSSN" runat="server" Text="SSN">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 300px;">
                                                <asp:Label ID="lblName" runat="server" Text="Name">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblDOB" runat="server" Text="DOB">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 100px;">
                                                <asp:Label ID="lblGender" runat="server" Text="Gender">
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
                                                                             <td  valign="top"align="left" style="width: 300px;" >
                                                                                   #= Attributes.pty_name #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Attributes.birth_date #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 100px;" >
                                                                                    #= Attributes.gender #     
                                                                                  </td>
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="ClaimsInPendStatus.aspx" Method="GetEmpSSN">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox runat="server" ID="rtbEmpSSN" Width="350px" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label runat="server" ID="lblNoteType" Width="80px" Text="Note Type"></asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbNoteType" runat="server" AppendDataBoundItems="true"
                                HighlightTemplatedItems="true" TabIndex="10" Width="152px" EmptyMessage="Select"
                                MarkFirstMatch="true" Filter="StartsWith" DropDownWidth="770px" DataTextField="ssn"
                                AutoPostBack="false" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbNoteType_OnClientItemsRequesting"
                                OnClientKeyPressing="ClmPendStatus_OnClientKeyPressing" OnClientItemsRequested="ClmPendStatus_OnClientItemsRequested"
                                OnClientSelectedIndexChanged="rcbNoteType_OnClientSelectedIndexChanged" ChangeTextOnKeyBoardNavigation="true"
                                OnClientDropDownClosed="rcbNoteType_OnClientDropDownClosed">
                                <HeaderTemplate>
                                    <table>
                                        <tr>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblNoteActionType" runat="server" Text="Note Action Type">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 150px;">
                                                <asp:Label ID="lblCode" runat="server" Text="Code">
                                                </asp:Label>
                                            </td>
                                            <td valign="top" align="left" style="width: 450px;">
                                                <asp:Label ID="lblDesc" runat="server" Text="Description">
                                                </asp:Label>
                                            </td>
                                        </tr>
                                    </table>
                                </HeaderTemplate>
                                <ClientItemTemplate>
                                                    <table>
                                                                           <tr>
                                                                       
                                                                             <td  valign="top"align="left" style="width: 150px;" >
                                                                                   #= Attributes.not_action_type #     
                                                                                  </td>
                                                                                  <td  valign="top"align="left" style="width: 150px;">
                                                                               #= Text #
                                                                         </td>
                                                                                  <td  valign="top"align="left" style="width: 450px;" >
                                                                                    #= Attributes.description #     
                                                                                  </td>
                                                                                  
                                                                              </tr>
                                                                                        </table>
                                </ClientItemTemplate>
                                <WebServiceSettings Path="ClaimsInPendStatus.aspx" Method="GetNoteType">
                                </WebServiceSettings>
                            </telerik:RadComboBox>
                        </td>
                        <td valign="top">
                            <telerik:RadTextBox runat="server" ID="rtbNoteType" Width="350px" ReadOnly="true"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td colspan="3" align="right">
                            <telerik:RadButton runat="server" ID="rbPrint" Text="Print(Pdf)" AutoPostBack="false"
                                OnClientClicking="rbPrint_OnClientClicking" ToolTip="Print Pdf" ValidationGroup="valClmPendStatus"
                                TabIndex="11">
                            </telerik:RadButton>
                            <telerik:RadButton runat="server" ID="rbPrintXls" Text="Print(Xls)" AutoPostBack="false"
                                OnClientClicking="rbPrintXls_OnClientClicking" ToolTip="Print Excel" ValidationGroup="valClmPendStatus"
                                TabIndex="12">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                            </telerik:RadButton>
                            <asp:HiddenField ID="hfReportName" runat="server" />
                            <asp:HiddenField runat="server" ID="hfGrpID" />
                            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
