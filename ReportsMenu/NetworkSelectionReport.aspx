<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NetworkSelectionReport.aspx.vb"
    Inherits="ReportsMenu_NetworkSelectionReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmNetworkSelection" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmNetworkSelection" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpNetworkSelection" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbNetworkSelection" runat="server">
                <script type="text/javascript">
                    var alertFlag = "YES";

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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                            $find("<%= rtbGrpName.ClientID %>").set_value(grpname);
                            document.getElementById("<%= hfGroupID.ClientID %>").value = sender.get_selectedItem().get_value();
                            document.getElementById("<%= hfGroupNum.ClientID %>").value = sender.get_selectedItem().get_attributes().getAttribute("grpnum");
                            document.getElementById("<%= hfGroupName.ClientID %>").value = grpname;
                        }
                    }

                    function rcbGroupOnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGrpName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGroupID.ClientID %>").value = "";
                            document.getElementById("<%= hfGroupNum.ClientID %>").value = "";
                            document.getElementById("<%= hfGroupName.ClientID %>").value = "";
                        }
                    }

                    function rcbNetwork_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["PtyID"] = document.getElementById("<%= hfPtyID.ClientID %>").value;
                    }

                    function rcbNetwork_OnClientItemsRequested(sender, args) {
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
                    //Addded by Kowsalya L on 08-21-2020 To Change calling method via ReportWS webservice
                    function rbGenerateReport_OnClientClicked(sender, args) {
                        var relationship, plnTypId, plnTypCode, asOfDate, rdfParamList, trdxParamList, network = "";
                        $find("<%= ralpNetworkSelection.ClientID %>").show("<%= tblNetwSelRep.ClientID %>");

                        if (document.getElementById("<%=rbEmp.ClientID%>").checked == true) {
                            relationship = "NO";
                        }
                        else {
                            relationship = "YES";
                        }

                        if ($find("<%= rcbPlanType.ClientID %>").get_text() == "Select") {
                            plnTypId = "";
                            plnTypCode = "";
                        }
                        else {
                            plnTypId = $find("<%= rcbPlanType.ClientID %>").get_value();
                            plnTypCode = $find("<%= rcbPlanType.ClientID %>").get_text();
                        }

                        if ($find("<%= rcbNetwork.ClientID %>").get_text() == "Select")
                            network = "";
                        else
                            network = $find("<%= rcbNetwork.ClientID %>").get_text();

                        asOfDate = ($find("<%= rdpAsofDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpAsofDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "";

                        rdfParamList = "+P_RELATIONSHIP=" + relationship + "+CG$P_AS_OF_DATE=" + asOfDate + "+CG$P_PLN_TYP_ID=" + plnTypId + "+CG$P_PLN_TYP_CODE=" + plnTypCode
                            + "+CG$P_NETWORK=" + network + "+CG$P_GRP_ID=" + document.getElementById("<%=hfGroupID.ClientID %>").value
                            + "+CG$P_GRP_NUM=" + document.getElementById("<%=hfGroupNum.ClientID %>").value;
                        trdxParamList = "+P_RELATIONSHIP=" + relationship + "+P_AS_OF_DATE=" + asOfDate + "+P_PLN_TYP_ID=" + plnTypId + "+P_PLN_TYP_CODE=" + plnTypCode + "+P_NETWORK=" + network
                            + "+P_GRP_ID=" + document.getElementById("<%=hfGroupID.ClientID %>").value + "+P_GRP_NUM="+document.getElementById("<%=hfGroupNum.ClientID %>").value; 

                         //Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunNetworkSelectionReport(trdxParamList, "PDF", "NetwSelectEmpwithdeps",RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("rpt_netw_select_empwithdeps", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("rpt_netw_select_empwithdeps", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunNetworkSelectionReport(trdxParamList, "PDF", "NetwSelectEmpwithdeps", RunReportSuccess, RunReportFailure);
                            }
                        }
                        return false;
                    }

                    //Added by Monica V K on 06-25-2020 To change the report calling method via ReportsWS webservice
                    function rbGenerateExcel_OnClientClicked(sender, args) {
                        var relationship, rdfReportName, plnTypId, plnTypCode, asOfDate, trdxReportName, rdfParamList, trdxParamList, network = "";
                        $find("<%= ralpNetworkSelection.ClientID %>").show("<%= tblNetwSelRep.ClientID %>");

                        if (document.getElementById("<%=rbEmp.ClientID%>").checked == true) {
                            relationship = "NO";
                            rdfReportName = "rpt_netw_select_excel_emp";
                            trdxReportName = "NetwSelectExcelEmp";
                        }
                        else {
                            relationship = "YES";
                            rdfReportName = "rpt_netw_select_excel_empwithdeps";
                            trdxReportName = "NetwSelExcelEmpwithdeps";
                        }

                        if ($find("<%= rcbPlanType.ClientID %>").get_text() == "Select") {
                            plnTypId = "";
                            plnTypCode = "";
                        }
                        else {
                            plnTypId = $find("<%= rcbPlanType.ClientID %>").get_value();
                            plnTypCode = $find("<%= rcbPlanType.ClientID %>").get_text();
                        }

                        if ($find("<%= rcbNetwork.ClientID %>").get_text() == "Select")
                            network = "";
                        else
                            network = $find("<%= rcbNetwork.ClientID %>").get_text();

                        asOfDate = ($find("<%= rdpAsofDate.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpAsofDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy") : "";

                        rdfParamList = "+P_RELATIONSHIP=" + relationship + "+CG$P_AS_OF_DATE=" + asOfDate + "+CG$P_PLN_TYP_ID=" + plnTypId + "+CG$P_PLN_TYP_CODE=" + plnTypCode
                            + "+CG$P_NETWORK=" + network + "+CG$P_GRP_ID=" + document.getElementById("<%=hfGroupID.ClientID %>").value
                            + "+CG$P_GRP_NUM=" + document.getElementById("<%=hfGroupNum.ClientID %>").value;
                        trdxParamList = "+P_AS_OF_DATE=" + asOfDate + "+P_PLN_TYP_ID=" + plnTypId + "+P_NETWORK=" + network
                            + "+P_GRP_ID=" + document.getElementById("<%=hfGroupID.ClientID %>").value;
                        //Report Conversion
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunNetworkSelectionReport(trdxParamList, "xlsx", trdxReportName, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName(rdfReportName, "DELIMITEDDATA", rdfParamList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName(rdfReportName, "DELIMITEDDATA", rdfParamList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunNetworkSelectionReport(trdxParamList, "xlsx", trdxReportName, RunReportSuccess, RunReportFailure);
                            }
                        }
                        return false;
                    }

                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(returnMsg.split("|")[1]);
                        }
                        $find("<%= ralpNetworkSelection.ClientID %>").hide("<%= tblNetwSelRep.ClientID %>");
                    }

                    function RunReportFailure(returnMsg) {
                        $find("<%= ralpNetworkSelection.ClientID %>").hide("<%= tblNetwSelRep.ClientID %>");
                        alert(returnMsg.get_message());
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
            <table id="tblNetwSelRep" runat="server" width="100%" style="table-layout: fixed">
                <tr>
                    <td>
                        <table id="tblReportType" runat="server">
                            <tr>
                                <td>
                                    <asp:Label ID="lblReportType" runat="server" Text="Report Type"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:RadioButton ID="rbDep" runat="server" Checked="true" GroupName="Rpt" Text="Employee With Dependents"
                                        Font-Size="12px" Font-Names="Segoe UI" TabIndex="1" />
                                </td>
                                <td>
                                    <asp:RadioButton ID="rbEmp" runat="server" GroupName="Rpt" Text="Employee Only" Font-Size="12px"
                                        Font-Names="Segoe UI" TabIndex="2" />
                                </td>
                            </tr>
                        </table>
                        <table id="NetworkSelection" runat="server">
                            <tr>
                                <td>
                                    <asp:Label ID="lblNetworkSelection" runat="server" Text="Network selection Report"></asp:Label>
                                </td>
                            </tr>
                        </table>
                        <table id="tblParameters" runat="server">
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbPlanType" runat="server" DataSourceID="sdsPlanTypes"
                                        DataValueField="pln_typ_id" DataTextField="pln_typ_code" Filter="StartsWith"
                                        MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" AppendDataBoundItems="true"
                                        TabIndex="3">
                                        <Items>
                                            <telerik:RadComboBoxItem Text="Select" Value="" Selected="true" />
                                        </Items>
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsPlanTypes" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	                                                        pln_typ_id
	                                                        , pln_typ_code
                                                        FROM
	                                                        plan_types
                                                        ORDER BY
	                                                        pln_typ_code"></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td valign="top" style="width: 180px">
                                    <UC:ucGroupForGrid ID="ucGrpForGrid" runat="server" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblGrpName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="320px"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblNetwork" runat="server" Text="Network"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbNetwork" runat="server" EnableLoadOnDemand="true" Filter="StartsWith"
                                        MarkFirstMatch="true" OnClientKeyPressing="OnClientKeyPressing" EmptyMessage="Select"
                                        DropDownWidth="410px" OnClientItemsRequesting="rcbNetwork_OnClientItemsRequesting"
                                        OnClientItemsRequested="rcbNetwork_OnClientItemsRequested" ChangeTextOnKeyBoardNavigation="true"
                                        DataTextField="pty_num" DataValueField="pty_id" HighlightTemplatedItems="true"
                                        TabIndex="5">
                                        <WebServiceSettings Method="GetNetwork" Path="NetworkSelectionReport.aspx">
                                        </WebServiceSettings>
                                        <HeaderTemplate>
                                            <table id="tblhdrNetwork" runat="server" width="400px">
                                                <tr>
                                                    <td valign="top" style="width: 100px">
                                                        <asp:Label ID="lblhdrPtyNum" runat="server" Text="Pty Num"></asp:Label>
                                                    </td>
                                                    <td valign="top" style="width: 280px">
                                                        <asp:Label ID="lblhdrPtyName" runat="server" Text="Name"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                        <ClientItemTemplate>
                            <table id="tblItmNetwork" runat="server" width="400px">
                                <tr>
                                    <td valign="top" align="left" style="width: 100px;">
                                        #= Text #
                                    </td>
                                    <td valign="top" align="left" style="width: 280px">
                                        #= Attributes.name #
                                    </td>
                                </tr>
                            </table>
                                        </ClientItemTemplate>
                                    </telerik:RadComboBox>
                                    <asp:HiddenField ID="hfGroupID" runat="server" />
                                    <asp:HiddenField ID="hfGroupNum" runat="server" />
                                    <asp:HiddenField ID="hfGroupName" runat="server" />
                                    <asp:HiddenField ID="hfPtyID" runat="server" />
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblAsofDate" runat="server" Text="As of Date"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpAsofDate" runat="server" Width="100px">
                                        <DateInput ID="diAsofDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="6">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table id="tblGenerate" runat="server">
                            <tr>
                                <td>
                                    <telerik:RadButton ID="rbGenerateReport" runat="server" Text="Generate Report" ToolTip="Enter value for Generate Report"
                                        TabIndex="7" OnClientClicked="rbGenerateReport_OnClientClicked" AutoPostBack="false"> 
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbGenerateExcel" runat="server" Text="Generate Excel" ToolTip="Enter value for Generate Excel"
                                        TabIndex="8" OnClientClicked="rbGenerateExcel_OnClientClicked" AutoPostBack="false">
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
