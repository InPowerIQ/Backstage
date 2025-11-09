<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollAccumulatorBucketReport.aspx.vb"
    Inherits="Payroll_PayrollAccumulatorBucketReport" %>

<%@ Register Src="~/Tools/Payroll/ucGroupsPayroll.ascx" TagName="ucGroupsPayroll"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmPayrollAccumulatorBucketReport" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayrollAccumulatorBucketReport" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollAccumulatorBucketReport" runat="server">
        </telerik:RadAjaxLoadingPanel>        
        <telerik:RadScriptBlock ID="rsbPayrollAccumulatorBucketReport" runat="server">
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
                            var keyCode = evt.charcode || evt.keyCode;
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

                function rcbPayrollGroups_SelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        $find("<%= rtbGroupname.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                        document.getElementById("<%= hfGroupId.ClientID %>").value = sender.get_value();
                    }
                }

                function rcbPayrollGroups_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");
                        document.getElementById("<%= hfGroupId.ClientID %>").value = "";
                    }
                }

                // Added by Vignesh Babu.S.S on 10-07-2016 to check the page validation  -- Start
                function rbReport_OnClientClicking(sender, args) { 
                    if (!Page_ClientValidate("vgpayrAccBuckRep")) {
                        args.set_cancel(true);                       
                    }
                }

                // Added by Vignesh Babu.S.S on 10-07-2016 to Generate the Report 
                function rbReport_OnClientClicked(sender, args) {
                    $find("<%= ralpPayrollAccumulatorBucketReport.ClientID %>").show("<%= tblPayrollAccumulatorBucketReport.ClientID %>");
                    var groupID = document.getElementById("<%= hfGroupId.ClientID %>").value;
                    if (groupID != "") {
                        PageMethods.GetCount(groupID, GetPageSuccess, GetPageFailure);                        
                    }
                    else
                        payrAccBuckRep_reportGen()
                }

                function GetPageSuccess(retval) {
                    if (retval[0] == "SUCCESS") {
                        var pageUserName = document.getElementById("<%= hfUserName.ClientID %>").value;
                        if (pageUserName != "ECS" && pageUserName != "YourRepName" && retval[1] != "0") {
                            $find("<%= ralpPayrollAccumulatorBucketReport.ClientID %>").hide("<%= tblPayrollAccumulatorBucketReport.ClientID %>");
                            alert("You do not have access to this group");
                            return false;
                        }
                        else
                            payrAccBuckRep_reportGen()
                    }
                    else {
                        $find("<%= ralpPayrollAccumulatorBucketReport.ClientID %>").hide("<%= tblPayrollAccumulatorBucketReport.ClientID %>");
                        alert(retval[0]);
                        return false;                        
                    }                    
                }

                function GetPageFailure(result) {
                    $find("<%= ralpPayrollAccumulatorBucketReport.ClientID %>").hide("<%= tblPayrollAccumulatorBucketReport.ClientID %>");
                    alert(result.get_message());                   
                }

                function payrAccBuckRep_reportGen() {
                    var RepYear = $find("<%= rntbReportYear.ClientID %>").get_value();
                    if (RepYear != "") {
                        var GroupId = document.getElementById("<%= hfGroupId.ClientID%>").value;
                        var cbAnnualVal = ((document.getElementById("<%= cbAnnual.ClientID%>").checked == true) ? "Y" : "N");
                        var cbQtr01Val = ((document.getElementById("<%= cbQtr1.ClientID%>").checked == true) ? "Y" : "N");
                        var cbQtr02Val = ((document.getElementById("<%= cbQtr2.ClientID%>").checked == true) ? "Y" : "N");
                        var cbQtr03Val = ((document.getElementById("<%= cbQtr3.ClientID%>").checked == true) ? "Y" : "N");
                        var cbQtr04Val = ((document.getElementById("<%= cbQtr4.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth01Val = ((document.getElementById("<%= cbMth01.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth02Val = ((document.getElementById("<%= cbMth02.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth03Val = ((document.getElementById("<%= cbMth03.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth04Val = ((document.getElementById("<%= cbMth04.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth05Val = ((document.getElementById("<%= cbMth05.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth06Val = ((document.getElementById("<%= cbMth06.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth07Val = ((document.getElementById("<%= cbMth07.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth08Val = ((document.getElementById("<%= cbMth08.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth09Val = ((document.getElementById("<%= cbMth09.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth10Val = ((document.getElementById("<%= cbMth10.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth11Val = ((document.getElementById("<%= cbMth11.ClientID%>").checked == true) ? "Y" : "N");
                        var cbMth12Val = ((document.getElementById("<%= cbMth12.ClientID%>").checked == true) ? "Y" : "N");

                        var paramList = "+P_GRP_ID=" + GroupId + "+P_YEAR=" + RepYear +
                            "+P_YTD_01=" + cbAnnualVal + "+P_QTD_01=" + cbQtr01Val + "+P_QTD_02=" + cbQtr02Val + "+P_QTD_03=" + cbQtr03Val +
                            "+P_QTD_04=" + cbQtr04Val + "+P_MTD_01=" + cbMth01Val + "+P_MTD_02=" + cbMth02Val + "+P_MTD_03=" + cbMth03Val +
                            "+P_MTD_04=" + cbMth04Val + "+P_MTD_05=" + cbMth05Val + "+P_MTD_06=" + cbMth06Val + "+P_MTD_07=" + cbMth07Val +
                            "+P_MTD_08=" + cbMth08Val + "+P_MTD_09=" + cbMth09Val + "+P_MTD_10=" + cbMth10Val + "+P_MTD_11=" + cbMth11Val + "+P_MTD_12=" + cbMth12Val;

                        // If Show_Report_Button="Y" and Default_to_trdx ="Y(or)N"
                        // If NewTechnolgy and rdf radio buttons are created
                        if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                        PageMethods.CallTRDXStoredProcedure(GroupId, RepYear, cbAnnualVal, cbQtr01Val, cbQtr02Val, cbQtr03Val, cbQtr04Val, cbMth01Val,
                                            cbMth02Val, cbMth03Val, cbMth04Val, cbMth05Val, cbMth06Val, cbMth07Val, cbMth08Val, cbMth09Val, cbMth10Val, cbMth11Val,
                                            cbMth12Val, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("payroll_QTD_Accumulator_report", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                        }
                        //If Show_Report_Button="N" and Default_to_trdx ="Y(or)N"
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("payroll_QTD_Accumulator_report", "EXCEL", paramList, RunReportSuccess, RunReportFailure);
                            }
                            else {
                                PageMethods.CallTRDXStoredProcedure(GroupId, RepYear, cbAnnualVal, cbQtr01Val, cbQtr02Val, cbQtr03Val, cbQtr04Val, cbMth01Val,
                                    cbMth02Val, cbMth03Val, cbMth04Val, cbMth05Val, cbMth06Val, cbMth07Val, cbMth08Val, cbMth09Val, cbMth10Val, cbMth11Val,
                                    cbMth12Val, RunReportSuccess, RunReportFailure);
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
                    $find("<%= ralpPayrollAccumulatorBucketReport.ClientID %>").hide("<%= tblPayrollAccumulatorBucketReport.ClientID %>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPayrollAccumulatorBucketReport.ClientID %>").hide("<%= tblPayrollAccumulatorBucketReport.ClientID %>");
                    alert(retval.get_message());
                }
                // -- End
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
        <table id="tblPayrollAccumulatorBucketReport" runat="server" >
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="left" valign="top" style="width: 80px">
                                <asp:Label ID="lblReportyear" runat="server" Text="Report Year"></asp:Label>
                            </td>
                            <td align="left" width="140px" valign="top">
                                <telerik:RadNumericTextBox ID="rntbReportYear" runat="server" NumberFormat-DecimalDigits="0"
                                    MaxLength="4" TabIndex="1" Width="70px" NumberFormat-GroupSeparator="" Style="text-align: left;"
                                    ClientEvents-OnKeyPress=" RestrictEnterKey">                                    
                                </telerik:RadNumericTextBox>
                                <asp:Label runat="server" Text="*" ForeColor="Red" />
                                <asp:RequiredFieldValidator runat="server" ID="rfvReportYear" Font-Bold="false" ControlToValidate="rntbReportYear" ForeColor="Red" ValidationGroup="vgpayrAccBuckRep" Display="Dynamic" ErrorMessage="</br>Please enter payroll year"/>
                            </td>
                            <td align="left" width="50px" valign="top">
                                <asp:Label ID="lblGroup" runat="server" Text="Group"> </asp:Label>
                            </td>
                            <td align="left" width="150px" valign="top">
                                <uc:ucGroupsPayroll ID="ucGroupsPayroll" runat="server" />
                            </td>
                            <td width="10px">
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="260px"
                                    ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblSelectAccumulatorBuckets" runat="server" Text="[ Select Accumulator Buckets ]"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td align="left" width="218px" valign="top">
                                <asp:CheckBox ID="cbAnnual" runat="server" Text="Annual" TabIndex="3" />
                            </td>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr1" runat="server" Text="Qtr 1" TabIndex="4" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr2" runat="server" Text="Qtr 2" TabIndex="5" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr3" runat="server" Text="Qtr 3" TabIndex="6" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr4" runat="server" Text="Qtr 4" TabIndex="7" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth01" runat="server" Text="Mth 01" TabIndex="8" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth02" runat="server" Text="Mth 02" TabIndex="9" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth03" runat="server" Text="Mth 03" TabIndex="10" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth04" runat="server" Text="Mth 04" TabIndex="11" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth05" runat="server" Text="Mth 05" TabIndex="12" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth06" runat="server" Text="Mth 06" TabIndex="13" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth07" runat="server" Text="Mth 07" TabIndex="14" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth08" runat="server" Text="Mth 08" TabIndex="15" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth09" runat="server" Text="Mth 09" TabIndex="16" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth10" runat="server" Text="Mth 10" TabIndex="17" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth11" runat="server" Text="Mth 11" TabIndex="18" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth12" runat="server" Text="Mth 12" TabIndex="19" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="605px" align="right" valign="top">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="20"
                                     OnClientClicking="rbReport_OnClientClicking" OnClientClicked="rbReport_OnClientClicked" ValidationGroup="vgpayrAccBuckRep" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <asp:HiddenField ID="hfGroupId" runat="server" />
        <asp:HiddenField ID="hfParam" runat="server" />
        <asp:HiddenField ID="hfUserName" runat="server" />
        <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
