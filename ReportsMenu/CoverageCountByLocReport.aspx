<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CoverageCountByLocReport.aspx.vb"
    Inherits="ReportsMenu_CoverageCountByLocReport" %>

<%@ Register Src="~/Tools/ucGroupForGrid.ascx" TagName="ucGroupForGrid" TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmCoverStateByLocRep" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmCoverStateByLocRep" runat="server" EnablePageMethods="true">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js" />
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js" />
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpCoverStateByLocRep" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbCoverStateByLocRep" runat="server">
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

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbCovGroup_SelectedIndexChanged(sender, args) {
                        if (sender.get_selectedItem() != null) {
                            var grpname = sender.get_selectedItem().get_attributes().getAttribute("name");
                            $find("<%= rtbCovGrpName.ClientID %>").set_value(grpname);
                        document.getElementById("<%= hfCovGrpID.ClientID %>").value = sender.get_value();
                        }
                    }

                    function rcbGroup_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbCovGrpName.ClientID %>").set_value("");
                        document.getElementById("<%= hfCovGrpID.ClientID %>").value = "";
                        }
                    }

                    function RestrictEnterKey(sender, args) {
                        if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                            args.set_cancel(true);
                        }
                    }

                    function rbGenExcel_OnClientClicking(sender, args) {
                        if ($find("<%= rcbCovTreaty.ClientID %>").get_text().length >= 30) {
                            alert("Treaty does not exist 30 character.Please select other treaty");
                            return false;
                        }
                        else {
                            $find('<%= ralpCoverStateByLocRep.ClientID %>').show('<%= tblCoverStateByLocRep.ClientID  %>');
                            var AsofDate = "";
                            var try_desc = $find("<%= rcbCovTreaty.ClientID %>").get_text();
                            if ($find("<%= rdpCovAsofDate.ClientID %>").get_selectedDate() != null) {
                                AsofDate = $find("<%= rdpCovAsofDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                            }                            
                            var param = "+P_FOR_EXCEL=Y+AS_OF_DATE=" + AsofDate + "+GRP_ID=" + document.getElementById("<%= hfCovGrpID.ClientID %>").value + "+try_id=" + $find("<%= rcbCovTreaty.ClientID %>").get_value() + "+try_desc=" + try_desc + "+pln_typ_code=" + $find("<%= rcbCovPlanType.ClientID %>").get_value();
                            var trdxparam = "+P_FOR_EXCEL=Y" + "+P_AS_OF_DATE=" + AsofDate + "+P_GRP_ID=" + document.getElementById("<%= hfCovGrpID.ClientID %>").value + "+P_TRY_ID=" + $find("<%= rcbCovTreaty.ClientID %>").get_value() + "+P_TRY_DESC=" + try_desc + "+P_PLN_TYP_CODE=" + $find("<%= rcbCovPlanType.ClientID %>").get_value();                            
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunCoverageCountByLocRptReport(trdxparam, "xlsx", RunReportSuccess, RunReportFailure);                                            
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {                                            
                                            wsBackStage.GetReportFileName("coverage_count_by_loc_excel", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                    }
                                }
                            }
                            //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    wsBackStage.GetReportFileName("coverage_count_by_loc_excel", "DELIMITEDDATA+DELIMITED_HDR=NO", param, RunReportSuccess, RunReportFailure);
                                }
                                else {
                                    PageMethods.RunCoverageCountByLocRptReport(trdxparam, "xlsx", RunReportSuccess, RunReportFailure);
                                }
                            }
                        }
                    }

                    function RunReportSuccess(returnMsg) {
                        if (returnMsg.split("|")[0] == "SUCCESS") {
                            document.getElementById("<%= hfParam.ClientID %>").value = returnMsg.split("|")[1];
                        $find("<%= rbFile.ClientID  %>").click();
                    }
                    else {
                        alert(returnMsg.split("|")[1]);
                    }
                    $find('<%= ralpCoverStateByLocRep.ClientID %>').hide('<%= tblCoverStateByLocRep.ClientID  %>');
                    }

                    function RunReportFailure(returnMsg) {
                        $find('<%= ralpCoverStateByLocRep.ClientID %>').hide('<%= tblCoverStateByLocRep.ClientID  %>');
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

                    function rbGenPDF_OnClientClicking(sender, args) {

                        if ($find("<%= rcbCovTreaty.ClientID %>").get_text().length >= 30) {
                            alert("Treaty does not exist 30 character.Please select other treaty");
                            return false;
                        }
                        else {
                            $find('<%= ralpCoverStateByLocRep.ClientID %>').show('<%= tblCoverStateByLocRep.ClientID  %>');
                            wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                                var AsofDate = "";
                                var try_desc = $find("<%= rcbCovTreaty.ClientID %>").get_text();
                                if ($find("<%= rdpCovAsofDate.ClientID %>").get_selectedDate() == null) {
                                    AsofDate = retDate;
                                }
                                else {
                                    AsofDate = $find("<%= rdpCovAsofDate.ClientID %>").get_selectedDate();
                                }                                
                                var param = "+P_FOR_EXCEL=N+AS_OF_DATE=" + AsofDate.format("dd-MMM-yyyy") + "+GRP_ID=" + document.getElementById("<%= hfCovGrpID.ClientID %>").value + "+try_id=" + $find("<%= rcbCovTreaty.ClientID %>").get_value() + "+try_desc=" + try_desc + "+pln_typ_code=" + $find("<%= rcbCovPlanType.ClientID %>").get_value();
                                var trdxparam = "+P_FOR_EXCEL=N" + "+P_AS_OF_DATE=" + AsofDate.format("dd-MMM-yyyy") + "+P_GRP_ID=" + document.getElementById("<%= hfCovGrpID.ClientID %>").value + "+P_TRY_ID=" + $find("<%= rcbCovTreaty.ClientID %>").get_value() + "+P_TRY_DESC=" + try_desc + "+P_PLN_TYP_CODE=" + $find("<%= rcbCovPlanType.ClientID %>").get_value();                                
                                if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                    var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                    var i;
                                    for (i = 0; i < radioLength; i++) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                            if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                                PageMethods.RunCoverageCountByLocRptReport(trdxparam, "pdf", RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                            else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                                wsBackStage.GetReportFileName("coverage_count_by_loc_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                                                break;
                                            }
                                        }
                                    }
                                }
                                //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                                else {
                                    if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                        wsBackStage.GetReportFileName("coverage_count_by_loc_rpt", "PDF", param, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        PageMethods.RunCoverageCountByLocRptReport(trdxparam, "pdf", RunReportSuccess, RunReportFailure);
                                    }
                                }

                            }, function GetServerCurrentDateFailure(retVal) {
                                alert(retVal.get_message());
                            });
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
                </script>
            </telerik:RadScriptBlock>
            <table id="tblCoverStateByLocRep" runat="server">
                <tr>
                    <td>
                        <asp:Label ID="lblCovCountByLocRep" runat="server" Text="Coverage Count By Location Report">
                        </asp:Label>
                    </td>
                </tr>
                <tr>
                    <td>
                        <table>
                            <tr>
                                <td valign="top" style="width: 70px">
                                    <asp:Label ID="lblCovTreaty" runat="server" Text="Treaty">
                                    </asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbCovTreaty" runat="server" DataSourceID="sdsCovTreaty"
                                        AllowCustomText="true" DataValueField="try_id" EmptyMessage="" DataTextField="description"
                                        AppendDataBoundItems="true" Filter="StartsWith" Width="300px" MarkFirstMatch="true"
                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="1">
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsCovTreaty" runat="server" ProviderName="System.Data.OracleClient"
                                        SelectCommand="SELECT
	                                               try_id
	                                               , description
                                                   FROM
	                                                   treaties
                                                   ORDER BY
	                                                    description"></asp:SqlDataSource>
                                </td>
                            </tr>
                        </table>
                        <table>
                            <tr>
                                <td valign="top" style="width: 70px">
                                    <asp:Label ID="lblHCGroup" runat="server" Text="Group"></asp:Label>
                                </td>
                                <td valign="top" style="width: 155px">
                                    <UC:ucGroupForGrid ID="ucGrpForGrid" runat="server" />
                                </td>
                                <td valign="top">
                                    <telerik:RadTextBox ID="rtbCovGrpName" runat="server" ReadOnly="true" onkeydown="PreventBackSpaceTemp(this, event);"
                                        ClientEvents-OnKeyPress="RestrictEnterKey" Width="320px">
                                    </telerik:RadTextBox>
                                </td>
                            </tr>
                            <tr>
                                <td valign="top" style="width: 70px">
                                    <asp:Label ID="lblCovPlanType" runat="server" Text="Plan Type"></asp:Label>
                                </td>
                                <td valign="top">
                                    <telerik:RadComboBox ID="rcbCovPlanType" runat="server" DataSourceID="sdsCovPlanType"
                                        AllowCustomText="true" DataValueField="pln_typ_id" DataTextField="pln_typ_code"
                                        Filter="StartsWith" MarkFirstMatch="true" EmptyMessage="" AppendDataBoundItems="true"
                                        OnClientKeyPressing="OnClientKeyPressing" TabIndex="3" Width="155px">
                                    </telerik:RadComboBox>
                                    <asp:SqlDataSource ID="sdsCovPlanType" runat="server" ProviderName="System.Data.OracleClient"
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
                                    <asp:Label ID="lblCovAsofDate" runat="server" Text="As Of Date"></asp:Label>
                                </td>
                                <td valign="top" style="width: 60px">
                                    <telerik:RadDatePicker ID="rdpCovAsofDate" runat="server" Width="100px">
                                        <DateInput ID="diCovAsofDate" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                            TabIndex="4" MinDate="01-01-1990" MaxDate="12-31-3000">
                                        </DateInput>
                                    </telerik:RadDatePicker>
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
                                                <telerik:RadButton ID="rbGenPDF" runat="server" Text="Generate pdf" TabIndex="5"
                                                    ToolTip="Enter value for Generate pdf" OnClientClicking="rbGenPDF_OnClientClicking"
                                                    AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                            <td>
                                                <telerik:RadButton ID="rbGenExcel" runat="server" Text="Generate Excel" TabIndex="6"
                                                    ToolTip="Enter value for Generate Excel" OnClientClicking="rbGenExcel_OnClientClicking"
                                                    AutoPostBack="false">
                                                </telerik:RadButton>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <asp:HiddenField ID="hfCovGrpID" runat="server" />
            <asp:HiddenField ID="hfParam" runat="server" Value="" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
