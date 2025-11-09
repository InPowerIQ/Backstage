<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ClaimsbyDiagnosis.aspx.vb"
    Inherits="ReportsMenu_ClaimsbyDiagnosis" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmClaimsbyDiagnosis" runat="server">
        <telerik:RadScriptManager ID="rsmClaimsbyDiagnosis" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpClaimsbyDiagnosis" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramClaimsbyDiagnosis" runat="server">
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbClaimsbyDiagnosis" runat="server">
            <script type="text/javascript" language="javascript">

                $(document).ready(function () { $("input").attr("autocomplete", "off"); });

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

                function RestrictEnterKey(sender, args) {
                    if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                        args.set_cancel(true);
                    }
                }

                function Group_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                    }
                }

                function Group_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");
                        document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                    }
                }

                function rcbDiagnosis_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function ClaimsDiagnosis_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() == "Session Expired") {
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

                function rcbDiagnosis_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != null) {
                        $find("<%= rtbDiagnosisCode.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbDiagnosis_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbDiagnosisCode.ClientID %>").set_value("");
                    }
                }

                function rcbProcCodes_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }

                function OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbProcCodes_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_value() != null) {
                        $find("<%= rtbProCode.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }

                function rcbProcCodes_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbProCode.ClientID %>").set_value("");
                    }
                }

                function rbReport_OnClientClicked(sender, args) {
                    if ($find("<%= rdpDOSFrom.ClientID%>").get_selectedDate() != null && $find("<%= rdpTo.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpClaimsbyDiagnosis.ClientID %>").show("<%=tblClaimsbyDiagnosis.ClientID %>");
                        var p_from_date = $find("<%=rdpDOSFrom.ClientID%>").get_selectedDate().format("MM-dd-yyyy");
                        var p_to_date = $find("<%=rdpTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var p_diagnosis_code = $find("<%=rcbDiagnosis.ClientID %>").get_value();
                        var p_proc_code = $find("<%=rcbProcCodes.ClientID%>").get_value();
                        var p_funding_type = $find("<%=rcbPlanFundTypeCode.ClientID%>").get_value();
                        var p_group = document.getElementById("<%= hfGrpID.ClientID %>").value;
                        var p_printing_order = $find("<%=rcbPrintingOrder.ClientID%>").get_value();
                        var rdfparamlist = "+P_DOS_FROM=" + p_from_date + "+P_DOS_TO=" + p_to_date + "+P_DX_ID=" + p_diagnosis_code + "+P_PRC_ID=" + p_proc_code + "+P_PAID_FROM=+P_THRESHOLD_AMOUNT=0+P_PLN_FND_ID=" + p_funding_type + "+P_CLM_STA_ID=+P_PAID_STATUS=PAID+P_GRP_ID=" + p_group + "+P_ORDERBY=" + p_printing_order;
                        var trdxparamlist = "+P_DOS_FROM=" + p_from_date + "+P_DOS_TO=" + p_to_date + "+P_DX_ID=" + p_diagnosis_code + "+P_PRC_ID=" + p_proc_code + "+P_THRESHOLD_AMOUNT=0+P_PLN_FND_ID=" + p_funding_type + "+P_PAID_STATUS=PAID+P_GRP_ID=" + p_group + "+P_ORDERBY=" + p_printing_order;
                        if (sender.get_text() == "Print (PDF)") {
                            trdxparamlist = trdxparamlist + "+P_FOR_EXCEL=N";
                            format = "PDF";
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            // If NewTechnolgy and rdf radio buttons are created
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunClaimsbyDiagnosisReport(trdxparamlist,format, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("uw_clm_query_detail", format, rdfparamlist, RunReportSuccess, RunReportFailure);
                                            break;

                                        }
                                    }
                                }
                            }


                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                                    wsBackStage.GetReportFileName("uw_clm_query_detail", format, rdfparamlist, RunReportSuccess, RunReportFailure);
                                else
                                    PageMethods.RunClaimsbyDiagnosisReport(trdxparamlist,format,RunReportSuccess, RunReportFailure);
                            }
                        }
                        else {
                            trdxparamlist = trdxparamlist + "+P_FOR_EXCEL=Y";
                            format = "xlsx";
                            PageMethods.RunClaimsbyDiagnosisReport(trdxparamlist, format, RunReportSuccess, RunReportFailure);
                        }
                    }
                }
                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfparam.ClientID %>").value = retval.split("|")[1];
                        $find("<%= rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find("<%= ralpClaimsbyDiagnosis.ClientID %>").hide("<%= tblClaimsbyDiagnosis.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpClaimsbyDiagnosis.ClientID %>").hide("<%= tblClaimsbyDiagnosis.ClientID %>");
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
        <div>
            <table id="tblClaimsbyDiagnosis" runat="server" style="table-layout: fixed">
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblManParams" runat="server" Text="Mandatory Parameters"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td width="120px" valign="top">
                                                <asp:Label ID="lblDOSFrom" runat="server" Text="DOS From">
                                                </asp:Label>
                                            </td>
                                            <td width="150px" valign="top">
                                                <telerik:RadDatePicker ID="rdpDOSFrom" runat="server" Width="110px">
                                                    <DateInput ID="diDOSTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblManFromdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvPeriodFromDate" runat="server" ControlToValidate="rdpDOSFrom"
                                                    ValidationGroup="valClaimsDiagnosis" Display="Dynamic" ErrorMessage="<br />Please enter DOS Date"
                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                            </td>
                                            <td width="11px" align="left" valign="top">
                                                <asp:Label ID="lblTO" runat="server" Text="To">
                                                </asp:Label>
                                            </td>
                                            <td valign="top">
                                                <telerik:RadDatePicker ID="rdpTo" runat="server" Width="110px">
                                                    <DateInput ID="diTO" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                    </DateInput>
                                                </telerik:RadDatePicker>
                                                <asp:Label ID="lblToDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                <asp:RequiredFieldValidator ID="rfvToDate" runat="server" ControlToValidate="rdpTo"
                                                    ValidationGroup="valClaimsDiagnosis" Display="Dynamic" ErrorMessage="<br />Please enter DOS Date"
                                                    ForeColor="Red"></asp:RequiredFieldValidator>
                                                <asp:CompareValidator ID="cvDate" runat="server" Type="Date" ControlToValidate="rdpTo"
                                                    ValidationGroup="valClaimsDiagnosis" ControlToCompare="rdpDOSFrom" Operator="GreaterThanEqual"
                                                    ErrorMessage="<br/>Please check the Date Range" Display="Dynamic" Font-Bold="false"
                                                    ForeColor="Red">             
                                                </asp:CompareValidator>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:Label ID="lblOptParams" runat="server" Text="Optional Parameters"></asp:Label>
                                </td>
                            </tr>
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td align="left" valign="top" width="120px">
                                                <asp:Label ID="lblFundingTypeText" runat="server" Text="Funding Type"></asp:Label>
                                            </td>
                                            <td align="left" valign="top">
                                                <telerik:RadComboBox ID="rcbPlanFundTypeCode" runat="server" DataSourceID="sdsPlnFndTyp"
                                                    AppendDataBoundItems="true" EnableLoadOnDemand="true" HighlightTemplatedItems="true"
                                                    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" TabIndex="3" DataTextField="pln_fnd_typ_code"
                                                    DataValueField="pln_fnd_id" MarkFirstMatch="True" Width="150px" EmptyMessage="Select"
                                                    Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing">
                                                </telerik:RadComboBox>
                                            </td>
                                            <td width="11px"></td>
                                        </tr>
                                        <tr>
                                            <td align="left" valign="top">
                                                <asp:Label ID="lblDiagCode" runat="server" Text="Diagnosis Code"></asp:Label>
                                            </td>
                                            <td align="left" valign="top">
                                                <telerik:RadComboBox ID="rcbDiagnosis" runat="server" OnClientItemsRequesting="rcbDiagnosis_OnClientItemsRequesting"
                                                    EnableLoadOnDemand="true" TabIndex="4" AllowCustomText="true" ChangeTextOnKeyBoardNavigation="true"
                                                    DropDownWidth="680px" Width="150px" Filter="StartsWith" MarkFirstMatch="true"
                                                    OnClientItemsRequested="ClaimsDiagnosis_OnClientItemsRequested" OnClientKeyPressing="OnClientKeyPressing"
                                                    OnClientSelectedIndexChanged="rcbDiagnosis_OnClientSelectedIndexChanged" OnClientDropDownClosed="rcbDiagnosis_OnClientDropDownClosed">
                                                    <WebServiceSettings Method="getDiagnosisCodes" Path="ClaimsbyDiagnosis.aspx">
                                                    </WebServiceSettings>
                                                    <HeaderTemplate>
                                                        <table>
                                                            <tr>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblDiagnosisCode" runat="server" Text="Code"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 100px;">
                                                                    <asp:Label ID="lblicdtype" runat="server" Text="Icd Type"></asp:Label>
                                                                </td>
                                                                <td align="left" style="width: 300px;">
                                                                    <asp:Label ID="lblProcDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                                        <table>
                                                                            <tr>
                                                                                <td align="left" style="width: 100px; vertical-align:top;">
                                                                                    #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 100px; vertical-align:top;">
                                                                                    #= Attributes.icd_type #
                                                                                </td>
                                                                                <td align="left" style="width: 300px; min-width: 400px;">
                                                                                    #= Attributes.description #     
                                                                                </td>                                                            
                                                                            </tr>
                                                                        </table>
                                                    </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td></td>
                                            <td align="left" style="vertical-align: top">
                                                <telerik:RadTextBox ID="rtbDiagnosisCode" runat="server" ReadOnly="true" Width="350px"
                                                    MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="left" valign="top">
                                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                            </td>
                                            <td align="left" width="100px" style="vertical-align: top">
                                                <UC:ucGroupForGrid ID="Groups" runat="server" />
                                            </td>
                                            <td></td>
                                            <td align="left" style="vertical-align: top">
                                                <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                                    MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="left" valign="top">
                                                <asp:Label ID="lblProCode" runat="server" Text="Procedure Code"></asp:Label>
                                            </td>
                                            <td align="left" valign="top">
                                                <telerik:RadComboBox ID="rcbProcCodes" runat="server" OnClientItemsRequesting="rcbProcCodes_OnClientItemsRequesting"
                                                    EnableLoadOnDemand="true" TabIndex="6" AllowCustomText="true" ChangeTextOnKeyBoardNavigation="true"
                                                    DropDownWidth="580px" Width="150px" Filter="StartsWith" MarkFirstMatch="true"
                                                    OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbProcCodes_OnClientSelectedIndexChanged"
                                                    OnClientDropDownClosed="rcbProcCodes_OnClientDropDownClosed" OnClientItemsRequested="ClaimsDiagnosis_OnClientItemsRequested">
                                                    <WebServiceSettings Method="getProcedureCodes" Path="ClaimsbyDiagnosis.aspx">
                                                    </WebServiceSettings>
                                                    <HeaderTemplate>
                                                        <table width="100%">
                                                            <tr>
                                                                <td align="center" style="width: 130px;">
                                                                    <asp:Label ID="lblProcedureCode" runat="server" Text="Code"></asp:Label>
                                                                </td>
                                                                <td align="center" style="width: 400px;">
                                                                    <asp:Label ID="lblProcDesc" runat="server" Text="Description"></asp:Label>
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </HeaderTemplate>
                                                    <ClientItemTemplate>
                                                                        <table width="100%">
                                                                            <tr>
                                                                                <td align="left" style="width: 130px; vertical-align:top; min-width: 130px; max-width: 130px;">
                                                                                    #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 400px; min-width: 400px; vertical-align:top; max-width: 400px;">
                                                                                    #= Attributes.description #     
                                                                                </td>                                                            
                                                                            </tr>
                                                                        </table>
                                                    </ClientItemTemplate>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td></td>
                                            <td align="left" style="vertical-align: top">
                                                <telerik:RadTextBox ID="rtbProCode" runat="server" ReadOnly="true" Width="350px"
                                                    MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                                </telerik:RadTextBox>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td align="left" valign="top">
                                                <asp:Label ID="lblPrintingOrder" runat="server" Text="Printing Order"></asp:Label>
                                            </td>
                                            <td align="left" valign="top">
                                                <telerik:RadComboBox ID="rcbPrintingOrder" runat="server" Filter="StartsWith" MarkFirstMatch="true"
                                                    EmptyMessage="Select" Width="150px" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                    AllowCustomText="true" TabIndex="7" OnClientKeyPressing="OnClientKeyPressing">
                                                    <Items>
                                                        <telerik:RadComboBoxItem runat="server" Value="Patient SSN" Text="Patient SSN" Selected="true" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Patient Name" Text="Patient Name" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Diagnosis" Text="Diagnosis" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Provider Name" Text="Provider Name" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Claim Number" Text="Claim Number" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Claim Date" Text="Claim Date" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Procedure" Text="Procedure" />
                                                        <telerik:RadComboBoxItem runat="server" Value="Group Name" Text="Group Name" />
                                                    </Items>
                                                </telerik:RadComboBox>
                                            </td>
                                            <td></td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td height="40px" valign="middle">
                                    <telerik:RadButton ID="rbReport" runat="server" Text="Print (PDF)" ValidationGroup="valClaimsDiagnosis"
                                        TabIndex="8" ToolTip="Enter value to print pdf" OnClientClicked="rbReport_OnClientClicked">
                                    </telerik:RadButton>
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <asp:HiddenField ID="hfGrpID" runat="server" />
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
                                </td>
                                <td>
                                    <telerik:RadButton ID="rbReportExcel" runat="server" Text="Print (EXCEL)" ValidationGroup="valClaimsDiagnosis"
                                        TabIndex="9" ToolTip="Enter value to print excel" OnClientClicked="rbReport_OnClientClicked">
                                    </telerik:RadButton>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td>
                                    <asp:SqlDataSource ID="sdsPlnFndTyp" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	                                            pln_fnd_id
                                                , pln_fnd_typ_code
                                            FROM
	                                            Plan_funding_types
	                                        ORDER BY
                                                pln_fnd_typ_code "></asp:SqlDataSource>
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
