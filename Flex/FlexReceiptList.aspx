<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexReceiptList.aspx.vb"
    Inherits="Flex_FlexReceiptList" %>

<%@ Register Src="~/Tools/ucBankAccForGrid.ascx" TagName="ucBankAccForGrid" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFlxRecepList" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmFlxRecepList" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralFlxRecepList" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbFlxRecepList" runat="server">
                <script language="javascript" type="text/javascript">

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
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

                    function rcbBankAcc_ClientSelectedIndexChanged(sender, args) {
                        var rtbFlxDesc = $find("<%= rtbFlxDesc.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbFlxDesc.set_value(sender.get_selectedItem().get_attributes().getAttribute("Description"));
                        }
                        else {
                            rtbFlxDesc.set_value("");
                        }

                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_items().clear();
                        $find("<%= rtbFlxGrpName.ClientID %>").set_value("");
                        $find("<%= rdpFlxFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxToDate.ClientID %>").set_selectedDate("");
                    }

                    function rcbFlxRepGroup_ClientSelectedIndexChanged(sender, args) {
                        var rtbFlxGrpName = $find("<%= rtbFlxGrpName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbFlxGrpName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        else {
                            rtbFlxGrpName.set_value("");
                        }
                    }

                    function rcbBankAcc_OnClientTextChange(sender, args) {
                        var rcbBankAcc = $find("<%= ucBankAccForGrid.ClientID %>" + "_rcbBankAcc");
                        if (sender.get_value() == "") {
                            $find("<%= rtbFlxDesc.ClientID %>").set_value("");
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                        $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_items().clear();
                        $find("<%= rtbFlxGrpName.ClientID %>").set_value("");
                        $find("<%= rdpFlxFrmDate.ClientID %>").set_selectedDate("");
                        $find("<%= rdpFlxToDate.ClientID %>").set_selectedDate("");
                        }
                    }

                    function rcbBankAcc_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbFlxDesc.ClientID %>").set_value("");
                            $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").clearSelection();
                            $find("<%= rtbFlxGrpName.ClientID %>").set_value("");
                        }
                    }

                    function rcbFlxRepGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbFlxGrpName.ClientID %>").set_value("");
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

                    function rbExFormat_OnClientClicked(sender, args) {

                        $find("<%= ralFlxRecepList.ClientID %>").show("<%= tblFlxRecepList.ClientID %>");

                        var BankId = $find("<%= ucBankAccForGrid.ClientID %>" + "_rcbBankAcc").get_value();
                        var GrpID = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();

                        var fromdate = "";

                        if ($find("<%= rdpFlxFrmDate.clientId %>").get_selectedDate() != null) {
                            fromdate = $find("<%= rdpFlxFrmDate.clientId %>").get_selectedDate().format("MM-dd-yyyy");
                        }

                        var todate = "";

                        if ($find("<%= rdpFlxToDate.clientId %>").get_selectedDate() != null) {
                            todate = $find("<%= rdpFlxToDate.clientId %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        

                        var rdfparam = "+P_BNK_ACC_ID=" + BankId + "+P_GRP_ID=" + GrpID + "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate;
                        var trdxparam = "+P_BNK_ACC_ID=" + BankId + "+P_GRP_ID=" + GrpID + "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate  + "+P_FOR_EXCEL=Y"  ;
                         // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnology and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                       PageMethods.RunFlexReceiptListXlsReport(trdxparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("flex_receipt_list", "DELIMITEDDATA", rdfparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("flex_receipt_list", "DELIMITEDDATA", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                               PageMethods.RunFlexReceiptListXlsReport(trdxparam, RunReportSuccess, RunReportFailure);
                            }
                        }
                       
                    }

                    function rbReportFormat_OnClientClicked(sender, args) {

                        $find("<%= ralFlxRecepList.ClientID %>").show("<%= tblFlxRecepList.ClientID %>");

                        var BankId = $find("<%= ucBankAccForGrid.ClientID %>" + "_rcbBankAcc").get_value();
                        var GrpID = $find("<%= ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();

                        var fromdate = "";

                        if ($find("<%= rdpFlxFrmDate.clientId %>").get_selectedDate() != null) {
                            fromdate = $find("<%= rdpFlxFrmDate.clientId %>").get_selectedDate().format("MM-dd-yyyy");
                        }

                        var todate = "";

                        if ($find("<%= rdpFlxToDate.clientId %>").get_selectedDate() != null) {
                            todate = $find("<%= rdpFlxToDate.clientId %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        var rdfparam = "+P_BNK_ACC_ID=" + BankId + "+P_GRP_ID=" + GrpID + "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate;
                         var trdxparam = "+P_BNK_ACC_ID=" + BankId + "+P_GRP_ID=" + GrpID + "+P_FROM_DATE=" + fromdate + "+P_TO_DATE=" + todate + "+P_FOR_EXCEL=N" ;
                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnology and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                       PageMethods.RunFlexReceiptListPdfReport(trdxparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("flex_receipt_list", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("flex_receipt_list", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                            }
                            else {
                               PageMethods.RunFlexReceiptListPdfReport(trdxparam, RunReportSuccess, RunReportFailure);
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
                        $find('<%= ralFlxRecepList.ClientID %>').hide('<%= tblFlxRecepList.ClientID %>');
                    }

                    function RunReportFailure(result) {
                        $find('<%= ralFlxRecepList.ClientID %>').hide('<%= tblFlxRecepList.ClientID %>');
                        alert(result.get_message());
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
            <table id="tblFlxRecepList" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <asp:HiddenField ID="hfBnkID" runat="server" />
                        <asp:HiddenField ID="hfReportName" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="middle">
                                    <asp:Label ID="lblBnkCde" runat="server" Text="Bank Code"></asp:Label>
                                </td>
                                <td>
                                    <UC:ucBankAccForGrid ID="ucBankAccForGrid" runat="server" />
                                </td>
                                <td style="padding-left: 10px" valign="middle">
                                    <asp:Label ID="lblFlxDesc" runat="server" Text="Description"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbFlxDesc" runat="server" Width="250px" ReadOnly="true"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="middle">
                                    <asp:Label ID="lblFlxGrp" runat="server" Text="Group Num"></asp:Label>
                                </td>
                                <td>
                                    <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                </td>
                                <td style="padding-left: 10px" valign="middle">
                                    <asp:Label ID="lblFlxName" runat="server" Text="Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbFlxGrpName" runat="server" Width="250px" ReadOnly="true"
                                        onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="middle">
                                    <asp:Label ID="lblFlxFrmDate" runat="server" Text="From Date"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpFlxFrmDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                        Width="100px" MaxDate="01-01-3000">
                                        <DateInput ID="diFlxFrmDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="3"
                                            DisplayDateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                                <td style="padding-left: 10px" valign="middle">
                                    <asp:Label ID="lblFlxToDate" runat="server" Text="To Date"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpFlxToDate" runat="server" AutoPostBack="false" MinDate="01-01-1900"
                                        Width="100px" MaxDate="01-01-3000">
                                        <DateInput ID="diFlxToDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="4" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                </td>
                            </tr>
                            <tr>
                                <td></td>
                                <td style="padding-left: 10px" height="30px">
                                    <telerik:RadButton ID="rbReportFormat" runat="server" Text="Generate Report" TabIndex="5"
                                        ToolTip="Enter value for Generate Report" OnClientClicked="rbReportFormat_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbExFormat" runat="server" Text="Generate Excel" TabIndex="6"
                                        ToolTip="Enter value for Generate Excel" OnClientClicked="rbExFormat_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                                </td>
                                <td></td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>
