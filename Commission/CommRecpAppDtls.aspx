<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommRecpAppDtls.aspx.vb"
    Inherits="Commission_CommRecpAppDtls" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCommRecApp" runat="server">
    <telerik:RadScriptManager ID="rsmCommRecpAppDtls" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCommRecpAppDtls" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCommRecpAppDtls" runat="server">
        <ClientEvents OnRequestStart="ramCommRecpAppDtls_OnRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblCommRecpAppDtls">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblCommRecpAppDtls" LoadingPanelID="ralpCommRecpAppDtls" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbCommRecpAppDtls" runat="server">
            <script type="text/javascript">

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

                function ramCommRecpAppDtls_OnRequestStart(sender, args) {
                    if (args.get_eventTarget().indexOf("rbPrint") >= 0) {
                        args.set_enableAjax(false);
                    }

                }

                function rcbReportType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_text(sender.get_highlightedItem().get_text());


                        }
                    }

                }

                // Added By Reshma.R on 20-Oct-2016 ---------Start
                function rbPrint_OnClientClicking(sender, args) {                    
                    $find("<%= ralpCommRecpAppDtls.ClientID%>").show("<%= tblCommRecpAppDtls.ClientID%>");
                    var paramList = "+P_REC_APPLY_AMT_TYPE=" + $find("<%= rcbReportType.ClientID %>").get_value();                    
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                    PageMethods.RunCommRecpAppDtlsReport(paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                    wsBackStage.GetReportFileName("comm_receipt_apply_detail", "PDF", paramList, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            }
                        }
                    }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                            wsBackStage.GetReportFileName("comm_receipt_apply_detail", "PDF", paramList, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunCommRecpAppDtlsReport(paramList, RunReportSuccess, RunReportFailure);
                        }
                    }
                    
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpCommRecpAppDtls.ClientID%>").hide("<%= tblCommRecpAppDtls.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpCommRecpAppDtls.ClientID%>").hide("<%= tblCommRecpAppDtls.ClientID%>");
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
                // ------End

            </script>
        </telerik:RadScriptBlock>
        <table id="tblCommRecpAppDtls" runat="server" width="15%" cellpadding="5">
            <tr>
                <td valign="top" style="white-space: nowrap; width: 2%" height="40px">
                    <asp:Label ID="lblReportType" runat="server" Text="Report Type"></asp:Label>
                </td>
                <td style="width: 5%" valign="top">
                    <telerik:RadComboBox ID="rcbReportType" runat="server" Width="200px" Filter="StartsWith"
                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="1" OnClientKeyPressing="rcbReportType_OnClientKeyPressing">
                        <Items>
                            <telerik:RadComboBoxItem Text="Partially Applied" Value="P" />
                            <telerik:RadComboBoxItem Text="All Receipts" Value="A" />
                            <telerik:RadComboBoxItem Text="Open Receipts Only" Value="O" Selected="true" />
                            <telerik:RadComboBoxItem Text="Fully Applied" Value="C" />
                        </Items>
                    </telerik:RadComboBox>
                </td>
                <td valign="top">
                    <telerik:RadButton ID="rbPrint" AutoPostBack="false" runat="server" Text="Print" TabIndex="2" OnClientClicking="rbPrint_OnClientClicking">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </div>
    </form>
</body>
</html>
