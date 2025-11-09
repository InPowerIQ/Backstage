<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ASOPayrollHistory.aspx.vb"
    Inherits="ASO_ASOPayrollHistory" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmASOPayrollHistory" runat="server">
        <telerik:RadScriptManager ID="rsmASOPayrollHistory" runat="server" EnablePageMethods="true" AsyncPostBackTimeout="9000">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpASOPayrollHistory" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbASOPayrollHistory" runat="server">
                <script type="text/javascript">
                    var alertFlag = "YES";

                    // Added by Muthukaalai G On 03-Feb-2020 - To change the payroll date to event date
                    var rdpEventDateFrom, rdpEventDateTo;

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    //Redirect to WelcomeScreen.aspx
                    function RedirectToWelcomeScreen() {
                        var url = location.href;
                        var urlparts = url.split("/");
                        var refloc = '';
                        if (urlparts[2].substr(9, 1) == ":") {
                            refloc = "/" + urlparts[3];
                        }
                        window.top.location.href = urlparts[0] + "//" + urlparts[2] + "/WelcomeScreen.aspx";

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

                    function rcbPayrollCycle_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbASOSerStatus_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "") {
                            document.getElementById("<%=hfASOServStateId.ClientID %>").value = sender.get_value();
                        }
                    }

                    function rcbASOSerStatus_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%=hfASOServStateId.clientID %>").value = "";
                        }
                    }

                    function rcbASOGroup_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                            $find("<%=rtbGrpName.ClientID%>").set_value(grpname);
                        }
                        if ($find("<%= rcbPayrollCycle.ClientID %>").get_value() != "") {
                            $find("<%= rcbPayrollCycle.ClientID %>").clearSelection();
                            $find("<%= rcbPayrollCycle.ClientID %>").set_value("");
                            $find("<%= rcbPayrollCycle.ClientID %>").get_items().clear();
                            $find("<%= rtbPayrollCycle.ClientID %>").set_value("");
                        }
                        if ($find("<%= rcbASOSerStatus.ClientID %>").get_value() != "") {
                            $find("<%= rcbASOSerStatus.ClientID %>").clearSelection();
                        }
                    }

                    function rcbASOGroup_OnClientItemsRequesting(sender, args) {
                        sender.trackChanges();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbASOGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                            $find("<%= rtbGrpName.ClientID %>").set_value("");

                            if ($find("<%= rcbPayrollCycle.ClientID %>").get_value() != "") {
                                $find("<%= rcbPayrollCycle.ClientID %>").clearSelection();
                                $find("<%= rcbPayrollCycle.ClientID %>").set_value("");
                                $find("<%= rcbPayrollCycle.ClientID %>").get_items().clear();
                                $find("<%= rtbPayrollCycle.ClientID %>").set_value("");
                            }
                            if ($find("<%= rcbASOSerStatus.ClientID %>").get_value() != "") {
                                $find("<%= rcbASOSerStatus.ClientID %>").clearSelection();
                            }
                        }
                        // Added by Muthukaalai G On (10-Feb-2020) - To clear the hidden field values 
                        document.getElementById("<%= hfCtyTypID.ClientID %>").value = "";
                        document.getElementById("<%= hfASOServStateId.ClientID %>").value = "";
                    }

                    function rcbPayrollCycle_OnClientItemsRequesting(sender, args) {

                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.clientID%>").value;
                    }


                    function rcbPayrollDate_OnClientItemsRequesting(sender, args) {
                        args.get_context()["matchStr"] = sender.get_text();
                        args.get_context()["grp_id"] = document.getElementById("<%= hfGrpID.clientID%>").value;
                        args.get_context()["cyc_typ_id"] = document.getElementById("<%= hfCtyTypID.clientID%>").value;
                    }

                    function rcbPayrollCycle_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            document.getElementById("<%= hfCtyTypID.ClientID %>").value = "";
                            $find("<%= rtbPayrollCycle.ClientID %>").set_value("");
                        }
                    }

                    function rcbComboBox_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                                var item = sender.findItemByValue(sender.get_value());
                                if (item != null) {
                                    item.select();
                                }
                                sender.commitChanges();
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
                                        alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrMsg"));
                                        sender.get_items().clear();
                                        return false;
                                    }
                                }
                            }
                        }
                    }

                    function rcbASOGroup_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keycode == "13")) {
                                sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                            }
                        }
                    }

                    function rcbPayrollCycle_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            document.getElementById("<%= hfCtyTypID.clientID%>").value = sender.get_value();
                            $find("<%= rtbPayrollCycle.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                        }
                    }

                    function rbPrintPdf_OnClientClicked(sender, args) {
                        // Changed P_PAYROLL_DATE to P_EVENT_DATE_FROM and P_EVENT_DATE_TO on 03-Feb-2020 - Muthukaalai G
                        rdpEventDateFrom = "", rdpEventDateTo = "";
                        if (!Page_ClientValidate("vgEventDate")) {
                            return false;
                        } else {
                            $find('<%= ralpASOPayrollHistory.ClientID %>').show('<%= tblASOPayrollHistory.ClientID %>');
                            if ($find("<%= rdpEventDateFrom.ClientID%>").get_selectedDate() != null) {
                                rdpEventDateFrom = $find("<%= rdpEventDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            if ($find("<%= rdpEventDateTo.ClientID%>").get_selectedDate() != null) {
                                rdpEventDateTo = $find("<%= rdpEventDateTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            // Added by Muthukaalai G On (09-Oct-2018) - Calling TelerikReport (ASOPayrollHistory) From ReportsWS
                            var rdfParam = "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value + "+P_EVENT_DATE_FROM=" + rdpEventDateFrom + "+P_EVENT_DATE_TO=" + rdpEventDateTo
                                + "+P_CYC_TYP_ID=" + document.getElementById("<%= hfCtyTypID.ClientID %>").value + "+P_ASO_SRV_STA_ID=" + document.getElementById("<%= hfASOServStateId.ClientID %>").value;
                            var trdxParam = "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value + "+P_EVENT_DATE_FROM=" + rdpEventDateFrom + "+P_EVENT_DATE_TO=" + rdpEventDateTo
                                + "+P_CYC_TYP_ID=" + document.getElementById("<%= hfCtyTypID.ClientID %>").value + "+P_ASO_SRV_STA_ID=" + document.getElementById("<%= hfASOServStateId.ClientID %>").value + "+P_FOR_EXCEL=N";
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunASOPayrollHistoryReport("pdf", trdxParam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("aso_payroll_history", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("aso_payroll_history", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunASOPayrollHistoryReport("pdf", trdxParam, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }

                    function RunReportSuccess(retVal) {
                        if (retVal.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retVal.split("|")[0]);
                        }
                        $find('<%= ralpASOPayrollHistory.ClientID %>').hide('<%= tblASOPayrollHistory.ClientID %>');
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralpASOPayrollHistory.ClientID %>').hide('<%= tblASOPayrollHistory.ClientID %>');
                        alert(result.get_message());
                    }

                    function rbPrintXls_OnClientClicked(sender, args) {
                        // Changed P_PAYROLL_DATE to P_EVENT_DATE_FROM and P_EVENT_DATE_TO on 03-Feb-2020 - Muthukaalai G
                        rdpEventDateFrom = "", rdpEventDateTo = "";
                        if (!Page_ClientValidate("vgEventDate")) {
                            return false;
                        } else {
                            $find('<%= ralpASOPayrollHistory.ClientID %>').show('<%= tblASOPayrollHistory.ClientID %>');
                            if ($find("<%= rdpEventDateFrom.ClientID%>").get_selectedDate() != null) {
                                rdpEventDateFrom = $find("<%= rdpEventDateFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            if ($find("<%= rdpEventDateTo.ClientID%>").get_selectedDate() != null) {
                                rdpEventDateTo = $find("<%= rdpEventDateTo.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                            }
                            // Added by Muthukaalai G On (09-Oct-2018) - Calling TelerikReport (ASOPayrollHistory) From ReportsWS
                            var rdfParam = "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value + "+P_EVENT_DATE_FROM=" + rdpEventDateFrom + "+P_EVENT_DATE_TO=" + rdpEventDateTo
                                + "+P_CYC_TYP_ID=" + document.getElementById("<%= hfCtyTypID.ClientID %>").value + "+P_ASO_SRV_STA_ID=" + document.getElementById("<%= hfASOServStateId.ClientID %>").value;
                            var trdxParam = "+P_GRP_ID=" + document.getElementById("<%= hfGrpID.ClientID %>").value + "+P_EVENT_DATE_FROM=" + rdpEventDateFrom + "+P_EVENT_DATE_TO=" + rdpEventDateTo
                                + "+P_CYC_TYP_ID=" + document.getElementById("<%= hfCtyTypID.ClientID %>").value + "+P_ASO_SRV_STA_ID=" + document.getElementById("<%= hfASOServStateId.ClientID %>").value + "+P_FOR_EXCEL=Y";
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunASOPayrollHistoryReport("xlsx", trdxParam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("aso_payroll_history_xls", "EXCEL", rdfParam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("aso_payroll_history_xls", "EXCEL", rdfParam, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunASOPayrollHistoryReport("xlsx", trdxParam, RunReportSuccess, RunReportFailure);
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
                </script>
            </telerik:RadScriptBlock>
            <table id="tblASOPayrollHistory" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblGrp" runat="server" Text="Group" Style="vertical-align: middle"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbASOGroup" runat="server" AppendDataBoundItems="true"
                            TabIndex="1" AutoPostBack="false" EmptyMessage="" Width="160px" DropDownWidth="400px"
                            EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbASOGroup_OnClientSelectedIndexChanged"
                            MarkFirstMatch="true" DataTextField="grp_num" OnClientItemsRequesting="rcbASOGroup_OnClientItemsRequesting"
                            OnClientKeyPressing="rcbASOGroup_OnClientKeyPressing" Filter="StartsWith" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                            ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbASOGroup_OnClientDropDownClosed">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 80px;">
                                            <asp:Label ID="lblASOGrpNum" runat="server" Text="Group Num">
                                            </asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblASOName" runat="server" Text="Name">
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
                            <WebServiceSettings Path="ASOPayrollHistory.aspx" Method="GetASOGroups">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="250px"
                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblPayrollCycle" runat="server" Text="Payroll Cycle" Style="vertical-align: middle"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbPayrollCycle" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                            EnableLoadOnDemand="true" Height="300" Width="160px" DropDownWidth="300px" Filter="StartsWith"
                            OnClientKeyPressing="rcbPayrollCycle_OnClientKeyPressing" OnClientItemsRequested="rcbComboBox_OnClientItemsRequested"
                            ChangeTextOnKeyBoardNavigation="true" EmptyMessage="" HighlightTemplatedItems="true"
                            OnClientItemsRequesting="rcbPayrollCycle_OnClientItemsRequesting" AutoPostBack="false"
                            OnClientSelectedIndexChanged="rcbPayrollCycle_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbPayrollCycle_OnClientDropDownClosed"
                            DataTextField="cyc_typ_code" DataValueField="cyc_typ_id" TabIndex="2">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" width="100px">
                                            <asp:Label ID="lblHdrCycTypeCode" runat="server" Text="Cycle Type"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblHdrCycTypeDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 100px;">
                                        #= Text #
                                    </td>
                                    <td align="left">
                                        #= Attributes.description #     
                                    </td>                                               
                                </tr>
                            </table>
                            </ClientItemTemplate>
                            <WebServiceSettings Path="ASOPayrollHistory.aspx" Method="GetPayrollCycle">
                            </WebServiceSettings>
                        </telerik:RadComboBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbPayrollCycle" runat="server" ReadOnly="true" Width="250px"
                            ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblPayrollStatus" runat="server" Text="Payroll Status" Style="vertical-align: middle"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbASOSerStatus" runat="server" MarkFirstMatch="true" AppendDataBoundItems="true"
                            HighlightTemplatedItems="true" Width="160px" DropDownWidth="300px" Filter="StartsWith"
                            OnClientKeyPressing="rcbPayrollCycle_OnClientKeyPressing" ChangeTextOnKeyBoardNavigation="true"
                            EmptyMessage="select" AllowCustomText="true" OnClientSelectedIndexChanged="rcbASOSerStatus_OnClientSelectedIndexChanged"
                            DataTextField="aso_status_code" DataValueField="aso_srv_sta_id" TabIndex="3"
                            OnClientDropDownClosed="rcbASOSerStatus_OnClientDropDownClosed" DataSourceID="sdsASOSerStatus">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" width="150px">
                                            <asp:Label ID="lblHdrASOStatusCode" runat="server" Text="Status"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblHdrASOStatusDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" width="150px">
                                            <asp:Label ID="lblASOStatusCode" runat="server" Text='<%# Eval("aso_status_code") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td align="left">
                                            <asp:Label ID="lblASOStatusDesc" runat="server" Text='<%# Eval("description") %>'
                                                SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ItemTemplate>
                        </telerik:RadComboBox>
                    </td>
                </tr>
                <tr>
                    <td colspan="3">
                        <table id="tblEventDate" runat="server" style="table-layout: fixed">
                            <tr>
                                <td valign="top" style="width: 76px">
                                    <asp:Label ID="lblEventDate" runat="server" Text="Event Date" Style="vertical-align: middle"></asp:Label>
                                </td>
                                <td style="width: 160px">
                                    <telerik:RadDatePicker ID="rdpEventDateFrom" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800" Width="102px">
                                        <DateInput ID="diEventDateFrom" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="4"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblToDate" runat="server" Text="To" Width="20px"></asp:Label>
                                </td>
                                <td>
                                    <telerik:RadDatePicker ID="rdpEventDateTo" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800" Width="102px">
                                        <DateInput ID="diEventDateTo" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy" TabIndex="5"
                                            onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td></td>
                                <td></td>
                                <td>
                                    <asp:CompareValidator ID="cvToDate" runat="server" ControlToCompare="rdpEventDateFrom" ForeColor="Red" ControlToValidate="rdpEventDateTo"
                                        Display="Dynamic" ErrorMessage="To Date should be greater than From Date" Operator="GreaterThanEqual" ValidationGroup="vgEventDate">
                                    </asp:CompareValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td align="center" colspan="3">
                        <telerik:RadButton ID="rbPrintPdf" runat="server" Text="Print (pdf)" TabIndex="5"
                            OnClientClicked="rbPrintPdf_OnClientClicked" AutoPostBack="false" ToolTip="Enter value for Print(pdf)">
                        </telerik:RadButton>
                        <telerik:RadButton ID="rbPrintXls" runat="server" Text="Print (xls)" TabIndex="6"
                            OnClientClicked="rbPrintXls_OnClientClicked" AutoPostBack="false" ToolTip="Enter value for Print(xls)">
                        </telerik:RadButton>
                        <asp:Label ID="lblFile" runat="server" ForeColor="Red" Style="display: none;"></asp:Label>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                        </telerik:RadButton>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:HiddenField ID="hfReportName" runat="server" Value="" />
                        <asp:HiddenField ID="hfGrpID" runat="server" />
                        <asp:HiddenField ID="hfCtyTypID" runat="server" />
                        <asp:HiddenField ID="hfASOServStateId" runat="server" />
                        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                    </td>
                </tr>
            </table>
            <asp:SqlDataSource ID="sdsASOSerStatus" runat="server" ProviderName="System.Data.OracleClient"
                SelectCommand=" SELECT
                                              ass.aso_srv_sta_id
                                            , ass.aso_status_code
                                             , ass.description
                                        FROM
                                            aso_service_status ass
                                                               "></asp:SqlDataSource>
        </div>
    </form>
</body>
</html>
