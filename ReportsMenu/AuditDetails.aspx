<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AuditDetails.aspx.vb" Inherits="ReportsMenu_AuditDetails" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmAuditDetails" runat="server" defaultbutton="btnHidden">
    <telerik:RadAjaxLoadingPanel ID="ralpAuditDetails" runat="server" BackgroundPosition="Center"
        IsSticky="false" />
    <telerik:RadScriptManager ID="rsmAuditDetails" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <div>
        <telerik:RadScriptBlock ID="rsbAuditDetails" runat="server">
            <script type="text/javascript">
                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbGroupName.ClientID %>").set_value(grpname);
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").clear();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbAuditor_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["Where"] = "Auditor";
                }

                function rcbAuditor_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var FullName = args.get_item().get_attributes().getAttribute("FullName");
                        $find("<%= rtbAuditorName.ClientID%>").set_value(FullName);
                    }
                    else {
                        $find("<%= rtbAuditorName.ClientID%>").set_value("ALL AUDITORS");
                    }
                }

                function rcbAuditor_OnClientDropDownClosed(sender, args) {                   
                    if (sender.get_value() == "") {
                        $find("<%= rtbAuditorName.ClientID%>").clear();
                          $find("<%= rtbAuditorName.ClientID%>").set_value("ALL AUDITORS");
                    }
                     
                }

                function AuditDetail_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbExaminer_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var FullName = args.get_item().get_attributes().getAttribute("FullName");
                        $find("<%= rtbExaminerName.ClientID%>").set_value(FullName);
                    }
                    else {
                        $find("<%= rtbExaminerName.ClientID%>").set_value("ALL EXAMINORS");
                    }
                }

                function rcbExaminer_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbExaminerName.ClientID%>").clear();
                        $find("<%= rtbExaminerName.ClientID%>").set_value("ALL EXAMINORS");
                    }
                }

                function rcbExaminer_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["Where"] = "Examiner";
                }

                function rcbPreloggers_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["Where"] = "Prelogger";
                }

                function rcbPreloggers_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        var FullName = args.get_item().get_attributes().getAttribute("FullName");
                        $find("<%= rtbPreloggerName.ClientID%>").set_value(FullName);
                    }
                    else {
                        $find("<%= rtbPreloggerName.ClientID%>").set_value("ALL PRELOGGERS");
                    }
                }

                function rcbPreloggers_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbPreloggerName.ClientID%>").clear();
                         $find("<%= rtbPreloggerName.ClientID%>").set_value("ALL PRELOGGERS");
                    }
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

                function rbPrint_OnClientClicking(sender, args) {
                    var auditfrom;
                    var auditthrough;
                    var ProcessedFrom;
                    var ProcessedTo;

                    if ($find("<%=rdpAuditFrom.ClientID%>").get_selectedDate() != null) {
                        auditfrom = $find("<%=rdpAuditFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        auditfrom = "";
                    }
                    if ($find("<%=rdpAuditThrough.ClientID%>").get_selectedDate() != null) {
                        auditthrough = $find("<%=rdpAuditThrough.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        auditthrough = "";
                    }
                    if ($find("<%=rdpProcessedFrom.ClientID%>").get_selectedDate() != null) {
                        ProcessedFrom = $find("<%=rdpProcessedFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        ProcessedFrom = "";
                    }
                    if ($find("<%=rdpProcThrough.ClientID%>").get_selectedDate() != null) {
                        ProcessedTo = $find("<%=rdpProcThrough.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        ProcessedTo = "";
                    }
                    if ((ProcessedFrom != "") && (ProcessedTo == "")) {
                        alert("Please enter Processed Through Date")
                        args.set_cancel(true);
                    }
                    else if ((ProcessedFrom == "") && (ProcessedTo != "")) {
                        alert("Please enter processed From Date")
                        args.set_cancel(true);
                    }
                    else if ((ProcessedTo) < (ProcessedFrom)) {
                        alert("Through Date should be greater than the Processed From Date")
                        args.set_cancel(true);
                    }
                    else if (!Page_ClientValidate("vgAuditDetails")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find("<%= ralpAuditDetails.ClientID %>").show("<%= tblAuditDetails.ClientID %>");
                        var rcbexaminer = $find("<%= rcbExaminer.ClientID%>").get_value();
                        var rcbauditor = $find("<%= rcbAuditor.ClientID%>").get_value();
                        var rcbpreloggers = $find("<%= rcbPreloggers.ClientID%>").get_text();
                        var hfgrpID = document.getElementById("hfGrpID").value;
                        ParmList = "+P_ORG_USR_ID=" + rcbauditor + "+P_EXM_ORG_USR_ID=" + rcbexaminer + "+P_PRELOGGER=" + rcbpreloggers + "+P_START_DATE=" + auditfrom + "+P_END_DATE=" + auditthrough + "+P_GRP_ID=" + hfgrpID;
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunAuditDetailsReport(ParmList, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("claims_audit", "PDF", ParmList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("claims_audit", "PDF", ParmList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunAuditDetailsReport(ParmList, RunReportSuccess, RunReportFailure);
                                // To call new trdx report via webservice call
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
                        return false;
                    }
                    $find('<%= ralpAuditDetails.ClientID %>').hide('<%= tblAuditDetails.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpAuditDetails.ClientID %>').hide('<%= tblAuditDetails.ClientID %>');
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

            </script>
        </telerik:RadScriptBlock>
        <table id="tblAuditDetails" runat="server">
            <tr>
                <td valign="top" align="left">
                    <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameter">
                    </asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="800px">
                        <tr>
                            <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                                <asp:Label ID="lblAuditFrm" runat="server" Text="Audits From">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" style="width: 170px">
                                <telerik:RadDatePicker ID="rdpAuditFrom" runat="server" Width="120px">
                                    <DateInput ID="diAuditFrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="1">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <%--<asp:Label ID="lblReqAuditrom" runat="server" Text="*" ForeColor="Red"></asp:Label>--%>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAuditFrom" runat="server" ControlToValidate="rdpAuditFrom"
                                    ErrorMessage="Please enter Audits From" Display="Dynamic" ForeColor="Red" ValidationGroup="vgAuditDetails"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" align="center" style="width: 50px">
                                <asp:Label ID="lblThrough" runat="server" Text="Through">
                                </asp:Label>
                            </td>
                            <td valign="top" align="left" style="width: 450px">
                                <telerik:RadDatePicker ID="rdpAuditThrough" runat="server" Culture="en-US" Width="120px">
                                    <DateInput ID="diAudThrough" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="2">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <%--<asp:Label ID="lblReqThrough" runat="server" Text="*" ForeColor="Red"></asp:Label>--%>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvAuditThrough" runat="server" ControlToValidate="rdpAuditThrough"
                                    ErrorMessage="Please enter Through" Display="Dynamic" ForeColor="Red" ValidationGroup="vgAuditDetails"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvProcessThrough" runat="server" ControlToCompare="rdpAuditFrom"
                                    ForeColor="Red" Type="Date" Display="Dynamic" ValidationGroup="vgAuditDetails"
                                    ControlToValidate="rdpAuditThrough" Operator="GreaterThanEqual" ErrorMessage="Audits From should be greater than Through"></asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td style="padding-top: 25px">
                    <asp:Label ID="lblOptionalHdr" runat="server" Text="Optional Parameters"></asp:Label>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="800px">
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                                            <asp:Label ID="lblProcFrom" runat="server" Text="Processed From">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 170px">
                                            <telerik:RadDatePicker ID="rdpProcessedFrom" runat="server" Width="120px">
                                                <DateInput ID="diProcesfrm" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="3">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                        <td valign="top" align="center" style="width: 50px">
                                            <asp:Label ID="lblHdrThrough" runat="server" Text="Through">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 450px">
                                            <telerik:RadDatePicker ID="rdpProcThrough" runat="server" Culture="en-US" Width="120px">
                                                <DateInput ID="diProcTHrough" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="4">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                                            <asp:Label ID="lblAuditor" runat="server" Text="Auditor">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 170px">
                                            <telerik:RadComboBox ID="rcbAuditor" runat="server" MarkFirstMatch="true" Width="130px"
                                                TabIndex="5" AutoPostBack="false" EnableLoadOnDemand="true" Filter="StartsWith"
                                                HighlightTemplatedItems="true" OnClientItemsRequesting="rcbAuditor_OnClientItemsRequesting"
                                                DropDownWidth="390px" OnClientSelectedIndexChanged="rcbAuditor_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbAuditor_OnClientDropDownClosed" OnClientKeyPressing="AuditDetail_OnClientKeyPressing">
                                                <HeaderTemplate>
                                                    <table width="360px">
                                                        <tr>
                                                            <th align="left" style="width: 100px">
                                                                UserName
                                                            </th>
                                                            <th align="left" style="width: 130px">
                                                                First Name
                                                            </th>
                                                            <th align="left" style="width: 130px">
                                                                Last Name
                                                            </th>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                        <table width="360px">
                                            <tr>
                                                <td align="left" style="width: 100px">
                                                    #= Text #
                                                </td>
                                                <td align="left" style="width: 130px">
                                                    #= Attributes.first_name #     
                                                </td>
                                                <td align="left" style="width: 130px">
                                                    #= Attributes.last_name #     
                                                </td>                                                             
                                            </tr>
                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="AuditDetails.aspx" Method="GetAuditor">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 500px">
                                            <telerik:RadTextBox ID="rtbAuditorName" runat="server" Width="320px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                        <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                                            <asp:Label ID="lblExaminer" runat="server" Text="Examiner">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 170px">
                                            <telerik:RadComboBox ID="rcbExaminer" runat="server" MarkFirstMatch="true" Width="130px"
                                                EnableLoadOnDemand="true" AutoPostBack="false" Filter="StartsWith" HighlightTemplatedItems="true"
                                                TabIndex="6" DropDownWidth="390px" OnClientKeyPressing="AuditDetail_OnClientKeyPressing"
                                                OnClientItemsRequesting="rcbExaminer_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbExaminer_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbExaminer_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table width="360px">
                                                        <tr>
                                                            <th align="left" style="width: 100px">
                                                                UserName
                                                            </th>
                                                            <th align="left" style="width: 130px">
                                                                First Name
                                                            </th>
                                                            <th align="left" style="width: 130px">
                                                                Last Name
                                                            </th>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                        <table width="360px">
                                            <tr>
                                                <td align="left" style="width: 100px">
                                                    #= Text #
                                                </td>
                                                <td align="left" style="width: 130px">
                                                    #= Attributes.first_name #     
                                                </td>
                                                <td align="left" style="width: 130px">
                                                    #= Attributes.last_name #     
                                                </td>                                                             
                                            </tr>
                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="AuditDetails.aspx" Method="GetAuditor">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 500px">
                                            <telerik:RadTextBox ID="rtbExaminerName" runat="server" Width="320px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                        <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                                            <asp:Label ID="lblPrelogger" runat="server" Text="Prelogger">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 170px">
                                            <telerik:RadComboBox ID="rcbPreloggers" runat="server" MarkFirstMatch="true" Width="130px"
                                                EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                                TabIndex="7" Filter="StartsWith" DropDownWidth="390px" OnClientKeyPressing="AuditDetail_OnClientKeyPressing"
                                                OnClientItemsRequesting="rcbPreloggers_OnClientItemsRequesting" OnClientSelectedIndexChanged="rcbPreloggers_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbPreloggers_OnClientDropDownClosed">
                                                <HeaderTemplate>
                                                    <table width="360px">
                                                        <tr>
                                                            <th align="left" style="width: 100px">
                                                                UserName
                                                            </th>
                                                            <th align="left" style="width: 130px">
                                                                First Name
                                                            </th>
                                                            <th align="left" style="width: 130px">
                                                                Last Name
                                                            </th>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                        <table width="360px">
                                            <tr>
                                                <td align="left" style="width: 100px">
                                                    #= Text #
                                                </td>
                                                <td align="left" style="width: 130px">
                                                    #= Attributes.first_name #     
                                                </td>
                                                <td align="left" style="width: 130px">
                                                    #= Attributes.last_name #     
                                                </td>                                                             
                                            </tr>
                                        </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="AuditDetails.aspx" Method="GetAuditor">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                        </td>
                                        <td valign="top" align="left" style="width: 500px">
                                            <telerik:RadTextBox ID="rtbPreloggerName" runat="server" Width="320px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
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
                                        <td valign="top" align="left" style="width: 100px; padding-left: 30px">
                                            <asp:Label ID="lblGroup" runat="server" Text="Group">
                                            </asp:Label>
                                        </td>
                                        <td valign="top" align="left" style="width: 170px">
                                            <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                        </td>
                                        <td valign="top" align="left" style="width: 500px">
                                            <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="320px" ReadOnly="true"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top" align="center" style="width: 400px; padding-top: 25px">
                    <telerik:RadButton ID="rbPrint" runat="server" Text=" Print" ValidationGroup="vgAuditDetails"
                        ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking" TabIndex="9">
                    </telerik:RadButton>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfGrpID" runat="server" />
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:Button ID="btnHidden" runat="server" OnClientClick="return false" Style="display: none" />
                      <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />       
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
