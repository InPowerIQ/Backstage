<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CarrierExceptionReport.aspx.vb"
    Inherits="Reconciliation_CarrierExceptionReport" %>

<%@ Register Src="~/Tools/ucReconciliationGroup.ascx" TagName="ucReconciliationGroup"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="CarrierExceptionReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCarrierExceptionReport" runat="server" AsyncPostBackTimeout="9000" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCarrierExceptionReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbCarrierExceptionReport" runat="server">
                <script type="text/javascript" language="javascript">

                     function pageLoad() {
                         $find("<%=rbprintpdf.ClientID %>").set_enabled(false);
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

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        $find("<%=rbprintpdf.ClientID %>").set_enabled(true);
                        if (sender.get_value() == "") {
                            $find("<%= rtbName.ClientID %>").set_value("");
                            document.getElementById("<%= hfCarGroupId.ClientID %>").value = "";
                            $find("<%=rbprintpdf.ClientID %>").set_enabled(false);
                        }
                    }


                    function rcbGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                            document.getElementById("<%= hfCarGroupId.ClientID %>").value = sender.get_value();
                        }
                    }

                    function preventBackSpaceTemp(sender, e) {
                        if (sender.readOnly) {
                            var evt = e || widnow.event;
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
                    function getRadWindow() {
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                    function rbprintpdf_OnClientClicked(sender, args) {
                        $find('<%= ralpCarrierExceptionReport.ClientID %>').show('<%= tblCarrierExceptionReport.ClientID %>');
                        var grpid = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                        var param = "+P_GRP_ID=" + grpid + "+P_CALLING_TYPE=SCREEN+P_THRESHOLD_AMT=" + "0" + "+P_THRESHOLD_PERECENTAGE=" + "0" + "+P_EXCEL_FLAG=" + "N";

                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.CarrierExceptionSummary("pdf",param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("carrier_exception_summary", "PDF", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("carrier_exception_summary", "PDF", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.CarrierExceptionSummary("pdf",param, RunReportSuccess, RunReportFailure);
                            }
                        }

                    }

                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find('<%= ralpCarrierExceptionReport.ClientID %>').hide('<%= tblCarrierExceptionReport.ClientID %>');
                            $find("<%= rbFile.ClientID %>").click();
                        }
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpCarrierExceptionReport.ClientID %>').hide('<%= tblCarrierExceptionReport.ClientID %>');
                        alert(retval.get_message());
                    }

                    function rbprintexcel_OnClientClicked(sender, args) {
                        $find('<%= ralpCarrierExceptionReport.ClientID %>').show('<%= tblCarrierExceptionReport.ClientID %>');
                        var grpid = $find("<%= ucReconciliationGroup.ClientID %>" + "_rcbGroup").get_value();
                        var param = "+P_GRP_ID=" + grpid + "+P_CALLING_TYPE=SCREEN+P_THRESHOLD_AMT=" + "0" + "+P_THRESHOLD_PERECENTAGE=" + "0" + "+P_EXCEL_FLAG=" + "Y";
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.CarrierExceptionSummary("xlsx",param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("carrier_exception_summary", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("carrier_exception_summary", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.CarrierExceptionSummary("xlsx",param, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblCarrierExceptionReport" runat="server" style="table-layout: fixed; height:50px;">
                <tr>
                    <td width="50px">
                        <asp:Label ID="lblGroup" runat="server" Text="Group">
                        </asp:Label>
                    </td>
                    <td align="left" width="150px">
                        <UC:ucReconciliationGroup ID="ucReconciliationGroup" runat="server"></UC:ucReconciliationGroup>
                    </td>
                    <td align="left">
                        <telerik:RadTextBox ID="rtbName" runat="server" Text="" Width="300px" TabIndex="2"
                            ReadOnly="true" ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="preventBackSpaceTemp(this,event);">
                        </telerik:RadTextBox>
                        <telerik:RadButton ID="rbprintpdf" runat="server" Text="Print ( pdf )" ToolTip="Enter value for Print( pdf )"
                            TabIndex="3" OnClientClicked="rbprintpdf_OnClientClicked" AutoPostBack="false">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbprintexcel" runat="server" Text="Print ( Excel )" ToolTip="Enter value for Print( Excel )"
                            TabIndex="4" OnClientClicked="rbprintexcel_OnClientClicked" AutoPostBack="false">
                        </telerik:RadButton>
                        <asp:HiddenField ID="hfCarGroupId" runat="server" />
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfParam" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        </div>
    </form>
</body>
</html>
