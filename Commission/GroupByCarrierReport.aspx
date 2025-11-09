<%@ Page Language="VB" AutoEventWireup="false" CodeFile="GroupByCarrierReport.aspx.vb"
    Inherits="Commission_GroupByCarrierReport" %>

<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmGropupCarrier" runat="server">
    <telerik:RadScriptManager ID="rsmGroupCarrReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpGroupByCarrier" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbGroupByCarrier" runat="server">
            <script type="text/javascript">

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                }

                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbCarrier.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                    if (sender.get_text() == "Select") {
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
                }

                function rcbParties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbCarrier.ClientID %>").set_value("");
                    }
                }

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode() == 8)) {
                        args.set_cancel(true);
                    }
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

                // Added by Vignesh Babu.S.S on 10-21-2016 To Generate the Report File and Client Validation Checking -- Start
                function rbGroupByCarrierPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgCommGroupParty")) {
                        args.set_cancel(true);
                    }
                    else {
                        $find('<%= ralpGroupByCarrier.ClientID %>').show('<%= tblCommGroupByCarrierReport.ClientID %>');
                         var paramList = "+P_AS_OF_DATE=" + $find("<%= rdpDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                        "+P_CARRIER_PTY_ID=" + $find("<%= ucParties.ClientID %>" + "_rcbParties").get_value();
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                               var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                               var i;
                               for (i = 0; i < radioLength; i++) {
                                   if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                       if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                           PageMethods.RunGroupByCarrierReport(paramList, RunReportSuccess, RunReportFailure);
                                           break;
                                       }
                                       else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                           wsBackStage.GetReportFileName("comm_group_by_carrier", "DELIMITEDDATA", paramList, RunReportSuccess, RunReportFailure);
                                           break;
                                       }
                                   }
                               }
                           }
                           //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                           else {
                               if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                                   wsBackStage.GetReportFileName("comm_group_by_carrier", "DELIMITEDDATA", paramList, RunReportSuccess, RunReportFailure);
                               else
                                   PageMethods.RunGroupByCarrierReport(paramList, RunReportSuccess, RunReportFailure);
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
                    $find('<%= ralpGroupByCarrier.ClientID %>').hide('<%= tblCommGroupByCarrierReport.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpGroupByCarrier.ClientID %>').hide('<%= tblCommGroupByCarrierReport.ClientID %>');
                    alert(retval.get_message())
                }
                function getRadWindow() {
                    var oWindow = null;
                    if (window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                      oWindow = window.frameElement.radWindow;
                return oWindow;
                }
                // -- End
                
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCommGroupByCarrierReport" runat="server" cellspacing="5">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                </td>
                <td style="width: 100px" valign="top">
                    <UC:ucParties ID="ucParties" runat="server" />
                </td>
                <td width="30px" valign="top">
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbCarrier" runat="server" Width="330px" Wrap="false" ReadOnly="true"
                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <asp:Label ID="lblDate" runat="server" Text="As Of Date"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadDatePicker ID="rdpDate" runat="server" Width="100px" MinDate="01-01-1800"
                        MaxDate="01-01-3000">
                        <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblDescStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="rdpDate"
                        ValidationGroup="vgCommGroupParty" Display="Dynamic" ErrorMessage="Please select As of Date"
                        ForeColor="Red"></asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbGroupByCarrierPrint" runat="server" Text="Print" AutoPostBack="false"
                        ToolTip="Enter value for Print" TabIndex="3" ValidationGroup="vgCommGroupParty"
                        OnClientClicking="rbGroupByCarrierPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
         <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
