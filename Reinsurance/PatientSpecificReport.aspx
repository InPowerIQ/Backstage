<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PatientSpecificReport.aspx.vb"
    Inherits="Reinsurance_PatientSpecificReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<%@ Register Src="~/Tools/ucReinsuranceReport.ascx" TagName="ucReinsuranceReport"
    TagPrefix="uc" %>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPatientSpecReport" runat="server">
    <div>
        <telerik:RadAjaxLoadingPanel ID="ralpPatientSpecReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptManager ID="rsmPatientSpecReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadScriptBlock ID="rsbPatientSpecReport" runat="server">
            <script type="text/javascript" language="javascript">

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

                function rbPrint_OnClientClicking(sender, args) {
                    var TRY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfTryID").value;
                    var RAG_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfRagID").value;
                    var PTY_ID = document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_hfPtyID").value;
                    var chkShowOnly = ((document.getElementById("<%= ucReinsuranceReport.ClientID %>" + "_chkShowOnly").checked == true) ? "Y" : "N");

                    $find("<%= ralpPatientSpecReport.ClientID%>").show("<%= tblPatientSpecReport.ClientID%>");
                    var param = "+cg$p_P_TRY_ID=" + TRY_ID + "+cg$p_P_RAG_ID=" + RAG_ID + "+cg$p_P_PTY_ID=" + PTY_ID + "+cg$p_P_UNFILED_FLAG=" + chkShowOnly;
                    var paramlist = "+P_RAG_ID=" + RAG_ID + "+P_PTY_ID=" + PTY_ID + "+P_UNFILED_FLAG=" + chkShowOnly;
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunPatientSpecificReport(paramlist, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("spec_emp", "PDF", param, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                    else {
                         if (document.getElementById("<%=hfDefaultToTrdx.ClientID %>").value == "N") {
                             wsBackStage.GetReportFileName("spec_emp", "PDF", param, RunReportSuccess, RunReportFailure);
                         }
                         else {
                             PageMethods.RunPatientSpecificReport(paramlist, RunReportSuccess, RunReportFailure);
                         }
                    }

                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        document.getElementById('<%= rbFile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPatientSpecReport.ClientID%>").hide("<%= tblPatientSpecReport.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPatientSpecReport.ClientID%>").hide("<%= tblPatientSpecReport.ClientID%>");
                    alert(retval.get_message());
                }
                function getRadWindow() {
                    var oWindow = null;
                    if (Window.radWindow)
                        oWindow = window.radWindow;
                    else if (window.frameElement.radWindow)
                        oWindow = window.frameElement.radWindow;
                    return oWindow;
                }
            
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPatientSpecReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <uc:ucReinsuranceReport ID="ucReinsuranceReport" runat="server" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" AutoPostBack="false"
                                    TabIndex="6" ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">                           
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
         <asp:HiddenField ID="hfDefaultToTrdx" runat="server" /> 
    </div>
    </form>
</body>
</html>
