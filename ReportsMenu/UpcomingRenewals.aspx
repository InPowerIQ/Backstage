<%@ Page Language="VB" AutoEventWireup="false" CodeFile="UpcomingRenewals.aspx.vb"
    Inherits="ReportsMenu_UpcomingRenewals" %>

<%@ Register Src="~/Tools/ucCobraGroup.ascx" TagName="ucCobraGroup" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmUpcomingRenewals" runat="server">
    <telerik:RadScriptManager ID="rsmUpcomingRenewals" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpUpcomingRenewals" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbCobraDisbursementDetails" runat="server">
        <script type="text/javascript">
            function pageLoad() {
                $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    args.set_cancel(true);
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

            function rcbGroup_SelectedIndexChanged(sender, args) {

                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbGroupName.ClientID %>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_value();
                }
            }

            function Group_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    document.getElementById("<%= hfGrpID.ClientID %>").value = "";
                }
            }

            function rcbPlnTypCode_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%=rcbPlnTypCode.ClientID%>").set_text("");
                }
            }

            function rcbPlnTypCode_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9" || args.get_domEvent().keyCode == "13") {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rbRenewalListPDF_OnClientClicking(sender, args) {                
                if (!Page_ClientValidate("valDate")) {
                    args.set_cancel(true);
                }
                else {                       
                    if ($find("<%=rdpAsOnDate.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpUpcomingRenewals.ClientID %>").show("<%=tblUpcomingRenewals.ClientID %>");
                        var PlnTypId = $find("<%= rcbPlnTypCode.ClientID %>").get_value();
                        var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;
                        var p_as_of_date = $find("<%= rdpAsOnDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var days = $find("<%= rntbUpcomingDays.ClientID %>").get_value();
                        var rdfparam = "+P_grp_id=" + GrpId + "+p_pln_typ_id=" + PlnTypId + "+p_as_of_date=" + p_as_of_date + "+p_days=" + days + "+P_EXCEL_FLAG=N"
                        var trdxparam = "+P_GRP_ID=" + GrpId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_AS_OF_DATE=" + p_as_of_date + "+P_DAYS=" + days + "+P_EXCEL_FLAG=N"                                             
                        var reportformat = "pdf"
                        var trdxname = "UpcomingRenewal";
                        //If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        //If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure)
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("upcoming_renewal", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                                wsBackStage.GetReportFileName("upcoming_renewal", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            else
                                PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                }
            }

              function rbRenewalListExcel_OnClientClicking(sender, args) {
                   if (!Page_ClientValidate("valDate")) {
                       args.set_cancel(true);
                   }
                   else {                       
                       if ($find("<%=rdpAsOnDate.ClientID %>").get_selectedDate() != null) {
                           $find("<%= ralpUpcomingRenewals.ClientID %>").show("<%=tblUpcomingRenewals.ClientID %>");
                           var PlnTypId = $find("<%= rcbPlnTypCode.ClientID %>").get_value();
                           var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;
                           var p_as_of_date = $find("<%= rdpAsOnDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                           var days = $find("<%= rntbUpcomingDays.ClientID %>").get_value();
                           var rdfparam = "+P_grp_id=" + GrpId + "+p_pln_typ_id=" + PlnTypId + "+p_as_of_date=" + p_as_of_date + "+p_days=" + days;
                           var trdxparam = "+P_GRP_ID=" + GrpId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_AS_OF_DATE=" + p_as_of_date + "+P_DAYS=" + days + "+P_EXCEL_FLAG=Y";                                                    
                           var reportformat ="xlsx"
                           var trdxname = "UpcomingRenewal";
                           // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                           // If NewTechnolgy and rdf radio buttons are created
                           if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                               var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                               var i;
                               for (i = 0; i < radioLength; i++) {
                                   if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                       if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                           PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure)
                                           break;
                                       }
                                       else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                           wsBackStage.GetReportFileName("upcoming_renewal_xls", "DELIMITEDDATA", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                           break;
                                       }
                                   }
                               }
                           }
                           //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                           else {
                               if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                                   wsBackStage.GetReportFileName("upcoming_renewal_xls", "DELIMITEDDATA", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                               else
                                   PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure);
                           }
                       }
                   }
              }
            function rbRenewalDistributionListPDF_OnClientClicking(sender, args) {             
                if (!Page_ClientValidate("valDate")) {
                    args.set_cancel(true);
                }
                else {             
                    if ($find("<%=rdpAsOnDate.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpUpcomingRenewals.ClientID %>").show("<%=tblUpcomingRenewals.ClientID %>");
                        var PlnTypId = $find("<%= rcbPlnTypCode.ClientID %>").get_value();
                        var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;
                        var p_as_of_date = $find("<%= rdpAsOnDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var days = $find("<%= rntbUpcomingDays.ClientID %>").get_value();
                        var rdfparam = "+P_grp_id=" + GrpId + "+p_pln_typ_id=" + PlnTypId + "+p_as_of_date=" + p_as_of_date + "+p_days=" + days + "+P_EXCEL_FLAG=N"
                        var trdxparam = "+P_GRP_ID=" + GrpId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_AS_OF_DATE=" + p_as_of_date + "+P_DAYS=" + days + "+P_EXCEL_FLAG=N"                                             
                        var reportformat = "pdf"
                        var trdxname = "UpcomingRenewalDistribution";
                        //If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        //If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure)
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("upcoming_renewal_distribution", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                        break;
                                    }
                                }
                            }

                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                                wsBackStage.GetReportFileName("upcoming_renewal_distribution", "PDF", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                            else
                                PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure);
                        }
                    }
                }
            }

            function rbRenewalDistributionListEXCEL_OnClientClicking(sender, args) {              
                if (!Page_ClientValidate("valDate")) {
                    args.set_cancel(true);
                }
                else {                    
                    if ($find("<%=rdpAsOnDate.ClientID %>").get_selectedDate() != null) {
                        $find("<%= ralpUpcomingRenewals.ClientID %>").show("<%=tblUpcomingRenewals.ClientID %>");
                        var PlnTypId = $find("<%= rcbPlnTypCode.ClientID %>").get_value();
                        var GrpId = document.getElementById("<%= hfGrpID.ClientID %>").value;
                        var p_as_of_date = $find("<%= rdpAsOnDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var days = $find("<%= rntbUpcomingDays.ClientID %>").get_value();
                        var rdfparam = "+P_grp_id=" + GrpId + "+p_pln_typ_id=" + PlnTypId + "+p_as_of_date=" + p_as_of_date + "+p_days=" + days;
                        var trdxparam = "+P_GRP_ID=" + GrpId + "+P_PLN_TYP_ID=" + PlnTypId + "+P_AS_OF_DATE=" + p_as_of_date + "+P_DAYS=" + days + "+P_EXCEL_FLAG=Y";                                                    
                        var reportformat ="xlsx"
                        var trdxname = "UpcomingRenewalDistribution";
                      // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                     // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                               var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                               var i;
                               for (i = 0; i < radioLength; i++) {
                                   if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                       if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                           PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure)
                                           break;
                                       }
                                       else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                           wsBackStage.GetReportFileName("upcoming_renewal_distribution", "DELIMITEDDATA", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                                           break;
                                       }
                                   }
                               }
                           }
                           //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                           else {
                               if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N")
                                   wsBackStage.GetReportFileName("upcoming_renewal_distribution", "DELIMITEDDATA", rdfparam, GetReportFileNameSuccess, GetReportFileNameFailure);
                               else
                                   PageMethods.RunUpcomingRenewalsReport(trdxparam, reportformat, trdxname, GetReportFileNameSuccess, GetReportFileNameFailure);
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
                    alert(retval.split("|")[1]);
                    return false;
                }

                $find('<%= ralpUpcomingRenewals.ClientID %>').hide('<%= tblUpcomingRenewals.ClientID %>');
            }


            function GetReportFileNameFailure(retVal) {
                $find('<%= ralpUpcomingRenewals.ClientID %>').hide('<%= tblUpcomingRenewals.ClientID %>');
                alert(retVal.get_message());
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
    <table id="tblUpcomingRenewals" runat="server">
        <tr>
            <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                <asp:Label ID="lblMandatory" runat="server" Text="Mandatory Parameters"></asp:Label>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblAsOnDate" runat="server" Text="As On Date "></asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadDatePicker ID="rdpAsOnDate" runat="server" DateInput-DateFormat="MM-dd-yyyy"
                                MaxDate="01-01-3000" MinDate="01-01-1800" Width="100px">
                                <DateInput ID="diAsOnDate" runat="server" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                </DateInput>
                            </telerik:RadDatePicker>
                            <asp:Label ID="lblAsDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                            <asp:RequiredFieldValidator ID="rfvAsOnDate" runat="server" ControlToValidate="rdpAsOnDate"
                                Display="Dynamic" ErrorMessage="<br/> Please select As On Date" ForeColor="Red"
                                ValidationGroup="valDate">
                            </asp:RequiredFieldValidator>
                        </td>
                        <td valign="top">
                            <asp:Label ID="lblUpcomingDays" runat="server" Text="Upcoming Days ">
                            </asp:Label>
                        </td>
                        <td valign="top">
                            <telerik:RadNumericTextBox ID="rntbUpcomingDays" runat="server" Width="50px" Wrap="false"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey"
                                TabIndex="2" NumberFormat-GroupSeparator="" NumberFormat-DecimalDigits="0">
                            </telerik:RadNumericTextBox>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td valign="top" style="white-space: nowrap; padding-bottom: 5px" colspan="3">
                <asp:Label ID="lblOptional" runat="server" Text="Optional Parameters"></asp:Label>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top">
                            <asp:Label ID="lblGroupNumber" runat="server" Text="Group ">
                            </asp:Label>
                        </td>
                        <td>
                            <uc:ucCobraGroup ID="ucCobraGroup" runat="server" />
                        </td>
                        <td>
                            <telerik:RadTextBox ID="rtbGroupName" runat="server" ReadOnly="true" Width="350px"
                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnKeyPress="RestrictEnterKey">
                            </telerik:RadTextBox>
                        </td>
                    </tr>
                    <tr>
                        <td>
                            <asp:Label ID="lblPlanType" runat="server" Text="Plan Type ">
                            </asp:Label>
                        </td>
                        <td>
                            <telerik:RadComboBox ID="rcbPlnTypCode" runat="server" DataSourceID="sdsPlanTypCode"
                                EmptyMessage="" Height="350px" Filter="StartsWith" AppendDataBoundItems="true"
                                DataTextField="PLN_TYP_CODE" OnClientKeyPressing="rcbPlnTypCode_OnClientKeyPressing"
                                OnClientDropDownClosed="rcbPlnTypCode_OnClientDropDownClosed" TabIndex="4" Width="140px"
                                DataValueField="PLN_TYP_ID" DropDownWidth="180px" MarkFirstMatch="true">
                                <Items>
                                    <telerik:RadComboBoxItem Value="" Text="" Selected="true" />
                                </Items>
                            </telerik:RadComboBox>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
        <tr>
            <td>
                <table>
                    <tr>
                        <td>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top" align="right" width="250px">
                            <telerik:RadButton ID="rbRenewalListPDF" runat="server" Text="Renewal List ( PDF )"
                                Width="200px" ToolTip="Enter value for Renewal List ( PDF )" ValidationGroup="valDate"
                                TabIndex="5" AutoPostBack="true" OnClientClicking="rbRenewalListPDF_OnClientClicking">
                            </telerik:RadButton>
                            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                            </telerik:RadButton>
                        </td>
                        <td valign="top" align="center">
                            <telerik:RadButton ID="rbRenewalListExcel" runat="server" Text="Renewal List ( EXCEL )"
                                Width="200px" ToolTip="Enter value for Renewal List ( EXCEL )" ValidationGroup="valDate"
                                TabIndex="6" AutoPostBack="true" OnClientClicking="rbRenewalListExcel_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                    <tr>
                        <td valign="top" align="right" width="250px">
                            <telerik:RadButton ID="rbRenewalDistributionListPDF" runat="server" Text="Renewal Distribution List ( PDF )"
                                Width="200px" ToolTip="Enter value for Renewal Distribution List ( PDF )" ValidationGroup="valDate"
                                TabIndex="7" AutoPostBack="true" OnClientClicking="rbRenewalDistributionListPDF_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                        <td valign="top" align="center">
                            <telerik:RadButton ID="rbRenewalDistributionListEXCEL" runat="server" Text="Renewal Distribution List ( EXCEL )"
                                Width="200px" ToolTip="Enter value for Renewal Distribution List ( EXCEL )" ValidationGroup="valDate"
                                TabIndex="8" AutoPostBack="true" OnClientClicking="rbRenewalDistributionListEXCEL_OnClientClicking">
                            </telerik:RadButton>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
    <asp:SqlDataSource ID="sdsPlanTypCode" runat="server" ProviderName="System.Data.OracleClient"
        SelectCommand="SELECT PLN_TYP_ID, PLN_TYP_CODE FROM PLAN_TYPES ORDER BY PLN_TYP_CODE">
    </asp:SqlDataSource>
    <asp:HiddenField ID="hfGrpID" runat="server" />
    <asp:HiddenField ID="hfReportName" runat="server" />
    <asp:HiddenField ID="hfDefaultToTrdx" runat="server"/>
    <div>
    </div>
    </form>
</body>
</html>
