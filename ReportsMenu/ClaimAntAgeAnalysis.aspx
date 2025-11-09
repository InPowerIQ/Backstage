<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimAntAgeAnalysis.aspx.vb"
    Inherits="ReportsMenu_ClaimAntAgeAnalysis" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimAntAgeAnalysis" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmClaimAntAgeAnalysis" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimAntAgeAnalysis" runat="server" BackgroundPosition="Center"
            IsSticky="false">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbClaimAntAgeAnalysis" runat="server">
            <script type="text/javascript" language="javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbGroupSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

               
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function cvGroup_ClientValidationFunction(sender, args) {
                    var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));

                    if (rcbGroup.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {
                        args.IsValid = true;
                    }
                }

                function PreventBackSpaceTemp(sender, e) {
                    if (sender.readOnly) {
                        var evt = e || window.event;
                        if (evt) {
                            var keyCode = evt.charcode || evt.keyCode;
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
                    if (!Page_ClientValidate("valDate")) {
                        args.set_cancel(true);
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
                function rbPrint_OnClientClicked(sender, args) {
                     if ($find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID%>").get_selectedDate() != null) {
                        $find("<%= ralpClaimAntAgeAnalysis.ClientID%>").show("<%= tblclaimsantageanalysis.ClientID%>");
                        var grp = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                        var paiddate = $find("<%= rdpPaidDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var todate = $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var param = "+P_GRP_ID=" + grp + "+P_PAID_DATE_FROM=" + paiddate + "+P_PAID_DATE_TO=" + todate;
                       
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.ClaimAntAgeAnalysis(param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("claimant_age_analysis", "PDF", param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }

                            }
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                     wsBackStage.GetReportFileName("claimant_age_analysis", "PDF", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.ClaimAntAgeAnalysis(param, RunReportSuccess, RunReportFailure);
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
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find('<%= ralpClaimAntAgeAnalysis.ClientID %>').hide('<%= tblclaimsantageanalysis.ClientID %>');

                }

                function RunReportFailure(retval) {
                    $find('<%= ralpClaimAntAgeAnalysis.ClientID %>').hide('<%= tblclaimsantageanalysis.ClientID %>');
                    alert(retval.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <table id="tblclaimsantageanalysis" runat="server">
            <tr>
                <td>
                    <table id="tblClaimAntAgeAnalysis" runat="server">
                        <tr>
                            <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                                <asp:Label ID="lblClaimAntAgeAnalysisParameters" runat="server" Text="ClaimAnt Age Analysis Parameters"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top" width="80px">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" wrap="false">
                                </asp:Label>
                            </td>
                            <td valign="top" width="180px">
                                <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                <asp:TextBox ID="txtGrpIDHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="txtGrpIDHidden"
                                    ValidationGroup="valDate" Display="Dynamic" ValidateEmptyText="true" ErrorMessage="Please choose a group"
                                    Font-Size="8pt" Font-Bold="false" Font-Names="verdana" ForeColor="Red" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td valign="top" width="140px">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                    onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table id="tblClaimAntAgeAnalysisReport" runat="server">
                        <tr>
                            <td width="80px" valign="top">
                                <asp:Label ID="lblPaidDateFrom" runat="server" Text=" Paid Dt from"></asp:Label>
                            </td>
                            <td valign="top" width="140px">
                                <telerik:RadDatePicker ID="rdpPaidDateFrom" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                     Width="100px">
                                    <DateInput ID="diPaidDateFrom" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvPaidDateFrom" runat="server" ControlToValidate="rdpPaidDateFrom"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter Paid date FROM" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" width="35px">
                                <asp:Label ID="lblToDate" runat="server" Text="To">
                                </asp:Label>
                            </td>
                            <td valign="top" width="170px">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                     Width="100px">
                                    <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        TabIndex="3">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblmandTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    Display="Dynamic" ErrorMessage="<br/> Please enter Paid date TO" ForeColor="Red"
                                    ValidationGroup="valDate">
                                </asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                                    ControlToCompare="rdpPaidDateFrom" Operator="GreaterThanEqual" ErrorMessage="<br/> Please check the date range"
                                    ForeColor="Red" ValidationGroup="valDate"></asp:CompareValidator>
                            </td>
                            <td>
                                <asp:HiddenField ID="hfGrpID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                            </td>
                            <td height="30px" align="right">
                                <telerik:RadButton ID="rbPrint" runat="server" TabIndex="4" ValidationGroup="valDate"
                                    OnClientClicked="rbPrint_OnClientClicked" OnClientClicking="rbPrint_OnClientClicking" Text="Print">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
                 <td>
                     <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
