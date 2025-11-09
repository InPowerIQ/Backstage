<%@ Page Language="VB" AutoEventWireup="false" CodeFile="HeadcountByState.aspx.vb"
    Inherits="ReportsMenu_HeadcountByState" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmHCState" runat="server">
        <div>
            <telerik:RadAjaxLoadingPanel ID="ralpHeadcountbystatereport" runat="server" />
            <telerik:RadScriptManager ID="rsmHCState" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadScriptBlock ID="rsbHCState" runat="server">
                <script type="text/javascript">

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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_text(sender.get_highlightedItem().get_text());
                            }
                        }
                    }

                    function rcbGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            $find("<%= rtbHCGrpName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            document.getElementById("<%= hfGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                        }
                    }

                    function rcbGroupOnClientDropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbHCGrpName.ClientID %>").set_value("");
                            document.getElementById("<%= hfGrpID.ClientID %>").value = "";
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
                    function getRadWindow() {
                        //Added by Jeevitha T, Anisha A on 06-Feb-2020 for Rdf to Trdx conversion
                        var oWindow = null;
                        if (window.radWindow)
                            oWindow = window.radWindow;
                        else if (window.frameElement.radWindow)
                            oWindow = window.frameElement.radWindow;
                        return oWindow;
                    }

                    function rbGenReport_OnClientClicking(sender, args) {  
                        //Added by Jeevitha T, Anisha A on 06-Feb-2020 for Rdf to Trdx conversion
                        if (!Page_ClientValidate("vgHCState")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%=ralpHeadcountbystatereport.ClientID %>").show("<%=tblHCState.ClientID %>");
                            var asofdate = $find("<%= rdpHCAsofDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                            var trdxasofdate = $find("<%= rdpHCAsofDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var HCTreat = $find("<%=rcbHCTreaty.ClientID %>").get_value();
                            var HCPlanTyp = $find("<%=rcbHCPlanType.ClientID %>").get_text();
                            var typDes = $find("<%=rcbHCPlanType.ClientID%>").get_value();
                            var hfGrpID = document.getElementById("hfGrpID").value;

                            if (HCPlanTyp == "Select") {
                                PlnTypCode = "";
                            }
                            else {
                                PlnTypCode = HCPlanTyp;
                            }
                            var param = "+P_FOR_EXCEL=Y+P_TRY_ID=" + HCTreat + "+P_TRY_DESC=+P_PLN_TYP_ID=" + typDes + "+P_PLN_TYP_CODE=" + PlnTypCode + "+P_GRP_ID=" + hfGrpID + "+P_AS_OF_DATE=" + asofdate;
                            var trdxParam = "+P_FOR_EXCEL=N+P_TRY_ID=" + HCTreat + "+P_PLN_TYP_ID=" + typDes + "+P_PLN_TYP_CODE=" + PlnTypCode + "+P_GRP_ID=" + hfGrpID + "+P_AS_OF_DATE=" + trdxasofdate;
                             // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunHeadCountByStateReport("pdf", trdxParam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("rpt_hc_bystate", "PDF", param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"

                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("rpt_hc_bystate", "PDF", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunHeadCountByStateReport("pdf", trdxParam, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }

                    function rbGenExcel_OnClientClicking(sender, args) { 
                        //Added by Jeevitha T, Anisha A on 06-Feb-2020 for Rdf to Trdx conversion
                        if (!Page_ClientValidate("vgHCState")) {
                            args.set_cancel(true);
                        }
                        else {
                            $find("<%=ralpHeadcountbystatereport.ClientID %>").show("<%=tblHCState.ClientID %>");
                            var asofdate = $find("<%= rdpHCAsofDate.ClientID %>").get_selectedDate().format("dd-MMM-yy");
                            var trdxasofdate = $find("<%= rdpHCAsofDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                            var HCTreat = $find("<%=rcbHCTreaty.ClientID %>").get_value();
                            var HCPlanTyp = $find("<%=rcbHCPlanType.ClientID %>").get_text();
                            var typDes = $find("<%=rcbHCPlanType.ClientID%>").get_value();
                            var hfGrpID = document.getElementById("hfGrpID").value;

                            if (HCPlanTyp == "Select") {
                                PlnTypCode = "";
                            }
                            else {
                                PlnTypCode = HCPlanTyp;
                            }
                            var param = "+P_FOR_EXCEL=Y+P_TRY_ID=" + HCTreat + "+P_TRY_DESC=+P_PLN_TYP_ID=" + typDes + "+P_PLN_TYP_CODE=" + PlnTypCode + "+P_GRP_ID=" + hfGrpID + "+P_AS_OF_DATE=" + asofdate;
                            var trdxParam =  "+P_FOR_EXCEL=Y+P_TRY_ID=" + HCTreat + "+P_PLN_TYP_ID=" + typDes + "+P_PLN_TYP_CODE=" + PlnTypCode + "+P_GRP_ID=" + hfGrpID + "+P_AS_OF_DATE=" + trdxasofdate;
                            // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunHeadCountByStateReport("xlsx", trdxParam, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            wsBackStage.GetReportFileName("rpt_hc_bystate", "EXCEL", param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("rpt_hc_bystate", "EXCEL", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunHeadCountByStateReport("xlsx", trdxParam, RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }
                    
                    function RunReportSuccess(retval) {
                        if (retval.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                            $find("<%= ralpHeadcountbystatereport.ClientID %>").hide("<%= tblHCState.ClientID %>");
                            $find("<%=rbFile.ClientID %>").click();
                        }
                        else {
                            alert(retval.split("|")[0]);
                            return false;
                        }
                        $find("<%= ralpHeadcountbystatereport.ClientID %>").hide("<%= tblHCState.ClientID %>");
                    }
                        
                    function RunReportFailure(retval) {
                       $find("<%= ralpHeadcountbystatereport.ClientID %>").hide("<%= tblHCState.ClientID %>");
                       alert(retval.get_message());
                       return false;
                    }
                </script>
            </telerik:RadScriptBlock>
            <table id="tblHCState" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblHCState" runat="server" Text="Headcount By State">
                        </asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblTreaty" runat="server" Text="Treaty"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbHCTreaty" runat="server" DataSourceID="sdsHCTreaty" DataTextField="description"
                                        DataValueField="try_id" MarkFirstMatch="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" EmptyMessage="Select"
                                        AppendDataBoundItems="true" Width="200px" DropDownWidth="300px" EnableLoadOnDemand="true"
                                        TabIndex="1">
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsHCTreaty" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	try.try_id
	, try.description
FROM
	treaties try
ORDER BY
	try.description"></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblPlanType" runat="server" Text="Plan Type"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbHCPlanType" runat="server" DataSourceID="sdsHCPlanType"
                                        DataValueField="pln_typ_id" DataTextField="pln_typ_code" MarkFirstMatch="true"
                                        EnableLoadOnDemand="true" Filter="StartsWith" OnClientKeyPressing="OnClientKeyPressing"
                                        ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true" EmptyMessage="Select"
                                        AppendDataBoundItems="true" DropDownWidth="400px" TabIndex="2">
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsHCPlanType" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	pln_typ_id
	, pln_typ_code
FROM
	plan_types
ORDER BY
	pln_typ_code"></asp:SqlDataSource>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblHCGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td valign="top" style="width: 180px">
                                    <UC:ucGroupForGrid ID="ucGrpForGrid" runat="server" />
                                </td>
                                <td valign="top">
                                    <asp:Label ID="lblHCGrpName" runat="server" Text="Grp Name"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbHCGrpName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="320px">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top">
                                    <asp:Label ID="lblAsofDate" runat="server" Text="As of Date"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadDatePicker ID="rdpHCAsofDate" runat="server" Width="100px">
                                        <DateInput ID="diHCAsofDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                            ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="4">
                                        </DateInput>
                                    </telerik:RadDatePicker>
                                    <asp:Label ID="lblManAsofDate" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                    <br />
                                    <asp:RequiredFieldValidator ID="rfvAsofdate" runat="server" ControlToValidate="rdpHCAsofDate"
                                        ErrorMessage="Please enter As Of Date" ValidationGroup="vgHCState" ForeColor="Red"></asp:RequiredFieldValidator>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table width="200px">
                            <tr>
                                <td>
                                    <table>
                                        <tr>
                                            <td>
                                                <telerik:RadButton ID="rbGenExcel" runat="server" Text="Generate Excel" ValidationGroup="vgHCState"
                                                    TabIndex="5" OnClientClicking="rbGenExcel_OnClientClicking" ToolTip="Enter value for Generate Excel">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbGenReport" runat="server" Text="Generate Report" ValidationGroup="vgHCState"
                                                    TabIndex="6" OnClientClicking="rbGenReport_OnClientClicking" ToolTip="Enter value for Generate Report">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                    <asp:HiddenField ID="hfGrpID" runat="server" />
                                    <asp:HiddenField ID="hfParam" runat="server" />
                                    <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
                                    </telerik:RadButton>
                                    <asp:HiddenField ID="hfDefaultToTrdx" runat="server" Value="" />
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