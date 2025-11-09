<%@ Page Language="VB" AutoEventWireup="false" CodeFile="AgencyAgentProductivityReport.aspx.vb" Inherits="Commission_AgencyAgentProductivityReport" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmAgyAgtProdRpt" runat="server">
        <telerik:RadScriptManager ID="rsmAgencyAgentProductivityRpt" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralAgtAgyProductivityRpt" runat="server"></telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbAgtAgyProRep" runat="server">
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

                function rcbAgtAgy_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "13") || (args.get_domEvent().keyCode == "9")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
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

                function cbShowDtls_onkeydown(sender, args) {
                    if (args.keyCode == 13) {
                        if (args.preventDefault)
                            args.preventDefault();
                    }
                    return false;
                }

                function rblAgtAgy_onclick(radioButtonList) {
                    if (document.getElementById("<%=rblAgtAgy.ClientID%>").getElementsByTagName("input")[0].checked == true) {
                        $find("<%= rcbAgency.ClientID %>").enable();
                        $find("<%= rcbAgent.ClientID %>").disable();
                        $find("<%= rcbAgent.ClientID %>").clearItems();
                        $find("<%= rcbAgent.ClientID %>").clearSelection();
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                        document.getElementById("<%=hfAgentID.ClientID%>").value = "";
                    }
                    else {
                        $find("<%= rcbAgency.ClientID %>").disable();
                        $find("<%= rcbAgent.ClientID %>").enable();
                        $find("<%= rcbAgency.ClientID %>").clearItems();
                        $find("<%= rcbAgency.ClientID %>").clearSelection();
                        $find("<%= rtbAgency.ClientID %>").set_value("");
                        document.getElementById("<%=hfAgencyId.ClientID%>").value = "";
                    }
                }

                function rcbAgency_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbAgency.ClientID %>").set_value(sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerText)
                        document.getElementById("<%=hfAgencyId.ClientID%>").value = sender.get_selectedItem().get_value()
                    }
                    else {
                        $find("<%= rtbAgency.ClientID %>").set_value("");
                        document.getElementById("<%=hfAgencyId.ClientID%>").value = "";
                    }
                }

                function rcbAgency_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbAgency.ClientID %>").set_value("");
                        $find("<%= rcbAgency.ClientID %>").clearItems();
                        $find("<%= rcbAgency.ClientID %>").clearSelection();
                        document.getElementById("<%=hfAgencyId.ClientID%>").value = "";
                    }
                }

                function rcbAgent_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != "") {
                        $find("<%= rtbAgent.ClientID %>").set_value(sender.get_highlightedItem().get_element().getElementsByTagName("span")[1].innerText)
                        document.getElementById("<%=hfAgentID.ClientID%>").value = sender.get_selectedItem().get_value()
                    }
                    else {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                        document.getElementById("<%=hfAgentID.ClientID%>").value = "";
                    }
                }

                function rcbAgent_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbAgent.ClientID %>").set_value("");
                        $find("<%= rcbAgent.ClientID %>").clearItems();
                        $find("<%= rcbAgent.ClientID %>").clearSelection();
                        document.getElementById("<%=hfAgentID.ClientID%>").value = "";
                    }
                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgAgtAgy")) {
                        args.set_cancel("true");
                    }
                    else {
                        var FromDate = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate();
                        var ToDate = $find("<%= rdpTo.ClientID %>").get_selectedDate();
                        if (FromDate != null && ToDate != null) {
                            $find('<%= ralAgtAgyProductivityRpt.ClientID %>').show('<%= divControls.ClientID %>');
                            PageMethods.CalculatePeriod(ToDate.format("dd-MMM-yyyy"), FromDate.format("dd-MMM-yyyy"), CalculateMonthPeriod_Success, CalculateMonthPeriod_Failure);
                        }
                    }
                }
                function CalculateMonthPeriod_Success(result) {
                    if (result[0] != "SUCCESS") {
                        $find('<%= ralAgtAgyProductivityRpt.ClientID %>').hide('<%= divControls.ClientID %>');
                        alert(result[0]);
                        return false;
                    }
                    if (result[1] > 12) {
                        $find('<%= ralAgtAgyProductivityRpt.ClientID %>').hide('<%= divControls.ClientID %>');
                        alert("From and To Date should not exceed one year");
                        return false;
                    }
                    else {
                        var p_rep_type;
                        if (document.getElementById("<%=rblAgtAgy.ClientID%>").getElementsByTagName("input")[0].checked == true)
                            p_rep_type = "AGENCY";
                        else
                            p_rep_type = "AGENT";
                        var p_agy_id = document.getElementById("<%=hfAgencyId.ClientID%>").value;
                        var p_agt_id = document.getElementById("<%=hfAgentID.ClientID%>").value;
                        var fromdate = $find("<%= rdpDateFrom.ClientID %>").get_selectedDate();
                        var todate = $find("<%= rdpTo.ClientID %>").get_selectedDate();
                        var ParamList = "+P_AGENCY_PTY_ID=" + p_agy_id + "+P_AGENT_PTY_ID=" + p_agt_id + "+P_START_DATE=" + fromdate.format("yyyyMMdd") + "+P_END_DATE=" + todate.format("yyyyMMdd") + "+P_REP_TYPE=" + p_rep_type;
                        if (document.getElementById("<%=cbShowDtls.ClientID%>").checked) {
                            PageMethods.GetOutFile(p_agt_id, p_agy_id, fromdate.format("dd-MMM-yyyy"), todate.format("dd-MMM-yyyy"), p_rep_type, RunReportSuccess, RunReportFailure);
                        }
                        else {
                            PageMethods.RunAgyAgtXlsxReport(ParamList, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retVal) {
                    if (retVal.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retVal.split("|")[1]);
                    }
                    $find('<%= ralAgtAgyProductivityRpt.ClientID %>').hide('<%= divControls.ClientID %>');
                }

                function RunReportFailure(retVal) {
                    $find('<%= ralAgtAgyProductivityRpt.ClientID %>').hide('<%= divControls.ClientID %>');
                    alert(retVal.get_message());
                }

                function CalculateMonthPeriod_Failure(result) {
                    $find('<%= ralAgtAgyProductivityRpt.ClientID %>').hide('<%= divControls.ClientID %>');
                    alert(result.get_message());
                }

            </script>
        </telerik:RadScriptBlock>
        <div id="divControls" runat="server">
            <table id="tblRadioButton" runat="server">
                <tr>
                    <td>
                        <asp:RadioButtonList ID="rblAgtAgy" runat="server" RepeatDirection="Horizontal" EnableTheming="true"
                            onclick="rblAgtAgy_onclick(this);" Style="font-family: segoe ui; font-size: 12px; font-weight: normal" TabIndex="1">
                            <asp:ListItem Value="Agency" Selected="True">Agency</asp:ListItem>
                            <asp:ListItem Value="Agent">Agent</asp:ListItem>
                        </asp:RadioButtonList>
                    </td>
                </tr>
            </table>
            <table id="tblAgyAgtProductivity" runat="server" cellpadding="3">
                <tr>
                    <td>
                        <asp:Label ID="lblAgency" runat="server" Text="Agency"></asp:Label>
                    </td>
                    <td>
                        <telerik:RadComboBox ID="rcbAgency" runat="server" Height="300px" Width="200px" Filter="Contains"
                            MarkFirstMatch="true" HighlightTemplatedItems="true" EnableLoadOnDemand="true" DropDownWidth="400px"
                            OnClientKeyPressing="rcbAgtAgy_OnClientKeyPressing" AppendDataBoundItems="true" DataSourceID="sdsAgency" DataValueField="agy_pty_id"
                            DataTextField="agy_pty_num" OnClientSelectedIndexChanged="rcbAgency_OnClientSelectedIndexChanged" EmptyMessage="All Agency"
                            OnClientDropDownClosed="rcbAgency_OnClientDropDownClosed" Enabled="true" TabIndex="2">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 150px;">
                                            <asp:Label ID="lblAgyPartyNum" runat="server" Text="Party Num"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 150px;">
                                            <asp:Label ID="lblAgyName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            <asp:Label ID="lblItemAgyPartyNum" runat="server" SkinID="NoBold" Text='<%#Eval("agy_pty_num") %>'></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 150px;">
                                            <asp:Label ID="lblItemAgyName" runat="server" SkinID="NoBold" Text='<%#Eval("agy_name") %>'></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ItemTemplate>
                        </telerik:RadComboBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbAgency" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblAgent" runat="server" Text="Agent"></asp:Label>
                    </td>
                    <td width="250px" valign="top">
                        <telerik:RadComboBox ID="rcbAgent" runat="server" Height="300px" Width="200px" Filter="Contains"
                            MarkFirstMatch="true" HighlightTemplatedItems="true" EnableLoadOnDemand="true" DropDownWidth="400px"
                            OnClientKeyPressing="rcbAgtAgy_OnClientKeyPressing" DataSourceID="sdsAgent" DataValueField="agt_pty_id"
                            DataTextField="agt_pty_num" OnClientSelectedIndexChanged="rcbAgent_OnClientSelectedIndexChanged" EmptyMessage="All Agents"
                            OnClientDropDownClosed="rcbAgent_OnClientDropDownClosed" Enabled="false" TabIndex="3">
                            <HeaderTemplate>
                                <table>
                                    <tr>
                                        <td align="left" style="width: 150px;">
                                            <asp:Label ID="lblAgtPartyNum" runat="server" Text="Party Num"></asp:Label>
                                        </td>
                                        <td align="left" style="width: 150px;">
                                            <asp:Label ID="lblAgtName" runat="server" Text="Name"></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </HeaderTemplate>
                            <ItemTemplate>
                                <table>
                                    <tr>
                                        <td align="left" valign="top" style="width: 150px;">
                                            <asp:Label ID="lblItemAgtPartyNum" runat="server" SkinID="NoBold" Text='<%#Eval("agt_pty_num") %>'></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="width: 150px;">
                                            <asp:Label ID="lblItemAgtName" runat="server" SkinID="NoBold" Text='<%#Eval("agt_name") %>'></asp:Label>
                                        </td>
                                    </tr>
                                </table>
                            </ItemTemplate>
                        </telerik:RadComboBox>
                    </td>
                    <td>
                        <telerik:RadTextBox ID="rtbAgent" runat="server" Width="300px" ClientEvents-OnKeyPress="RestrictEnterKey"
                            ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);">
                        </telerik:RadTextBox>
                    </td>
                </tr>
                <tr>
                    <td valign="top">
                        <asp:Label ID="lblDateFrom" runat="server" Text="Date From"></asp:Label>
                    </td>
                    <td valign="top">
                        <telerik:RadDatePicker ID="rdpDateFrom" runat="server" Width="100px" MaxDate="3000-01-01" MinDate="1800-01-01">
                            <DateInput ID="diFromDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReqDateFrom" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        </br>
                    <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpDateFrom"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgAgtAgy" ErrorMessage="Please select From Date"></asp:RequiredFieldValidator>
                    </td>
                    <td valign="top">
                        <asp:Label ID="lblTo" runat="server" Text="To"></asp:Label>
                        <telerik:RadDatePicker ID="rdpTo" runat="server" Width="100px" MinDate="1800-01-01"
                            MaxDate="3000-01-01">
                            <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="5">
                            </DateInput>
                        </telerik:RadDatePicker>
                        <asp:Label ID="lblReqrdpTo" runat="server" Text="*" ForeColor="Red"></asp:Label>
                        </br>
                    <asp:RequiredFieldValidator ID="rfvDateTo" runat="server" ControlToValidate="rdpTo"
                        Display="Dynamic" ForeColor="Red" ValidationGroup="vgAgtAgy" ErrorMessage="Please select To Date"></asp:RequiredFieldValidator>
                        <asp:CompareValidator ID="cmpareTodate" runat="server" ControlToCompare="rdpDateFrom"
                            ValidationGroup="vgAgtAgy" ErrorMessage="To date should be greater than From date."
                            ForeColor="Red" ControlToValidate="rdpTo" Operator="GreaterThanEqual" Display="Dynamic"></asp:CompareValidator>
                    </td>
                </tr>
                <tr>
                    <td>
                        <asp:Label ID="lblShowDetails" runat="server" Text="Show Details?"></asp:Label>
                    </td>
                    <td style="padding-left: 0%">
                        <asp:CheckBox ID="cbShowDtls" runat="server" TabIndex="6" onkeydown="cbShowDtls_onkeydown(this,event);" />
                    </td>
                </tr>
                <tr>
                    <td colspan="3" align="left" style="padding-left: 45%">
                        <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgAgtAgy" OnClientClicking="rbPrint_OnClientClicking" AutoPostBack="false" TabIndex="7"></telerik:RadButton>
                        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;"></telerik:RadButton>
                    </td>
                </tr>
            </table>
        </div>
        <asp:SqlDataSource ID="sdsAgent" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT DISTINCT cp.agent_pty_id agt_pty_id, p.pty_num agt_pty_num, p.name agt_name FROM comm_plans cp JOIN parties p ON(p.pty_id = cp.agent_pty_id) ORDER BY agt_pty_num"></asp:SqlDataSource>
        <asp:SqlDataSource ID="sdsAgency" runat="server" ProviderName="System.Data.OracleClient"
            SelectCommand="SELECT DISTINCT cp.agency_pty_id agy_pty_id, p.pty_num agy_pty_num, p.name agy_name FROM comm_plans cp JOIN parties p ON(p.pty_id = cp.agency_pty_id) ORDER BY agy_pty_num"></asp:SqlDataSource>
        <asp:HiddenField ID="hfAgentID" runat="server" />
        <asp:HiddenField ID="hfAgencyId" runat="server" />
        <asp:HiddenField ID="hfReportName" runat="server" />
    </form>
</body>
</html>
