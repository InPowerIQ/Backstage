<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BillingRateExceptionReport.aspx.vb"
    Inherits="ReportsMenu_BillingRateExceptionReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmBillingRateExceptionReport" runat="server">
    <telerik:RadScriptManager ID="rsmBillingRateExceptionReport" runat="server" EnablePageMethods ="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBillingRateExceptionReport" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsBillingRateExceptionReport" runat="server">
            <script type="text/javascript" language="javascript">
              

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

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });


                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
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

                function rbReport_OnClientClicked(sender, args) {
                    if ($find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate() != null) {
                        $find('<%= ralpBillingRateExceptionReport.ClientID %>').show('<%= tblBillingRateExceptionReport.ClientID %>');
                        var paramlist = "+P_AS_OF_DATE=" + $find("<%= rdpEffectiveDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunBillingRateExceptionReport(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("billing_rate_exception", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("billing_rate_exception", "PDF", paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                            else {
                                PageMethods.RunBillingRateExceptionReport(paramlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                            }
                        }
                    }
                }

                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();

                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }

                    $find('<%= ralpBillingRateExceptionReport.ClientID %>').hide('<%= tblBillingRateExceptionReport.ClientID %>');
                }


                function GetReportFileNameFailure(retval) {
                    $find('<%= ralpBillingRateExceptionReport.ClientID %>').hide('<%= tblBillingRateExceptionReport.ClientID %>');
                    alert(retval.get_message());
                }

                                         
            </script>
        </telerik:RadScriptBlock>
        <table id="tblBillingRateExceptionReport" runat="server">
            <tr>
                <td valign="top" align="left" width="160px">
                    <asp:Label ID="lblEffectiveDate" runat="server" Text="Plan & Rate Effective As of : "></asp:Label>
                </td>
                <td valign="top" align="left">
                    <telerik:RadDatePicker ID="rdpEffectiveDate" runat="server" Width="110px" MaxDate="01-01-3000" MinDate="01-01-1800">
                        <DateInput ID="diEffectiveDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                            TabIndex="1">
                        </DateInput>
                    </telerik:RadDatePicker>
                    <asp:Label ID="lblManEffectiveDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                    <br />
                    <asp:RequiredFieldValidator ID="rfvEffectiveDate" runat="server" ControlToValidate="rdpEffectiveDate"
                        ValidationGroup="valEffectiveDate" Display="Dynamic" ErrorMessage="<br />Please Enter the Plans & Rate Effective Date"
                        ForeColor="Red">
                    </asp:RequiredFieldValidator>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td align="right" valign="middle" height="30px" width="200">
                    <telerik:RadButton ID="rbReport" runat="server" Text="Print" TabIndex="2" ValidationGroup="valEffectiveDate"
                        OnClientClicked="rbReport_OnClientClicked">
                    </telerik:RadButton>
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfReportName" runat="server" Value="" />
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
