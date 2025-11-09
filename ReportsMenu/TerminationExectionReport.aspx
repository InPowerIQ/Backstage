<%@ Page Language="VB" AutoEventWireup="false" CodeFile="TerminationExectionReport.aspx.vb"
    Inherits="ReportsMenu_TerminationExectionReport" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmTerminationExectionReport" runat="server">
    <telerik:RadScriptManager ID="rsmTerminationExectionReport" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpTerminationExectionReport" runat="server" BackgroundPosition="Center"
        IsSticky="false">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsTerminationExectionReport" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";

            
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

            function rcbGroup_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_value(sender.get_highlightedItem().get_attributes().getAttribute("grp_num"));
                    }
                }
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbGroup_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        var item = sender.findItemByValue(sender.get_value());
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
                                alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                sender.get_items().clear();
                                return false;
                            }
                        }
                    }
                }
            }

            function rcbGroup_OnSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find(sender.get_id().replace("rcbGroup", "rtbGroupname")).set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupname.ClientID %>").set_value("");
                }
            }

            function rbGenerateReport_OnClientClicked(sender, args) {
                $find("<%= ralpTerminationExectionReport.ClientID%>").show("<%= tblTerminationExectionReport.ClientID%>");
                var rcbgrp = $find("<%= rcbGroup.ClientID%>").get_value(); 
                var param = "+P_GRP_ID=" + rcbgrp + "+P_FROM_DATE=+P_TO_DATE=";
                var paramList = "+P_GRP_ID=" + rcbgrp;
                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                    var i;
                    for (i = 0; i < radioLength; i++) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                // To call new trdx report via webservice call
                                PageMethods.GetPartyTermExceptionRpt(paramList, RunReportSuccess, RunReportFailure);                                
                                break;
                            }
                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                // To Call  rdf report
                                wsBackStage.GetReportFileName("party_term_exception_report", "DELIMITEDDATA", param, RunReportSuccess, RunReportFailure);
                                break;
                            }
                        }
                    }
                }
                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                else {
                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                        wsBackStage.GetReportFileName("party_term_exception_report", "DELIMITEDDATA", param, RunReportSuccess, RunReportFailure);
                    }
                    else {
                        PageMethods.GetPartyTermExceptionRpt(paramList, RunReportSuccess, RunReportFailure);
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
                $find('<%= ralpTerminationExectionReport.ClientID %>').hide('<%= tblTerminationExectionReport.ClientID %>');
            }

            function RunReportFailure(retval) {
                $find('<%= ralpTerminationExectionReport.ClientID %>').hide('<%= tblTerminationExectionReport.ClientID %>');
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
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblTerminationExectionReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="left" width="60px" valign="top">
                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td align="left" width="170px" valign="top">
                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                    DataValueField="grp_id" Width="160px" DropDownWidth="500px" EnableLoadOnDemand="true"
                                    Filter="StartsWith" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true"
                                    DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                    OnClientKeyPressing="rcbGroup_OnClientKeyPressing" AutoPostBack="false" OnClientSelectedIndexChanged="rcbGroup_OnSelectedIndexChanged"
                                    OnClientItemsRequested="rcbGroup_OnClientItemsRequested" OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed"
                                    TabIndex="1">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                <table>
                                      <tr>
                                            <td align="left" style="width: 80px;">
                                                #= Text #
                                              </td>
                                              <td align="left" >
                                                    #= Attributes.name #     
                                               </td>
                                               
                                       </tr>
                                 </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="TerminationExectionReport.aspx" Method="GetGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="450px">
                            </td>
                            <td height="30px" valign="middle">
                                <telerik:RadButton ID="rbGenerateReport" runat="server" TabIndex="2" Text="Generate Report"
                                    OnClientClicked="rbGenerateReport_OnClientClicked" AutoPostBack="false">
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
