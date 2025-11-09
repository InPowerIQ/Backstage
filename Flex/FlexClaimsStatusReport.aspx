<%@ Page Language="VB" AutoEventWireup="false" CodeFile="FlexClaimsStatusReport.aspx.vb"
    Inherits="Flex_FlexClaimsStatusReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCbPlanSearch.ascx" TagName="ucPlanSearch" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmFlxClmStatusRpt" runat="server">
        <telerik:RadScriptManager ID="rsmFlexClaimsStatusReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpFlexClaimsStatusReport" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <div>
            <telerik:RadScriptBlock ID="rsbFlexClaimsStatusReport" runat="server">
                <script type="text/javascript" language="javascript">

                    var alertFlag = "YES";

                    function pageLoad() {
                        $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    }

                    function rcbFlxClmStaGroup_SelectedIndexChanged(sender, args) {
                        var rtbGroupName = $find("<%= rtbGroupName.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbGroupName.set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        }
                        else {
                            rtbGroupName.set_value("");
                        }
                        document.getElementById("<%= ucPlanNum.ClientID  %>" + "_hfGrpID").value = sender.get_value();

                        $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                        $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").get_items().clear();
                        $find("<%= rtbDescription.ClientID %>").set_value("");

                        $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                        $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                        $find("<%= rtbEmployeeName.ClientID %>").set_value("");

                        $find("<%= rdpStatClaimsBetween.ClientID %>").set_selectedDate("");
                        $find("<%= rdpStatAnd.ClientID %>").set_selectedDate("");

                    }

                    function rcbFlxClmStaGroup_OnClientTextChange(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbGroupName.ClientID %>").set_value("");

                            document.getElementById("<%=ucPlanNum.ClientID %>" + "_hfGrpID").value = "";

                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").clearSelection();
                            $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans").get_items().clear();
                            $find("<%= rtbDescription.ClientID %>").set_value("");

                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");

                            $find("<%= rdpStatClaimsBetween.ClientID %>").set_selectedDate("");
                            $find("<%= rdpStatAnd.ClientID %>").set_selectedDate("");
                        }
                    }

                    function rcbPlans_OnClientDropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbDescription.ClientID %>").set_value("");
                            $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                        }
                    }

                    function rcbPlans_OnClientSelectedIndexChanged(sender, args) {
                        var rtbPlans = $find("<%= rtbDescription.ClientID %>");
                        if (sender.get_selectedItem() != null) {
                            rtbPlans.set_value(sender.get_selectedItem().get_attributes().getAttribute("Descrip"));
                        }
                        else {
                            rtbPlans.set_value("");
                        }
                        $find("<%= rcbEmployeeSSN.ClientID %>").clearSelection();
                        $find("<%= rcbEmployeeSSN.ClientID %>").trackChanges();
                        $find("<%= rcbEmployeeSSN.ClientID %>").get_items().clear();
                        $find("<%= rcbEmployeeSSN.ClientID %>").commitChanges();
                        $find("<%= rtbEmployeeName.ClientID %>").set_value("");
                    }

                    function rcbEmployeeSSN_OnClientDropDownClosed(sender, args) {
                        if (sender.get_text() == "") {
                            $find("<%= rtbEmployeeName.ClientID %>").set_value("");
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

                    function rcbEmployeeSSN_OnClientSelectedIndexChanged(sender, args) {
                        var rcbEmployeeSSN = sender.get_id();
                        var rtbEmployeeName = $find("<%= rtbEmployeeName.ClientID %>");
                        var senderID = sender.get_element().id;
                        if (args.get_item() != null) {
                            var lblEmpName = sender.get_selectedItem().get_attributes().getAttribute("PTY_NAME");
                            rtbEmployeeName.set_value(lblEmpName);
                        }
                        else {
                            rtbEmployeeName.set_value("");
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
                        var rcbGroup = $find(sender.id.replace("cvGroup", "ucGroupForGrid_rcbGroup"));
                        if (rcbGroup.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }

                    function cvPlanNum_ClientValidationFunction(sender, args) {
                        var rcbPlans = $find(sender.id.replace("cvPlanNum", "ucPlanNum_rcbPlans"));
                        if (rcbPlans.get_value() == "") {
                            args.IsValid = false;
                        }
                        else {
                            args.IsValid = true;
                        }
                    }


                    function rcbEmployeeSSN_OnClientItemsRequesting(sender, args) {
                        var rcbPlans = $find("<%= ucPlanNum.ClientID %>" + "_rcbPlans");
                        sender.trackChanges();

                        args.get_context()["PLN_ID"] = rcbPlans.get_value();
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
                    // Added by M.Ushanandhini on(11-14-2016)  To generate the Report --Begin
                    function rbPrint_OnClientClicking(sender, args) {
                        if (!Page_ClientValidate("valFlexClaimsStatusReport"))
                            args.set_cancel(true);
                        else {
                            $find("<%=ralpFlexClaimsStatusReport.ClientID %>").show("<%=tblFlexClaimsStatusRpt.ClientID %>")
                            var ShowFailOnly = document.getElementById("<%=cbShowFailedOnly.ClientID %>").checked == true ? "Y" : "N";
                            // Added by Abinaya B on(02-12-2020)  As per the Jambu's instruction we have added MaskSSN parameter in both rdf & trdx.
                            var MaskSSN = document.getElementById("<%=cbMaskSSN.ClientID %>").checked == true ? "Y" : "N";
                            var rdfparam = "+cg$p_p_from_date=" + $find("<%=rdpStatClaimsBetween.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+cg$p_p_grp_id=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() +
                                "+cg$p_p_pln_id=" + $find("<%=ucPlanNum.ClientID%>" + "_rcbPlans").get_value() +
                                "+cg$p_p_pty_id=" + $find("<%=rcbEmployeeSSN.ClientID %>").get_value() +
                                "+cg$p_p_show_err=" + ShowFailOnly +
                                "+cg$p_p_to_date=" + $find("<%=rdpStatAnd.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+cg$p_p_mask_ssn=" + MaskSSN 
                            var trdxparam = "+P_FROM_DATE=" + $find("<%=rdpStatClaimsBetween.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_GRP_ID=" + $find("<%=ucGroupForGrid.ClientID%>" + "_rcbGroup").get_value() +
                                "+P_PLN_ID=" + $find("<%=ucPlanNum.ClientID%>" + "_rcbPlans").get_value() +
                                "+P_PTY_ID=" + $find("<%=rcbEmployeeSSN.ClientID %>").get_value() +
                                "+P_SHOW_ERR=" + ShowFailOnly +
                                "+P_TO_DATE=" + $find("<%=rdpStatAnd.ClientID %>").get_selectedDate().format("MM-dd-yyyy") +
                                "+P_MASK_SSN=" + MaskSSN 
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnology and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunFlexClaimsStatusReport(trdxparam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("flex_clm_status_rep_01", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("flex_clm_status_rep_01", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunFlexClaimsStatusReport(trdxparam, RunReportSuccess, RunReportFailure);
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
                        $find("<%= ralpFlexClaimsStatusReport.ClientID %>").hide("<%= tblFlexClaimsStatusRpt.ClientID %>");
                    }

                    function RunReportFailure(retval) {
                        $find("<%= ralpFlexClaimsStatusReport.ClientID %>").hide("<%= tblFlexClaimsStatusRpt.ClientID %>");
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

                //End
                </script>
            </telerik:RadScriptBlock>
            <table id="tblFlexClaimsStatusRpt" runat="server" width="680px">
                <tr>
                    <td>
                        <table id="tblFlexClaimsStatusReport" runat="server" width="100%" style="table-layout: fixed; white-space: nowrap">
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td height="30px" width="100px" valign="middle">
                                                <asp:Label ID="lblFlxClmStaGrpNum" runat="server" Text="Group Num"></asp:Label>
                                            </td>
                                            <td width="180px" align="left">
                                                <table>
                                                    <tr valign="top">
                                                        <td style="padding-left: 2px">
                                                            <uc:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                                                        </td>
                                                        <td valign="middle">
                                                            <asp:Label ID="lblrfvGroup" runat="server" ForeColor="Red" Text="*"></asp:Label><br />
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="middle">
                                                <asp:Label ID="lblFlxClmStaGrpNme" runat="server" Text="Group Name"></asp:Label>
                                            </td>
                                            <td valign="middle">
                                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td></td>
                                            <td style="padding-left: 6px; width: 180px" valign="middle">
                                                <asp:CustomValidator ID="cvGroup" runat="server" ControlToValidate="rtbGroupName"
                                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Group"
                                                    ValidationGroup="valFlexClaimsStatusReport" ClientValidationFunction="cvGroup_ClientValidationFunction"></asp:CustomValidator>
                                            </td>
                                        </tr>
                                        <tr valign="top">
                                            <td height="30px" width="100px" align="left" valign="middle">
                                                <asp:Label ID="lblFlxClmStaPlnNum" runat="server" Text="Plan Num"></asp:Label>
                                            </td>
                                            <td width="180px" align="left" valign="middle">
                                                <table>
                                                    <tr valign="middle">
                                                        <td>
                                                            <uc:ucPlanSearch ID="ucPlanNum" runat="server" />
                                                            <br />

                                                        </td>
                                                        <td valign="middle">
                                                            <asp:Label ID="lblrfvPlan" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td valign="middle">
                                                <asp:Label ID="lblFlxClmStaPlnDesc" runat="server" Text="Description"></asp:Label>
                                            </td>
                                            <td valign="middle">
                                                <telerik:RadTextBox ID="rtbDescription" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td></td>
                                            <td style="padding-left: 8px; width: 180px" valign="middle">
                                                <asp:CustomValidator ID="cvPlanNum" runat="server" ControlToValidate="rtbDescription"
                                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="Please select the Plan"
                                                    ValidationGroup="valFlexClaimsStatusReport" ClientValidationFunction="cvPlanNum_ClientValidationFunction"></asp:CustomValidator>
                                            </td>
                                        </tr>
                                        <tr valign="top">
                                            <td height="30px" width="100px" align="left" valign="top">
                                                <asp:Label ID="lblFlxClmStaEmpSSN" runat="server" Text="Employee SSN"></asp:Label>
                                            </td>
                                            <td>
                                                <table>
                                                    <tr>
                                                        <td>
                                                            <telerik:RadComboBox ID="rcbEmployeeSSN" runat="server" Width="150px" DropDownWidth="400px"
                                                                OnClientItemsRequesting="rcbEmployeeSSN_OnClientItemsRequesting" MarkFirstMatch="true"
                                                                Height="400px" TabIndex="3" OnClientDropDownClosed="rcbEmployeeSSN_OnClientDropDownClosed"
                                                                OnClientKeyPressing="rcbEmployeeSSN_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbEmployeeSSN_OnClientSelectedIndexChanged"
                                                                Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" OnClientItemsRequested="rcbEmployeeSSN_OnClientItemsRequested"
                                                                HighlightTemplatedItems="true" EnableLoadOnDemand="true" AutoPostBack="false">
                                                                <WebServiceSettings Path="FlexClaimsStatusReport.aspx" Method="GetFlexParties">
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
                                                                                <asp:Label ID="lblHdrFirstName" runat="server" Text="First Name"></asp:Label>
                                                                            </td>
                                                                        </tr>
                                                                    </table>
                                                                </HeaderTemplate>
                                                                <ClientItemTemplate>
                                                    <table>
                                                        <tr>
                                                            <td style="width: 100px;">
                                                                #= Text #
                                                            </td>
                                                            <td style="width: 150px;">
                                                                #= Attributes.NAME #
                                                            </td>
                                                            <td style="width: 150px;">
                                                                #= Attributes.FIRST_NAME #
                                                            </td>                                               
                                                        </tr>
                                                    </table>
                                                                </ClientItemTemplate>
                                                            </telerik:RadComboBox>
                                                        </td>
                                                    </tr>
                                                </table>
                                            </td>
                                            <td>
                                                <asp:Label ID="lblFlxClmStaEmpNme" runat="server" Text="Employee Name"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadTextBox ID="rtbEmployeeName" runat="server" Width="300px" onkeydown="PreventBackSpaceTemp(this, event);"
                                                    ClientEvents-OnKeyPress="RestrictEnterKey" ReadOnly="true">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr valign="top">
                                            <td>
                                                <fieldset>
                                                    <legend>
                                                        <asp:Label ID="lblFlxClmStaDteRng" runat="server" Text="Date Range"></asp:Label>
                                                    </legend>
                                                    <table>
                                                        <tr>
                                                            <td></td>
                                                        </tr>
                                                        <tr>
                                                            <td height="30px" width="100px" align="left" valign="middle">
                                                                <asp:Label ID="lblFlxClmStaClmBet" runat="server" Text="Claims Between"></asp:Label>
                                                            </td>
                                                            <td width="160px" align="left" valign="middle">
                                                                <telerik:RadDatePicker ID="rdpStatClaimsBetween" runat="server" CssClass="rsAdvDatePicker"
                                                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                                                    Width="100px">
                                                                    <DateInput ID="diFlxClmStatClmBet" runat="server" TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfvClaimBet" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                            </td>
                                                            <td width="40px" align="left" valign="middle">
                                                                <asp:Label ID="lblFlxClmStaAnd" runat="server" Text="And"></asp:Label>
                                                            </td>
                                                            <td width="180px" align="left" valign="middle">
                                                                <telerik:RadDatePicker ID="rdpStatAnd" runat="server" CssClass="rsAdvDatePicker"
                                                                    MinDate="1900-01-01" DateInput-DateFormat="MM-dd-yyyy" Calendar-ShowRowHeaders="false"
                                                                    Width="100px">
                                                                    <DateInput ID="diFlxClmStatAnd" runat="server" TabIndex="5" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                    </DateInput>
                                                                </telerik:RadDatePicker>
                                                                <asp:Label ID="lblrfvTo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                <br />
                                                            </td>
                                                        </tr>
                                                        <tr>
                                                            <td></td>
                                                            <td valign="middle">
                                                                <asp:RequiredFieldValidator ID="rfvStatClaimsBetween" runat="server" ControlToValidate="rdpStatClaimsBetween"
                                                                    ValidationGroup="valFlexClaimsStatusReport" InitialValue="" ErrorMessage="Please enter the Claims Between Date."
                                                                    ForeColor="Red" Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                            </td>
                                                            <td></td>
                                                            <td valign="middle">
                                                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpStatAnd"
                                                                    ValidationGroup="valFlexClaimsStatusReport" InitialValue="" ErrorMessage="Please enter the And Date."
                                                                    ForeColor="Red" Display="Dynamic">
                                                                </asp:RequiredFieldValidator>
                                                                <asp:CompareValidator ID="cvAnd" runat="server" ControlToValidate="rdpStatAnd" ControlToCompare="rdpStatClaimsBetween"
                                                                    Operator="GreaterThanEqual" ValidationGroup="valFlexClaimsStatusReport" Type="Date"
                                                                    ForeColor="Red" ErrorMessage="Invalid date range. " Display="Dynamic"></asp:CompareValidator>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </fieldset>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr valign="top">
                                            <td height="50px" width="200px" align="left" valign="top">
                                                <asp:CheckBox ID="cbShowFailedOnly" runat="server" TabIndex="6" Checked="true" />
                                                <asp:Label ID="lblShwFailedOnly" runat="server" Text="Show Failed Only?"></asp:Label>
                                            </td>
                                            <td width="150px" align="left" valign="top">
                                                <asp:CheckBox ID="cbMaskSSN" runat="server" TabIndex="7" Checked="true" />
                                                <asp:Label ID="lblMaskSSN" runat="server" Text="Mask SSN?"></asp:Label>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="8" ValidationGroup="valFlexClaimsStatusReport"
                                                    AutoPostBack="false" ToolTip="Enter value for Print" OnClientClicking="rbPrint_OnClientClicking">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                    <table>
                                        <tr>
                                            <td>
                                                <asp:HiddenField ID="hfParam" runat="server" />
                                                <telerik:RadButton ID="rbFile" runat="server" Style="display: none" />
                                                <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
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
