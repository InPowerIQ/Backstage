<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ParticipantReport-Parameter.aspx.vb"
    Inherits="ReportsMenu_ParticipantReport_Parameter" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmParticipantReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmParticipantsReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpParticipantsReport" runat="server" BackgroundPosition="Center"
                IsSticky="false">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsParticipantsReport" runat="server">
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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function Group_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        var grp_id = sender.get_selectedItem().get_value();
                        document.getElementById("<%= hfGrpNum.ClientID %>").value = sender.get_text();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = grp_id;
                        var combo = $find("<%=rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                        var combobox = $find("<%= rcbPlan.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        $find("<%= rtbPlan.ClientID %>").set_value("");
                        }
                    }

                    function Group_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                        document.getElementById("<%= hfGrpNum.ClientID %>").value = "";
                        var combo = $find("<%=rcbReportingLocation.ClientID %>");
                        combo.clearSelection();
                        combo.get_items().clear();
                        $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                        var combobox = $find("<%= rcbPlan.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        $find("<%= rtbPlan.ClientID %>").set_value("");
                        }
                    }

                    function rcbReportingLocation_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_num"] = document.getElementById("<%= hfGrpNum.ClientID %>").value;
                    }

                    function rcbReportingLocation_OnClientItemsRequested(sender, args) {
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

                    function rcbReportingLocation_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbLocationDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        var combobox = $find("<%= rcbPlan.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        $find("<%= rtbPlan.ClientID %>").set_value("");
                        }
                    }

                    function rcbReportingLocation_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbLocationDesc.ClientID %>").set_value("");
                        var combobox = $find("<%= rcbPlan.ClientID %>");
                        combobox.clearSelection();
                        combobox.get_items().clear();
                        $find("<%= rtbPlan.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlan_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_num"] = document.getElementById("<%= hfGrpNum.ClientID %>").value;
                    args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.ClientID %>").value;
                    }

                    function rcbPlan_OnClientItemsRequested(sender, args) {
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

                    function rcbPlan_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbPlan.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                    }

                    function rcbPlan_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbPlan.ClientID %>").set_value("");
                        }
                    }
                    function rbReport_OnClientClicking(sender, args) {
                        if (document.getElementById("<%= hfGrpID.ClientID %>").value == "") {
                            alert("Please select Group")
                            args.set_cancel(true);
                        }
                    }
                    function rbReport_OnClientClicked(sender, args) {
                        if ($find("<%= rdpAsOfDate.ClientID%>").get_selectedDate() != null && $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() != null) {
                      $find('<%= ralpParticipantsReport.ClientID%>').show('<%= tblparticipantsReports.ClientID%>');
                        var AsOfDate = $find("<%= rdpAsOfDate.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var rcbgrp = $find("<%= ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value();
                        var rcbplan = $find("<%= rcbPlan.ClientID%>").get_value();
                        var rcbreploc = $find("<%= rcbReportingLocation.ClientID%>").get_value();
                        var param = "+P_GRP_ID=" + rcbgrp + "+P_PLN_ID=" + rcbplan + "+P_REP_LOC_ID=" + rcbreploc + "+P_AS_OF_DATE=" + AsOfDate;
                        var format;
                        var reportName;
                        if (sender._uniqueID == "rbReport") {
                            reportName = "Participant";
                            format = "PDF";
                        }
                        else if (sender._uniqueID == "rbReportExcel") {
                            reportName = "ParticipantXls";
                            format = "XLS";
                        }
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunParticipantReportParameter(reportName, param, format, RunReportSuccess, RunReportFailure);
                                        // To call new trdx report via webservice call
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName(reportName, format, param, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    // To Call  rdf report
                                    wsBackStage.GetReportFileName(reportName, format, param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunParticipantReportParameter(reportName,param, format, RunReportSuccess, RunReportFailure);
                                    // To call new trdx report via webservice call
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
                        alert(retval.split("|")[1]);
                    }
                    $find('<%= ralpParticipantsReport.ClientID %>').hide('<%= tblparticipantsReports.ClientID %>');
                    }

                    function RunReportFailure(retval) {
                        $find('<%= ralpParticipantsReport.ClientID%>').hide('<%= tblparticipantsReports.ClientID %>');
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
            <table id="tblparticipantsReports" runat="server">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td align="left" width="80px">
                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td align="left">
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td align="left" style="white-space: nowrap">
                                    <asp:Label ID="Label1" runat="server" Text="*" ForeColor="Red">
                                    </asp:Label>
                                </td>
                                <td align="left">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="350px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                        <table id="tblParticipantRpt" runat="server" style="padding-bottom: 20px">
                            <tr>
                                <td>
                                    <asp:Label ID="lblRepLocation" runat="server" Text="Reporting Loc"></asp:Label>
                                </td>
                                <td width="160px">
                                    <telerik:RadComboBox ID="rcbReportingLocation" runat="server" MarkFirstMatch="true"
                                        Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true"
                                        Width="150px" DropDownWidth="560px" EnableLoadOnDemand="true" AutoPostBack="false"
                                        TabIndex="2" AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbReportingLocation_OnClientSelectedIndexChanged"
                                        OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbReportingLocation_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbReportingLocation_OnClientItemsRequested" OnClientDropDownClosed="rcbReportingLocation_OnClientDropDownClosed">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 150px">
                                                        <asp:Label ID="lblLocation" runat="server" Text="Location"></asp:Label>
                                                    </td>
                                                    <td align="left">
                                                        <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                  <table>
                                                   <tr>
                                                      <td align="left" style="width:150px">
                                                            #= Text #
                                                      </td>
                                                      <td align="left" >
                                                           #= Attributes.description #
                                                      </td>
                                                   </tr>
                                                 </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="ParticipantReport-Parameter.aspx" Method="GetReportingLocation">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbLocationDesc" runat="server" ReadOnly="true" Width="350px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblPlan" runat="server" Text="Plan"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbPlan" runat="server" MarkFirstMatch="true" Filter="StartsWith"
                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" Width="150px"
                                        DropDownWidth="700px" EnableLoadOnDemand="true" AutoPostBack="false" TabIndex="2"
                                        AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbPlan_OnClientSelectedIndexChanged"
                                        OnClientKeyPressing="OnClientKeyPressing" OnClientItemsRequesting="rcbPlan_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbPlan_OnClientItemsRequested" OnClientDropDownClosed="rcbPlan_OnClientDropDownClosed">
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 120px;" align="left">
                                                        <asp:Label ID="lblHdrPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px;" align="left">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px;" align="left">
                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 220px;" align="left">
                                                        <asp:Label ID="lblHdrPlnDescription" runat="server" Text="Description"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                                                  <table>
                                                   <tr>
                                                      <td align="left" style="width:120px">
                                                            #= Text #
                                                      </td>
                                                      <td style="width: 100px;" align="left" >
                                                           #= Attributes.effective_date #
                                                      </td>
                                                       <td style="width: 100px;" align="left" >
                                                           #= Attributes.termination_date #
                                                      </td>
                                                       <td style="width: 220px;" align="left">
                                                           #= Attributes.description #
                                                      </td>
                                                   </tr>
                                                 </table>
                                        </ClientItemTemplate>
                                        <WebServiceSettings Path="ParticipantReport-Parameter.aspx" Method="GetPlan">
                                        </WebServiceSettings>
                                    </telerik:RadComboBox>
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbPlan" runat="server" ReadOnly="true" Width="350px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblAsOfDate" runat="server" Text="As of ">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpAsOfDate" runat="server" CssClass="rsAdvDatePicker"
                                        MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy"
                                        Width="105px">
                                        <DateInput ID="diAsof" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblAsOfDateStar" runat="server" SkinID="NoBold" ForeColor="Red" Text="*"></asp:Label>
                                    <asp:RequiredFieldValidator ID="rfvAsOfDate" runat="server" ErrorMessage="<br/>Please select As Of Date"
                                        ForeColor="Red" ControlToValidate="rdpAsOfDate" Display="Dynamic" ValidationGroup="Validate"
                                        Font-Bold="false" Font-Size="8pt" Font-Names="Verdana">
                                    </asp:RequiredFieldValidator>
                                </td>
                                <td></td>
                            </tr>
                            <tr>
                                <td></td>
                                <td height="30px" valign="middle">
                                    <telerik:RadButton ID="rbReport" runat="server" TabIndex="4" ValidationGroup="Validate"
                                        ToolTip="Enter value for Print" Text="Generate Report" OnClientClicked="rbReport_OnClientClicked" OnClientClicking="rbReport_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                                <td height="30px" valign="middle" style="margin-left: -38px; margin-top: 9px; display: block;">
                                    <telerik:RadButton ID="rbReportExcel" runat="server" TabIndex="5" ValidationGroup="Validate"
                                        ToolTip="Enter value for Print" Text="Generate Excel" OnClientClicked="rbReport_OnClientClicked" OnClientClicking="rbReport_OnClientClicking">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfGrpID" runat="server" />
                                    <asp:HiddenField ID="hfGrpNum" runat="server" />
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>

                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
