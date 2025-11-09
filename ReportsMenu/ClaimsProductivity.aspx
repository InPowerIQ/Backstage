<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsProductivity.aspx.vb"
    Inherits="ReportsMenu_ClaimsProductivity" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmClaimAnalysis" runat="server">
        <telerik:RadScriptManager ID="rsmClaimAnalysis" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimAnalysis" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsClaimsProductivity" runat="server">
                <script type="text/javascript">                   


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


                    function rcbUser_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("FullName"));
                        }
                        else {
                            $find("<%= rtbName.ClientID %>").set_value("ALL USERS")
                        }
                    }


                    function rcbUser_OnClientTextChange(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                            $find("<%= rtbName.ClientID %>").set_value("ALL USERS")

                        }
                    }

                    function ClaimsProductivity_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbUser_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rbReportOnStatus_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("ValClaimProd")) {
                            args.set_cancel(true);
                        }
                    }

                    function rbReportOnClaim_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("ValClaimProd")) {
                            args.set_cancel(true);
                        }
                    }

                    function rbReportOnStatusWithClaimsNum_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("ValClaimProd")) {
                            args.set_cancel(true);
                        }
                    }

                    function rbReportOnClaim_OnClientClicked(sender, args) {
                        if ($find("<%= rtbName.ClientID %>").get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("ALL USERS");
                        }
                        $find("<%= ralpClaimAnalysis.ClientID%>").show("<%= tblclmproductivity.ClientID%>");
                        var parmValue = "";
                        var User = $find("<%= rcbUser.ClientID%>").get_value();
                        parmValue = "+P_ORG_USR_ID=" + User;
                        var fromdate = $find("<%= rdpFromDate.ClientID%>").get_selectedDate();
                        var todate = $find("<%= rdptoDate.ClientID%>").get_selectedDate();
                        var reporttype = $find("<%= rcbreporttype.ClientID%>").get_value();
                        if (fromdate != null) {
                            parmValue = parmValue + "+P_FROM_DATE=" + fromdate.format("dd-MMM-yy");
                        }
                        else {
                            parmValue = parmValue + "+P_FROM_DATE=";
                        }
                        if (todate != null) {
                            parmValue = parmValue + "+P_TO_DATE=" + todate.format("dd-MMM-yy");
                        }
                        else {
                            parmValue = parmValue + "+P_TO_DATE=";
                        }
                        parmValue = parmValue + "+P_REP_TYPE=" + reporttype;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimsProductivityReport("ClaimsProductivityByClaim", parmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("claims_productivity_by_claim", "PDF", parmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claims_productivity_by_claim", "PDF", parmValue, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunClaimsProductivityReport("ClaimsProductivityByClaim", parmValue, RunReportSuccess, RunReportFailure);

                            }
                        }
                    }

                    // ClaimsProductivity.trdx
                    function rbReportOnStatus_OnClientClicked(sender, args) {
                        if ($find("<%= rtbName.ClientID %>").get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("ALL USERS");
                        }
                        $find("<%= ralpClaimAnalysis.ClientID%>").show("<%= tblclmproductivity.ClientID%>");
                        var parmValue = "";
                        var User = $find("<%= rcbUser.ClientID%>").get_value();
                        parmValue = "+P_ORG_USR_ID=" + User;
                        var fromdate = $find("<%= rdpFromDate.ClientID%>").get_selectedDate();
                        var todate = $find("<%= rdptoDate.ClientID%>").get_selectedDate();
                        var reporttype = $find("<%= rcbreporttype.ClientID%>").get_value();
                        if (fromdate != null) {
                            parmValue = parmValue + "+P_FROM_DATE=" + fromdate.format("dd-MMM-yy");
                        }
                        else {
                            parmValue = parmValue + "+P_FROM_DATE=";
                        }
                        if (todate != null) {
                            parmValue = parmValue + "+P_TO_DATE=" + todate.format("dd-MMM-yy");
                        }
                        else {
                            parmValue = parmValue + "+P_TO_DATE=";
                        }
                        parmValue = parmValue + "+P_REP_TYPE=" + reporttype;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunClaimsProductivityReport("ClaimsProductivity", parmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("claims_productivity", "PDF", parmValue, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("claims_productivity", "PDF", parmValue, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunClaimsProductivityReport("ClaimsProductivity", parmValue, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                    //Added by Suresh Kannan.R on 17-Aug-2020 to get Report Output fileName via procedure for ClaimsProductivityXls
                    function rbReportOnStatusWithClaimsNum_OnClientClicked(sender, args) {
                        if ($find("<%= rtbName.ClientID %>").get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("ALL USERS");
                        }
                        $find("<%= ralpClaimAnalysis.ClientID%>").show("<%= tblclmproductivity.ClientID%>");
                        var User = $find("<%= rcbUser.ClientID%>").get_value();
                        var fromdate = $find("<%= rdpFromDate.ClientID%>").get_selectedDate();
                        var todate = $find("<%= rdptoDate.ClientID%>").get_selectedDate();
                        var reporttype = $find("<%= rcbreporttype.ClientID%>").get_value();
                        if (fromdate != null) {
                            fromdate = fromdate.format("dd-MMM-yy");
                        }
                        else {
                            fromdate = "";
                        }
                        if (todate != null) {
                            todate = todate.format("dd-MMM-yy");
                        }
                        else {
                            todate = "";
                        }
                        PageMethods.CallTRDXStoredProcedure(User, fromdate, todate, reporttype, RunReportSuccess, RunReportFailure);
                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find('<%=rbfile.ClientID %>').click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                            return false;
                        }
                        $find('<%= ralpClaimAnalysis.ClientID %>').hide('<%= tblclmproductivity.ClientID %>');

                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpClaimAnalysis.ClientID %>').hide('<%= tblclmproductivity.ClientID %>');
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

                    function rcbUser_OnClientItemsRequested(sender, args) {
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
                                        alert(sender.get_items().getItem(0).Attributes("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }


                </script>
            </telerik:RadScriptBlock>
            <table id="tblclmproductivity" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr id="90px">
                                <td align="left" valign="top">
                                    <asp:Label ID="lblUserName" Width="100px" runat="server" Text="User"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbUser" MarkFirstMatch="true" Width="160px" DropDownWidth="470px"
                                        TabIndex="1" AutoPostBack="false" OnClientKeyPressing="ClaimsProductivity_OnClientKeyPressing"
                                        OnClientItemsRequesting="rcbUser_OnClientItemsRequesting" Filter="StartsWith"
                                        OnClientTextChange="rcbUser_OnClientTextChange" EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true"
                                        OnClientItemsRequested="rcbUser_OnClientItemsRequested" OnClientSelectedIndexChanged="rcbUser_SelectedIndexChanged"
                                        runat="server">
                                        <WebServiceSettings Path="ClaimsProductivity.aspx" Method="GetClaimProductivity">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table width="470px">
                                                <tr>
                                                    <td align="left">
                                                        <asp:Label ID="lblUserName" Width="150px" runat="server" Text="User Name"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblLastName" Width="150px" runat="server" Text="Last Name"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblFirstName" Width="150px" runat="server" Text="First Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table  width="470px">
                                                        <tr>
                                                            <td align="left" style="width: 150px;">
                                                               #= Text #
                                                            </td>
                                                            <td align="left" style="width: 150px;">
                                                                #= Attributes.Last_Name #     
                                                            </td>
                                                             <td align="left" style="width: 150px">
                                                                #= Attributes.First_Name #     
                                                            </td>
                                                        </tr>
                                                    </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                </td>
                                <td align="left" valign="top" colspan="2">
                                    <asp:Label ID="lblName" runat="server" Text="Name" Width="50px"></asp:Label>
                                    <telerik:RadTextBox ID="rtbName" runat="server" ReadOnly="True" Width="350px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" LabelWidth="140px" Resize="None">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblTransactionFromDate" Width="100px" runat="server" Text="Transaction From"></asp:Label>
                                </td>
                                <td align="left" width="160px" valign="top">
                                    <telerik:RadDatePicker ID="rdpFromDate" runat="server" Width="100px">
                                        <DateInput ID="diFromdate" runat="server" TabIndex="2" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress=" RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblFromDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                        ValidationGroup="ValClaimProd" Display="Dynamic" ErrorMessage="Please select from date"
                                        ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                                <td valign="top" style="width: 0px;">
                                    <asp:Label ID="lblToDate" Width="50px" runat="server" Text="Through "> </asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <telerik:RadDatePicker ID="rdptoDate" runat="server" Width="100px">
                                        <DateInput ID="diTodate" runat="server" TabIndex="3" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress=" RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblToDateMan" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                        ValidationGroup="ValClaimProd" InitialValue="" ErrorMessage="Please select To Date"
                                        ForeColor="Red" Display="Dynamic">
                                    </asp:RequiredFieldValidator>
                                    <asp:CompareValidator ID="CVToDate" runat="server" Type="Date" ControlToValidate="rdptoDate"
                                        ControlToCompare="rdpFromDate" Operator="GreaterThanEqual" ErrorMessage="</br>Please Check the Date Range"
                                        Display="Dynamic" Font-Bold="false" ForeColor="Red" ValidationGroup="ValClaimProd">             
                                    </asp:CompareValidator>
                                </td>
                            </tr>
                            <tr>
                                <td align="left" valign="top">
                                    <asp:Label ID="lblReportOrderBy" Width="100px" runat="server" Text="Report Order By"></asp:Label>
                                </td>
                                <td align="left" valign="top">
                                    <telerik:RadComboBox ID="rcbreporttype" runat="server" EmptyMessage="Select" Width="160px"
                                        TabIndex="4" SelectedValue='<%# Bind("ReportOrderBy") %>' Filter="StartsWith"
                                        MarkFirstMatch="true" OnClientKeyPressing="ClaimsProductivity_OnClientKeyPressing">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Status-User-Txn Date" Value="2" Selected="true" />
                                            <telerik:RadComboBoxItem Text="User-Txn Date-Status" Value="1" />
                                        </Items>
                                    </telerik:RadComboBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tblReportOnStatus" runat="server" width="100%">
                            <tr>
                                <td align="right" width="100px">
                                    <telerik:RadButton ID="rbReportOnStatusWithClaim" runat="server" Text="Report On Status w/Claim#" TabIndex="5"
                                        ToolTip="Enter value for Report On Status With claims Number" OnClientClicking="rbReportOnStatusWithClaimsNum_OnClientClicking"
                                        OnClientClicked="rbReportOnStatusWithClaimsNum_OnClientClicked" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td align="right" width="100px">
                                    <telerik:RadButton ID="rbReportOnStatus" runat="server" Text="Report On Status" TabIndex="6"
                                        ToolTip="Enter value for Report On Status" OnClientClicking="rbReportOnStatus_OnClientClicking"
                                        OnClientClicked="rbReportOnStatus_OnClientClicked" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                                <td align="left" width="350px">
                                    <telerik:RadButton ID="rbReportOnClaim" runat="server" Text="Report On Claim" TabIndex="7"
                                        ToolTip="Enter value for Report On Claim" OnClientClicking="rbReportOnClaim_OnClientClicking"
                                        OnClientClicked="rbReportOnClaim_OnClientClicked" AutoPostBack="false">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
