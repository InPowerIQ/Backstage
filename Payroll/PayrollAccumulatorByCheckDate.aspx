<%@ Page Language="VB" AutoEventWireup="false" CodeFile="PayrollAccumulatorByCheckDate.aspx.vb"
    Inherits="Payroll_PayrollAccumulatorByCheckDate" %>

<%@ Register Src="~/Tools/Payroll/ucGroupsPayroll.ascx" TagName="ucGroupsPayroll"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmPayrollAccumulatorByCheckDate" runat="server">
    <div>
        <telerik:RadScriptManager ID="rsmPayrollAccumulatorByCheckDate" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
                </asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
                </asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxLoadingPanel ID="ralpPayrollAccumulatorByCheckDate" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadAjaxManager ID="ramPayrollAccumulatorByCheckDate" runat="server" AsyncPostBackTimeout="9000">
            <ClientEvents OnRequestStart="onRequestStart" />
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblPayrollAccumulatorByCheckDate">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblPayrollAccumulatorByCheckDate" LoadingPanelID="ralpPayrollAccumulatorByCheckDate" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadScriptBlock ID="rsbPayrollAccumulatorByCheckDate" runat="server">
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

                function onRequestStart(sender, args) {
                    if ((args.get_eventTarget().indexOf("rbReport") >= 0)) {
                        args.set_enableAjax(false);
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
                    }
                }

                function rcbPayrollGroups_DropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        $find("<%= rtbGroupname.ClientID %>").set_value("");                        
                    }
                }

                //called Pagemethod to get the count of Groups
                //Added by Poorna.K (10-07-2016) -- started

                function rbReport_OnClientClicking(sender, args) {
                    if ($find("<%= rdpCheckDate.ClientID%>").get_selectedDate() != null) {
                        $find("<%= ralpPayrollAccumulatorByCheckDate.ClientID%>").show("<%= tblPayrollAccumulatorByCheckDate.ClientID%>");
                        if ($find("<%= ucGroupsPayroll.ClientID %>" + "_rcbPayrollGroups").get_value() != "") {
                            PageMethods.GetCount($find("<%= ucGroupsPayroll.ClientID %>" + "_rcbPayrollGroups").get_value(), GetPageSuccess, GetPageFailure);
                        }
                        else {
                            CallReport();
                        }
                    }
                }

                function GetPageSuccess(retval) {
                    if (retval[0] == "SUCCESS") {
                        if (document.getElementById("<%= hfusername.ClientID %>").value != "ECS" && document.getElementById("<%= hfusername.ClientID %>").value != "YourRepName" && retval[1] != "0") {
                            $find("<%= ralpPayrollAccumulatorByCheckDate.ClientID%>").hide("<%= tblPayrollAccumulatorByCheckDate.ClientID%>");
                            alert("You do not have access to this group");
                            return false;
                        }
                        else
                            CallReport()
                    }
                    else {
                        $find("<%= ralpPayrollAccumulatorByCheckDate.ClientID%>").hide("<%= tblPayrollAccumulatorByCheckDate.ClientID%>");
                        alert(retval[0]);
                        return false;
                    }
                }

                function GetPageFailure(result) {
                    $find("<%= ralpPayrollAccumulatorByCheckDate.ClientID%>").hide("<%= tblPayrollAccumulatorByCheckDate.ClientID%>");
                    alert(result.get_message());
                    args.set_cancel(true);
                }

                function CallReport() {
                     if ($find("<%= rdpCheckDate.ClientID%>").get_selectedDate() != null) {
                         var grpid = $find("<%= ucGroupsPayroll.ClientID %>" + "_rcbPayrollGroups").get_value();
                         var checkdate = $find("<%= rdpCheckDate.ClientID%>").get_selectedDate();
                        var paramlist = "+P_GRP_ID=" + grpid + "+P_CHECK_DATE=" + checkdate.format("dd-MMM-yy") +
                         "+P_LTD_01=" + ((document.getElementById("<%= cbLife.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_YTD_01=" + ((document.getElementById("<%= cbAnnual.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_QTD_01=" + ((document.getElementById("<%= cbQtr1.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_QTD_02=" + ((document.getElementById("<%= cbQtr2.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_QTD_03=" + ((document.getElementById("<%= cbQtr3.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_QTD_04=" + ((document.getElementById("<%= cbQtr4.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_01=" + ((document.getElementById("<%= cbMth01.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_02=" + ((document.getElementById("<%= cbMth02.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_03=" + ((document.getElementById("<%= cbMth03.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_04=" + ((document.getElementById("<%= cbMth04.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_05=" + ((document.getElementById("<%= cbMth05.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_06=" + ((document.getElementById("<%= cbMth06.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_07=" + ((document.getElementById("<%= cbMth07.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_08=" + ((document.getElementById("<%= cbMth08.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_09=" + ((document.getElementById("<%= cbMth09.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_10=" + ((document.getElementById("<%= cbMth10.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_11=" + ((document.getElementById("<%= cbMth11.ClientID%>").checked == true) ? "Y" : "N") +
                         "+P_MTD_12=" + ((document.getElementById("<%= cbMth12.ClientID%>").checked == true) ? "Y" : "N") +
                            "+DELIMITED_HDR=YES";
                         var paramListTrdx = "+P_GRP_ID=" + grpid + "+P_CHECK_DATE=" +  checkdate.format("MM-dd-yyyy")+
                            "+P_LTD_01=" + ((document.getElementById("<%= cbLife.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_YTD_01=" + ((document.getElementById("<%= cbAnnual.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_QTD_01=" + ((document.getElementById("<%= cbQtr1.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_QTD_02=" + ((document.getElementById("<%= cbQtr2.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_QTD_03=" + ((document.getElementById("<%= cbQtr3.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_QTD_04=" + ((document.getElementById("<%= cbQtr4.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_01=" + ((document.getElementById("<%= cbMth01.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_02=" + ((document.getElementById("<%= cbMth02.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_03=" + ((document.getElementById("<%= cbMth03.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_04=" + ((document.getElementById("<%= cbMth04.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_05=" + ((document.getElementById("<%= cbMth05.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_06=" + ((document.getElementById("<%= cbMth06.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_07=" + ((document.getElementById("<%= cbMth07.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_08=" + ((document.getElementById("<%= cbMth08.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_09=" + ((document.getElementById("<%= cbMth09.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_10=" + ((document.getElementById("<%= cbMth10.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_11=" + ((document.getElementById("<%= cbMth11.ClientID%>").checked == true) ? "Y" : "N") +
                            "+P_MTD_12=" + ((document.getElementById("<%= cbMth12.ClientID%>").checked == true) ? "Y" : "N");
                         if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                            var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                            var i;
                            for (i = 0; i < radioLength; i++) {
                                if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                       PageMethods.RunPayrollAccumulatorByCheckDateReport(paramListTrdx, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                    else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                        wsBackStage.GetReportFileName("payroll_accumulator_report", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                                        break;
                                    }
                                }
                            }
                         }
                        else {
                            if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                wsBackStage.GetReportFileName("payroll_accumulator_report", "DELIMITEDDATA_ONLY", paramlist, RunReportSuccess, RunReportFailure);
                            }
                            else {
                             PageMethods.RunPayrollAccumulatorByCheckDateReport(paramListTrdx, RunReportSuccess, RunReportFailure);
                            }
                        }
                     }
                }

                function RunReportSuccess(retval) {
                    if (retval.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfParam.ClientID %>").value = retval.split("|")[1];
                        $find('<%=rbfile.ClientID %>').click();
                    }
                    else {
                        alert(retval.split("|")[1]);
                    }
                    $find("<%= ralpPayrollAccumulatorByCheckDate.ClientID%>").hide("<%= tblPayrollAccumulatorByCheckDate.ClientID%>");
                }

                function RunReportFailure(retval) {
                    $find("<%= ralpPayrollAccumulatorByCheckDate.ClientID%>").hide("<%= tblPayrollAccumulatorByCheckDate.ClientID%>");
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

                //-- End     
                                              
            </script>
        </telerik:RadScriptBlock>
        <table id="tblPayrollAccumulatorByCheckDate" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td align="left" width="80px" valign="top">
                                <asp:Label ID="lblCheckDate" runat="server" Text="Check Date"></asp:Label>
                            </td>
                            <td align="left" width="140px" valign="top">
                                <telerik:RadDatePicker ID="rdpCheckDate" runat="server" Width="110px" MinDate="01-01-1800"
                                    MaxDate="01-01-3000">
                                    <DateInput ID="diCheckDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                    </DateInput>
                                </telerik:RadDatePicker>
                                <asp:Label ID="lblMandCheckdate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                <asp:RequiredFieldValidator ID="rfvcheckdate" runat="server" ControlToValidate="rdpCheckDate"
                                    Display="Dynamic" ErrorMessage="<br/>Please enter check date" ForeColor="Red"></asp:RequiredFieldValidator>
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
                                <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="240px"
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
                            <td>
                                <asp:Label ID="lblSelectAccumulatorBuckets" runat="server" Text="[ Select Accumulator Buckets ]"></asp:Label>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbLife" runat="server" Text="Life" TabIndex="3" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbAnnual" runat="server" Text="Annual" TabIndex="4" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr1" runat="server" Text="Qtr 1" TabIndex="5" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr2" runat="server" Text="Qtr 2" TabIndex="6" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr3" runat="server" Text="Qtr 3" TabIndex="7" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbQtr4" runat="server" Text="Qtr 4" TabIndex="8" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td valign="top">
                                <table>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth01" runat="server" Text="Mth 01" TabIndex="9" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth02" runat="server" Text="Mth 02" TabIndex="10" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth03" runat="server" Text="Mth 03" TabIndex="11" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth04" runat="server" Text="Mth 04" TabIndex="12" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth05" runat="server" Text="Mth 05" TabIndex="13" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth06" runat="server" Text="Mth 06" TabIndex="14" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth07" runat="server" Text="Mth 07" TabIndex="15" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth08" runat="server" Text="Mth 08" TabIndex="16" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth09" runat="server" Text="Mth 09" TabIndex="17" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth10" runat="server" Text="Mth 10" TabIndex="18" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth11" runat="server" Text="Mth 11" TabIndex="19" />
                                        </td>
                                        <td width="100px" valign="top">
                                            <asp:CheckBox ID="cbMth12" runat="server" Text="Mth 12" TabIndex="20" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td width="130px">
                            </td>
                            <td align="right" valign="top" width="557px">
                                <telerik:RadButton ID="rbReport" runat="server" AutoPostBack="false" Text="Generate Report"
                                    TabIndex="21" OnClientClicking="rbReport_OnClientClicking">
                                </telerik:RadButton>
                                <asp:HiddenField ID="hfusername" runat="server" />
                                <asp:HiddenField ID="hfParam" runat="server" />
                                 <asp:HiddenField ID="hfDefaultToTrdx" runat="server"/>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
        <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
        </telerik:RadButton>
    </div>
    </form>
</body>
</html>
