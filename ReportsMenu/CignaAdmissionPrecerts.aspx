<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CignaAdmissionPrecerts.aspx.vb"
    Inherits="ReportsMenu_CignaAdmissionPrecert" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCignaAdmissionPrecert" runat="server">
    <telerik:RadAjaxLoadingPanel ID="ralpCignaAdmPercerts" runat="server" />
    <div>
        <telerik:RadScriptManager ID="rsmCignaAdmissionPrecert" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbCignaAdmissionPrecert" runat="server">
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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function rdpReceivedFromDate_OnValueChanged(sender, args) {
                    if (sender.get_selectedDate() != null) {
                        $find("<%=rdpToDate.ClientID %>").get_dateInput().set_value(sender.get_selectedDate().format("MM-dd-yyyy"));
                    }
                    else {
                        $find("<%=rdpToDate.ClientID %>").get_dateInput().set_value("");
                    }
                }

                function rbGenerateReport_OnClientClicked(sender, args) {
                 var fromdate = ($find("<%= rdpReceivedFromDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpReceivedFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "";
                    if (fromdate != "") {
                        $find("<%= ralpCignaAdmPercerts.ClientID %>").show("<%=tblCignaAdmissionPrecert.ClientID %>");                        
                        var paralist = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + (($find("<%= rdpToDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "");                        
                         if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                             var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                             var i;
                             for (i = 0; i < radioLength; i++) {
                             if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCignaAdmissionPrecert(paralist,"CignaAdmissionPrecert", RunReportSuccess, RunReportFailure);
                                break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("cigna_admission_precert", "PDF", paralist, RunReportSuccess, RunReportFailure);
                                break;
                                }
                             }
                             }
                        }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("cigna_admission_precert", "PDF", paralist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunCignaAdmissionPrecert(paralist,"CignaAdmissionPrecert", RunReportSuccess, RunReportFailure);
                            }
                         }         
                    }
                }
                function rbGenerateServiceReport_OnClientClicked() {
                    var fromdate = ($find("<%= rdpReceivedFromDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpReceivedFromDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "";
                    if (fromdate != "") {
                        $find("<%= ralpCignaAdmPercerts.ClientID %>").show("<%=tblCignaAdmissionPrecert.ClientID %>");                        
                        var paralist = "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + (($find("<%= rdpToDate.ClientID%>").get_selectedDate() != null) ? $find("<%= rdpToDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy") : "");                        
                        PageMethods.RunCignaAdmissionPrecert(paralist,"CignaServicePrecerts", RunReportSuccess, RunReportFailure);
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
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }
                    $find('<%= ralpCignaAdmPercerts.ClientID %>').hide('<%= tblCignaAdmissionPrecert.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpCignaAdmPercerts.ClientID %>').hide('<%= tblCignaAdmissionPrecert.ClientID %>');
                    alert(retval.get_message());
                }   
                      
            </script>
        </telerik:RadScriptBlock>
        <table id="tblCignaAdmissionPrecert" runat="server" style="table-layout: fixed"> 
            <tr>
                <td width="120px" valign="top">
                    <asp:Label ID="lblReceivedFromDate" runat="server" Text="Received From Date"></asp:Label>
                </td>
                <td valign="top" width="150px">
                    <telerik:RadDatePicker ID="rdpReceivedFromDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                         Width="100px" MinDate="01-01-1900" MaxDate="01-01-3000">
                        <DateInput ID="diFromDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                            <ClientEvents OnValueChanged="rdpReceivedFromDate_OnValueChanged" />
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <asp:RequiredFieldValidator ID="rfvReceivedFromDate" runat="server" ControlToValidate="rdpReceivedFromDate"
                        Display="Dynamic" ErrorMessage="<br/> Please select received date " ForeColor="Red"
                        ValidationGroup="valDate">
                    </asp:RequiredFieldValidator>
                </td>
                <td valign="top" width="50px">
                    <asp:Label ID="lblToDate" runat="server" Text="To date">
                    </asp:Label>
                </td>
                <td valign="top" width="170px">
                    <telerik:RadDatePicker ID="rdpToDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                         Width="100px" MinDate="01-01-1900" MaxDate="01-01-3000">
                        <DateInput ID="diToDate" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="2">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:CompareValidator ID="cvTo" runat="server" ControlToValidate="rdpToDate" Display="Dynamic"
                        ControlToCompare="rdpReceivedFromDate" Operator="GreaterThanEqual" ErrorMessage="<br/> Please check the date range"
                        ForeColor="Red" ValidationGroup="valDate"></asp:CompareValidator>
                </td>
            </tr>
            </table>
        <table style="white-space:nowrap;">
            <tr>
                <td width="50px" height="30px">
                </td>
                <td height="30px" align="right">
                    <telerik:RadButton ID="rbGenerateReport" runat="server" TabIndex="3" ValidationGroup="valDate"
                        ToolTip="Enter value for Generate Report" Text="Generate Admission Report" OnClientClicked="rbGenerateReport_OnClientClicked">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </td>
                
                <td>
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                </td>
                <td>
                    <telerik:RadButton ID="rbGenerateServiceReport" ValidationGroup="valDate" ToolTip="Enter value for Generate Service Report"
                      OnClientClicked="rbGenerateServiceReport_OnClientClicked"  runat="server" Text="Generate Service Report">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
