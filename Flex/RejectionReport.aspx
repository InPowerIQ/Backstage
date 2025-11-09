<%@ Page Language="VB" AutoEventWireup="false" CodeFile="RejectionReport.aspx.vb"
    Inherits="Flex_RejectionReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucPlanSearch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmRejectionReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmFlexRejectionReport" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpFlexRejectionReport" runat="server" />
            <telerik:RadScriptBlock ID="rsbRejectionReport" runat="server">
                <script type="text/javascript" language="javascript">
                    var alertFlag = "YES";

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

                    function rcbRejRepGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            document.getElementById("<%= ucPlanNum.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }
                    }

                    function rcbRejRepGroup_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");
                            document.getElementById("<%= ucPlanNum.ClientID  %>" + "_hfGrpID").value = sender.get_value();
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbDescription.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }

                    }

                    function rcbEmployeeSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }
                    }

                    function rcbEmployeeSSN_OnClientSelectedIndexChanged(sender, args) {
                        if (args.get_item() != null) {
                            $find("<%= rtbEmployeeName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("NAME"));
                        }
                    }

                    function rcbEmployeeSSN_OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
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

                    function cvGroup_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function cvPlanNum_ClientValidationFunction(sender, args) {
                        if ($find(sender.id.replace("cvPlanNum", "ucPlanNum_rcbPlans")).get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }

                    }

                    function rcbEmployeeSSN_OnClientItemsRequesting(sender, args) {
                        args.get_context()["PLN_ID"] = $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").get_value();
                        args.get_context()["matchStr"] = sender.get_text();
                    }

                    function rcbEmployeeSSN_OnClientItemsRequested(sender, args) {
                        if (sender.get_items().get_count() != 0) {
                            if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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
                    // Added by M.Ushanandhini M on (11-16-2016) - To generate the report --Begin
                    function rbRejRepPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valFlexClaimsStatusReport")) {
                            args.set_cancel(true)
                        }
                        else {
                            $find("<%=ralpFlexRejectionReport.ClientID %>").show("<%=tblRejectionRpt.ClientID %>")
                            // Added by Muthukaalai G On (25-Apr-2019) - Calling TelerikReport (FlexRejectAmtRep01) From ReportsWS
                            var rdfParamList = "+cg$p_p_from_date=" + $find("<%=rdpClaimsBetween.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+cg$p_p_grp_id=" + $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+cg$p_p_pln_id=" + $find("<%=ucPlanNum.ClientID%>" + "_rcbPlans").get_value() + "+cg$p_p_pln_prt_id=" + $find("<%=rcbEmployeeSSN.ClientID %>").get_value() + "+cg$p_p_to_date=" + $find("<%=rdpAnd.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var trdxParamList = "+P_FROM_DATE=" + $find("<%=rdpClaimsBetween.ClientID %>").get_selectedDate().format("MM-dd-yyyy") + "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value() + "+P_PLN_ID=" + $find("<%=ucPlanNum.ClientID%>" + "_rcbPlans").get_value() + "+P_PLN_PRT_ID=" + $find("<%=rcbEmployeeSSN.ClientID %>").get_value() + "+P_TO_DATE=" + $find("<%=rdpAnd.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunFlexRejectAmtRep01Report("PDF", trdxParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("flex_reject_amt_rep_01", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("flex_reject_amt_rep_01", "PDF", rdfParamList, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunFlexRejectAmtRep01Report("PDF", trdxParamList, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retval.split("|")[1]);
                        }
                        $find("<%= ralpFlexRejectionReport.ClientID %>").hide("<%= tblRejectionRpt.ClientID %>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpFlexRejectionReport.ClientID %>").hide("<%= tblRejectionRpt.ClientID %>");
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
            <table id="tblRejectionRpt" runat="server" width="680px">
                <tr>
                    <td>
                        <table id="tblRejectionReport" runat="server" width="100%" style="table-layout: fixed; white-space: nowrap">
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td height="30px" width="100px" align="left" valign="top">
                                                <asp:Label ID="lblRejRptGrpNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td width="180px" align="left" valign="top">
                                                <table>
                                                    <tr valign="top">
                                                        <td>
                                                            <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                            <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbGroupName"
                                                                Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                                                ValidationGroup="valFlexClaimsStatusReport" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblrfvGroup" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblRejRptGrpNme" runat="server" Text="Group Name"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td height="30px" width="100px" align="left" valign="top">
                                                <asp:Label ID="lblRejRptPlnNum" runat="server" Text="Plan Num"></asp:Label>
                                            </td>
                                            <td width="180px" align="left" valign="top">
                                                <table>
                                                    <tr valign="top">
                                                        <td>
                                                            <uc:ucPlanSearch ID="ucPlanNum" runat="server" />
                                                            <br />
                                                            <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbDescription"
                                                                Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                                                ValidationGroup="valFlexClaimsStatusReport" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                                        </td>
                                                        <td>
                                                            <asp:Label ID="lblrfvPlan" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblRejRptPlnDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td height="30px" width="100px" align="left" valign="top">
                                                <asp:Label ID="lblRejRptEmpSSN" runat="server" Text="Employee SSN"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <table>
                                                    <tr>
                                                        <td>
                                                            <telerik:RadComboBox ID="rcbEmployeeSSN" runat="server" TabIndex="3" MarkFirstMatch="true"
                                                                EnableLoadOnDemand="true" OnClientKeyPressing="rcbEmployeeSSN_OnClientKeyPressing"
                                                                Filter="StartsWith" OnClientItemsRequesting="rcbEmployeeSSN_OnClientItemsRequesting"
                                                                HighlightTemplatedItems="true" DropDownWidth="600px" Width="150px" OnClientItemsRequested="rcbEmployeeSSN_OnClientItemsRequested"
                                                                AppendDataBoundItems="true" OnClientSelectedIndexChanged="rcbEmployeeSSN_OnClientSelectedIndexChanged"
                                                                OnClientDropDownClosed="rcbEmployeeSSN_OnClientDropDownClosed">
                                                                <WebServiceSettings Path="RejectionReport.aspx" Method="GetFlexParties">
                                                                </WebServiceSettings>
                                                                <HeaderTemplate>
                                                                    <table width="100%" style="table-layout: fixed">
                                                                        <tr>
                                                                            <td style="width: 100px;" align="left">
                                                                                <asp:Label ID="lblHdrCostCenter" runat="server" Text="SSN"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 150px;" align="left">
                                                                                <asp:Label ID="lblHdrDescription" runat="server" Text="Name"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 150px;" align="left">
                                                                                <asp:Label ID="lblHdrPlanNum" runat="server" Text="Plan Num"></asp:Label>
                                                                            </td>
                                                                            <td style="width: 150px;" align="left">
                                                                                <asp:Label ID="lblDescription" runat="server" Text="Description"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                        <table>
                                            <tr>
                                                <td style="width: 100px;" align="left">
                                                     #= Text #
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                     #= Attributes.NAME #
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    #= Attributes.PLN_NUM #
                                                </td>
                                                <td style="width: 150px;" align="left">
                                                    #= Attributes.DESCRIPTION #
                                                </td>
                                            </tr>
                                        </table>
                                                                </ClientItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="top">
                                                <asp:Label ID="lblRejRptEmpNme" runat="server" Text="Employee Name"></asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadTextBox ID="rtbEmployeeName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:Label ID="lblRejRptDteRge" runat="server" Text="Date Range"></asp:Label>
                                                <table>
                                                    <tr>
                                                        <td height="30px" width="100px" align="left" valign="top">
                                                            <asp:Label ID="lblRejRptClmBet" runat="server" Text="Claims between"></asp:Label>
                                                        </td>
                                                        <td width="160px" align="left" valign="top">
                                                            <telerik:RadDatePicker ID="rdpClaimsBetween" runat="server" MinDate="1900-01-01"
                                                                MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                                                <DateInput ID="diRejRptClmBet" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblrfvClaimBet" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvClaimsBetween" runat="server" ControlToValidate="rdpClaimsBetween"
                                                                ValidationGroup="valFlexClaimsStatusReport" InitialValue="" ErrorMessage="Please enter the Claims Between Date."
                                                                ForeColor="Red" Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                        </td>
                                                        <td width="40px" align="left" valign="top">
                                                            <asp:Label ID="lblRejRptAnd" runat="server" Text="and"></asp:Label>
                                                        </td>
                                                        <td width="180px" align="left" valign="top">
                                                            <telerik:RadDatePicker ID="rdpAnd" runat="server" MinDate="1900-01-01" MaxDate="01-01-3000"
                                                                DateInput-DateFormat="MM-dd-yyyy" Width="100px">
                                                                <DateInput ID="diRejRptAnd" runat="server" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                </DateInput>
                                                            </telerik:RadDatePicker>
                                                            <asp:Label ID="lblrfvTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                            <br />
                                                            <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpAnd"
                                                                ValidationGroup="valFlexClaimsStatusReport" InitialValue="" ErrorMessage="Please enter the And Date."
                                                                ForeColor="Red" Display="Dynamic">
                                                            </asp:RequiredFieldValidator>
                                                            <asp:CompareValidator ID="cvAnd" runat="server" ControlToValidate="rdpAnd" ControlToCompare="rdpClaimsBetween"
                                                                Operator="GreaterThanEqual" ValidationGroup="valFlexClaimsStatusReport" Type="Date"
                                                                ForeColor="Red" ErrorMessage="Invalid date range." Display="Dynamic"></asp:CompareValidator>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                        </tr>
                                    </table>
                                    <table width="100%" style="table-layout: fixed">
                                        <tr valign="middle" height="45px">
                                            <td width="220px"></td>
                                            <td>
                                                <telerik:RadButton ID="rbRejRepPrint" runat="server" Text="Print" TabIndex="6" ValidationGroup="valFlexClaimsStatusReport"
                                                    OnClientClicking="rbRejRepPrint_OnClientClicking" ToolTip="Enter value for Print"
                                                    AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:HiddenField ID="hfParam" runat="server" />
                                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
                                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
                                            </td>
                                        </tr>
                                    </table>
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
