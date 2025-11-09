<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PreCertificationLogged.aspx.vb"
    Inherits="ReportsMenu_PreCertificationLogged" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPreCertLogged" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPreCertLogged" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPreCertLogged" runat="server"/>
        <telerik:RadScriptBlock ID="rsbPreCertLogged" runat="server">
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

                function rcbFundType_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rcbGroup_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                    }
                }

                function rcbGroup_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupName.ClientID %>").set_value("");
                        sender.set_value("");
                    }
                }

                function rcbFundType_OnClientDropDownClosed(sender, args) {
                    if (sender.get_text() == "") {
                        sender.set_value("");
                        sender.set_text("");
                    }
                }

                function rbPrint_OnClientClicked(sender, args) {                   
                    $find("<%= ralpPreCertLogged.ClientID %>").show("<%=tblPreCertLogged.ClientID %>");
                    var rcbGroup = $find("<%=ucGroupForGrid.ClientID %>" + "_rcbGroup").get_value();
                    var preCertLogFrom = ($find("<%= rdpPreCertLogFrom.ClientID %>").get_selectedDate() != null) ? $find("<%= rdpPreCertLogFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var preCertLogTo = ($find("<%=rdpPreCertLogTo.ClientID %>").get_selectedDate() != null ) ? $find("<%=rdpPreCertLogTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "" ;
                    var authPeriodFrom = ($find("<%=rdpAuthPeriodFrom.ClientID %>").get_selectedDate() != null )?$find("<%=rdpAuthPeriodFrom.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "" ;
                    var authPeriodTo = ($find("<%=rdpAuthPeriodTo.ClientID %>").get_selectedDate() != null) ? $find("<%=rdpAuthPeriodTo.ClientID %>").get_selectedDate().format("MM-dd-yyyy") : "";
                    var planType = $find("<%=rcbFundType.ClientID %>").get_value();
                    var mask = (document.getElementById("<%= cbMask.ClientID %>").checked == true ) ? 'Y' : 'N' ;
                    var rdfparam = "+p_pre_cert_from_date=" + preCertLogFrom + "+p_pre_cert_to_date=" + preCertLogTo + "+p_sch_auth_from_date=" + authPeriodFrom + "+p_sch_auth_to_date=" + authPeriodTo + "+p_pln_fnd_id=" + planType + "+p_grp_id=" + rcbGroup + "+p_mask=" + mask;
                    var trdxparam = "+P_PRE_CERT_FROM_DATE=" + preCertLogFrom + "+P_PRE_CERT_TO_DATE=" + preCertLogTo + "+P_SCH_AUTH_FROM_DATE=" + authPeriodFrom + "+P_SCH_AUTH_TO_DATE=" + authPeriodTo + "+P_PLN_FND_ID=" + planType + "+P_GRP_ID=" + rcbGroup + "+P_MASK=" + mask;                    
                    // Report Conversion
                    // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                    // If NewTechnolgy and rdf radio buttons are created
                    if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                        var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                        var i;
                        for (i = 0; i < radioLength; i++) {
                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {                                    
                                    PageMethods.RunPreCertsRep(trdxparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                                else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                                    
                                    wsBackStage.GetReportFileName("pre_certs_rep", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                                    break;
                                }
                            } 
                        }
                    }
                    //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                    else {
                        if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {                            
                            wsBackStage.GetReportFileName("pre_certs_rep", "PDF", rdfparam, RunReportSuccess, RunReportFailure);
                        }
                        else {                            
                            PageMethods.RunPreCertsRep(trdxparam, RunReportSuccess, RunReportFailure);
                        }
                    }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find("<%=rbFile.ClientID %>").click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                        return false;
                    }
                    $find('<%= ralpPreCertLogged.ClientID %>').hide('<%= tblPreCertLogged.ClientID %>');
                }

                function RunReportFailure(retval) {
                    $find('<%= ralpPreCertLogged.ClientID %>').hide('<%= tblPreCertLogged.ClientID %>');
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
        <table id="tblPreCertLogged" runat="server" style="table-layout: fixed">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameter"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td style="width: 170px; vertical-align: top">
                                <asp:Label ID="lblPreCertLogPeriod" runat="server" Text="Pre Certification Log Period"></asp:Label>
                            </td>
                            <td style="width: 160px; vertical-align: top">
                                <telerik:RadDatePicker ID="rdpPreCertLogFrom" runat="server" MinDate="01-01-1900"
                                    MaxDate="01-01-3000" Width="110px">
                                    <DateInput ID="diPreCertLogFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" style="width: 130px">
                                <telerik:RadDatePicker ID="rdpPreCertLogTo" runat="server" MinDate="01-01-1900" MaxDate="01-01-3000"
                                    Width="110px">
                                    <DateInput ID="diPreCertLogTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="2"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvPreCertLogPeriod" runat="server" ControlToValidate="rdpPreCertLogTo"
                                    ForeColor="Red" Display="Dynamic" ControlToCompare="rdpPreCertLogFrom" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/> To Date should be greater than From Date" ValidationGroup="valPreCertLogged">
                                </asp:CompareValidator>
                            </td>
                            <td valign="top" colspan="2">
                                <asp:CheckBox ID="cbMask" runat="server" Text="Mask Name?" TabIndex="3" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td style="width: 170px; vertical-align: top">
                                <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                            </td>
                            <td valign="top">
                                <UC:ucGroupForGrid ID="ucGroupForGrid" runat="server" />
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupName" runat="server" Width="300px" ReadOnly="true"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblFundType" runat="server" Text="Funding Type"></asp:Label>
                            </td>
                            <td style="width: 160px; vertical-align: top">
                                <telerik:RadComboBox ID="rcbFundType" runat="server" TabIndex="5" Width="150px" Filter="StartsWith"
                                    MarkFirstMatch="true" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                    AppendDataBoundItems="true" OnClientKeyPressing="rcbFundType_OnClientKeyPressing"
                                    DataSourceID="sdsFundType" DataTextField="pln_fnd_typ_code" DataValueField="pln_fnd_id"
                                    EmptyMessage="Select" OnClientDropDownClosed="rcbFundType_OnClientDropDownClosed">
                                    <Items>
                                        <telerik:RadComboBoxItem runat="server" Text="Select" Value="" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:SqlDataSource ID="sdsFundType" runat="server" ProviderName="System.Data.OracleClient"
                                    SelectCommand="SELECT
	                                        pln_fnd_id
	                                        , pln_fnd_typ_code
                                        FROM
	                                        plan_funding_types
                                        ORDER BY
	                                        pln_fnd_typ_code"></asp:SqlDataSource>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblAuthorizedPeriod" runat="server" Text="Authorized Period"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpAuthPeriodFrom" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diAuthPeriodFrom" runat="server" DateFormat="MM-dd-yyyy" TabIndex="6"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpAuthPeriodTo" runat="server" Width="110px" MinDate="01-01-1900"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diAuthPeriodTo" runat="server" DateFormat="MM-dd-yyyy" TabIndex="7"
                                        ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:CompareValidator ID="cvAuthorizedPeriod" runat="server" ControlToValidate="rdpAuthPeriodTo"
                                    ForeColor="Red" Display="Dynamic" ControlToCompare="rdpAuthPeriodFrom" Operator="GreaterThanEqual"
                                    ErrorMessage="<br/> To Date should be greater than From Date" ValidationGroup="valPreCertLogged">
                                </asp:CompareValidator>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td valign="top">
                    <telerik:RadButton ID="rbPrint" runat="server" Text="Print" TabIndex="8" ToolTip="Enter value for Print"
                        Font-Bold="true" ValidationGroup="valPreCertLogged" OnClientClicked="rbPrint_OnClientClicked">
                    </telerik:RadButton>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfParam" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;" />
    </div>
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
    </form>
</body>
</html>
