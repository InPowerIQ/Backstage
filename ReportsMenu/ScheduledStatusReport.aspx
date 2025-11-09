<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ScheduledStatusReport.aspx.vb"
    Inherits="ReportsMenu_ScheduledStatusReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .clsBorderTd
        {
            border: 1px solid #cbdff2;
        }
        .DivRow
        {
            height: 30px;
            width: 500px;
            white-space: nowrap;
            vertical-align: top;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmCustomerServiceResolution" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCustomerServiceResolution" runat="server" BackgroundPosition="Center"
        IsSticky="false">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCustomerServiceResolution" runat="server">
        <script type="text/javascript" language="javascript">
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


            function CustomerServiceResolution_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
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

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
                }
            }

            function rcbRepCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    sender.clearItems();
                    sender.clearSelection();
                }
            }


            function rcbGroupSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                }
            }

            function Group_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                }
            }

            function rbReport_OnClientClicked(sender, args) {               
                if (!Page_ClientValidate("valScheduledStatusReport")) {                  
                    return false;
                }
                else {
                    if ($find("<%= rdpFrmDate.ClientID %>").get_selectedDate() != null && $find("<%= rdpToDate.ClientID %>").get_selectedDate() != null) {
                        $find('<%= ralpCustomerServiceResolution.ClientID %>').show('<%= tblScheduledStatusReport.ClientID %>');
                        var Radiogrp = "";
                        var Grp = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                        var Reportcode = $find("<%= rcbReportCode.ClientID %>").get_text();
                        var Fromdate = $find("<%= rdpFrmDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var Todate = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        if (document.getElementById("<%= rbAll.ClientID %>").checked == true) {
                            Radiogrp = "ALL";
                        }
                        else if (document.getElementById("<%= rbSuccess.ClientID %>").checked == true) {
                            Radiogrp = "SUCCESS";
                        }
                        else if (document.getElementById("<%= rbFailed.ClientID %>").checked == true) {
                            Radiogrp = "FAILED";
                        }
                        var rdfParam = "+P_grp_id=" + Grp + "+p_sent_flag=" + Radiogrp + "+p_type_flag=" + Reportcode + "+p_from_date=" + Fromdate + "+p_to_date=" + Todate;
                        var trdxParam = "+P_GRP_ID=" + Grp + "+P_SENT_FLAG=" + Radiogrp + "+P_TYPE_FLAG=" + Reportcode + "+P_FROM_DATE=" + Fromdate + "+P_TO_DATE=" + Todate;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunScheduledStatusReport(trdxParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("scheduled_status", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }

                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("scheduled_status", "PDF", rdfParam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.RunScheduledStatusReport(trdxParam, RunReportSuccess, RunReportFailure);
                            }
                        }
                    }
                }
            }
                function RunReportSuccess(returnMsg) {
                    if (returnMsg.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbfile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpCustomerServiceResolution.ClientID %>').hide('<%=tblScheduledStatusReport.ClientID %>');
                }

                function RunReportFailure(returnMsg) {
                    $find('<%= ralpCustomerServiceResolution.ClientID %>').hide('<%= tblScheduledStatusReport.ClientID %>');
                    alert(returnMsg.get_message());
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
    <table id="tblScheduledStatusReport" runat="server">
        <tr>
            <td>
                <div style="height: 30px; padding-top: 10px">
                    <asp:Label ID="lblMParameter" runat="server" Text="Mandatory Parameters"></asp:Label>
                </div>
                <div id="tblCustomerServiceResolution" style="padding-left: 2px;
                    padding-top: 2px">
                    <div style="padding-top: 10px;">
                        <div class="DivRow">
                            <asp:Label runat="server" ID="lblFrmDate" Width="60px" Text="From Date"></asp:Label>
                            <telerik:RadDatePicker ID="rdpFrmDate" runat="server" MaxDate="01-01-3000" DateInput-TabIndex="1"
                                MinDate="01-01-1800" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblrfvFrmDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <asp:Label runat="server" ID="lblToDate" Width="30px" Text="To"></asp:Label>
                            <telerik:RadDatePicker ID="rdpToDate" runat="server" MaxDate="01-01-3000" DateInput-TabIndex="2"
                                MinDate="01-01-1800" Width="100px" DateInput-DateFormat="MM-dd-yyyy">
                                <DateInput runat="server" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblrfvToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                        </div>
                        <div style="height: 20px">
                            <asp:RequiredFieldValidator ID="rfvFrmDate" runat="server" ErrorMessage="Please enter From Date"
                                Style="padding-left: 60px" Width="200px" Font-Names="Verdana" Font-Size="8pt"
                                Font-Bold="false" ControlToValidate="rdpFrmDate" ValidateEmptyText="true" ForeColor="Red"
                                ValidationGroup="valScheduledStatusReport" Display="Dynamic"></asp:RequiredFieldValidator>
                            <asp:RequiredFieldValidator ID="rfvIncurredToDate" runat="server" ErrorMessage="Please enter To Date"
                                Style="padding-left: 20px" Font-Names="Verdana" Font-Size="8pt" Font-Bold="false"
                                ControlToValidate="rdpToDate" Width="150px" ValidateEmptyText="true" ForeColor="Red"
                                ValidationGroup="valScheduledStatusReport" Display="Dynamic"></asp:RequiredFieldValidator>
                            <asp:CompareValidator ID="cvTermDate" runat="server" ControlToValidate="rdpToDate"
                                Style="padding-left: 200px" Operator="GreaterThanEqual" Display="Dynamic" ValidationGroup="valScheduledStatusReport"
                                ForeColor="Red" Type="Date" ControlToCompare="rdpFrmDate" ErrorMessage="To Date should be greater than From Date"></asp:CompareValidator>
                        </div>
                            <div class="DivRow">
                            <asp:Label runat="server" ID="lbSelect" Width="10px" Style="width: 10px"></asp:Label>
                            <asp:Label runat="server" ID="lblSelect" Style="vertical-align: top" Text="Select"></asp:Label>
                            <asp:RadioButton runat="server" Style="padding-left: 10px" ID="rbAll" Text="All"
                                GroupName="Select" Checked="true" />
                            <asp:RadioButton ID="rbSuccess" runat="server" Text="Success" GroupName="Select" />
                            <asp:RadioButton ID="rbFailed" runat="server" Text="Failed" GroupName="Select" />
                        </div>
                    </div>
                </div>
                <div >
                    <asp:Label ID="lblOParameter" runat="server" Text="Optional Parameters"></asp:Label>
                </div>          
                <div style="width: 520px; height: 70px; padding-left: 4px; padding-top: 8px">
                    <div class="DivRow" style="white-space: nowrap; padding: 4px">
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblReportCode" Width="60px" runat="server" Text="Report">
                                    </asp:Label>
                                </td>
                                <td>
                                    <telerik:RadComboBox ID="rcbReportCode" runat="server" DataSourceID="sdsReportCode"
                                        EmptyMessage="" Height="350px" Filter="StartsWith" AppendDataBoundItems="true"
                                        HighlightTemplatedItems="true" DataTextField="REPORT_CODE" OnClientKeyPressing="CustomerServiceResolution_OnClientKeyPressing"
                                        DataValueField="REPORT_ID" OnClientDropDownClosed="rcbRepCode_OnClientDropDownClosed"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="3" Width="130px" onkeydown="PreventBackSpaceTemp(this, event);"
                                        DropDownWidth="180px" MarkFirstMatch="true">
                                        <Items>
                                            <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                        </Items>
                                        <HeaderTemplate>
                                            <table>
                                                <tr>
                                                    <td align="left" style="width: 80px;">
                                                        <asp:Label ID="lblcode" runat="server" Text="Report Code"></asp:Label>
                                                    </td>
                                                </tr>
                                            </table>
                                        </HeaderTemplate>
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsReportCode" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
                                            REPORT_ID
                                            , REPORT_CODE
                                       FROM 
                                            SCHEDULED_REPORTS"></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <asp:Label ID="lblGrp" runat="server" Width="60px" Text="Group">
                                    </asp:Label>
                                </td>
                                <td>
                                    <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td>
                                    <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="300px"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                        </table>
                    </div>
                </div>
                <div style="white-space: nowrap;height: 30px; padding-left: 390px;
                    padding-top: 10px">
                    <telerik:RadButton runat="server" ID="rbReport" Text="Generate Report" ValidationGroup="valScheduledStatusReport"
                        TabIndex="5" ToolTip="Generate Report" Width="130px" OnClientClicked="rbReport_OnClientClicked" AutoPostBack ="false">
                    </telerik:RadButton>
                    <asp:HiddenField ID="hfParam" runat="server" />
                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                    <telerik:RadButton ID="rbfile" runat="server" Style="display: none;">
                    </telerik:RadButton>
                </div>
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
