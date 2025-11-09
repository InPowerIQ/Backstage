<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FundAllocationAdjustments.aspx.vb"
    Inherits="Commission_FundAllocationAdjustments" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmFundAllocAdj" runat="server">
        <telerik:RadScriptManager ID="rsmFundAllocAdj" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpFundAllocationAdj" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramFundAllocationAdj" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblFundAllocationAdj">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblFundAllocationAdj" LoadingPanelID="ralpFundAllocationAdj" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbFundAllocationAdj" runat="server">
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
            //Added by Poorna.K (11-08-2016) --- Begin
            //Added by Bilal.J  (01-08-2019) --- Changed Report path calling from New Server and Added Button for Legacy and New Technology Report Calling
            function rbFundadjPrint_OnClientClicking(sender, args) {                  
                $find("<%= ralpFundAllocationAdj.ClientID%>").show("<%= tblFundAllocation.ClientID%>"); 
                var paramList = "+P_AGENT_PTY_ID= ";
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                PageMethods.RunCommFund(RunReportSuccess, RunReportFailure);
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                wsBackStage.GetReportFileName("comm_fa_adj_trns", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                break; 
                            }
                        }
                    }
                }
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("comm_fa_adj_trns", "PDF", paramList, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.RunCommFund(RunReportSuccess, RunReportFailure);
                    }
                }
            }


            function RunReportSuccess(retval) {
                if (retval.split("|")[0] == "SUCCESS") {
                    document.getElementById("<%= hfParam.ClientID%>").value = retval.split("|")[1];
                    $find("<%= rbfile.ClientID%>").click();
                }
                else {
                    alert(retval.split("|")[1]);
                }
                $find("<%= ralpFundAllocationAdj.ClientID%>").hide("<%= tblFundAllocation.ClientID%>");
            }

            function RunReportFailure(retval) {
                $find("<%= ralpFundAllocationAdj.ClientID%>").hide("<%= tblFundAllocation.ClientID%>");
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

            // --- End

        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblFundAllocation" runat="server">
            <tr>
                <td height="50px" valign="top">
                    <telerik:RadButton ID="rbFundadjPrint" runat="server" Text="Print" Wrap="false" OnClientClicking="rbFundadjPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbfile" runat="server" Style="display: none;">
        </telerik:RadButton>
       <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
