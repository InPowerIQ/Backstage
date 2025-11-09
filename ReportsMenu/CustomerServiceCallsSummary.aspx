<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CustomerServiceCallsSummary.aspx.vb"
    Inherits="ReportsMenu_CustomerServiceCallsSummary" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<telerik:RadScriptBlock ID="rsbCustomerServiceCallsSummary" runat="server">
    <script type="text/javascript">

        function RestrictEnterKey(sender, args) {
            if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                args.set_cancel(true);
            }
        }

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

        function CustomerServiceCallsSummary_OnClientKeyPressing(sender, args) {
            if (sender.get_highlightedItem() != null) {
                if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                    sender.set_value(sender.get_highlightedItem().get_value());
                }
            }
        }

        function rbReportInPDFandExcel_OnClientClicking(sender, args) {
            var rdtpCallDateTimeFROM = $find("<%= rdtpCallDateTimeFROM.clientID %>").get_selectedDate();
            var rdtpUpto = $find("<%= rdtpUpto.clientID %>").get_selectedDate();
            if (rdtpCallDateTimeFROM == null) {
                alert('Please enter From Date');
                args.set_cancel(true);
            }
            else if (rdtpUpto == null) {
                alert('Please enter To Date');
                args.set_cancel(true);
            }
            else if (rdtpCallDateTimeFROM > rdtpUpto) {
                alert('Please check the Date Range');
                args.set_cancel(true);
            }
        }

        function rdtpUpto_OnValueChanged(sender, args) {
            if ($find("<%= rdtpUpto.clientId %>").get_selectedDate() != null) {
                var rdtpUpto = $find("<%= rdtpUpto.clientID %>");
                var time = rdtpUpto.get_selectedDate().format("HH:mm:ss");
                var date = rdtpUpto.get_selectedDate().format("MM-dd-yyyy");
                if (time == "00:00:00") {
                    var dt = date + " 23:59:59"
                    rdtpUpto.set_selectedDate(new Date(dt));
                }
            }
        }
        function rbReportInPDF_OnClientClicked(sender, args) {
            $find("<%= ralpCustomerServiceCallsSummary.ClientID %>").show("<%=tblCustomerServiceCallsSummary.ClientID %>");
            //Date parameter for RdfReport
            var fromdate = "";
            if ($find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate() != null) {
                fromdate = $find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
            }

            var todate = "";
            if ($find("<%= rdtpUpto.ClientID %>").get_selectedDate() != null) {
                todate = $find("<%= rdtpUpto.clientId %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
            }
            //Date parameter for TrdxReport
            var from_date = "";
            if ($find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate() != null) {
                from_date = $find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH:mm:ss");
            }

            var to_date = "";
            if ($find("<%= rdtpUpto.ClientID %>").get_selectedDate() != null) {
                to_date = $find("<%= rdtpUpto.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH:mm:ss");
            }   

            var GroupRow = $find("<%= rcbGroupingRowBy.ClientID %>").get_value();
            var GroupColumn = $find("<%= rcbGroupingClm1By.ClientID%>").get_value();
            var GroupColumns = $find("<%= rcbGroupingClm2By.ClientID%>").get_value();
            var rdfParam = "+P_FROM_DATETIME=" + fromdate + "+P_UPTO_DATETIME=" + todate + "+P_ROW_NAME=" + GroupRow + "+P_COL1_NAME=" + GroupColumn + "+P_COL2_NAME=" + GroupColumns + "+P_FOR_EXCEL=N";
            var trdxParam = "+P_FROM_DATETIME=" + from_date + "+P_UPTO_DATETIME=" + to_date + "+P_ROW_NAME=" + GroupRow + "+P_COL1_NAME=" + GroupColumn + "+P_COL2_NAME=" + GroupColumns + "+P_FOR_EXCEL=N";
            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                var i;
                for (i = 0; i < radioLength; i++) {
                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                            PageMethods.RunCustServSummary("pdf", trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            break;
                        }
                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                            wsBackStage.GetReportFileName("cust_serv_summary", "PDF", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            break;
                        }
                    }
                }
            }
            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
            else {
                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                    wsBackStage.GetReportFileName("cust_serv_summary", "PDF", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                }
                else {
                    PageMethods.RunCustServSummary("pdf", trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                }
            }         
        }


        function rbReportInFandExcel_OnClientClicked(sender, args) {
            $find("<%= ralpCustomerServiceCallsSummary.ClientID %>").show("<%=tblCustomerServiceCallsSummary.ClientID %>");
            //Date parameter for RdfReport
            var fromdate = "";
            if ($find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate() != null) {
                fromdate = $find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
            }

            var todate = "";
            if ($find("<%= rdtpUpto.ClientID %>").get_selectedDate() != null) {
                todate = $find("<%= rdtpUpto.ClientID %>").get_selectedDate().format("MM-dd-yyyyHH:mm:ss");
            }
            //Date parameter for TrdxReport
            var from_date = "";
            if ($find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate() != null) {
                from_date = $find("<%= rdtpCallDateTimeFROM.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH:mm:ss");
            }

            var to_date = "";
            if ($find("<%= rdtpUpto.ClientID %>").get_selectedDate() != null) {
                to_date = $find("<%= rdtpUpto.ClientID %>").get_selectedDate().format("MM-dd-yyyy HH:mm:ss");
            }   
            var GroupRow = $find("<%= rcbGroupingRowBy.ClientID %>").get_value();
            var GroupColumn = $find("<%= rcbGroupingClm1By.ClientID%>").get_value();
            var GroupColumns = $find("<%= rcbGroupingClm2By.ClientID%>").get_value();
            var rdfParam = "+P_FROM_DATETIME=" + fromdate + "+P_UPTO_DATETIME=" + todate + "+P_ROW_NAME=" + GroupRow + "+P_COL1_NAME=" + GroupColumn + "+P_COL2_NAME=" + GroupColumns + "+P_FOR_EXCEL=Y";
            var trdxParam = "+P_FROM_DATETIME=" + from_date + "+P_UPTO_DATETIME=" + to_date + "+P_ROW_NAME=" + GroupRow + "+P_COL1_NAME=" + GroupColumn + "+P_COL2_NAME=" + GroupColumns + "+P_FOR_EXCEL=Y";
            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                var i;
                for (i = 0; i < radioLength; i++) {
                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                            PageMethods.RunCustServSummary("xlsx", trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            break;
                        }
                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                            wsBackStage.GetReportFileName("cust_serv_summary", "DELIMITEDDATA", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            break;
                        }
                    }
                }
            }
            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
            else {
                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                    wsBackStage.GetReportFileName("cust_serv_summary", "DELIMITEDDATA", rdfParam, GetReportFileNameSuccess, GetReportFileNameFailure);
                }
                else {
                    PageMethods.RunCustServSummary("xlsx", trdxParam, GetReportFileNameSuccess, GetReportFileNameFailure);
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

        function GetReportFileNameSuccess(retVal) {

            if (retVal.split("|")[0] == "SUCCESS") {
                document.getElementById("<%= hfReportName.ClientID %>").value = retVal.split("|")[1];
                $find("<%= rbFile.ClientID %>").click();

            }
            else {
                alert(retVal.split("|")[0]);
                return false;
            }

            $find('<%= ralpCustomerServiceCallsSummary.ClientID %>').hide('<%= tblCustomerServiceCallsSummary.ClientID %>');
        }


        function GetReportFileNameFailure(retVal) {
            $find('<%= ralpCustomerServiceCallsSummary.ClientID %>').hide('<%= tblCustomerServiceCallsSummary.ClientID %>');
            alert(retVal.get_message());
        }    
    </script>
</telerik:RadScriptBlock>
<body>
    <form id="fmCustomerServiceCallsSummary" runat="server">
    <telerik:RadScriptManager ID="rsmCustomerServiceCallsSummary" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCustomerServiceCallsSummary" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <table id="tblCustomerServiceCallsSummary" runat="server">
        <tr>
            <td>
                <asp:Label ID="lblCallDateTimeFROM" runat="server" Width="130px" Text="Calls DateTime FROM:"></asp:Label>
            </td>
            <td>
                <telerik:RadDateTimePicker runat="server" ID="rdtpCallDateTimeFROM" MaxDate="01-01-3000"
                    MinDate="01-01-1800" DateInput-TabIndex="1" Width="170px" DateInput-DateFormat="MM-dd-yyyy HH:mm:ss" 
                    DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                    <TimePopupButton Visible="false" />
                </telerik:RadDateTimePicker>
            </td>
            <td>
                <asp:Label ID="lblUpto" runat="server" Width="130px" Text="Calls DateTime UPTO:"></asp:Label>
            </td>
            <td>
                <telerik:RadDateTimePicker runat="server" ID="rdtpUpto" MaxDate="01-01-3000" MinDate="01-01-1800"
                    DateInput-ClientEvents-OnValueChanged="rdtpUpto_OnValueChanged" DateInput-TabIndex="2" 
                    Width="170px" DateInput-DateFormat="MM-dd-yyyy HH:mm:ss" DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                    <TimePopupButton Visible="false" />
                </telerik:RadDateTimePicker>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblGroupingRowBy" runat="server" Width="130px" Text="Grouping Row by:"></asp:Label>
            </td>
            <td>
                <telerik:RadComboBox runat="server" ID="rcbGroupingRowBy" Width="150px" TabIndex="3"
                    OnClientKeyPressing="CustomerServiceCallsSummary_OnClientKeyPressing" MarkFirstMatch="true"
                    Filter="StartsWith" HighlightTemplatedItems="true">
                    <Items>
                        <telerik:RadComboBoxItem runat="server" Text="Call Rep Name" Value="C" Selected="true" />
                        <telerik:RadComboBoxItem runat="server" Text="Call Date" Value="D" />
                        <telerik:RadComboBoxItem runat="server" Text="Call Type" Value="T" />
                    </Items>
                </telerik:RadComboBox>
            </td>
        </tr>
        <tr>
            <td>
                <asp:Label ID="lblGroupingClm1By" runat="server" Width="130px" Text="Grouping Column1 by:"></asp:Label>
            </td>
            <td>
                <telerik:RadComboBox runat="server" ID="rcbGroupingClm1By" Width="150px" TabIndex="4"
                    OnClientKeyPressing="CustomerServiceCallsSummary_OnClientKeyPressing" Filter="StartsWith"
                    MarkFirstMatch="true" HighlightTemplatedItems="true">
                    <Items>
                        <telerik:RadComboBoxItem runat="server" Text="Call Rep Name" Value="C" />
                        <telerik:RadComboBoxItem runat="server" Text="Call Date" Value="D" Selected="true" />
                        <telerik:RadComboBoxItem runat="server" Text="Call Type" Value="T" />
                    </Items>
                </telerik:RadComboBox>
            </td>
            <td>
                <asp:Label ID="lblGroupingClm2By" runat="server" Width="130px" Text="Grouping Column2 by:"></asp:Label>
            </td>
            <td>
                <telerik:RadComboBox runat="server" ID="rcbGroupingClm2By" Width="150px" TabIndex="5"
                    OnClientKeyPressing="CustomerServiceCallsSummary_OnClientKeyPressing" HighlightTemplatedItems="true"
                    MarkFirstMatch="true" Filter="StartsWith">
                    <Items>
                        <telerik:RadComboBoxItem runat="server" Text="Call Rep Name" Value="C" />
                        <telerik:RadComboBoxItem runat="server" Text="Call Date" Value="D" />
                        <telerik:RadComboBoxItem runat="server" Text="Call Type" Value="T" Selected="true" />
                    </Items>
                </telerik:RadComboBox>
            </td>
        </tr>
        <tr align="center">
            <td colspan="4">
                <telerik:RadButton ID="rbReportInPDF" Text="Report in PDF" ToolTip="Report in PDF"
                    TabIndex="6" OnClientClicked="rbReportInPDF_OnClientClicked" runat="server" OnClientClicking="rbReportInPDFandExcel_OnClientClicking">
                </telerik:RadButton>
                <telerik:RadButton ID="rbReportInExcel" Text="Report in Excel" ToolTip="Report in Excel"
                    TabIndex="7" OnClientClicked="rbReportInFandExcel_OnClientClicked" runat="server"
                    OnClientClicking="rbReportInPDFandExcel_OnClientClicking">
                </telerik:RadButton>
                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                </telerik:RadButton>
                <asp:HiddenField ID="hfReportName" runat="server" />
                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
            </td>
        </tr>
    </table>
    </form>
</body>
</html>
