<%@ Page Language="VB" AutoEventWireup="false" CodeFile="EligibilityChangeReport.aspx.vb"
    Inherits="Payroll_EligibilityChangeReport" %>

<%@ Register Src="~/Tools/Payroll/ucGroupsPayroll.ascx" TagName="ucGroupsPayroll"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="frmEligibilityChangeReport" runat="server">
        <div>
            <telerik:RadScriptManager ID="rsmEligibilityChangeReport" runat="server" EnablePageMethods="true"
                AsyncPostBackTimeout="9000">
                <Scripts>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                    <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
                </Scripts>
            </telerik:RadScriptManager>
            <telerik:RadAjaxLoadingPanel ID="ralpEligibilityChangeReport" runat="server">
            </telerik:RadAjaxLoadingPanel>
            <telerik:RadScriptBlock ID="rsbEligibilityChangeReport" runat="server">
                <script type="text/javascript">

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

                    function PreventBackspaceTemp(sender, e) {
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
                            $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("name"));
                            document.getElementById("<%= hfAddGroupId.ClientID %>").value = sender.get_selectedItem().get_value();
                        }
                    }

                    function rcbPayrollGroups_DropDownClosed(sender, args) {
                        if (sender.get_value() == "") {
                            $find("<%= rtbGroupname.ClientID %>").set_value("");
                            document.getElementById("<%= hfAddGroupId.ClientID %>").value = "";
                        }
                    }

                    function OnClientKeyPressing(sender, args) {
                        if (sender.get_highlightedItem() != null) {
                            if (args.get_domEvent().keyCode == "9") {
                                sender.set_value(sender.get_highlightedItem().get_value());
                            }
                        }
                    }

                    function rcbRecordsUpdatedin_OnClientSelectedIndexChanged(sender, args) {
                        if (sender.get_value() != "CUSTOM_DATE") {
                            $find("<%= rdpFromdate.ClientID %>").set_selectedDate("");
                            $find("<%= rdpTodate.ClientID %>").set_selectedDate("");
                        }
                    }

                    function rbReport_OnClientClicking(sender, args) {
                        var rdpFromdate = $find("<%= rdpFromdate.ClientID %>").get_selectedDate();
                        var rdpTodate = $find("<%= rdpTodate.ClientID %>").get_selectedDate();
                        if ($find("<%= rcbRecordsUpdatedin.ClientID %>").get_value() == "CUSTOM_DATE") {
                            if (rdpFromdate == null) {
                                alert("Please enter From date");
                                return false;
                            }
                            else if (rdpTodate == null) {
                                alert("Please enter To date");
                                return false;
                            }
                        }

                        $find('<%= ralpEligibilityChangeReport.ClientID %>').show('<%= tblEligibilityChangeReport.ClientID %>');
                        var reportname = "";
                        if (document.getElementById("<%= rbAddress.ClientID %>").checked == true) {
                            reportname = "payroll_address_change_report";
                            trdxreportname = "PayrollAddressChangeReport";
                        }
                        else if (document.getElementById("<%= rbCoverage.ClientID %>").checked == true) {
                            reportname = "payroll_coverage_change_report";
                            trdxreportname = "PayrollCoverageChangeReport";
                        }
                        else {
                            reportname = "payroll_employment_change_report";
                            trdxreportname = "PayrollEmploymentChangeReport";
                        }
                        var Fromdate = "";
                        if (rdpFromdate != null) {
                            Fromdate = $find("<%= rdpFromdate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }
                        var Todate = "";
                        if (rdpTodate != null) {
                            Todate = $find("<%= rdpTodate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        }

                         // Added by Pavithra K, Kavitha S on 02-27-2020

                        if (document.getElementById("<%= rbpdf.ClientID %>").checked == true) {
                            var format = "PDF";
                            var trdxformat = "PDF";
                            var paramlist = "+P_DATE_RANGE_TYPE=" + $find("<%= rcbRecordsUpdatedin.ClientID %>").get_value() + "+P_GROUP_TYPE=" + $find("<%= rcbClientType.ClientID %>").get_value() + "+P_REPORT_OUTPUT=" + "PDF" + "+P_GRP_ID=" + document.getElementById("<%= hfAddGroupId.ClientID %>").value + "+P_FROM_DATE=" + Fromdate + "+P_UPTO_DATE=" + Todate;
                        }
                        else {
                            var format = "DELIMITEDDATA+DELIMITED_HDR=NO";
                            var trdxformat = "xlsx";
                            var paramlist = "+P_DATE_RANGE_TYPE=" + $find("<%= rcbRecordsUpdatedin.ClientID %>").get_value() + "+P_GROUP_TYPE=" + $find("<%= rcbClientType.ClientID %>").get_value() + "+P_REPORT_OUTPUT=" + "EXCEL" + "+P_GRP_ID=" + document.getElementById("<%= hfAddGroupId.ClientID %>").value + "+P_FROM_DATE=" + Fromdate + "+P_UPTO_DATE=" + Todate;
                        }
                        // Added by Gowtham RK on 05-19-2020 for PayrollCoverageChangeReport
                            if ($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").innerHTML.indexOf("rbTelerik") > 0) {
                                var radioLength = $($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]').length;
                                var i;
                                for (i = 0; i < radioLength; i++) {
                                    if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].checked == true) {
                                        if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbTelerik") {
                                            PageMethods.RunEligibilityChangeReport(paramlist, trdxreportname, trdxformat, RunReportSuccess, RunReportFailure);
                                            break;
                                        }
                                        else if ($($telerik.getElementByClassName(getRadWindow()._tableElement, "rwControlButtons").getElementsByTagName("li")).find('input[type="radio"]')[i].id == "rbLegacy") {
                                            if (document.getElementById("<%= rbpdf.ClientID %>").checked == true) {
                                                wsBackStage.GetReportFileName(reportname, "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                            else {
                                                wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportSuccess, RunReportFailure);
                                            }
                                            break;
                                        }
                                    }
                                }
                            }
                            // If Show_Report_Button = "N" and Default_to_trdx = "Y(or)N"
                            else {
                                if (document.getElementById("<%= hfDefaultToTrdx.ClientID %>").value == "N") {
                                    // To call rdf report
                                    if (document.getElementById("<%= rbpdf.ClientID %>").checked == true) {
                                        wsBackStage.GetReportFileName(reportname, "PDF", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                    else {
                                        wsBackStage.GetReportFileName(reportname, "DELIMITEDDATA+DELIMITED_HDR=NO", paramlist, RunReportSuccess, RunReportFailure);
                                    }
                                }
                                else {
                                    PageMethods.RunEligibilityChangeReport(paramlist, trdxreportname, trdxformat, RunReportSuccess, RunReportFailure);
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
                        $find('<%= ralpEligibilityChangeReport.ClientID %>').hide('<%= tblEligibilityChangeReport.ClientID %>');
                    }

                    function RunReportFailure(returnMsg) {
                        $find('<%= ralpEligibilityChangeReport.ClientID %>').hide('<%= tblEligibilityChangeReport.ClientID %>');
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


                </script>
            </telerik:RadScriptBlock>
            <table id="tblEligibilityChangeReport" runat="server">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <table>
                                                <tr>
                                                    <td align="left" width="130px" valign="top">
                                                        <asp:Label ID="lblReportOutput" runat="server" Text="Report Output:"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td>
                                                        <table>
                                                            <tr>
                                                                <td align="left" width="100px" valign="top">
                                                                    <asp:RadioButton ID="rbpdf" runat="server" Checked="true" GroupName="Export" Text="PDF"
                                                                        TabIndex="1" Font-Size="12px" Font-Names="Segoe UI" />
                                                                </td>
                                                                <td width="70px" align="left" valign="top">
                                                                    <asp:RadioButton ID="rbexcel" runat="server" Text="Excel" GroupName="Export" TabIndex="2"
                                                                        Font-Size="12px" Font-Names="Segoe UI" />
                                                                </td>
                                                            </tr>
                                                        </table>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>                                        
                                        <td>
                                            <table>
                                                <tr>
                                                    <td align="left" colspan="3" valign="top">
                                                        <asp:Label ID="lblReportForChangesin" runat="server" Text="Report For Changes in:"></asp:Label>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td align="left" width="90px" valign="top">
                                                                    <asp:RadioButton ID="rbAddress" runat="server" GroupName="Workers" Checked="true"
                                                                        TabIndex="3" Text="Address" Font-Size="12px" Font-Names="Segoe UI" />
                                                                </td>
                                                    <td width="95px" valign="top">
                                                                    <asp:RadioButton ID="rbCoverage" runat="server" Text="Coverage" TabIndex="4" GroupName="Workers"
                                                                        Font-Size="12px" Font-Names="Segoe UI" />
                                                                </td>
                                                    <td width="95px" valign="top">
                                                                    <asp:RadioButton ID="rbEmployment" runat="server" Text="Employment" TabIndex="5"
                                                                        GroupName="Workers" Font-Size="12px" Font-Names="Segoe UI" />
                                                                </td>
                                                 </tr>
                                            </table>
                                        </td>
                                    </tr>                                            
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <table style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td width="130px" valign="top">
                                                        <asp:Label ID="lblRecordsUpdatedin" runat="server" Text="Records Updated in:"></asp:Label>
                                                    </td>
                                                    <td align="left" width="183px" valign="top">
                                                        <telerik:RadComboBox ID="rcbRecordsUpdatedin" runat="server" Width="140px" TabIndex="6"
                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true"
                                                            HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing" OnClientSelectedIndexChanged="rcbRecordsUpdatedin_OnClientSelectedIndexChanged">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="Last 2 Days" Value="LAST_2DAYS" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Last 7 Days" Value="LAST_7DAYS" />
                                                                <telerik:RadComboBoxItem runat="server" Text="Given Range" Value="CUSTOM_DATE" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td width="82px" valign="top">
                                                        <asp:Label ID="lblClientType" runat="server" Text="Client Type"></asp:Label>
                                                    </td>
                                                    <td align="left" width="150px" valign="top">
                                                        <telerik:RadComboBox ID="rcbClientType" runat="server" TabIndex="7" Width="120px"
                                                            MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="OnClientKeyPressing"
                                                            Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true">
                                                            <Items>
                                                                <telerik:RadComboBoxItem runat="server" Text="ASO Only" Value="ASO_ONLY" Selected="true" />
                                                                <telerik:RadComboBoxItem runat="server" Text="ALL" Value="ALL" />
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
                                                    <td width="130px" valign="top">
                                                        <asp:Label ID="lblFromdate" runat="server" Text="From date"></asp:Label>
                                                    </td>
                                                    <td width="170px" valign="top" style="white-space: nowrap">
                                                        <telerik:RadDatePicker ID="rdpFromdate" runat="server" Width="110px" MinDate="01-01-1800"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diFromdate" runat="server" TabIndex="8" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress=" RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                       </td>
                                                    <td width="10px">
                                                    </td>
                                                    <td width="80px" valign="top">
                                                        <asp:Label ID="lblTodate" runat="server" Text="To date"></asp:Label>
                                                    </td>
                                                    <td align="left" width="150px" valign="top" style="white-space: nowrap">
                                                        <telerik:RadDatePicker ID="rdpTodate" runat="server" Width="110px" MinDate="01-01-1800"
                                                            MaxDate="01-01-3000">
                                                            <DateInput ID="diTodate" runat="server" TabIndex="9" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress=" RestrictEnterKey">
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                            <asp:CompareValidator ID="cvDate" runat="server" ControlToValidate="rdpTodate" Display="Dynamic"
                                                            ForeColor="Red" Type="Date" Operator="GreaterThanEqual" ControlToCompare="rdpFromdate"
                                                            ErrorMessage="<br/> Please Check the Date Range" ValidationGroup="valDate">
                                                        </asp:CompareValidator>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr>
                                                    <td width="130px" valign="top">
                                                        <asp:Label ID="lblGroup" runat="server" Text="Group"></asp:Label>
                                                    </td>
                                                    <td align="left" width="170px" valign="top">
                                                        <uc:ucGroupsPayroll ID="ucGroupsPayroll" runat="server" />
                                                    </td>
                                                    <td width="10px">
                                                    </td>
                                                    <td width="295px" align="left" valign="top">
                                                        <telerik:RadTextBox ID="rtbGroupname" runat="server" ReadOnly="true" Width="280px"
                                                            MaxLength="40" ClientEvents-OnKeyPress=" RestrictEnterKey" onkeydown="PreventBackspaceTemp(this,event);">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                    </table>
                    <table width="613px" style="table-layout: fixed;">
                        <tr>
                            <td align="right" valign="top">
                                <telerik:RadButton ID="rbReport" runat="server" Text="Generate Report" TabIndex="11"
                                    Font-Bold="true" ValidationGroup="valDate" OnClientClicking="rbReport_OnClientClicking" AutoPostBack="false">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
            <asp:HiddenField ID="hfAddGroupId" runat="server" />
            <asp:HiddenField ID="hfParam" runat="server" />
            <asp:HiddenField ID="hfDefaultToTrdx" runat="server" />
            <telerik:RadButton ID="rbFile" runat="server" Style="display: none;">
            </telerik:RadButton>
        </div>
    </form>
</body>
</html>
