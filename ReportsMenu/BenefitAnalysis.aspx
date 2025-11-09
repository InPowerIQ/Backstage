<%@ Page Language="VB" AutoEventWireup="false" CodeFile="BenefitAnalysis.aspx.vb"
    Inherits="ReportsMenu_BenefitAnalysis" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmBenAnalysis" runat="server">
    <telerik:RadScriptManager ID="rsmBenAnalysis" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpBenefitAnalysis" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <div>
        <telerik:RadScriptBlock ID="rsbBenAnalysis" runat="server">
            <script type="text/javascript">
                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function RedirectToWelcomeScreen() {
                    var url = location.href;
                    var urlparts = url.split("/");
                    var refloc = '';
                    if (urlparts[2].substr(9, 1) == ":") {
                        refloc = "/" + urlparts[3];
                    }
                    window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
                }

                function rcbGroup_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                        $find("<%= rtbBenGrpName.ClientID %>").set_value(grpname);
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }

                function rcbGroup_OnClientTextChange(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbBenGrpName.ClientID %>").clear();
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rbPrint_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgBenAnalysis")) {
                        args.set_cancel(true);
                    }
                    else {
                        if ($find("<%=rdpFromdate.ClientID %>").get_selectedDate() != null) {
                            if ($find("<%=rdpToDate.ClientID %>").get_selectedDate() != null) {
                                $find('<%= ralpBenefitAnalysis.ClientID %>').show('<%= tblBenAnalysis.ClientID %>');
                                var p_grp_id = document.getElementById("<%= hfGrpId.ClientID %>").value;
                                var p_amount_paid = $find("<%= rntbAmtPaid.ClientID %>").get_value();
                                var p_amount_charged = $find("<%= rntbAmtCharged.ClientID %>").get_value();
                                var p_from_date = $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("MM/dd/yyyy");
                                var p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("MM/dd/yyyy");
                                var trdx_p_from_date = $find("<%= rdpFromDate.ClientID%>").get_selectedDate().format("dd-MMM-yyyy");
                                var trdx_p_to_date = $find("<%= rdpToDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                                var rdfparamlist = "+P_AMOUNT_PAID=" + p_amount_paid + "+P_AMOUNT_CHARGED=" + p_amount_charged + "+P_FROM_DATE=" + p_from_date + "+P_TO_DATE=" + p_to_date + "+P_GRP_ID=" + p_grp_id
                                var trdxparamlist = "+P_AMOUNT_PAID=" + p_amount_paid + "+P_AMOUNT_CHARGED=" + p_amount_charged + "+P_FROM_DATE=" + trdx_p_from_date + "+P_TO_DATE=" + trdx_p_to_date + "+P_GRP_ID=" + p_grp_id
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunBenefitAnalysisReport(trdxparamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                                // To call new trdx report via webservice call
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                // To Call  rdf report
                                                wsBackStage.GetReportFileName("benefit_analysis", "PDF", rdfparamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        // To Call  rdf report
                                        wsBackStage.GetReportFileName("benefit_analysis", "PDF", rdfparamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                    }
                                    else {
                                        PageMethods.RunBenefitAnalysisReport(trdxparamlist, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        // To call new trdx report via webservice call
                                    }
                                }
                            }
                        }
                    }
                }

                function GetReportFileNameSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfReportName.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();

                    }
                    else {
                        alert(retval.split("|")[0]);
                        return false;
                    }

                    $find('<%= ralpBenefitAnalysis.ClientID %>').hide('<%= tblBenAnalysis.ClientID %>');
                }


                function GetReportFileNameFailure(retVal) {
                    $find('<%= ralpBenefitAnalysis.ClientID %>').hide('<%= tblBenAnalysis.ClientID %>');
                    alert(retVal.get_message());
                }

                function Group_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbBenGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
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
        <asp:HiddenField ID="hfGrpId" runat="server" />
        <table id="tblBenAnalysis" runat="server" width="100%" style="table-layout: fixed">
            <tr>
                <td>
                    <table width="900px">
                        <tr>
                            <td valign="top" align="left" style="width: 70px">
                                <asp:Label ID="lblHdrGroup" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td valign="top" align="left" style="white-space: nowrap">
                                <UC:ucGroupForGrid ID="ucGrpForGrid" runat="server" />
                            </td>
                            <td valign="top" align="left" style="width: 300px">
                                <telerik:RadTextBox ID="rtbBenGrpName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Width="679px">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table width="900px">
                        <tr>
                            <td valign="top" align="left" style="width: 70px">
                                <asp:Label ID="lblBenfromDate" runat="server" Text="From date"></asp:Label>
                            </td>
                            <td valign="top" align="left" style="width: 132px">
                                <telerik:RadDatePicker ID="rdpFromDate" runat="server" Culture="en-US" Width="110px">
                                    <DateInput ID="diFrmDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="2" MaxDate="01/01/3000" MinDate="01-01-1800">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblfrmReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvFromDate" runat="server" ControlToValidate="rdpFromDate"
                                    ValidationGroup="vgBenAnalysis" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter from date"></asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" align="left" style="width: 59px">
                                <asp:Label ID="lblToDate" runat="server" Text="To date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpToDate" runat="server" Culture="en-US" Width="110px">
                                    <DateInput ID="diToDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                        TabIndex="3" MaxDate="01/01/3000" MinDate="01-01-1800">
                                        <ClientEvents OnKeyPress="RestrictEnterKey" />
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblToReq" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpToDate"
                                    ValidationGroup="vgBenAnalysis" Display="Dynamic" ForeColor="Red" ErrorMessage="Please enter to date"></asp:RequiredFieldValidator>
                                <asp:CompareValidator ID="cvTodate" runat="server" ControlToValidate="rdpToDate"
                                    Type="Date" Display="Dynamic" Operator="GreaterThanEqual" ControlToCompare="rdpFromDate"
                                    ValidationGroup="vgBenAnalysis" ErrorMessage="To Date should be<br/> greater than From date"
                                    ForeColor="Red"></asp:CompareValidator>
                            </td>
                            <td>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblAmtCharged" runat="server" Text="Amount charged"></asp:Label>
                            </td>
                            <td valign="top" style="width: 50px">
                                <telerik:RadNumericTextBox ID="rntbAmtCharged" runat="server" NumberFormat-DecimalDigits="0"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4" Width="110px" Type="Number">
                                    <EnabledStyle HorizontalAlign="Right" />
                                </telerik:RadNumericTextBox>
                            </td>
                            <td valign="top">
                                <asp:Label ID="lblAmountPaid" runat="server" Text="Amount paid"></asp:Label>
                            </td>
                            <td valign="top" style="width: 50px">
                                <telerik:RadNumericTextBox ID="rntbAmtPaid" runat="server" NumberFormat-DecimalDigits="0"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="5" Width="110px" Type="Number">
                                    <EnabledStyle HorizontalAlign="Right" />
                                </telerik:RadNumericTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 875px" align="right" valign="top">
                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" ValidationGroup="vgBenAnalysis"
                                    OnClientClicking="rbPrint_OnClientClicking" TabIndex="6">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfReportName" runat="server" />
                                 <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />                               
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
