<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ActualVsProjectedReceivables.aspx.vb"
    Inherits="Commission_ActualVsProjectedReceivables" %>

<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmActualProj" runat="server">
    <telerik:RadScriptManager ID="rsmActualVsProjRec" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpActualProj" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramActProjRec" runat="server">
        <ClientEvents OnRequestStart="onRequestStart" />
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblProjRec">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblActProjRec" LoadingPanelID="ralpActualProj" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <div>
        <telerik:RadScriptBlock ID="rsbProjRec" runat="server">
            <script type="text/javascript">
                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });

                }

                function cvGroupParties_ClientValidationFunction(sender, args) {
                    var rcbGroup = $find(sender.id.replace("cvGroupParties", "ucParties_rcbParties"));

                    if (rcbGroup.get_value() == "") {
                        args.IsValid = false;
                    }
                    else {

                        args.IsValid = true;
                    }

                }
                function rcbParties_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbAgent.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                    if (sender.get_text() == "Select") {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                    }

                }

                function rcbGroupParties_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {

                        $find("<%= rtbAgent.ClientID %>").set_value("");
                    }
                }
                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbPrint") >= 0)) {
                        args.set_enableAjax(false);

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

                //Added by Poorna.K (10-20-2016) --- Begin
                function rbPrint_OnClientClicking(sender, args) {                   
                        if ($find("<%= ucParties.ClientID%>" + "_rcbParties").get_value() != "") {
                        $find("<%= ralpActualProj.ClientID%>").show("<%= tblActProjRec.ClientID%>");                       
                        var paramlist = "+P_AGENT_PTY_ID=" + $find("<%= ucParties.ClientID%>" + "_rcbParties").get_value();

                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunActualVsProjectedReceivablesReport(paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("comm_actual_vs_projected", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("comm_actual_vs_projected", "PDF", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunActualVsProjectedReceivablesReport(paramlist, RunReportSuccess, RunReportFailure);
                            }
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
                    $find("<%= ralpActualProj.ClientID%>").hide("<%= tblActProjRec.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpActualProj.ClientID%>").hide("<%= tblActProjRec.ClientID%>");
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
        <table id="tblActProjRec" runat="server" cellspacing="5">
            <tr>
                <td valign="top">
                    <asp:Label ID="lblAgent" runat="server" Text="Agent"></asp:Label>
                </td>
                <td style="width: 100px">
                    <UC:ucParties ID="ucParties" runat="server" />
                    <asp:TextBox ID="txtCommProjRec" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                    <asp:CustomValidator ID="cvGroupParties" runat="server" ControlToValidate="txtCommProjRec"
                        Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select Agent"
                        ClientValidationFunction="cvGroupParties_ClientValidationFunction"></asp:CustomValidator>
                </td>
                <td width="30px" valign="top">
                    <asp:Label ID="lblPartyStar" runat="server" Text="*" ForeColor="Red"></asp:Label>
                </td>
                <td valign="top">
                    <telerik:RadTextBox ID="rtbAgent" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                        TabIndex="20" onkeydown="PreventBackSpaceTemp(this, event);" ReadOnly="True">
                    </telerik:RadTextBox>
                </td>
            </tr>
            <tr>
                <td>
                </td>
                <td>
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="2" ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking"
                        wrap="false" AutoPostBack="false">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server"/>
        <telerik:RadButton ID="rbfile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
